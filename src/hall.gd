extends "res://src/pages.gd"

const JOB_ICONS := ["house","blade","book"]
var reveal := 0.0

func special_color(p:Dictionary) -> Color:
	return GOLD if p.root>=95 else (RED if p.root>=85 else JADE)

func duty_yield(p:Dictionary,duty:int) -> String:
	var power:=sect.strength(p,duty)
	match duty:
		0: return "建筑 +%s%%  ·  收取 %d 灵石"%[game.trim_num(sect.building_bonus(p)),sect.harvest(p,game)]
		1: return "锻造 +%d  ·  每重铭纹使法宝 +2%%"%power
		_: return "带回 "+game.trim_num(sect.study_seconds(p))+" 秒修炼所得"

func guest_dialog():
	var p:=sect.visitor
	var scene:Array=sect.SCENES[p.story]
	var hue:=special_color(p) if p.saved else RED
	panel(173,112,934,492,Color("faf7ed"),GOLD)
	draw_texture_rect_region(VALLEY,Rect2(184,123,296,470),Rect2(1410,26,752,1194))
	draw_rect(Rect2(184,123,296,470),Color("f9f4e437") if p.saved else Color("273c3c4d"))
	draw_circle(Vector2(332,342),117,Color("fffbec83"))
	draw_arc(Vector2(332,342),117,0,TAU,96,Color(GOLD,.7),1.5,true)
	portrait(p.face,332,349,234,Color.WHITE if p.saved else Color("b8ad99"))
	draw_texture_rect(BRUSH,Rect2(224,510,216,54),false,hue)
	text(p.name if p.saved else "遇险的散修",332,537,26,WHITE,0,bold)
	text("问道塔  ·  第 %d 层"%p.level,520,159,18,RED,-1)
	text("稍后再看",1028,159,16,RED if hit("later",Rect2(977,137,102,42)) else MUTED)
	rule(520,186,545)
	if p.saved:
		text("根骨初显",520,231,34,INK,-1,bold)
		text("“"+scene[2]+"”",520,282,18,MUTED,-1,sans,544)
		text(sect.grade(p.root)+"根骨",520,340,24,hue,-1,bold)
		text("%d / 100"%p.root,1062,340,20,hue,1)
		draw_rect(Rect2(520,368,542,8),HAIR)
		draw_rect(Rect2(520,368,542*p.root/100.0*(1-reveal*reveal),8),hue)
		icon(JOB_ICONS[p.gift],536,415,hue,24)
		text(sect.CALLINGS[p.gift]+"  ·  擅长"+sect.DUTIES[p.gift]+"，效力 +50%",562,415,18,INK,-1)
		text("按专长任职，每 30 秒一轮  ·  "+duty_yield(p,p.gift),520,464,16,MUTED,-1,sans,544)
		var full:=sect.pupils.size()>=sect.LIMIT
		button("farewell","送下山",520,510,192,52)
		button("manage" if full else "accept","名额已满，管理弟子" if full else "收为弟子",730,510,332,52,true)
	else:
		text("塔中求救",520,250,37,INK,-1,bold)
		text(scene[0],520,318,21,INK,-1,sans,544)
		text("“前辈，请助我脱困！”",520,369,20,RED,-1,kai)
		text("救人后可查看根骨与专长，再决定是否收徒。",520,455,17,MUTED,-1)
		button("farewell","继续赶路",520,510,192,52)
		button("rescue",scene[1]+"  ·  救人",730,510,332,52,true)
	if reveal>0:
		for i in 16:
			var v:=Vector2.from_angle(i*TAU/16)*(170-reveal*73)
			jewel(332+v.x,342+v.y,5*reveal,Color(GOLD,reveal))

func modal():
	# Only controls in the open dialog can receive pointer events.
	zones.clear()
	hovered=""
	draw_rect(Rect2(0,0,1280,720),Color("192926aa"))
	if dialog=="guest":
		guest_dialog()
	elif dialog=="graduate":
		var p:Dictionary=sect.pupils[selected]
		panel(359,204,562,310,Color("fcfaef"),GOLD)
		text("准许%s出师？"%p.name,640,272,32,INK,0,bold)
		text("弟子将永久离开，所任差事与在岗加成会结束。",640,338,17,MUTED)
		text("已刻的铭纹、锻造进度和所得收益都会保留。",640,374,17,MUTED)
		button("later","再想想",398,425,226,48)
		button("graduate","准许出师",656,425,226,48,true)
	elif dialog=="records":
		panel(250,61,780,598,Color("fcfaef"),GOLD)
		text("门中纪事",292,112,30,INK,-1,bold)
		button("later","收起",876,91,112,40)
		rule(292,151,694)
		if sect.records.is_empty(): text("尚无纪事，前往问道塔寻访有缘人。",640,378,20,MUTED)
		for i in sect.records.size():
			var y:=184+i*39
			jewel(303,y,4,RED if i==0 else GOLD)
			text(sect.records[i],327,y,17,JADE if i==0 else INK,-1,sans,652)

