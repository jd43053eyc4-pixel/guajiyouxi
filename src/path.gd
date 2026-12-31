extends RefCounted

# Stored qi is measured in units of the current realm. Only the display
# needs the (potentially unbounded) decimal exponent of those units.
const SAVE := "user://journey.json"
const REALMS := ["凡人","炼气","筑基","金丹","元婴","化神","炼虚","合体","大乘","渡劫",
	"人仙","地仙","天仙","真仙","金仙","太乙金仙","大罗金仙","仙尊","仙帝",
	"神人","真神","天神","神王","神皇","神尊","神帝","创世神","准圣","圣人","天道","大道","道祖"]
const NUM := ["零","一","二","三","四","五","六","七","八","九","十"]
const NAMES := ["吐纳术","聚灵诀","长生经","本命剑","灵狐","聚灵阵","灵石矿","丹房","炼器阁","灵兽园","藏经阁"]
const COST := [25,180,1200,80,100,60,90,120,190,230,260]
const GROW := [1.50,1.59,1.70,1.48,1.50,1.64,1.75,1.7,1.7,1.7,1.7]
const PILL := ["凝气丹","青阳丹","九转金丹"]
const PILLCOST := [90,900,7200]
const POWER := [2,4,8]
const EVENTS := ["天降灵雨","大道顿悟","灵石矿脉","时间乱流"]
const WEIGHTS := ["功法","炼器","灵宠","洞府","炼丹"]
const GROUPS := [[0,1,2],[3],[4],[5,6,7,8,9,10],[]]
const OFFLINE_LIMIT := 43200
const BASE_STEP := 1.008
const PERM_STEP := 1.006
const BASE_REALM := 1.06
const PERM_REALM := 1.03
const STEP_SCALE := BASE_STEP * PERM_STEP
const REALM_SCALE := BASE_REALM * PERM_REALM
const EARLY_GROWTH := 1.59
const TAPER_AT := 18
const ASCENSION := 90
const MINE_BONUS := 0.6
const PET_YIELD := 0.20
const FLOOR_YIELD := 0.05
const BALANCE_VERSION := 2
var school := preload("res://src/school.gd").new()
var step := 0
var qi := 0.0
var stones := 0.0
var levels := [0,0,0,0,0,0,0,0,0,0,0]
var grid := []
var floor_no := 0
var pill := -1
var pill_time := 0.0
var rain := 0.0
var encounter := -1
var next_event := 68.0
var auto_on := false
var shares := [30,20,20,20,10]
var funds := [0.0,0.0,0.0,0.0,0.0]
var auto_pill := 0
var auto_tower := true
var sound := true
var pinned := false
var tick := 0.0
var half := false
var last_time := 0
var notices := []
var save_error := false

func _init():
	grid.resize(24)
	grid.fill(-1)

func rank_no(s := -1) -> int:
	return ceili((step if s < 0 else s) / 10.0)

func title(s := -1) -> String:
	if s < 0: s = step
	var r := rank_no(s)
	if r == 0: return "凡人"
	if r >= REALMS.size(): return "超脱 · %d 重天" % (r-REALMS.size()+1) + "  " + NUM[(s-1)%10+1] + "层"
	return REALMS[r] + " · " + NUM[(s-1)%10+1] + "层"

func world() -> String:
	var r := rank_no()
	return "凡界" if r < 10 else ("仙界" if r < 19 else ("神界" if r < 27 else "超脱"))

func major() -> bool:
	return step % 10 == 0

func unit_log() -> float:
	return (step*log(STEP_SCALE) + rank_no()*log(REALM_SCALE))/log(10.0)

func trim_num(x: float) -> String:
	if x >= 10000: return "%.0f" % x
	if x >= 100: return ("%.1f" % x).trim_suffix(".0")
	return ("%.2f" % x).trim_suffix("0").trim_suffix("0").trim_suffix(".")

func fmt(v: float, exp10 := 0.0) -> String:
	if v <= 0.0: return "0"
	var mag := log(v)/log(10.0) + exp10
	if mag >= 16.0:
		return trim_num(pow(10.0, mag-floor(mag))) + "e" + str(floori(mag))
	var tier := clampi(floori((mag+0.0000001)/4.0),0,3)
	var n := v*pow(10.0,exp10-4*tier)
	return (str(roundi(n)) if tier == 0 and n >= 10 else trim_num(n)) + ["","万","亿","万亿"][tier]

func amount(v: float) -> String:
	return fmt(v,unit_log())

func building(i:int) -> int:
	return grid.count(i)

