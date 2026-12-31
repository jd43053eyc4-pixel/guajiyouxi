extends RefCounted

const LIMIT := 6
const CYCLE := 30
const VISIT_DELAY := 90
const DUTIES := ["管理洞府","改良法宝","参悟功法"]
const CALLINGS := ["善理庶务","天生剑心","过目不忘"]
const NAMES := ["清禾","听澜","云岫","照川","明烛","望舒","知微","长风","星晚","临溪","怀瑾","无尘"]
const SURNAMES := ["沈","陆","苏","裴","温","谢","顾","林","叶","宁","江","柳"]
# Each encounter has a particular danger, a response, and a line after rescue.
const SCENES := [
	["石阶突然塌陷，一名散修悬在断壁边。","抛出缚灵索","多谢前辈！我差一点就松手了。"],
	["塔门紧闭，阵眼里传来微弱的敲击声。","破开困阵","我在阵里走了三天，终于见到天光了。"],
	["一名剑客气息紊乱，剑气正反噬经脉。","护住心脉","这一剑太急了。多谢前辈替我稳住心神。"],
	["寒雾涌进回廊，有人被冻在石灯下。","引火驱寒","方才听见铃响，我就知道有人来救我了。"],
	["灵火沿着残卷蔓延，守卷人被困在书架间。","引泉灭火","人和书都保住了，这份恩情我会记得。"],
	["幻境中，一名修士反复走向同一面石镜。","叩钟唤醒","原来那条回家的小路，只是镜里的幻影。"]
]
var pupils := []
var visitor := {}
var cooldown := 0
var next_floor := 1
var blade_rank := 0
var blade_points := 0
var records := []
var cave_bonus := 0.0
var last_report := ""

func note(msg:String):
	records.push_front(msg)
	if records.size()>12: records.pop_back()

func grade(root:int) -> String:
	if root>=95: return "天品"
	if root>=85: return "地品"
	if root>=70: return "玄品"
	return "黄品"

func skill(p:Dictionary) -> int:
	return mini(10,1+int(p.runs)/10)

func strength(p:Dictionary, duty:int) -> int:
	var points := 6+roundi(p.root*0.08)+skill(p)-1
	return roundi(points*1.5) if p.gift==duty else points

func building_bonus(p:Dictionary) -> float:
	# All six building types share this boost, and several multiply together.
	return strength(p,0)/5.0

func study_seconds(p:Dictionary) -> float:
	return strength(p,2)/8.0

func forge_need() -> int:
	return ceili(10.0*pow(1.65,blade_rank))

func recalc():
	cave_bonus=0
	for p in pupils:
		if p.job==0: cave_bonus+=building_bonus(p)

func encounter_at(level:int):
	if level<=0 or not visitor.is_empty(): return
	var who:String=SURNAMES.pick_random()+NAMES.pick_random()
	while pupils.any(func(p): return p.name==who):
		who=SURNAMES.pick_random()+NAMES.pick_random()
	var faces:=range(8)
	for p in pupils: faces.erase(p.face)
	visitor={"name":who,"level":level,"story":randi_range(0,SCENES.size()-1),
		"face":faces.pick_random(),"saved":false,"gift":randi_range(0,2),
		"root":randi_range(70 if pupils.is_empty() else 45,100),
		"job":-1,"runs":0,"time":0,"result":"尚未开始差事"}
	note("问道塔第 %d 层传来求救声。"%level)

func climb(previous:int,current:int):
	if current<=previous or not visitor.is_empty(): return
	if current>=next_floor:
		encounter_at(maxi(previous+1,next_floor))

func explore(level:int) -> bool:
	if level<1 or cooldown>0 or not visitor.is_empty(): return false
	encounter_at(randi_range(1,level))
	return true

func rescue() -> bool:
	if visitor.is_empty() or visitor.saved: return false
	visitor.saved=true
	note("救下%s，测得%s根骨 %d。"%[visitor.name,grade(visitor.root),visitor.root])
	return true

func resolve(level:int,accept:bool) -> bool:
	if visitor.is_empty() or (accept and (not visitor.saved or pupils.size()>=LIMIT)):
		return false
	if accept:
		visitor.job=visitor.gift
		pupils.append(visitor)
		note("%s拜入门下，开始%s。"%[visitor.name,DUTIES[visitor.job]])
		recalc()
	elif visitor.saved:
		note("%s拱手辞别，独自下山。"%visitor.name)
	visitor={}
	next_floor=level+randi_range(4,8)
	cooldown=VISIT_DELAY
	return true

