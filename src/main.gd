extends "res://src/hall.gd"

var last_save := 0.0
var last_ms := 0
var dirty := true
var announce := ""
var lifetime := 0.0
var saved_rect := Rect2i()
var was_full := false
var tones := []
var players := []
var voice := 0
var read_only := false
var testing := false
var away_summary := ""
var last_lane:=0

func _ready():
	testing = "--preview" in OS.get_cmdline_user_args()
	setup_ink()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	get_window().min_size = Vector2i(848,477)
	if not testing:
		var away := game.load_game()
		if away<0:
			read_only = true
		elif away>0:
			var prev := game.stones
			var previous := game.step
			var work_before:=0
			for p in sect.pupils: work_before+=int(p.runs)
			game.advance(away)
			game.notices.clear()
			sect.last_report=""
			if away>=10:
				away_summary = "离线 "+clock_text(away)+"  ·  灵石净增 "+game.fmt(maxf(0,game.stones-prev))
				if game.step>previous: away_summary += "  ·  已至 "+game.title()
				var work_done:=-work_before
				for p in sect.pupils: work_done+=int(p.runs)
				if work_done>0: away_summary+="  ·  弟子完成 %d 次差事"%work_done
				say(away_summary,5)
			save()
		get_window().always_on_top = game.pinned
	for i in 3:
		tones.append(make_tone(i))
		var player:=AudioStreamPlayer.new()
		add_child(player)
		players.append(player)
	last_ms = Time.get_ticks_msec()
	get_tree().auto_accept_quit=false

func make_tone(kind:int) -> AudioStreamWAV:
	var stream:=AudioStreamWAV.new()
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate=22050
	var len_s:float=[0.13,0.28,0.66][kind]
	var f:float=[670.0,935.0,532.0][kind]
	var data:=PackedByteArray()
	data.resize(int(len_s*stream.mix_rate)*2)
	for i in data.size()/2:
		var t:=float(i)/stream.mix_rate
		var env:=minf(t*300.0,1.0)*exp(-6*t/len_s)
		var phase:=TAU*t*f
		var v:=sin(phase)+0.35*sin(phase*2.15)+0.12*sin(phase*3.93)
		data.encode_s16(i*2,roundi(v*env*5500))
	stream.data=data
	return stream

func fx(n:=0):
	if game.sound and not testing:
		var p:AudioStreamPlayer=players[voice]
		voice=(voice+1)%players.size()
		p.stream=tones[n]
		p.play()

func say(t:String,seconds:=2.5):
	announce=t
	lifetime=seconds
	dirty=true

func save():
	if read_only or testing: return
	game.save_game()
	last_save=0
	dirty=true

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		save()
		get_tree().quit()

func _process(delta):
	var now:=Time.get_ticks_msec()
	var dt:=minf((now-last_ms)*0.001,43200)
	last_ms=now
	var frame_before:=int(elapsed*15)
	elapsed+=delta
	if not mini and page==0 and game.step>=3 and dialog=="" and frame_before!=int(elapsed*15) and get_window().mode!=Window.MODE_MINIMIZED:
		dirty=true
	last_save+=dt
	if game.tick+dt>=.5: dirty=true
	var no_guest:=sect.visitor.is_empty()
	var floor_before:=game.floor_no
	if not testing: game.advance(dt)
	if last_save>=10: save()
	if floor_before<game.floor_no:
		tower_flash=1
		if no_guest and not sect.visitor.is_empty(): say("问道塔有人求救，前往秘境查看",4)
	if sect.last_report!="":
		report_flash=1
		if lifetime<=0 and dialog=="" and not mini:
			say(sect.last_report)
			if page==9: fx(1)
		sect.last_report=""
	if game.notices.size()>0:
		var count:=game.notices.size()
		say(("连破 %d 层  ·  "%count if count>1 else "")+game.notices.back())
		game.notices.clear()
		burst=1
		fx(2)
	if lifetime>0:
		lifetime-=delta
		if lifetime<=0: dirty=true
	if reveal>0 or report_flash>0 or burst>0 or tower_flash>0 or crit_flash>0:
		dirty=true
		reveal=maxf(0,reveal-delta*1.6)
		report_flash=maxf(0,report_flash-delta)
		burst=maxf(0,burst-delta*1.05)
		tower_flash=maxf(0,tower_flash-delta*1.25)
		crit_flash=maxf(0,crit_flash-delta*2.35)
	if pulse>0 or not motes.is_empty() or not floating.is_empty():
		dirty=true
		pulse=maxf(0,pulse-delta*5.2)
		for group in [motes,floating]:
			for j in range(group.size()-1,-1,-1):
				group[j].t-=delta*(2.4 if group==motes else 1.15)
				if group[j].t<=0: group.remove_at(j)
	if dirty:
		queue_redraw()
		dirty=false

