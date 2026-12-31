extends "res://src/ink.gd"

const Journey = preload("res://src/path.gd")
var game := Journey.new()
var page := 0
var batch := 1
var chosen := 5
var moving := -1
var mini := false
var ledger := false
var pulse := 0.0
var motes := []
var floating := []
var sect := game.school
var burst := 0.0
var crit_flash := 0.0
var tower_flash := 0.0
var report_flash := 0.0
var dialog := ""
var selected := 0
const BUILD_ICONS := ["lotus","stone","vase","blade","paw","book"]
const BUILD_EFFECTS := ["修炼速度 +22%","基础灵石产量 +60%","丹药时长 +18%","本命剑加成 +12%","灵宠加成 +12%","功法加成 +12%"]

func clock_text(t:float) -> String:
	var s := ceili(t)
	return ("%d:%02d:%02d" % [s/3600,s/60%60,s%60]) if s>=3600 else ("%02d:%02d" % [s/60,s%60])

func top_icon(id:String, glyph:String, x:int, tip:String,active:=false,y:=32):
	var over := hit(id,Rect2(x-21,y-20,42,40),tip)
	if over or active: draw_circle(Vector2(x,y),18,Color("f1e2d4"))
	icon(glyph,x,y,RED if over or active else MUTED,21)

func frame():
	draw_texture_rect(PAPER,Rect2(0,0,1280,720),false)
	draw_rect(Rect2(0,0,195,720),Color("c2b79224"))
	draw_texture_rect(SEAL,Rect2(18,30,31,31),false)
	text("挂机修仙",116,45,31,INK,0,bold)
	ornament(98,86,154)
	for i in [0,1,2,3,4,5,6,9,7,8]:
		var y:int = 120+i*55 if i<7 else (505 if i==9 else 603+(i-7)*62)
		var over := hit("tab%d"%i,Rect2(9,y-26,178,52))
		if i==page or over:
			draw_texture_rect(TAB,Rect2(6,y-27,183,54),false,RED if i==page else Color("deceba99"))
		var col := WHITE if i==page else INK
		icon(ICONS[i],54,y,col,26)
		text(TABS[i].left(1)+"  "+TABS[i].substr(1) if i!=7 else TABS[i],91,y,24,col,-1,bold)
		if i==7 and game.auto_on: draw_circle(Vector2(171,y),3.5,WHITE if i==page else JADE)
		if i==6 and not sect.visitor.is_empty():
			draw_circle(Vector2(173,y-13),5,WHITE if i==page else RED)
	ornament(98,555,143)
	draw_line(Vector2(195,0),Vector2(195,720),HAIR,1)
	var open_income := hit("ledger",Rect2(210,5,373,54))
	if open_income or ledger: draw_rect(Rect2(210,5,373,54), Color(JADE,.06))
	icon("stone",236,32,JADE,26)
	text("灵石",260,32,18,INK,-1)
	text(game.fmt(game.stones),314,31,23,INK,-1,sans,126)
	var dx:=minf(126,sans.get_string_size(game.fmt(game.stones),0,-1,23).x)
	text("+"+game.trim_num(game.income())+" / 秒",330+dx,33,16,JADE,-1,sans,73 if dx>100 else 95)
	text("收起" if ledger else "明细",552,32,15,JADE)
	rule(537,45,30,Color(JADE,.5))
	if game.pill>=0: text(game.PILL[game.pill]+" ×%d  "%game.POWER[game.pill]+clock_text(game.pill_time),684,32,16,RED,0,sans,180)
	if game.rain>0: text("灵雨 ×10  "+clock_text(game.rain),866,32,16,JADE)
	top_icon("sound","sound" if game.sound else "mute",1063,"关闭音效" if game.sound else "开启音效")
	top_icon("pin","pin",1117,"取消置顶" if game.pinned else "窗口置顶",game.pinned)
	top_icon("mini","mini",1171,"迷你挂机")
	top_icon("full","expand",1225,"全屏 / 窗口    F11")
	rule(196,63,1084)