func assign(index:int,duty:int) -> bool:
	if index<0 or index>=pupils.size() or duty<0 or duty>=DUTIES.size(): return false
	var p:Dictionary=pupils[index]
	if p.job==duty: return false
	p.job=duty
	p.time=0
	note("%s改任%s。"%[p.name,DUTIES[duty]])
	recalc()
	return true

func graduate(index:int) -> bool:
	if index<0 or index>=pupils.size(): return false
	note("%s出师下山，剑上铭纹留在门中。"%pupils[index].name)
	pupils.remove_at(index)
	recalc()
	return true

func harvest(p:Dictionary,game) -> int:
	var buildings:int=game.grid.size()-game.grid.count(-1)
	return roundi((10+buildings*2+game.rank_no()*6)*strength(p,0)/10.0)

func work(p:Dictionary,game,totals:Array):
	var power:=strength(p,p.job)
	match p.job:
		0:
			var collected:=harvest(p,game)
			game.stones+=collected
			totals[0]+=collected
			p.result="整理洞府，灵石 +"+game.fmt(collected)
		1:
			blade_points+=power
			totals[1]+=power
			var before:=blade_rank
			while blade_points>=forge_need():
				blade_points-=forge_need()
				blade_rank+=1
			p.result="淬炼青霄剑，锻造 +%d"%power
			if before!=blade_rank: p.result+=" · 铭纹升至 %d 重"%blade_rank
		2:
			var seconds:=study_seconds(p)
			var qi:float=11.0*game.mult()*seconds
			totals[2]+=seconds
			p.result="参悟心法，修为 +"+game.amount(qi)
			game.qi+=qi
			game.settle()
	var prev:=skill(p)
	p.runs+=1
	if skill(p)>prev:
		p.result+=" · 熟练度升至 %d"%skill(p)
		recalc()
	note(p.name+" "+p.result)

func second(game):
	if cooldown>0: cooldown-=1
	var completed:=0
	var totals:Array
	var old_rank:=blade_rank
	for p in pupils:
		p.time+=1
		if p.time>=CYCLE:
			p.time=0
			if completed==0: totals=[0,0,0.0]
			work(p,game,totals)
			completed+=1
	if completed==1:
		last_report=records.front()
	elif completed>1:
		var details:=PackedStringArray(["%d 名弟子回报"%completed])
		if totals[0]: details.append("灵石 +%d"%totals[0])
		if totals[1]: details.append("锻造 +%d"%totals[1])
		if blade_rank>old_rank: details.append("铭纹升至 %d 重"%blade_rank)
		if totals[2]: details.append("修炼 +"+game.trim_num(totals[2])+" 秒")
		last_report="  ·  ".join(details)

func snapshot() -> Dictionary:
	return {"pupils":pupils,"visitor":visitor,"cooldown":cooldown,"next_floor":next_floor,
		"blade_rank":blade_rank,"blade_points":blade_points,"records":records}

func load_person(p:Dictionary,member:bool) -> bool:
	if not p.has_all(["name","level","story","face","saved","gift","root","job","runs","time","result"]): return false
	for key in ["level","story","face","gift","root","job","runs","time"]: p[key]=int(p[key])
	return (p.face in range(8) and p.story in range(SCENES.size()) and p.gift in range(3)
		and (not member or p.job in range(3)) and p.root>=1 and p.root<=100)

func restore(data:Dictionary,level:int) -> bool:
	if data.is_empty():
		# Let returning players revisit immediately, even if auto-climb cleared the tower.
		next_floor=level+1
		return true
	if not data.has_all(snapshot().keys()) or not data.pupils is Array or data.pupils.size()>LIMIT: return false
	if not data.visitor is Dictionary or not data.records is Array: return false
	if not data.visitor.is_empty() and not load_person(data.visitor,false): return false
	for p in data.pupils:
		if not p is Dictionary or not load_person(p,true): return false
	pupils=data.pupils
	visitor=data.visitor
	cooldown=int(data.cooldown)
	next_floor=int(data.next_floor)
	blade_rank=int(data.blade_rank)
	blade_points=int(data.blade_points)
	records=data.records
	recalc()
	return true