func _draw():
	var canvas:=Vector2(460,202) if mini else Vector2(1280,720)
	zoom=minf(size.x/canvas.x,size.y/canvas.y)
	origin=(size-canvas*zoom)*.5
	draw_texture_rect(PAPER,Rect2(Vector2.ZERO,size),false)
	draw_set_transform(origin,0,Vector2.ONE*zoom)
	zones.clear()
	hovered=""
	hover_hint=""
	if mini:
		tiny()
	else:
		frame()
		match page:
			0: hero()
			1,2: library()
			3,4: companion()
			5: cave()
			6: tower()
			7: automation()
			8: settings()
			9: roster()
		if game.encounter>=0:
			if page==0:
				button("event","奇遇 · "+game.EVENTS[game.encounter],1023,605,193,44,true)
			else:
				button("event","奇遇",956,13,72,38,true)
		if ledger:
			income_detail()
		elif hover_hint!="":
			panel(hovered_x()-76,66,152,34,SOFT)
			text(hover_hint,hovered_x(),83,15)
	for obj in floating:
		var v:Vector2=obj.pos+Vector2(0,-86*(1-obj.t))
		var c:=Color("ad6008") if obj.crit else JADE
		c.a=clampf(obj.t*2,0,1)
		var px:=roundi(26+7*maxf(0,obj.t-.63)/.37) if obj.crit else 20
		if obj.crit:
			draw_rect(Rect2(v-Vector2(103,21),Vector2(206,43)),Color(WHITE,c.a*.88))
			jewel(v.x-98,v.y,4,Color(GOLD,c.a))
			jewel(v.x+98,v.y,4,Color(GOLD,c.a))
		text(obj.label,v.x+1,v.y+1,px,Color(WHITE,c.a),0,bold,183)
		text(obj.label,v.x,v.y,px,c,0,bold,183)
		if not mini:
			text(obj.stones,v.x+1,v.y+23,16,Color(WHITE,c.a))
			text(obj.stones,v.x,v.y+22,16,Color(GOLD,c.a))
	if dialog!="": modal()
	var warning:="" if not game.save_error else "存档写入失败，请检查可用空间"
	if read_only: warning="原存档无法读取，已暂停写入以保护原进度"
	if warning!="" or (lifetime>0 and (dialog=="" or dialog=="guest")):
		var t:=warning if warning!="" else announce
		var w:=clampf(sans.get_string_size(t,0,-1,16).x+50,190,429 if mini else 750)
		var cx:=230 if mini else (640 if dialog!="" else 738)
		var cy:=182 if mini else (663 if dialog!="" else (78 if page!=0 else 218))
		draw_rect(Rect2(cx-w/2,cy-18,w,36),Color("273a36ed"))
		text(t,cx,cy,16,WHITE,0,sans,w-18)
	mouse_default_cursor_shape=CURSOR_POINTING_HAND if hovered!="" else CURSOR_ARROW

func hovered_x() -> float:
	return clampf(mouse.x,90,1198)

func _input(e):
	if e is InputEventMouse:
		mouse=(e.position-origin)/zoom
		dirty=true
	if e is InputEventMouseButton and e.pressed:
		if dialog!="":
			if e.button_index==MOUSE_BUTTON_RIGHT:
				dialog=""
			elif e.button_index==MOUSE_BUTTON_LEFT:
				# Rescue and accept share a button position; a double click must not recruit.
				if e.double_click: return
				for zone in zones:
					if zone[0].has_point(mouse) and zone[1] in ["rescue","accept","later","farewell","manage","graduate"]:
						act(zone[1])
						break
			return
		if ledger and e.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
			ledger=false
			return
		if e.button_index==MOUSE_BUTTON_RIGHT:
			moving=-1
		if e.button_index!=MOUSE_BUTTON_LEFT: return
		for i in range(zones.size()-1,-1,-1):
			if zones[i][0].has_point(mouse):
				act(zones[i][1])
				return
		if mini or (page==0 and Rect2(196,64,1084,656).has_point(mouse)): meditate()
	elif e is InputEventKey and e.pressed and not e.echo:
		dirty=true
		if dialog!="":
			if e.keycode==KEY_ESCAPE: dialog=""
			return
		if ledger:
			ledger=false
			return
		match e.keycode:
			KEY_F11: act("full")
			KEY_ESCAPE:
				if mini: act("mini")
				elif get_window().mode==Window.MODE_FULLSCREEN: act("full")
				else: page=0
			KEY_SPACE:
				if mini or page==0: act("cultivate")

func meditate():
	var result:=game.tap()
	pulse=1.0
	fx(1 if result[1] else 0)
	if result[1]: crit_flash=1
	last_lane=(last_lane+1)%4
	var pos:=Vector2(100,109) if mini else Vector2(738+[-136,131,-89,79][last_lane],315+(last_lane/2)*58)
	floating.append({"t":1.0,"pos":pos,"crit":result[1],"label":("暴击 +" if result[1] else "+")+result[0]+" 修为","stones":"+%d 灵石"%result[2]})
	if not mini:
		for i in 12:
			var vec:=Vector2.from_angle(randf()*TAU)*randf_range(79,192)
			motes.append({"t":1.0,"dir":vec*Vector2(1,.70)})