func income_detail():
	draw_rect(Rect2(196,64,1084,656),Color("142b2e33"))
	draw_rect(Rect2(220,77,494,453),Color("1a231f25"))
	panel(216,72,494,453,Color("fcfaef"),GOLD)
	icon("stone",254,109,JADE,25)
	text("灵石来源",280,109,24,INK,-1,bold)
	text("合计  +"+game.trim_num(game.income())+" / 秒",676,109,18,JADE,1)
	rule(248,139,428)
	var names:=["境界俸禄","自动修炼","洞府灵矿","灵狐寻宝","问道塔供奉"]
	var details:=["随境界提升","炼气三层开启","已建 %d 座"%game.building(6),"灵狐 %d 级"%game.levels[4],"已登 %d 层"%game.floor_no]
	var rates:=[game.base_income(),game.training_income(),game.mine_income(),game.pet_income(),game.tower_income()]
	for i in 5:
		var y:=169+i*39
		text(names[i],248,y,18,INK,-1)
		text(details[i],387,y,15,MUTED,-1)
		text("+"+game.trim_num(rates[i])+" / 秒",676,y,17,JADE if rates[i]>0 else DIM,1)
	rule(248,355,428)
	text("额外收入",248,387,21,RED,-1,bold)
	text("点击修炼 +%d，暴击翻倍    ·    下次突破 +%d"%[game.tap_stones(),game.rise_stones()],248,429,16,INK,-1,sans,425)
	var extra:=0
	for p in sect.pupils:
		if p.job==0: extra+=sect.harvest(p,game)
	var line:="弟子理事  +%d 灵石 / 30 秒    ·    登塔、奇遇另计"%extra if extra>0 else "登塔、奇遇和派弟子管理洞府也可获得灵石。"
	text(line,248,462,16,MUTED,-1,sans,425)
	text("点击任意位置收起",463,500,14,DIM)

func progress(x:float,y:float,w:float,small:=false):
	var f := minf(1,game.qi/game.need())
	text("修为",x,y,17 if small else 21,INK,-1,bold)
	text(game.amount(game.qi)+" / "+game.amount(game.need()),x+w/2,y,16 if small else 20,INK,0,sans,w-133)
	text("%.1f%%"%(f*100),x+w,y,15 if small else 17,RED,1)
	var yy := y+22 if small else y+31
	var h := 6 if small else 10
	draw_rect(Rect2(x,yy,w,h),Color("ded9c8"))
	draw_rect(Rect2(x,yy,w*f,h),RED)
	if f>0.0:
		jewel(x+w*f,yy+h/2.0,h*0.81,RED)
		jewel(x+w*f,yy+h/2.0,h*0.37,WHITE)

func ready_up() -> bool:
	return game.major() and game.qi>=game.need()

func rate_text() -> String:
	return game.amount(game.mult()*11.0)+"/秒" if game.step>=3 else "尚未开启"

func aura(ctr:Vector2):
	if game.step>=3:
		for i in 8:
			var t:=fmod(elapsed*.42+i*.125,1.0)
			var angle:=elapsed*.56+i*TAU/8
			var pos:=ctr+Vector2(cos(angle),sin(angle)*.76)*(149-59*t)
			jewel(pos.x,pos.y,2+1.6*sin(t*PI),Color(JADE,sin(t*PI)*.74))
	if pulse>0 or crit_flash>0:
		var phase:=maxf(pulse,crit_flash)
		var c:=Color("cb891c") if crit_flash>0 else JADE
		draw_arc(ctr,94+(1-phase)*43,0,TAU,96,Color(c,phase*.85),3*phase+.3,true)
		draw_circle(ctr,99,Color(c,.13*phase))
	if burst>0:
		var phase:=1-burst
		for i in 24:
			var v:=Vector2.from_angle(i*TAU/24+.24*phase)
			var r:=94+(1-burst*burst)*(62+i%4*11)
			draw_line(ctr+v*r,ctr+v*(r+burst*23),Color(GOLD,burst),2,true)
			jewel(ctr.x+v.x*r,ctr.y+v.y*r,burst*6,Color(RED,burst))
		draw_arc(ctr,104+phase*75,0,TAU,128,Color(GOLD,burst),2.3,true)

