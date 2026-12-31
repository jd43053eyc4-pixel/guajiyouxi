extends SceneTree

const J = preload("res://src/path.gd")
const TEST_SAVE := "res://.tools/test.json"

func _init():
	quit(1)
	seed(417)
	if not check_balance() or not check_migration() or not check_school(): return
	var g = J.new()
	for i in 200:
		var before = g.qi
		var hit = g.tap()
		assert(g.qi-before>=1 and g.qi-before<=(20 if hit[1] else 10))
	assert(g.step==0)
	assert(g.breakthrough())
	while g.step<3: g.tap()
	var q = g.qi
	g.advance(.49)
	assert(g.qi==q)
	g.advance(.011)
	assert(is_equal_approx(g.qi,q+5.5))
	g.stones=2500
	assert(g.build(6,5))
	assert(g.upgrade(0,2))
	assert(g.upgrade(3,1))
	assert(g.upgrade(4,1))
	assert(is_equal_approx(g.mult(),1.36*1.45*1.50))
	assert(g.brew(0))
	assert(not g.brew(1))
	g.advance(120.0)
	assert(g.pill==-1 and g.step<=10)
	g.auto_on=true
	g.advance(43200)
	assert(g.step==10 and g.qi>g.need())
	assert(g.floor_no==20 and g.climb()==0)
	g.save_game(TEST_SAVE)
	assert(not g.save_error)
	var h=J.new()
	var away=h.load_game(TEST_SAVE)
	print("Reload: ",away," delta ",h.qi-g.qi," grid ",h.grid==g.grid, " levels ",h.levels==g.levels)
	assert(away>=0 and absf(h.qi-g.qi)<.00001 and h.grid==g.grid and h.levels==g.levels)
	g.advance(123)
	for i in 246: h.advance(.5)
	assert(absf(g.qi-h.qi)<.00001 and absf(g.stones-h.stones)<.00001)
	for j in 5: assert(absf(g.funds[j]-h.funds[j])<.00001)
	h.step=20000
	assert("e" in h.amount(h.need()))
	print("Checks passed: progression, buffs, cap, upgrades, tower, save, offline, huge values")
	sim(false)
	sim(true)
	quit()

func check_balance() -> bool:
	var g=J.new()
	var prev:=g.need()
	for s in range(1,501):
		g.step=s
		var shown:float=g.need()*pow(10,g.unit_log())
		assert(shown>prev and shown/prev<1.8)
		prev=shown
	g=J.new()
	g.advance(1)
	assert(g.stones==2.0)
	g.qi=g.need()
	assert(g.breakthrough() and g.stones==142.0)
	assert(not g.breakthrough() and g.stones==142.0)
	g.step=22
	g.levels[4]=5
	var wallet:float=g.stones
	assert(g.climb()==44 and g.stones-wallet==7920.0)
	assert(g.climb()==0 and g.stones-wallet==7920.0)
	assert(is_equal_approx(g.income(),8.84))
	wallet=g.stones
	g.advance(120.0)
	assert(is_equal_approx(g.stones-wallet,1060.8))
	assert(g.build(6,0))
	assert(is_equal_approx(g.income(),11.624))
	print("Checked 500 adjacent targets, breakthrough, tower, pet, mine and passive earnings")
	return true

func check_migration() -> bool:
	var g=J.new()
	g.step=22
	g.qi=4733938.0
	g.stones=291
	g.levels[4]=5
	g.floor_no=44
	var legacy:={}
	for k in g.STATE: legacy[k]=g.get(k)
	var file:=FileAccess.open(TEST_SAVE,FileAccess.WRITE)
	file.store_string(JSON.stringify(legacy))
	file.close()
	var h=J.new()
	assert(h.load_game(TEST_SAVE)==43200)
	assert(h.step==23 and h.qi>0 and h.stones==436 and h.floor_no==44 and h.levels[4]==5)
	h.save_game(TEST_SAVE)
	var again=J.new()
	assert(again.load_game(TEST_SAVE)>=0 and again.step==23 and again.stones==436)
	h.step=3
	h.qi=76.0
	h.migrate_v1()
	assert(h.step==3 and h.qi/h.need()>=0.5)
	h.step=90
	h.qi=189440735755.3
	h.migrate_v1()
	assert(h.step==90 and h.qi>=h.need())
	print("Checked old saves, one-time payout, retained progress, and manual gate")
	return true

func reload_game(g):
	g.save_game(TEST_SAVE)
	var h=J.new()
	if g.save_error or h.load_game(TEST_SAVE)<0: return null
	return h

