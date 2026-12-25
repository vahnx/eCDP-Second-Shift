extends RefCounted
# Eggs, third Self Study activity. Same idea as hash.gd: each step is data, main.gd forwards input and drawing.
# Order, points and the cost of each hint were measured on the supplied game (see HANDOFF.md).
# kind: tap (goal), carry (bring a tool into area), turn (swipe the scraper round)
# Unlike the fries, the original acts as soon as a tool arrives, and letting go too early shows the hint at once.
# play: seconds of animation before the step counts. carry_hint: a shown hint is charged on the next step instead.

const RING = 64 # distance between two rings; the original works from the right ring to the left
const spots = [Vector2(248,0),Vector2(184,0),Vector2(312,0)] # rings in the order the eggs land

var g
var steps = []
var step = 0
var time = 0.0
var quiet = 0.0
var hinted = false
var held = false
var active = false # false once a step completes mid-touch, so lifting the finger does nothing
var origin = Vector2.ZERO
var pos = Vector2.ZERO
var rest = null # where a tool was put down, or null while it is in its own place
var swept = 0.0
var playing = -1.0

func _init(game):
	g = game
	steps = [
		{"kind":"tap","img":"e_closed","goal":Vector2(340,545),"pts":4,"cost":1,"hint":"Tap the knob to open the lid"},
		{"kind":"carry","img":"e_open","gone":["e_no_oil",Vector2(424,520)],"spr":"e_oil","grab":Vector2(18,30),"hit":Rect2(424,532,66,112),"area":Rect2(150,440,200,100),"play":3.6,"pts":3,"cost":2,"hint":"Spray oil into the rings"}
	]
	for i in 3:
		steps.append({"kind":"carry","img":["e_open","e_1","e_2"][i],"egg":i,"spr":"e_egg","grab":Vector2(20,16),"hit":Rect2(290+i*38,712,130-i*38,56),"area":Rect2(140,390,220,150),"play":0.9,"pts":3,"cost":2,"hint":"Crack an egg into a ring"})
	steps.append({"kind":"tap","img":"e_3","goal":Vector2(470,652),"play":1.2,"pts":4,"cost":4,"hint":"Tap the bottle to clean your hands"})
	for i in 3:
		var x = 312-RING*i
		var img = ["e_3","e_4","e_5"][i]
		var put = {"kind":"carry","img":img,"gone":["e_no_scraper",Vector2(0,600)],"spr":"e_scraper","grab":Vector2(14,40),"hit":Rect2(0,596,146,110),"area":Rect2(x-32,430,64,70),"pts":4,"cost":3,"hint":"Stand the scraper in the ring"}
		if i>0:
			put.merge({"hit":Rect2(x+RING-46,384,92,130),"stand":x+RING,"pts":0,"cost":0,"carry_hint":true,"hint":"Move the scraper to the next ring"},true)
		steps.append(put)
		steps.append({"kind":"turn","img":img,"gone":["e_no_scraper",Vector2(0,600)],"stand":x,"hit":Rect2(x-76,384,152,130),"play":0.45,"pts":4,"cost":3,"hint":"Swipe left to turn the scraper"})
	steps.append_array([
		{"kind":"tap","img":"e_6","goal":Vector2(340,398),"pts":4,"cost":2,"hint":"Tap the knob to close the lid"},
		{"kind":"carry","img":"e_shut","gone":["e_no_jug",Vector2(426,452)],"spr":"e_jug","grab":Vector2(60,36),"hit":Rect2(426,452,86,92),"area":Rect2(200,455,105,80),"play":1.1,"pts":4,"cost":2,"hint":"Pour water into the lid"},
		{"kind":"tap","img":"e_shut","goal":Vector2(282,602),"pts":4,"cost":2,"hint":"Tap the button to start the timer"},
		{"kind":"tap","img":"e_timer","goal":Vector2(96,742),"pts":8,"cost":1,"hint":"Take out a tray"},
		{"kind":"tap","img":"e_tray","steam":true,"goal":Vector2(282,602),"pts":4,"hint":"Tap the button to stop the timer"},
		{"kind":"tap","img":"e_stop","goal":Vector2(340,545),"pts":4,"cost":2,"hint":"Tap the knob to open the lid"},
		{"kind":"tap","img":"e_cooked","goal":Vector2(366,514),"pts":4,"cost":2,"hint":"Tap the handle to lift the rings"}
	])
	for i in 3:
		var x = 312-RING*i
		steps.append({"kind":"carry","img":["e_rings","e_p2","e_p4"][i],"gone":["e_no_turner",Vector2(0,554)],"spr":"e_turner","grab":Vector2(12,40),"hit":Rect2(0,530,146,110),"area":Rect2(x-32,528,64,48),"keep":true,"pts":4,"cost":3,"hint":"Slide the turner under an egg"})
		steps.append({"kind":"carry","img":["e_p1","e_p3","e_p5"][i],"spr":"e_lift","grab":Vector2(30,89),"hit":Rect2(),"area":Rect2(90,640,340,80),"keep":true,"pts":4,"cost":3,"hint":"Put the egg in the tray"})
	steps[-1].merge({"keep":false,"play":0.6,"fade":true},true)
	steps.append_array([
		{"kind":"carry","img":"e_cab","enter":true,"spr":"e_box","grab":Vector2(46,185),"at":Vector2(208,472),"hit":Rect2(200,464,112,216),"area":Rect2(205,470,110,110),"play":0.35,"pts":4,"cost":2,"hint":"Slide the tray into the cabinet"},
		{"kind":"tap","img":"e_cab","goal":Vector2(282,496),"pts":4,"cost":2,"hint":"Tap the EGG timer"}
	])