func school_shortcut():
	var pending:=not sect.visitor.is_empty()
	if pending:
		var p:=sect.visitor
		portrait(p.face,348,545,96)
		button("visit","查看根骨" if p.saved else "塔中求救",254,604,188,42,true)
	elif not sect.pupils.is_empty():
		var count:=mini(3,sect.pupils.size())
		for i in count:
			var x:=348+(i-(count-1)*.5)*55
			var lift:=0.0
			if report_flash>0 and sect.pupils[i].time==0:
				lift=sin((1.0-report_flash)*PI)*9
				jewel(x,495-lift,5*report_flash,Color(GOLD,report_flash))
			portrait(sect.pupils[i].face,x,553-lift,78)
		button("tab9","门下弟子  %d"%sect.pupils.size(),254,604,188,42)
	elif game.floor_no>0 and sect.cooldown==0:
		icon("tower",348,563,JADE,38)
		button("visit","入塔历练",254,604,188,42)

func hero():
	draw_texture_rect(VALLEY,Rect2(196,64,1084,656),false)
	ornament(652,105,68)
	ornament(824,105,68)
	text(game.world().left(1)+"  "+game.world().right(1),738,105,20,RED,0,bold)
	text(game.title(),738,161,49,INK,0,bold,440)
	var ctr := Vector2(738,318)
	aura(ctr)
	for radius in [102,108]:
		draw_arc(ctr,radius,.16,TAU-.16,112,Color("a586513f"),1.1,true)
	for i in 24:
		var v := Vector2.from_angle(i*PI/12)
		if i%6==0:
			var j := ctr+v*105
			jewel(j.x,j.y,5,Color("b59760"))
			jewel(j.x,j.y,2,WHITE)
		else: draw_line(ctr+v*102,ctr+v*108,Color("a586515b"),1,true)
	var s := 178.0*(1.0-pulse*0.065+burst*0.07+crit_flash*0.045)
	draw_texture_rect(SAGE,Rect2(738-s/2,418-s,s,s),false)
	for p in motes:
		var v:Vector2 = ctr+Vector2(0,28)+p.dir*pow(p.t,1.4)
		draw_line(v,v+p.dir*0.065,Color("6fbb997a"),2,true)
		draw_circle(v,2.7,JADE)
		draw_circle(v,1.45,WHITE)
	progress(492,461,492)
	for i in 3:
		var x := 554+i*184
		var stats := ["每次点击","自动修炼","总倍率"]
		var vals := [game.amount(game.mult())+" ~ "+game.amount(game.mult()*10),rate_text(),"×"+game.fmt(game.mult(),game.perm_log())]
		text(stats[i],x,535,15,MUTED)
		text(vals[i],x,562,18,INK if i!=1 else JADE,0,sans,172)
		if i<2: draw_line(Vector2(x+92,533),Vector2(x+92,565),HAIR,1)
	var over := hit("cultivate",Rect2(607,586,262,68))
	draw_texture_rect(BRUSH,Rect2(607,586,262,68),false,Color("c24433") if over else RED)
	text("飞 升" if ready_up() and game.step==game.ASCENSION else ("突 破 境 界" if ready_up() else "点 击 修 炼"),738,620,26,WHITE,0,bold)
	jewel(650,620,4,Color("ebc8a9"))
	jewel(826,620,4,Color("ebc8a9"))
	var tip := "点击画面或按空格修炼  ·  炼气三层开启自动修炼" if game.step<3 else "每 0.5 秒自动修炼  ·  下个境界："+game.title(game.step+1)
	if ready_up(): tip = "突破至 "+game.title(game.step+1)+"  ·  灵石 +%d  ·  多出的修为将保留"%game.rise_stones()
	text(tip,738,680,16,MUTED)
	school_shortcut()

func tiny():
	draw_texture_rect(PAPER,Rect2(0,0,460,202),false)
	draw_texture_rect(VALLEY,Rect2(0,0,460,202),false,Color(1,1,1,.17))
	draw_texture_rect(SAGE,Rect2(6,43,122,122),false)
	text(game.title(),137,34,24,INK,-1,bold,208)
	top_icon("pin","pin",387,"置顶",game.pinned,32)
	top_icon("mini","expand",431,"还原",false,32)
	progress(137,79,296,true)
	text(rate_text(),137,149,16,JADE,-1,sans,147)
	button("cultivate","突破" if ready_up() else "点击修炼",299,130,134,40,true)
	if game.encounter>=0: button("event","领取奇遇",12,161,105,33)
	if not sect.visitor.is_empty(): button("restore_guest","塔中来信",150,166,109,32)

