extends RefCounted
# Sausage Patty, sixth Self Study activity. Same idea as muf.gd: each step is data, main.gd forwards input and drawing.
# Order, points and the cost of each hint were measured on the supplied game, a few details looked up (see HANDOFF.md).
# kind: tap (goal), side (tap the right edge or press Right), take (just touch it),
#       carry (bring something into area), scoop (push the turner up by dist, for the front row from inside area),
#       wipe (rub up and down inside area)
# from: where the finger is when the item is in its own place. grab: that point inside the picture of the item.
# keep: the finger stays on the item for the next step. free: letting go halfway shows no hint.
# film: pictures of the lower screen played before the step counts, for play seconds.
# strict: touching next to the item shows the hint too. late: cost of a hint while already at work.
# carry_hint: a shown hint is charged on the next step instead. slide: the station scrolls in from this side.
# 10:1, 4:1 and Teriyaki Patty use the same grill and freezer, so this table can be the start for them.

var g
var steps = []
var step = 0
var time = 0.0
var quiet = 0.0
var hinted = false
var held = false
var active = false # false once a step completes mid-touch, so lifting the finger does nothing
var pos = Vector2.ZERO
var start_pos = Vector2.ZERO # finger position the current drag counts from
var shift = Vector2.ZERO # how far a dropped item lies from its own place
var low = 0.0 # lowest point of the turner in this push, or -1 while it is not below the patties yet
var rubs = 0
var heading = 0
var playing = -1.0
var late = false # the hint came while already rubbing on the towel, which costs more

func _init(game):
	g = game
	steps = [
		{"kind":"tap","img":"s_shut","goal":Vector2(222,748),"film":["s_open",11],"play":1.9,"pts":3,"cost":1,"hint":"Tap the green button to raise the grill plate"},
		{"kind":"side","img":"s_open","goal":Vector2(478,576),"free":true,"pts":0,"carry_hint":true,"hint":"Tap the right edge or press Right"},
		{"kind":"tap","img":"s_frz","slide":1,"goal":Vector2(256,624),"pts":4,"cost":1,"hint":"Tap the freezer to take the patties"},
		{"kind":"carry","img":"s_frz","spr":"s_pat","from":Vector2(256,624),"grab":Vector2(42,32),"area":Rect2(-60,384,110,384),"pts":0,"carry_hint":true,"hint":"Slide the patties left to the grill"},
		{"kind":"carry","img":"s_grill","slide":-1,"spr":"s_pat","from":Vector2(430,624),"grab":Vector2(42,32),"area":Rect2(90,440,230,190),"film":["s_lay",8],"play":1.67,"pts":4,"cost":3,"hint":"Drag the patties onto the grill"},
		{"kind":"tap","img":"s_raw","goal":Vector2(222,748),"film":["s_close",11],"play":1.9,"pts":3,"cost":1,"hint":"Tap the green button to lower the grill plate"},
		{"kind":"tap","img":"s_shut2","goal":Vector2(464,544),"play":2.0,"pts":4,"cost":4,"hint":"Tap the bottle to clean your hands"},
		{"kind":"take","img":"s_shut2","from":Vector2(368,416),"keep":true,"pts":4,"cost":1,"hint":"Drag a tray from the stack"},
		{"kind":"carry","img":"s_shut2","tray":true,"from":Vector2(368,416),"area":Rect2(-20,630,136,130),"film":["s_cook",15],"play":3.0,"pts":4,"cost":1,"hint":"Put the tray at the front left of the grill"}
	]
	for c in 2:
		var row = ["s_c","s_d"][c]
		var x = 74*(1-c)
		steps.append({"kind":"scoop","img":row+"0","column":c,"spr":"s_turner","from":[Vector2(320,604),Vector2(44,730)][c],"grab":Vector2(40,22),"area":Rect2(136+x,626,100,100),"dist":20,"film":[["s_p0","s_q0"][c],5],"play":0.9,"keep":true,"free_after":true,"pts":8,"cost":4,"hint":"Move the turner below the patties, then push up"})
		for i in 2:
			steps.append({"kind":"scoop","img":row+str(i+1),"spr":"s_tools","from":Vector2([182,178][i]+x-[0,2][i]*(1-c),[662,624][i]),"grab":Vector2(80,86),"dist":30,"strict":true,"film":[[["s_p1","s_p2"],["s_q1","s_q2"]][c][i],5],"play":0.9,"keep":true,"free_after":true,"pts":8,"cost":4,"hint":"Push the turner up under the next patty"})
		steps.append({"kind":"scoop","img":row+"3","spr":"s_tools","from":Vector2(174+x-4*(1-c),586),"grab":Vector2(80,86),"dist":30,"strict":true,"keep":true,"pts":4,"cost":4,"hint":"Push up once more to lift the stack"})
		steps.append({"kind":"carry","img":row+"4","spr":"s_load","from":Vector2(174+x-4*(1-c),534),"grab":Vector2(80,60),"area":Rect2(-20,640,[150,196][c],128),"strict":true,"pts":4,"cost":4,"hint":"Carry the stack down into the tray"})
	steps.append_array([
		{"kind":"wipe","img":"s_e0","spr":"s_wash","still":["s_rest2",Vector2(30,674)],"from":Vector2(110,730),"grab":Vector2(44,72),"area":Rect2(336,590,140,150),"play":0.4,"fade":true,"pts":4,"cost":2,"late":5,"hint":"Wipe the turner up and down on the towel"},
		{"kind":"carry","img":"s_uhc","enter":true,"spr":"s_box","from":Vector2(128,640),"grab":Vector2(48,200),"area":Rect2(120,430,104,136),"pts":3,"cost":1,"hint":"Slide the tray into the empty SAUS shelf"},
		{"kind":"tap","img":"s_uhc2","goal":Vector2(146,458),"pts":3,"cost":1,"hint":"Tap the SAUS timer"}
	])

