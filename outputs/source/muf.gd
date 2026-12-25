extends RefCounted
# English Muffins, fifth Self Study activity. Same idea as egg.gd: each step is data, main.gd forwards input and drawing.
# Order, points and the cost of each hint were measured on the supplied game (see HANDOFF.md).
# kind: tap (goal), take (lift a muffin off the rack), carry (bring something into area),
#       pull and push (move the platen down or up by dist), swipe (up by dist)
# keep: the finger stays on the item for the next step. free: letting go halfway shows no hint.
# play: seconds of animation before the step counts. carry_hint: a shown hint is charged on the next step instead.

const SLOT = 56 # distance between two muffins on the platen, filled from the right

var g
var steps = []
var step = 0
var time = 0.0
var quiet = 0.0
var hinted = false
var held = false
var active = false # false once a step completes mid-touch, so lifting the finger does nothing
var pos = Vector2.ZERO
var rest = null # where an item was put down, or null while it is in its own place
var ref = 0.0 # turning point of the finger, distances count from here
var travel = 0.0
var playing = -1.0

func _init(game):
	g = game
	for i in 3:
		var img = "m_"+str(i)
		steps.append({"kind":"take","img":img,"spr":"m_bun","grab":Vector2(25,15),"hit":Rect2(370,464,84,84),"keep":true,"free":true,"pts":5,"cost":1,"hint":"Drag a muffin to the toaster"})
		steps.append({"kind":"carry","img":img,"n":i,"spr":"m_bun","grab":Vector2(25,15),"area":Rect2(236-SLOT*i-32,490,64,56),"play":0.9,"pts":4 if i==0 else 5,"cost":3,"hint":"Put the muffin on the plate"})
	steps.append_array([
		{"kind":"pull","img":"m_3","frames":["m_a",0,6,588,684],"from":588,"dist":70,"keep":true,"free":true,"pts":4,"cost":2,"hint":"Pull the handle down"},
		{"kind":"push","img":"m_a6","frames":["m_a",0,6,588,684],"from":668,"dist":18,"flash":"m_in","play":0.15,"pts":4,"cost":2,"hint":"Push the plate up into the slot"},
		{"kind":"tap","img":"m_shut","goal":Vector2(68,612),"pts":4,"cost":1,"hint":"Tap the knob on the left"},
		{"kind":"pull","img":"m_knob","frames":["m_b",1,6,634,674],"from":634,"dist":34,"keep":true,"free":true,"pts":0,"carry_hint":true,"hint":"Pull the handle down"},
		{"kind":"push","img":"m_b6","frames":["m_b",1,6,634,674],"from":674,"dist":24,"free":true,"pts":4,"cost":2,"hint":"Push the plate into the lower slot"},
		{"kind":"tap","img":"m_low","goal":Vector2(102,742),"pts":10,"cost":1,"hint":"Take out a tray"},
		{"kind":"tap","img":"m_tray","goal":Vector2(68,622),"pts":5,"cost":2,"hint":"Tap the knob on the left"},
		{"kind":"pull","img":"m_tray2","frames":["m_c",1,6,674,714],"from":674,"dist":34,"keep":true,"free":true,"pts":0,"carry_hint":true,"hint":"Pull the handle down"},
		{"kind":"push","img":"m_c6","frames":["m_c",1,6,674,714],"from":714,"dist":24,"flash":"m_in2","play":0.12,"keep":true,"pts":5,"cost":3,"hint":"Push the plate back up one slot"},
		{"kind":"pull","img":"m_mid","frames":["m_d",0,7,650,724],"from":658,"dist":50,"keep":true,"pts":5,"cost":3,"hint":"Pull the handle down again"},
		{"kind":"push","img":"m_d6","frames":["m_d",0,7,650,724],"from":714,"dist":66,"pts":5,"cost":4,"hint":"Lift the plate to the top"},
		{"kind":"carry","img":"m_toast","gone":true,"spr":"m_oil","grab":Vector2(20,28),"hit":Rect2(14,414,84,124),"area":Rect2(204,528,62,72),"play":3.2,"pts":5,"cost":4,"hint":"Spray oil from the right muffin"},
		{"kind":"swipe","img":"m_oiled","hit":Rect2(70,484,230,110),"dist":20,"free":true,"pts":5,"cost":3,"hint":"Swipe the muffins up into the tray"},
		{"kind":"swipe","img":"m_crown","hit":Rect2(70,484,230,110),"dist":34,"free":true,"play":1.3,"pts":5,"cost":3,"hint":"Swipe the other halves up too"},
		{"kind":"carry","img":"m_uhc","enter":true,"spr":"m_box","grab":Vector2(47,185),"at":Vector2(208,464),"hit":Rect2(200,456,112,210),"area":Rect2(12,440,100,140),"play":0.25,"pts":5,"cost":2,"hint":"Slide the tray into the empty MUFF shelf"},
		{"kind":"tap","img":"m_uhc2","goal":Vector2(56,508),"pts":5,"cost":2,"hint":"Tap the MUFF timer"}
	])