func subhead(name_:String,desc:String,bulk:=false):
	text(name_,250,121,37,INK,-1,bold)
	text(desc,251,168,17,MUTED,-1)
	if bulk:
		for i in 4:
			var n:int = [1,10,100,0][i]
			button("batch%d"%n,"最多" if n==0 else "×%d"%n,869+i*90,112,78,40,batch==n)
	rule(250,201,967)

func buy(i:int,x:float,y:float,w:=180):
	var n := batch if batch>0 else maxi(1,game.affordable(i,game.stones))
	var cost := game.price(i,n)
	text(game.fmt(cost)+" 灵石",x+w*0.5,y-23,17,MUTED)
	var verb:String = "修习" if i<3 and game.levels[i]==0 else ["升级","升级","升级","强化","培养","升级"][min(i,5)]
	button("up%d"%i,verb+"  ×%d"%n,x,y,w,42,true,cost<=game.stones and (i<5 or game.grid.has(i)))

func library():
	var book := page==1
	if book:
		subhead("藏经阁","功法永久生效，各卷增益相加。当前功法倍率  ×"+game.trim_num(game.book_mult()),true)
	else:
		subhead("丹炉","炼成即服用。同一时间只能服用一颗，丹房可以延长药效。")
	for i in 3:
		var y := 228+148*i
		panel(251,y,965,126)
		var c:Color = [JADE,GOLD,RED][i]
		draw_circle(Vector2(320,y+63),41,Color(c,.08))
		icon("book" if book else "vase",320,y+63,c,42)
		text(game.NAMES[i] if book else game.PILL[i],391,y+42,28,INK,-1,bold)
		if book:
			text("第 %d 重"%game.levels[i],525,y+43,17,c,-1)
			text("每重修炼速度 +%d%%"%[18,44,105][i]+"    ·    当前 +"+game.fmt(game.levels[i]*[18,44,105][i])+"%",392,y+85,17,MUTED,-1)
			buy(i,1000,y+56)
		else:
			text("修炼速度 ×%d    ·    持续 "%game.POWER[i]+clock_text(round(120.0*(1.0+game.effect(7)*.18))),392,y+85,17,MUTED,-1)
			text(game.fmt(game.PILLCOST[i])+" 灵石",1090,y+34,17,MUTED)
			var t := "炼制并服用" if game.pill<0 else ("药效 "+clock_text(game.pill_time) if game.pill==i else "药效未尽")
			button("brew%d"%i,t,1000,y+56,180,42,true,game.pill<0 and game.stones>=game.PILLCOST[i])

func companion():
	var pet := page==4
	subhead("灵兽园" if pet else "本命法宝","灵狐每十级进化一次。每级寻宝 +0.2 灵石/秒，离线也能寻宝。" if pet else "派弟子改良青霄剑，每重铭纹使法宝倍率永久增加 2%。",true)
	panel(252,239,962,397)
	draw_arc(Vector2(478,437),142,0,TAU,128,HAIR,1.3,true)
	draw_circle(Vector2(478,437),134,Color("d4c49424"))
	var lv:int=game.levels[page]
	if pet:
		draw_texture_rect(FOX[min(2,lv/10)],Rect2(365,312,226,226),false)
	else:
		# A jade blade with a red tassel.
		draw_colored_polygon(PackedVector2Array([Vector2(478,317),Vector2(461,364),Vector2(466,480),Vector2(490,480),Vector2(495,364)]),JADE)
		draw_colored_polygon(PackedVector2Array([Vector2(478,323),Vector2(465,365),Vector2(470,476),Vector2(478,476)]),Color("b1d6c6"))
		draw_rect(Rect2(471,482,14,55),INK)
		for i in 6: rule(471,493+i*7,14,GOLD)
		draw_rect(Rect2(438,478,80,10),GOLD)
		jewel(478,483,12,RED)
		draw_polyline(PackedVector2Array([Vector2(478,533),Vector2(474,545),Vector2(452,554),Vector2(447,573)]),RED,4,true)
	var name_ := "青霄剑"
	if pet: name_ = ["赤尾灵狐","青丘仙狐","鎏金天狐"][min(2,lv/10)]
	text(name_,714,311,35,INK,-1,bold)
	text("第 %d 阶  ·  等级 %d"%[lv/10+1,lv] if pet else "强化 +%d"%lv,716,362,20,MUTED,-1)
	text("修炼倍率   ×"+game.trim_num(game.pet_mult() if pet else game.sword_mult()),716,419,25,JADE,-1)
	text("每级 +50%    ·    灵兽园额外增幅 " + game.trim_num(game.effect(9)*12)+"%" if pet else "每级 +45%    ·    炼器阁额外增幅 "+game.trim_num(game.effect(8)*12)+"%",716,465,17,MUTED,-1)
	if pet: text("寻宝  +"+game.trim_num(game.pet_income())+" 灵石/秒",478,548,17,JADE)
	else:
		text("铭纹 %d 重  ·  法宝 +%d%%  ·  锻造 %d / %d"%[sect.blade_rank,sect.blade_rank*2,sect.blade_points,sect.forge_need()],478,608,17,GOLD)
	buy(page,715,552,254)