func start():
	step = 0
	hinted = false
	held = false
	active = false
	begin()

func begin():
	time = 0.0
	quiet = 0.0
	playing = -1.0
	late = false
	rubs = 0
	heading = 0
	shift = Vector2.ZERO
	start_pos = pos
	if held and now().kind=="carry":
		shift = pos-now().from # already in the hand, so it stays under the finger
	low = -1.0
	if now().kind=="scoop" and not now().has("area"):
		low = now().from.y

func now():
	return steps[step]

func hand():
	# Where the held point of the item is.
	return now().from+shift+(pos-start_pos if held else Vector2.ZERO)

func arrive():
	# The step is done. Play its animation first if it has one.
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
			g.fault(s.late if late else s.get("cost",0))
		hinted = false
	if s.get("keep",false) and not held and not s.has("free_after"):
		hinted = true # let go of the tray or the lifted stack
	step += 1
	if step==steps.size():
		g.go("finish")
	else:
		begin()

func right_key():
	if now().kind=="side" and playing<0:
		arrive()

func process(dt):
	time += dt
	if playing>=0:
		playing += dt
		if playing>=now().play:
			advance()
		return
	quiet += dt
	if quiet>g.HINT_AFTER:
		if not hinted and held and now().has("late") and heading!=0:
			late = true
		hinted = true

func reach():
	# Where the item can be picked up.
	var s = now()
	var c = s.from+shift
	if s.has("tray") or s.kind=="take":
		return Rect2(c-Vector2(60,60),Vector2(124,124))
	if s.kind=="scoop":
		return Rect2(c-Vector2(84,88),Vector2(160,150))
	return Rect2(c-Vector2(70,90),Vector2(140,150))

func press(p):
	pos = p
	start_pos = p
	active = playing<0
	held = active and now().has("from") and reach().has_point(p)
	if not held:
		if active and now().has("strict"):
			hinted = true
		return
	if now().kind=="take":
		arrive()
	elif now().kind=="scoop" and (not now().has("area") or low>=0):
		low = hand().y