func roster():
	subhead("门下弟子","每轮差事 30 秒，根骨越高收益越多。专长效力 +50%，每完成 10 轮提升一级熟练度，最高十级。")
	var waiting:=not sect.visitor.is_empty()
	button("records","门中纪事",901,100,140,43)
	button("visit" if waiting else "tab6","查看缘分" if waiting else "前往问道塔",1056,100,160,43,true)
	if sect.pupils.is_empty():
		panel(251,228,965,424)
		draw_texture_rect_region(VALLEY,Rect2(252,229,963,422),Rect2(0,0,2168,951),Color(1,1,1,.45))
		ornament(734,285,238)
		text("山门初开，静候有缘人",734,341,32,INK,0,bold)
		text("在问道塔救下修士，查看根骨后可收为弟子。",734,399,19,INK)
		text("弟子能照料洞府、改良青霄剑，也能为你参悟功法。",734,439,17,MUTED)
		button("visit" if waiting else "tab6","查看有缘人" if waiting else "去塔中历练",608,510,252,52,true)
		return
	selected=clampi(selected,0,sect.pupils.size()-1)
	text("弟子名册   %d / %d"%[sect.pupils.size(),sect.LIMIT],252,234,20,INK,-1,bold)
	for i in sect.LIMIT:
		var y:=260+i*70
		if i>=sect.pupils.size():
			rule(253,y+32,322)
			draw_rect(Rect2(363,y+14,105,34),SOFT)
			text("虚位以待",415,y+31,15,DIM)
			continue
		var p:Dictionary=sect.pupils[i]
		var over:=hit("select%d"%i,Rect2(251,y,327,62))
		panel(251,y,327,62,Color("f4e7d6") if i==selected else Color("fffdf2a5"),RED if i==selected or over else HAIR)
		portrait(p.face,282,y+31,54)
		text(p.name,316,y+19,21,INK,-1,bold)
		text(sect.grade(p.root)+"  "+str(p.root),316,y+44,14,special_color(p),-1)
		text(sect.DUTIES[p.job],553,y+22,16,JADE,1)
		rule(449,y+44,104)
		draw_rect(Rect2(449,y+42,104.0*p.time/sect.CYCLE,4),JADE)
	var p:Dictionary=sect.pupils[selected]
	panel(609,227,608,449)
	portrait(p.face,675,293,104)
	text(p.name,742,265,28,INK,-1,bold)
	text(sect.grade(p.root)+"根骨  %d  ·  "%p.root+sect.CALLINGS[p.gift],742,306,17,special_color(p),-1)
	text("熟练度 %d / 10  ·  已完成 %d 次差事"%[sect.skill(p),p.runs],742,335,15,MUTED,-1)
	button("release","出师",1101,250,88,36)
	rule(640,362,545)
	for i in 3:
		var y:=401+61*i
		icon(JOB_ICONS[i],653,y,JADE if p.job==i else MUTED,22)
		text(sect.DUTIES[i],679,y,19,INK,-1,bold)
		if p.gift==i: text("专长",781,y,14,RED)
		text(duty_yield(p,i),808,y,15,MUTED,-1,sans,271)
		button("job%d"%i,"在任" if p.job==i else "派任",1095,y-19,94,38,p.job==i)
	rule(640,558,545)
	text("本轮还需 %d 秒  ·  调任会重新计时"%(sect.CYCLE-p.time),639,585,15,MUTED,-1)
	draw_rect(Rect2(948,581,238,7),HAIR)
	draw_rect(Rect2(948,581,238.0*p.time/sect.CYCLE,7),JADE)
	draw_rect(Rect2(627,610,571,48),Color(JADE,.06+.15*report_flash))
	text("上次回报  ·  "+p.result,642,634,16,JADE,-1,sans,535)