func cave():
	subhead("洞府","选择建筑后点击空地建造；点选已有建筑，再点另一格搬移或交换。",true)
	for j in 24:
		var x := 252+99*(j%6)
		var y := 228+106*(j/6)
		var i:int = game.grid[j]
		var over := hit("cell%d"%j,Rect2(x,y,92,98))
		panel(x,y,92,98,Color("f4e3d3") if moving==j else Color("fffdf2ab"),RED if over or moving==j else HAIR)
		if i<0:
			text("＋",x+46,y+47,27,RED if over else Color("bfb49c"))
		else:
			icon(BUILD_ICONS[i-5],x+46,y+32,JADE,32)
			text(game.NAMES[i],x+46,y+66,17,INK,0,bold)
			text("%d 级"%(game.levels[i]+1),x+46,y+85,13,MUTED)
	for j in 6:
		button("pick%d"%(j+5),game.NAMES[j+5],876+(j%2)*176,228+int(j/2)*56,164,45,chosen==j+5)
	var desc:String=BUILD_EFFECTS[chosen-5]+" / 座"
	if chosen==6:
		desc="每座 +"+game.trim_num(100*game.MINE_BONUS*(1+0.32*game.levels[6])*(1.0+sect.cave_bonus/100.0))+"%  ·  合计 +"+game.trim_num(game.mine_income())+" 灵石/秒"
	text(desc,1046,424,18,JADE,0,sans,336)
	text("已有 %d 座   ·   同类共享 %d 级"%[game.building(chosen),game.levels[chosen]+1],1046,461,17,MUTED)
	text("建造  "+game.fmt(game.build_price(chosen))+" 灵石",1046,502,19,INK)
	rule(886,537,320)
	if moving>=0:
		button("remove","拆除选中建筑",879,604,154,42)
		buy(chosen,1044,604,168)
	else: buy(chosen,924,604,244)
	text("选择其他建筑可取消搬移；拆除返还一半建造费。",544,678,15,MUTED)
	text("弟子管理  ·  全部建筑效果 +"+game.trim_num(sect.cave_bonus)+"%",1046,678,16,JADE)