func move(p):
	pos = p
	if not held or playing>=0:
		return
	var s = now()
	var h = hand()
	match s.kind:
		"carry":
			if s.area.has_point(h):
				arrive()
		"scoop":
			if low<0:
				if s.area.has_point(h):
					low = h.y
			else:
				low = maxf(low,h.y)
				if low-h.y>=s.dist:
					arrive()
		"wipe":
			if not s.area.has_point(h):
				heading = 0
			elif heading==0:
				heading = 2 # just arrived, any direction counts
				low = h.y
			elif heading==2:
				if absf(h.y-low)>=16:
					heading = 1 if h.y>low else -1
					low = h.y
					rubs += 1
			elif (h.y-low)*heading>0:
				low = h.y
			elif absf(h.y-low)>=16:
				heading = -heading
				low = h.y
				rubs += 1
			if rubs>=3:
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
	if playing>=0:
		held = false
		active = false
		return
	active = false
	var s = now()
	var had = held
	if held:
		var h = hand()
		shift = Vector2(clampf(h.x,24,488),clampf(h.y,410,750))-s.from
	held = false
	if s.kind=="tap" and p.distance_to(s.goal)<56 or s.kind=="side" and p.x>400 and p.y>384:
		arrive()
		return
	if had and not s.get("free",false):
		hinted = true
		late = false
	g.message(s.hint)

func goal():
	var s = now()
	if s.has("goal"):
		return s.goal
	match s.kind:
		"take":
			return Vector2(256,560)
		"scoop":
			return s.area.get_center() if low<0 and s.has("area") else hand()-Vector2(0,40)
	return s.area.get_center() if s.area.position.x>-30 else Vector2(40,624)

func sprite(key,at):
	g.draw_texture(g.picture(key),at)

func item(s,at):
	# The tray turns while it is carried from the stack to the front.
	if s.has("tray"):
		var i = 0 if at.x>290 else 1 if at.x>190 else 2
		sprite("s_tray"+str(i),at-[Vector2(62,116),Vector2(20,128),Vector2(12,54)][i])
	else:
		sprite(s.spr,at-s.grab)

func draw():
	var s = now()
	var moved = held or shift!=Vector2.ZERO
	if playing>=0:
		draw_play(s)
	elif s.has("slide") and time<0.35:
		var f = ease(time/0.35,0.5)
		var x = 512*s.slide*(1-f)
		g.scene(steps[step-1].img,Vector2(x-512*s.slide,0))
		g.scene(s.img,Vector2(x,0))
	else:
		g.scene(s.img)
		if s.has("column"):
			if s.column==0:
				sprite("s_brush",Vector2(92,576))
			else:
				sprite("s_rest1",Vector2(0,674))
		if s.has("still") and not moved:
			sprite(s.still[0],s.still[1])
		elif (s.has("spr") or s.has("tray") and moved):
			item(s,hand())
	if s.has("enter") and time<0.4:
		g.draw_rect(Rect2(0,0,512,768),Color(0,0,0,1-time/0.4))
	if playing<0 and (quiet>g.HINT_AFTER or g.ttl>0):
		g.banner(s.hint)
		g.pulse(s.from+shift if s.has("from") and not held and fmod(time,3.0)<1.5 else goal())

func draw_play(s):
	var f = playing/s.play
	g.scene(s.img if s.img!="s_open" else "s_grill")
	if s.has("film"):
		sprite(s.film[0]+str(mini(s.film[1]-1,int(f*s.film[1]))),Vector2(0,384))
	elif s.has("fade"):
		sprite("s_wash",Vector2(396,640)-s.grab)
		g.draw_rect(Rect2(0,0,512,768),Color(0,0,0,f))
	else:
		var i = [0,2,1,2][int(playing/0.15)%4]
		sprite("s_hand"+str(i),Vector2(214,506 if i==1 else 512))