func start():
	step = 0
	hinted = false
	held = false
	active = false
	rest = null
	begin()

func begin():
	time = 0.0
	quiet = 0.0
	travel = 0.0
	ref = pos.y
	playing = -1.0

func now():
	return steps[step]

func arrive():
	# The step is done. Play its animation first if it has one.
	g.noise(now())
	if not now().get("keep",false):
		held = false
		active = false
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
	rest = pos if s.kind=="take" else null
	if s.get("keep",false) and not held and not s.get("free",false):
		hinted = true # let go while the plate clicked into its slot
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

func plate():
	# Where the handle of the platen is now.
	var s = now()
	return clampf(s.from+(travel if s.kind=="pull" else -travel),s.frames[3],s.frames[4])

func reach():
	# Where the item can be picked up.
	var s = now()
	if rest!=null:
		return Rect2(rest-Vector2(56,56),Vector2(112,112))
	if s.has("frames"):
		return Rect2(84,plate()-(110 if s.kind=="push" else 64),200,150 if s.kind=="push" else 104)
	return s.hit

func press(p):
	pos = p
	ref = p.y
	travel = 0.0
	active = playing<0
	held = active and now().kind!="tap" and reach().has_point(p)

func move(p):
	pos = p
	if not held or playing>=0:
		return
	var s = now()
	var done = false
	match s.kind:
		"take":
			done = p.distance_to(s.hit.get_center())>46
		"carry":
			done = s.area.has_point(p)
		"pull":
			ref = minf(ref,p.y)
			travel = p.y-ref
			done = travel>=s.dist
		_:
			ref = maxf(ref,p.y)
			travel = ref-p.y
			done = travel>=s.dist
	if done:
		arrive()

func release(p):
	if playing>=0:
		held = false
		active = false
		return
	if not active:
		return
	move(p)
	if not active:
		return
	active = false
	var s = now()
	var had = held
	held = false
	travel = 0.0
	if s.kind=="tap" and p.distance_to(s.goal)<56:
		arrive()
		return
	if had:
		if s.kind=="carry":
			rest = Vector2(clampf(p.x,24,488),clampf(p.y,410,740))
		if not s.get("free",false):
			hinted = true
	g.message(s.hint)

func goal():
	var s = now()
	match s.kind:
		"tap":
			return s.goal
		"take":
			return Vector2(236,516)
		"carry":
			return s.area.get_center()
		"pull":
			return Vector2(180,s.from+s.dist)
		"push":
			return Vector2(182,s.from-s.dist)
	return Vector2(184,450)

func start_point():
	# Where to put the finger.
	var s = now()
	if rest!=null:
		return rest
	if s.has("frames"):
		return Vector2(180,s.from)
	return s.hit.get_center() if s.has("hit") else goal()

func sprite(key,at):
	g.draw_texture(g.picture(key),at)

func draw():
	var s = now()
	if playing>=0:
		draw_play(s)
	else:
		var img = s.img
		if s.has("frames") and held and (travel>3 or s.kind=="push"):
			var f = s.frames
			img = f[0]+str(clampi(roundi(remap(plate(),f[3],f[4],f[1],f[2])),f[1],f[2]))
		g.scene(img)
		if s.has("gone") and (held or rest!=null):
			sprite("m_no_oil",Vector2(20,410))
		if s.has("spr"):
			if held:
				sprite(s.spr,pos-s.grab)
			elif rest!=null:
				sprite(s.spr,rest-s.grab)
			elif s.has("at"):
				sprite(s.spr,s.at)
	if s.has("enter") and time<0.4:
		g.draw_rect(Rect2(0,0,512,768),Color(0,0,0,1-time/0.4))
	if playing<0 and (quiet>g.HINT_AFTER or g.ttl>0):
		g.banner(s.hint)
		g.pulse(start_point() if not held and fmod(time,3.0)<1.5 else goal())

func draw_play(s):
	var f = playing/s.play
	if s.has("flash"):
		g.scene(s.flash)
	elif s.kind=="swipe":
		g.scene("m_f"+str(mini(7,1+int(f*12))) if f<0.6 else "m_heel")
		if f>0.7:
			g.draw_rect(Rect2(0,0,512,768),Color(0,0,0,(f-0.7)/0.3))
	else:
		g.scene("m_uhc2" if s.has("at") else s.img)
		if s.has("n"):
			sprite("m_hands0" if f<0.45 else "m_hands1",Vector2(154 if f<0.45 else 152,532 if f<0.45 else 480)-Vector2(SLOT*s.n,0))
		elif s.has("gone"):
			sprite("m_no_oil",Vector2(20,410))
			var k = mini(2,int(f*3))
			sprite("m_oil2",Vector2(272-SLOT*k,484))
			if fmod(playing,0.5)<0.3:
				sprite("m_mist",Vector2(206-SLOT*k,506))
