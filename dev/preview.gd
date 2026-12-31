extends SceneTree

var app

func _init():
	call_deferred("preview")

func snap(label:String):
	app.dirty=true
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var frame=root.get_texture().get_image()
	frame.save_png("res://.tools/"+label+".png")

func click_at(point:Vector2,twice:=false):
	var e:=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	e.double_click=twice
	e.position=point*app.zoom+app.origin
	app._input(e)

func preview():
	if not "--preview" in OS.get_cmdline_user_args(): quit(1);return
	seed(417)
	app=load("res://main.tscn").instantiate()
	root.add_child(app)
	await snap("start")
	click_at(Vector2(738,308))
	var first=app.game.qi
	click_at(Vector2(1130,292))
	var second=app.game.qi
	var key:=InputEventKey.new()
	key.keycode=KEY_SPACE
	key.pressed=true
	app._input(key)
	if not (first>0 and second>first and app.game.qi>second):
		push_error("Bad input")
		quit(1)
		return
	app.game.qi=app.game.need()
	click_at(Vector2(740,620))
	assert(app.game.step==1)
	app.motes.clear()
	app.floating.clear()
	app.pulse=0
	app.game.notices.clear()
	app.game.stones=35220
	app.game.step=11
	app.game.qi=app.game.need()*.73
	app.game.encounter=1
	for i in 6:
		app.act("pick%d"%(5+i))
		app.act("cell%d"%i)
	app.act("cell0")
	app.act("cell9")
	for i in 10:
		click_at(Vector2(86,120+55*i if i<7 else (505 if i==9 else 603+(i-7)*62)))
		assert(app.page==i)
		app.mouse=Vector2(-1,-1)
		await snap("page%d"%i)
		if i==0:
			click_at(Vector2(555,30))
			assert(app.ledger)
			await snap("ledger")
			click_at(Vector2(738,320))
			assert(not app.ledger and app.floating.is_empty())
	app.act("mini")
	await snap("small")
	app.act("mini")
	app.act("event")
	assert(app.game.step>11 and app.game.encounter==-1)
	app.act("auto")
	app.act("up0")
	app.act("up3")
	app.act("up4")
	app.act("brew0")
	app.act("tab6")
	app.act("climb")
	print("UI actions: ",app.game.levels, " ",app.game.grid, " ",app.game.floor_no)
	assert(app.game.levels[3]==1 and app.game.grid[9]==5 and app.game.floor_no==app.game.step*2)
	assert(app.dialog=="guest" and not app.sect.visitor.saved)
	await snap("tower-help")
	click_at(Vector2(855,541))
	assert(app.sect.visitor.saved)
	app.reveal=0
	await snap("tower-saved")
	click_at(Vector2(855,541),true)
	assert(app.dialog=="guest" and app.sect.pupils.is_empty())
	click_at(Vector2(907,537))
	assert(app.page==9 and app.sect.pupils.size()==1)
	app.game.advance(90)
	app.act("visit")
	app.act("rescue")
	app.act("accept")
	app.act("job1")
	app.game.advance(90)
	app.act("visit")
	app.act("rescue")
	app.act("accept")
	app.act("job2")
	app.act("select0")
	app.act("job0")
	app.game.advance(38)
	app.game.notices.clear()
	app.sect.last_report=""
	app.lifetime=0
	app.mouse=Vector2(-1,-1)
	await snap("disciples")
	click_at(Vector2(974,121))
	assert(app.dialog=="records")
	await snap("chronicle")
	app.act("later")
	app.act("tab0")
	await snap("with-pupils")
	click_at(Vector2(555,30))
	await snap("ledger")
	click_at(Vector2(738,320))
	app.act("tab3")
	await snap("upgraded")
	app.act("tab6")
	app.game.advance(60)
	app.game.notices.clear()
	app.sect.last_report=""
	app.act("visit")
	app.act("later")
	await snap("waiting")
	app.act("visit")
	app.act("farewell")
	assert(app.sect.visitor.is_empty() and app.sect.pupils.size()==3)
	for i in 3:
		app.game.advance(90)
		app.act("visit")
		app.act("rescue")
		app.act("accept")
	app.game.advance(90)
	app.act("visit")
	app.act("rescue")
	app.reveal=0
	app.lifetime=0
	var waiting=app.sect.visitor.name
	await snap("full-hall")
	click_at(Vector2(906,532))
	assert(app.dialog=="" and app.page==9 and app.sect.pupils.size()==6)
	await snap("six-pupils")
	click_at(Vector2(1141,267))
	assert(app.dialog=="graduate")
	await snap("farewell")
	click_at(Vector2(767,450))
	assert(app.sect.pupils.size()==5 and app.sect.visitor.name==waiting)
	await snap("vacancy")
	click_at(Vector2(1141,127))
	assert(app.dialog=="guest" and app.sect.visitor.saved)
	await snap("resume")
	click_at(Vector2(906,532))
	assert(app.sect.pupils.size()==6 and app.sect.pupils.back().name==waiting)
	print("Tower rescue, double-click guard, recruitment, work reports, farewells and replacement at full capacity passed.")
	quit()
