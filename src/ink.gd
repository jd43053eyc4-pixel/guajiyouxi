extends Control

const PAPER := preload("res://art/paper.jpg")
const VALLEY := preload("res://art/valley.jpg")
const SEAL := preload("res://art/seal.svg")
const SAGE := preload("res://art/sage.png")
const FOX := [preload("res://art/fox0.png"),preload("res://art/fox1.png"),preload("res://art/fox2.png")]
const BRUSH := preload("res://art/stroke.png")
const TAB := preload("res://art/tab.png")
const INK := Color("242f2f")
const MUTED := Color("596660")
const DIM := Color("857e6a")
const HAIR := Color("d6cfba")
const RED := Color("a83224")
const JADE := Color("216752")
const WHITE := Color("fffbed")
const GOLD := Color("997030")
const SOFT := Color("f6f1e5")
const ICONS := ["lotus","book","vase","blade","paw","house","tower","flow","gear","pupil"]
const TABS := ["修炼","功法","炼丹","炼器","灵宠","洞府","秘境","自动化","设置","弟子"]
const PORTRAITS := preload("res://art/pupils.png")
var kai := SystemFont.new()
var sans := SystemFont.new()
var bold := SystemFont.new()
var zones := []
var mouse := Vector2(-1,-1)
var zoom := 1.0
var origin := Vector2.ZERO
var elapsed := 0.0
var hovered := ""
var hover_hint := ""

func setup_ink():
	kai.font_names = PackedStringArray(["KaiTi","STKaiti","SimSun","Microsoft YaHei"])
	sans.font_names = PackedStringArray(["Microsoft YaHei UI","Microsoft YaHei","Noto Sans SC"])
	bold.font_names = kai.font_names
	bold.font_weight = 700

func text(t:String, x:float, y:float, px:int=18, c:=INK, align:=0, f:Font=null, limit:=0.0):
	if f==null: f = sans
	var w := f.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	if limit>0 and w>limit:
		px = maxi(10,floori(px*limit/w))
		w = f.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	var pos := Vector2(x-w*(align+1)*0.5,y+(f.get_ascent(px)-f.get_descent(px))*0.5)
	draw_string(f,pos.round(),t,HORIZONTAL_ALIGNMENT_LEFT,-1,px,c)

func rule(x:float,y:float,w:float,c:=HAIR):
	draw_line(Vector2(x,y),Vector2(x+w,y),c,1.0)

func panel(x:float,y:float,w:float,h:float,fill:=Color("fffdf491"),edge:=HAIR):
	var r := Rect2(x,y,w,h)
	draw_rect(r,fill)
	draw_rect(r,edge,false,1)
	for a in [r.position,r.end]:
		draw_rect(Rect2(a-Vector2(1.5,1.5),Vector2(3,3)),edge)

func jewel(x:float,y:float,r:float,c:=RED):
	draw_colored_polygon(PackedVector2Array([Vector2(x-r,y),Vector2(x,y-r),Vector2(x+r,y),Vector2(x,y+r)]),c)

func ornament(x:float,y:float,w:float,c:=GOLD):
	rule(x-w/2,y,w/2-9,Color(c,0.5))
	rule(x+9,y,w/2-9,Color(c,0.5))
	jewel(x,y,4.0,c)
	jewel(x,y,2,SOFT)

func portrait(face:int,x:float,y:float,h:float,shade:=Color.WHITE):
	draw_texture_rect_region(PORTRAITS,Rect2(x-h*.375,y-h*.5,h*.75,h),Rect2(48*face,0,48,64),shade)

func hit(id:String, r:Rect2, hint:="") -> bool:
	zones.append([r,id])
	if r.has_point(mouse):
		hovered=id
		hover_hint=hint
		return true
	return false

func button(id:String,t:String,x:float,y:float,w:float,h:=44.0,primary:=false,enabled:=true):
	var over := hit(id,Rect2(x,y,w,h))
	var fg := WHITE if primary else RED
	var bg := RED if primary else Color("fff9ed")
	if over:
		bg = Color("c04a36") if primary else Color("f6e2d3")
	if not enabled:
		bg = Color("ece8dc")
		fg = Color("817c6e")
	panel(x,y,w,h,bg,(RED if enabled else HAIR))
	text(t,x+w/2,y+h/2,21,fg,0,bold,w-12)