func effect(i:int) -> float:
	return building(i) * (1.0+0.32*levels[i]) * (1.0+school.cave_bonus/100.0)

func book_mult() -> float:
	return 1.0+(levels[0]*0.18 + levels[1]*0.44 + levels[2]*1.05)*(1.0+0.12*effect(10))

func sword_mult() -> float:
	return (1.0+levels[3]*0.45*(1.0+0.12*effect(8)))*(1.0+school.blade_rank*0.02)

func pet_mult() -> float:
	return 1.0+levels[4]*0.5*(1.0+0.12*effect(9))

func cave_mult() -> float:
	return 1.0+effect(5)*0.22

func tower_mult() -> float:
	return 1.0+floor_no*0.08

func mult() -> float:
	var buff := float(POWER[pill]) if pill >= 0 else 1.0
	return book_mult()*sword_mult()*pet_mult()*cave_mult()*tower_mult()*buff*(10.0 if rain>0 else 1.0)

func perm_log() -> float:
	return (step*log(PERM_STEP)+rank_no()*log(PERM_REALM))/log(10.0)

func need() -> float:
	# Match slopes at the transition from geometric to polynomial growth.
	# Late realms use a lower exponent so waits do not grow faster after ascension.
	var target := 210.0 * pow(EARLY_GROWTH, mini(step,TAPER_AT))
	if step>TAPER_AT:
		target *= pow(float(mini(step,ASCENSION))/TAPER_AT, TAPER_AT*log(EARLY_GROWTH))
	if step>ASCENSION:
		target *= pow(float(step)/ASCENSION,5.0)
	return target

func base_income() -> float:
	return 2.0 + step*0.12

func mine_income() -> float:
	return base_income()*effect(6)*MINE_BONUS

func pet_income() -> float:
	return levels[4]*PET_YIELD

func tower_income() -> float:
	return floor_no*FLOOR_YIELD

func training_income() -> float:
	return 1.0 if step>=3 else 0.0

func income() -> float:
	return base_income()+mine_income()+pet_income()+tower_income()+training_income()

func tap_stones() -> int:
	return 1+rank_no()

func rise_stones() -> int:
	return (30+5*(step+1))*(4 if major() else 1)

func climb_reward() -> int:
	var count := maxi(0,step*2-floor_no)
	return count*(floor_no*2+count+1)*4

func price(i:int, count:=1) -> float:
	var rate:float = GROW[i]
	return ceil(COST[i]*pow(rate,levels[i])*(pow(rate,count)-1.0)/(rate-1.0)-0.0000001)

func build_price(i:int) -> float:
	return round(COST[i]*0.65*pow(1.9,building(i)))

func affordable(i:int, wallet:float) -> int:
	var rate:float = GROW[i]
	var n := maxi(0,floori(log(1.0+floor(wallet)*(rate-1.0)/(COST[i]*pow(rate,levels[i])))/log(rate)+0.00000001))
	return n if n == 0 or price(i,n) <= wallet else n-1

func upgrade(i:int, n:int) -> bool:
	if i >= 5 and not grid.has(i): return false
	if n == 0: n = affordable(i,stones)
	if n <= 0 or price(i,n)>stones: return false
	spend(price(i,n))
	levels[i] += n
	return true

func build(i:int, cell:int) -> bool:
	if grid[cell] != -1 or stones < build_price(i): return false
	spend(build_price(i))
	grid[cell] = i
	return true

func brew(i:int) -> bool:
	if pill_time>0 or stones<PILLCOST[i]: return false
	spend(PILLCOST[i])
	pill_time = round(120.0*(1.0+0.18*effect(7)))
	pill = i
	return true

func climb() -> int:
	var count := maxi(0,step*2-floor_no)
	if count > 0:
		stones += climb_reward()
		school.climb(floor_no,floor_no+count)
		floor_no += count
	return count

func spend(v:float):
	var fraction := 1.0-v/maxf(stones,0.001)
	stones = maxf(0.0,stones-v)
	for i in 5: funds[i] *= maxf(0.0,fraction)

func breakthrough() -> bool:
	if not major() or qi<need(): return false
	rise()
	settle()
	return true

func rise():
	var reward := rise_stones()
	stones += reward
	qi = maxf(0.0,(qi-need())/(STEP_SCALE*(REALM_SCALE if major() else 1.0)))
	step += 1
	var msg := "突破至 " + title() if step!=3 else "炼气三层 · 已开启自动修炼"
	notices.append(msg+"  ·  灵石 +%d"%reward)

func settle():
	while not major() and qi >= need(): rise()