func check_school() -> bool:
	var g=J.new()
	assert(not g.school.explore(0))
	g.step=1
	assert(g.climb()==2 and g.school.visitor.level==1)
	var person:Dictionary=g.school.visitor.duplicate()
	assert(not g.school.resolve(2,true))
	g=reload_game(g)
	assert(g.school.visitor==person)
	g.step=10
	g.auto_on=true
	g.advance(1)
	assert(g.floor_no==20 and g.school.visitor==person)
	assert(g.school.rescue() and not g.school.rescue())
	g=reload_game(g)
	assert(g.school.visitor.saved and g.school.visitor.root==person.root)
	assert(g.school.resolve(20,false) and g.school.pupils.is_empty())
	assert(g.school.next_floor in range(24,29))
	g.advance(89)
	assert(not g.school.explore(20))
	g.advance(1)
	assert(g.school.explore(20) and g.school.resolve(20,false))

	# A returning 0.2.0 player with no new floors available.
	g=J.new()
	g.step=30
	g.floor_no=60
	g.stones=1610
	g.grid[0]=5
	g.levels[3]=4
	var old:={"balance_version":2}
	for k in g.STATE: old[k]=g.get(k)
	var file:=FileAccess.open(TEST_SAVE,FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	g=J.new()
	assert(g.load_game(TEST_SAVE)==43200 and g.grid[0]==5 and g.levels[3]==4)
	assert(g.step==30 and g.floor_no==60 and g.school.explore(g.floor_no))
	assert(g.climb()==0 and g.stones==1610 and not g.school.explore(60))
	assert(g.school.rescue() and g.school.resolve(60,true))
	g=reload_game(g)
	assert(g.school.pupils[0].job==g.school.pupils[0].gift)
	g.school.assign(0,0)
	assert(g.effect(5)>1.0)
	var passive:float=g.income()*30
	g.advance(29)
	assert(g.school.pupils[0].runs==0)
	g.advance(1)
	assert(g.school.pupils[0].runs==1 and g.stones>1610+passive)
	g.advance(18)
	assert(g.school.assign(0,1) and g.effect(5)==1.0)
	g=reload_game(g)
	assert(g.school.pupils[0].time==0 and g.school.pupils[0].job==1)
	var sword:float=g.sword_mult()
	g.advance(30)
	assert(g.school.blade_rank==1 and is_equal_approx(g.sword_mult(),sword*1.02))
	assert(g.school.graduate(0))
	g=reload_game(g)
	assert(g.school.pupils.is_empty() and is_equal_approx(g.sword_mult(),sword*1.02))
	g.advance(12)
	for i in 6:
		assert(g.school.explore(60) and g.school.rescue() and g.school.resolve(60,true))
		g.school.assign(i,i%3)
		g.advance(90)
	assert(g.school.explore(60) and g.school.rescue())
	assert(not g.school.resolve(60,true))
	g=reload_game(g)
	assert(g.school.pupils.size()==6 and g.school.visitor.saved)
	assert(g.school.graduate(0) and g.school.resolve(60,true))
	g.school.assign(5,2)
	g.encounter=2
	g.save_game(TEST_SAVE)
	var data=JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))
	data.last_time-=86400
	file=FileAccess.open(TEST_SAVE,FileAccess.WRITE)
	file.store_string(JSON.stringify(data,"",true,true))
	file.close()
	var h=J.new()
	var away:=h.load_game(TEST_SAVE)
	assert(away==43200 and g.school.cave_bonus==h.school.cave_bonus)
	h.advance(away)
	for i in 86400: g.advance(.5)
	assert(g.step==h.step and absf(g.qi-h.qi)<.00001 and absf(g.stones-h.stones)<.00001)
	assert(g.school.snapshot()==h.school.snapshot() and h.school.pupils[5].runs==1440)
	assert(h.school.records.size()==12 and h.school.skill(h.school.pupils[5])==10)
	var resumed=reload_game(h)
	assert(resumed.school.pupils[5].runs==1440 and absf(resumed.stones-h.stones)<.00001)
	data.school.pupils[1].job=99
	file=FileAccess.open(TEST_SAVE,FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	assert(J.new().load_game(TEST_SAVE)==-1)
	print("Checked v2 revisit, pending rescue, refusal, recruitment, jobs, graduation, full roster, corrupt data and 12h offline parity")
	return true

func sim(recruit:bool):
	seed(417)
	var g=J.new()
	g.step=3
	g.stones=80
	g.auto_on=true
	var duration=0
	while g.step<91 and duration<1000000:
		for i in 6:
			if g.grid[i]<0: g.build(5+i,i)
		g.advance(60)
		duration+=60
		if recruit and g.school.pupils.size()<g.school.LIMIT and g.school.rescue():
			g.school.resolve(g.floor_no,true)
		if g.breakthrough():
			print(g.title()," ",duration,"s,  ",g.levels,"  mult: ",g.mult())
	print("Simulated days ",duration/86400.0," disciples ",g.school.pupils.size())