func line_icon(ox:float,oy:float,s:float,p:Array,c:Color,w:float):
	var pts := PackedVector2Array()
	for i in range(0,p.size(),2):
		pts.append(Vector2(ox+(p[i]-12)*s,oy+(p[i+1]-12)*s))
	draw_polyline(pts,c,w,true)

func icon(name_:String,ox:float,oy:float,c:=INK,sz:=24.0):
	var paths := []
	var circles := []
	var s := sz/24
	var w := maxf(1.45,sz/15)
	match name_:
		"pupil":
			circles=[[12,8,4],[12,3,1.5]]
			paths=[[3,22,4,17,8,14,16,14,20,17,21,22,3,22],[8,14,13,19],[16,14,10,22]]
		"lotus": paths=[[12,19,8,14,8,9,12,3,16,9,16,14,12,19],[8,11,2,8,3,14,7,18,12,19,17,18,21,14,22,8,16,11],[4,21,20,21]]
		"book": paths=[[12,6,8,4,2,4,2,19,8,19,12,21,16,19,22,19,22,4,16,4,12,6,12,21],[5,9,9,10],[5,13,9,14],[15,10,19,9],[15,14,19,13]]
		"vase": paths=[[9,3,15,3,15,6,17,8,16,11,20,15,20,18,17,21,7,21,4,18,4,15,8,11,7,8,9,6,9,3],[7,11,19,11,21,13],[9,16,15,16],[12,14,12,18]]
		"blade": paths=[[6,15,16,4,22,2,20,8,9,18],[3,12,12,21],[8,16,3,21],[2,19,5,22],[10,14,17,7]]
		"paw": circles=[[4,10,2],[9,6,2],[15,6,2],[20,10,2]]; paths=[[5,18,6,15,10,11,14,11,18,15,19,18,17,21,12,20,7,21,5,18]]
		"house": paths=[[2,10,6,9,12,4,18,9,22,10,18,12,6,12,2,10],[6,12,6,20,18,20,18,12],[10,20,10,15,14,15,14,20],[2,21,22,21],[12,2,12,5]]
		"tower": paths=[[12,2,12,4,6,8,18,8,12,4],[8,9,8,11,4,13,20,13,16,11,16,9],[7,14,7,16,2,18,22,18,17,16,17,14],[7,18,7,22,17,22,17,18],[12,19,12,22]]
		"flow": paths=[[3,10,5,6,10,3,15,3,21,7,21,2],[21,7,16,7],[21,14,19,18,14,21,9,21,3,17,3,22],[3,17,8,17],[9,9,15,12,9,15,9,9]]
		"gear":
			circles=[[12,12,8],[12,12,3]]
			for i in 8:
				var v:=Vector2.from_angle(i*PI/4)
				draw_line(Vector2(ox,oy)+v*7*s,Vector2(ox,oy)+v*11*s,c,w*1.6,true)
		"pin": paths=[[6,3,18,3,16,5,16,10,20,14,4,14,8,10,8,5,6,3],[12,14,12,23]]
		"mini": paths=[[2,4,22,4,22,20,2,20,2,4],[12,12,22,12,22,20,12,20,12,12]]
		"expand": paths=[[3,10,3,4,9,4],[15,4,21,4,21,10],[3,14,3,20,9,20],[15,20,21,20,21,14]]
		"sound","mute":
			paths=[[3,9,7,9,12,4,12,20,7,15,3,15,3,9]]
			paths += [[16,8,18,12,16,16],[19,5,22,12,19,19]] if name_=="sound" else [[16,9,22,15],[16,15,22,9]]
		"stone": paths=[[2,9,7,3,17,3,22,9,12,21,2,9,22,9],[7,3,8,9,12,21,16,9,17,3]]
		"clock": circles=[[12,12,9]]; paths=[[12,6,12,12,16,15]]
	for p in paths: line_icon(ox,oy,s,p,c,w)
	for a in circles: draw_arc(Vector2(ox+(a[0]-12)*s,oy+(a[1]-12)*s),a[2]*s,0,TAU,32,c,w,true)