func tower():
	subhead("问道塔","每升一层境界可登两层塔。登塔或重返旧层历练，都有机会遇到求救的修士。")
	button("tab9","弟子名册  %d / %d"%[sect.pupils.size(),sect.LIMIT],1005,108,208,45)
	panel(252,224,964,448)
	draw_circle(Vector2(467,436),159,Color("d4c49424"))
	var pending:=not sect.visitor.is_empty()
	for i in 6:
		var yy:=342+i*39
		var w:=46+i*13
		var col:=JADE if game.floor_no>0 else MUTED
		draw_rect(Rect2(469-w*.64,yy,w*1.28,41),col)
		var lit:bool = pending and i==5-(sect.visitor.level-1)%6
		if tower_flash>0 and i>=int(tower_flash*6)-1: lit=true
		for j in [-1,0,1]:
			if lit: draw_circle(Vector2(469+j*w*.36,yy+21),17,Color("ffb43755"))
			draw_rect(Rect2(464+j*w*.36,yy+12,10,19),Color("ffce66") if lit else SOFT)
		draw_colored_polygon(PackedVector2Array([Vector2(469-w,yy-5),Vector2(469-w*.67,yy-4),Vector2(469,yy-26),Vector2(469+w*.67,yy-4),Vector2(469+w,yy-5),Vector2(469+w*.76,yy+5),Vector2(469-w*.76,yy+5)]),INK)
	draw_rect(Rect2(467,281,4,43),GOLD)
	jewel(469,290,8,RED)
	text("第 %d 层"%game.floor_no,700,283,37,INK,-1,bold)
	text("秘境倍率  ×"+game.trim_num(game.tower_mult()),700,340,23,JADE,-1)
	text("供奉  +"+game.trim_num(game.tower_income())+" 灵石/秒   ·   每层修炼速度 +8%",700,385,17,MUTED,-1)
	text("下一层需要  "+game.title(game.floor_no/2+1),700,425,17,MUTED,-1)
	var count:=game.step*2-game.floor_no
	button("climb","连登 %d 层  ·  灵石 +"%count+game.fmt(game.climb_reward()) if count>0 else "已登至当前最高层",700,463,456,47,true,count>0)
	if pending:
		var guest:String="查看根骨" if sect.visitor.saved else "有人求救"
		button("visit","第 %d 层  ·  "%sect.visitor.level+guest,700,542,456,48,true)
		portrait(sect.visitor.face,573,527,110)
		text("有缘人正在塔中等你",927,623,16,RED)
	else:
		var ready:=game.floor_no>0 and sect.cooldown==0
		var t:="入塔历练  ·  寻访有缘人"
		if sect.cooldown>0: t="再次历练  "+clock_text(sect.cooldown)
		button("visit",t,700,542,456,48,count<=0,ready)
		text("历练不消耗灵石，也不重复领取登塔奖励。" if game.floor_no>0 else "进入炼气一层并登塔后开启历练。",927,623,16,MUTED)

func automation():
	subhead("自动化","按权重预留挂机灵石，每秒优先升级各项中最便宜的一项。权重为零即暂停。")
	button("auto","自动升级已开启" if game.auto_on else "开启自动升级",1008,108,207,47,game.auto_on)
	var total := 0
	for w in game.shares: total+=w
	for i in 5:
		var y := 251+i*67
		icon(["book","blade","paw","house","vase"][i],278,y,JADE,26)
		text(game.WEIGHTS[i],321,y,24,INK,-1,bold)
		button("less%d"%i,"−",435,y-18,44,36)
		text(str(game.shares[i]),529,y,19)
		button("more%d"%i,"+",578,y-18,44,36)
		var frac:float=game.shares[i]/maxf(total,1)
		draw_rect(Rect2(674,y-4,186,8),HAIR)
		draw_rect(Rect2(674,y-4,186*frac,8),JADE)
		text("%.1f%%"%(frac*100),916,y,18,JADE)
		text("预留 "+game.fmt(game.funds[i])+" 灵石",1215,y,16,MUTED,1)
		rule(251,y+33,964)
	text("自动服用",255,604,19,INK,-1,bold)
	for i in 3: button("pill%d"%i,game.PILL[i],382+i*155,584,144,42,game.auto_pill==i)
	button("tower","自动登塔：开" if game.auto_tower else "自动登塔：关",1007,584,208,42,game.auto_tower)
	text("预留灵石仍可手动使用。建筑需手动放置，自动登塔随自动升级一起启停。",254,669,16,MUTED,-1)

func settings():
	subhead("设置","每 10 秒自动保存，退出时再保存一次。离线收益 100%，最多累计 12 小时。")
	var rows := [["sound","操作音效","点击、升级和突破提示音",game.sound],["pin","窗口置顶","让游戏显示在其他窗口前面",game.pinned],["mini","迷你挂机","缩小窗口，仅保留核心修炼操作",false],["full","全屏显示","按 F11 切换，Esc 退出全屏",false]]
	for i in 4:
		var yy := 250+i*82
		text(rows[i][1],267,yy,24,INK,-1,bold)
		text(rows[i][2],473,yy,17,MUTED,-1)
		button(rows[i][0],"切换" if i>=2 else ("已开启" if rows[i][3] else "已关闭"),1065,yy-21,135,42,rows[i][3])
		rule(251,yy+41,965)
	text("修炼须知",265,586,22,RED,-1,bold)
	text("点击随机获得 1～10 点基础修为，10% 概率翻倍。炼气三层起每半秒自动修炼一次。",265,629,17,MUTED,-1)
	text("小境界自动提升，大境界需手动突破。每次突破都会提高基础修为与永久倍率。",265,664,17,MUTED,-1)