func tap() -> Array:
	var crit := randi_range(1,10) == 1
	var add := randi_range(1,10)*mult()*(2.0 if crit else 1.0)
	var label := amount(add)
	qi += add
	var reward := tap_stones()*(2 if crit else 1)
	stones += reward
	settle()
	return [label,crit,reward]

func automate():
	if auto_tower: climb()
	for g in 4:
		if shares[g] <= 0: continue
		var pick := -1
		var low := INF
		for i in GROUPS[g]:
			if i >= 5 and not grid.has(i): continue
			var cost := price(i)
			if cost < low:
				pick = i
				low = cost
		if pick >= 0 and low <= funds[g] and low <= stones:
			stones -= low
			funds[g] -= low
			levels[pick] += 1
	if pill < 0 and funds[4]>=PILLCOST[auto_pill] and stones>=PILLCOST[auto_pill]:
		funds[4] -= PILLCOST[auto_pill]
		# The budget is debited here; do not reduce the other four reserves.
		stones -= PILLCOST[auto_pill]
		pill_time = round(120.0*(1.0+0.18*effect(7)))
		pill = auto_pill

func advance(seconds:float):
	tick += seconds
	while tick >= 0.5:
		tick -= 0.5
		half = not half
		var gain := income()*0.5
		stones += gain
		if step>=3:
			qi += 5.5*mult()
			settle()
		if pill>=0:
			pill_time = maxf(0,pill_time-0.5)
			if pill_time == 0: pill = -1
		if rain>0: rain = maxf(0,rain-0.5)
		if encounter<0:
			next_event -= 0.5
			if next_event<=0:
				encounter = randi_range(0,3) if step>=3 else 2
		if auto_on:
			var total := 0
			for w in shares: total += w
			if total>0:
				for g in 5: funds[g] += gain*shares[g]/total
			if not half: automate()
		if not half and (not school.pupils.is_empty() or school.cooldown>0):
			school.second(self)

func claim() -> String:
	var e := encounter
	if e < 0: return ""
	encounter = -1
	next_event = randi_range(150,300)
	var msg:String = EVENTS[e]+" · "
	match e:
		0:
			rain += 60
			msg += "修炼 ×10，持续 60 秒"
		2:
			var bonus := 120.0*income()
			stones += bonus
			msg += "灵石 +" + fmt(bonus)
		1,3:
			var t := 1800 if e==1 else 7200
			var bonus := 11.0*mult()*t
			qi += bonus
			msg += "修为 +" + amount(bonus)
			if e==3: stones += income()*t
			settle()
	return msg

const STATE := ["step","qi","stones","levels","grid","floor_no","pill","pill_time",
	"rain","encounter","next_event","auto_on","shares","funds","auto_pill","auto_tower",
	"sound","pinned","tick","half","last_time"]

func save_game(path:=SAVE):
	var data := {"balance_version":BALANCE_VERSION,"school":school.snapshot()}
	last_time = int(Time.get_unix_time_from_system())
	for key in STATE: data[key] = get(key)
	var file := FileAccess.open(path+".tmp",FileAccess.WRITE)
	if file == null:
		save_error = true
		return
	file.store_string(JSON.stringify(data,"",true,true))
	file.flush()
	var ok := file.get_error()==OK
	file.close()
	save_error = not ok or DirAccess.rename_absolute(ProjectSettings.globalize_path(path+".tmp"),ProjectSettings.globalize_path(path)) != OK

func migrate_v1():
	# Retain the greater of time earned and progress through the previous bar.
	var old_target:float
	if step<3:
		old_target=[210.0,355.0,520.0][step]
	else:
		var x := (step-2)/98.0
		old_target=11.0*(12.0+17000.0*pow(x,2.1))*(1.0+1910000.0*pow(x,3.8))
	qi *= maxf(1.0,need()/old_target)
	settle()

func load_game(path:=SAVE) -> int:
	if not FileAccess.file_exists(path): return 0
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary or not data.has_all(STATE): return -1
	for key in ["levels","grid","funds","shares"]:
		if not data[key] is Array or data[key].size()!=get(key).size(): return -1
		for j in data[key].size():
			if key!="funds": data[key][j] = int(data[key][j])
	for key in STATE:
		var val = data[key]
		if typeof(get(key)) == TYPE_INT: val = int(val)
		set(key,val)
	if int(data.get("balance_version",1))<2: migrate_v1()
	if not data.get("school",{}) is Dictionary or not school.restore(data.get("school",{}),floor_no): return -1
	return clampi(int(Time.get_unix_time_from_system())-last_time,0,OFFLINE_LIMIT)