func act(id:String):
	dirty=true
	if handle_school(id): return
	if id=="cultivate":
		if not game.breakthrough(): meditate()
		return
	fx()
	match id:
		"ledger": ledger=not ledger
		"sound": game.sound=not game.sound
		"pin":
			game.pinned=not game.pinned
			get_window().always_on_top=game.pinned
		"mini": toggle_mini()
		"full":
			if mini: toggle_mini()
			var w:=get_window()
			w.mode=Window.MODE_WINDOWED if w.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
		"event": say(game.claim())
		"climb":
			var reward:=game.climb_reward()
			var count:=game.climb()
			if count>0:
				tower_flash=1
				say("已登 %d 层  ·  灵石 +"%count+game.fmt(reward)+"  ·  修炼加成 +%d%%"%(count*8))
				fx(2)
				if not sect.visitor.is_empty(): dialog="guest"
				save()
			else: say("提升境界后再来问道")
		"auto": game.auto_on=not game.auto_on
		"tower": game.auto_tower=not game.auto_tower
		"remove":
			if moving>=0:
				game.grid[moving]=-1
				game.stones+=floor(game.build_price(chosen)*.5)
				moving=-1
		_:
			var n:=id.to_int()
			if id.begins_with("tab"):
				page=n
				moving=-1
				batch=1
				floating.clear()
			elif id.begins_with("batch"): batch=n
			elif id.begins_with("up"):
				var before:int=game.levels[n]
				var speed:=game.mult()
				if game.upgrade(n,batch):
					fx(1)
					var extra:="  ·  修炼速度 +"+game.trim_num((game.mult()/speed-1)*100)+"%" if game.mult()>speed else ""
					if n==6: extra="  ·  矿场 +"+game.trim_num(game.mine_income())+" 灵石/秒"
					if n==7: extra="  ·  新丹药时长 "+clock_text(round(120.0*(1.0+game.effect(7)*.18)))
					say(game.NAMES[n]+"  %d → %d 级"%[before+int(n>=5),game.levels[n]+int(n>=5)]+extra)
				else: say("请先在空地建造" if n>=5 and not game.grid.has(n) else "灵石不足，可降低升级数量")
			elif id.begins_with("brew"):
				if game.brew(n): say("已服用"+game.PILL[n])
				else: say("当前药效尚未结束" if game.pill>=0 else "灵石不足")
			elif id.begins_with("pick"):
				chosen=n
				moving=-1
			elif id.begins_with("cell"):
				if moving>=0:
					var old:int=game.grid[n]
					game.grid[n]=chosen
					game.grid[moving]=old
					moving=-1
				elif game.grid[n]>=0:
					chosen=game.grid[n]
					moving=n
				elif game.build(chosen,n): fx(1)
				else: say("建造所需灵石不足")
			elif id.begins_with("less"): game.shares[n]=maxi(0,game.shares[n]-5)
			elif id.begins_with("more"): game.shares[n]=mini(100,game.shares[n]+5)
			elif id.begins_with("pill"): game.auto_pill=n

func handle_school(id:String) -> bool:
	var commit:=false
	var effect:=0
	match id:
		"restore_guest":
			toggle_mini()
			dialog="guest"
		"visit":
			if sect.visitor.is_empty():
				if not sect.explore(game.floor_no):
					say("请先登塔" if game.floor_no==0 else "历练休整中  "+clock_text(sect.cooldown))
					return true
				commit=true
			dialog="guest"
			tower_flash=1
			effect=1
		"records": dialog="records"
		"later": dialog=""
		"rescue":
			if dialog!="guest" or not sect.rescue(): return true
			reveal=1.0
			effect=2
			commit=true
		"farewell","accept":
			var accept:=id=="accept"
			if dialog!="guest" or sect.visitor.is_empty(): return true
			var helped:bool=sect.visitor.saved
			if not sect.resolve(game.floor_no,accept): return true
			dialog=""
			if accept:
				page=9
				selected=sect.pupils.size()-1
				effect=2
				report_flash=1
			say(sect.records.front() if helped else "继续历练，下次有缘再会。",3)
			commit=true
		"manage":
			page=9
			dialog=""
		"release": dialog="graduate"
		"graduate":
			if dialog!="graduate" or not sect.graduate(selected): return true
			selected=maxi(0,selected-1)
			dialog=""
			say(sect.records.front())
			commit=true
		_:
			if id.begins_with("select"):
				selected=id.to_int()
			elif id.begins_with("job"):
				if not sect.assign(selected,id.to_int()): return true
				var p:Dictionary=sect.pupils[selected]
				say(sect.records.front()+"  "+duty_yield(p,p.job))
				commit=true
				effect=1
			else: return false
	fx(effect)
	if commit: save()
	return true

func toggle_mini():
	var w:=get_window()
	floating.clear()
	if not mini:
		was_full=w.mode==Window.MODE_FULLSCREEN
		if was_full: w.mode=Window.MODE_WINDOWED
		saved_rect=Rect2i(w.position,w.size)
		w.min_size=Vector2i(391,172)
		w.size=Vector2i(460,202)
		w.position=saved_rect.end-w.size
	else:
		w.min_size=Vector2i(848,477)
		w.size=saved_rect.size
		w.position=saved_rect.position
		if was_full: w.mode=Window.MODE_FULLSCREEN
	mini=not mini
	mouse=Vector2(-1,-1)