func start():
	step = 0
	hinted = false
	rest = null
	begin()

func begin():
	time = 0.0
	quiet = 0.0
	swept = 0.0
	playing = -1.0

func now():
	return steps[step]

func arrive():
	# The step is done. Play its animation first if it has one.
	g.noise(now())
	if not now().get("keep",false):
		held = false
		active = false
		rest = null
	if now().has("play"):
		playing = 0.0
	else:
		advance()

func advance():
	var s = now()
	g.earn(s.pts)
	if not s.has("carry_hint"):
		if hinted:
			g.fault(s.get("cost",0))
		hinted = false
	if s.get("keep",false):
		rest = pos
	step += 1
	if step==steps.size():
		g.go("finish")
	else:
		begin()

func right_key():
	pass

func process(dt):
	time += dt
	if playing>=0:
		playing += dt
		if playing>=now().play:
			advance()
		return
	quiet += dt
	if quiet>g.HINT_AFTER:
		hinted = true

func reach():
	# Where the tool can be picked up.
	return Rect2(rest-Vector2(56,64),Vector2(112,128)) if rest!=null else now().hit

func press(p):
	origin = p
	pos = p
	active = playing<0
	held = active and now().kind!="tap" and reach().has_point(p)

func move(p):
	if held and now().kind=="turn":
		swept += maxf(0,pos.x-p.x)
	pos = p
	if not held or playing>=0:
		return
	if now().kind=="carry" and now().area.has_point(p) or now().kind=="turn" and swept>=78:
		arrive()

func release(p):
	if not active:
		return
	move(p)
	if not active:
		return
	active = false
	var s = now()
	var had = held
	held = false
	if s.kind=="tap":
		if p.distance_to(s.goal)<56:
			arrive()
		else:
			g.message(s.hint)
		return
	if s.kind=="turn":
		swept = 0.0
	elif had:
		rest = Vector2(clampf(p.x,24,488),clampf(p.y,400,740))
		hinted = true
	g.message(s.hint)

func goal():
	var s = now()
	if s.kind=="tap":
		return s.goal
	if s.kind=="turn":
		return Vector2(s.stand,410)
	return s.area.get_center()

func sprite(key,at):
	g.draw_texture(g.picture(key),at)

func draw():
	var s = now()
	g.scene(s.img)
	if s.get("steam",false):
		if fmod(time,0.5)<0.25:
			g.part("e_flash",140,590,300,30,Vector2(140,590))
		var f = int(fmod(time,1.1)/0.14)
		if f<3:
			sprite("e_steam"+str(f),[Vector2(166,456),Vector2(152,448),Vector2(150,428)][f])
	if s.has("gone") and (held or rest!=null or playing>=0 or s.has("stand")):
		sprite(s.gone[0],s.gone[1])
	if s.has("egg") and (held or rest!=null or playing>=0):
		g.part(["e_1","e_2","e_3"][s.egg],290,716,140,52,Vector2(290,716))
	if playing>=0:
		draw_play(s)
	elif s.kind=="turn":
		var f = int(clampf(swept/78.0,0,0.99)*4)
		sprite("e_turn"+str(f),Vector2((270 if f==0 else 288)+s.stand-312,400))
	elif s.kind=="carry":
		if held:
			sprite(s.spr,pos-s.grab)
		elif rest!=null:
			sprite(s.spr,rest-s.grab)
		elif s.has("stand"):
			sprite("e_turn6",Vector2(288+s.stand-312,400))
		elif s.has("at"):
			sprite(s.spr,s.at)
	if s.has("enter") and time<0.4:
		g.draw_rect(Rect2(0,0,512,768),Color(0,0,0,1-time/0.4))
	if playing<0 and (quiet>g.HINT_AFTER or g.ttl>0):
		g.banner(s.hint)
		var from = goal()
		if s.kind=="carry" and not held and fmod(time,3.0)<1.5:
			from = rest if rest!=null else (s.hit.get_center() if s.hit.has_area() else goal())
		g.pulse(from)

func draw_play(s):
	var f = playing/s.play
	if s.has("egg"):
		var x = spots[s.egg].x-248
		if f<0.25:
			sprite("e_crack0",Vector2(228+x,394))
		elif f<0.65:
			sprite("e_crack1",Vector2(218+x,396))
		else:
			sprite("e_crack2",Vector2(230+x,438+(f-0.65)*110))
	elif s.get("spr","")=="e_oil":
		var ring = mini(2,int(f*3))
		sprite("e_oil2",Vector2(348-RING*ring,422))
		if fmod(playing,0.6)<0.35:
			sprite("e_mist",Vector2(276-RING*ring,456))
	elif s.get("spr","")=="e_jug":
		sprite("e_pour"+str(int(playing*6)%2),Vector2(234,418))
	elif s.kind=="turn":
		var k = 4+mini(2,int(f*3))
		sprite("e_turn"+str(k),Vector2(288+s.stand-312,400))
	elif s.kind=="tap":
		var k = int(playing*5)%3
		sprite("e_hand"+str(k),Vector2(214,416 if k==2 else 422))
	elif s.has("fade"):
		g.scene("e_p6")
		g.draw_rect(Rect2(0,0,512,768),Color(0,0,0,f))
