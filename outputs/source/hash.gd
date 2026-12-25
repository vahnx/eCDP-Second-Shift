extends RefCounted
# Hashbrowns, second Self Study activity. Each step is data; main.gd forwards input and drawing.
# Points and the cost of each hint were measured on the supplied game (see HANDOFF.md).
# kind: drag (item to goal), slide (item to screen edge), tap, clock, drain, edge, wait

const vat_goal = Vector2(400,625)
const sleeve_goal = Vector2(92,650)
const grip_goal = Vector2(112,645)
const rack_goal = Vector2(416,630)
const timer = Vector2(438,730)

var g
var steps = []
var step = 0
var time = 0.0
var quiet = 0.0
var hinted = false
var begun = false # the basket was lifted to drain, so its first hint is settled
var slip = 0 # letting go while draining costs 4 once
var held = false
var origin = Vector2.ZERO
var pos = Vector2.ZERO
var drained = 0.0
var gripped = false
var active = false # false once a step completes mid-touch, so lifting the finger does nothing
var previous = ""

func _init(game):
	g = game
	steps = [
		{"kind":"drag","img":"h_bag","hit":Rect2(300,624,136,144),"goal":Vector2(165,590),"r":95,"pts":5,"cost":1,"hint":"Drag the hashbrowns into the basket"},
		{"kind":"wait","img":"h_bag","time":1.1,"pts":5},
		{"kind":"slide","img":"h_freezer","spr":"h_basket","at":Vector2(100,490),"hit":Rect2(112,484,112,190),"dir":1,"hint":"Slide basket to the right."},
		{"kind":"drag","img":"h_vat","enter":1,"spr":"h_basket2","at":Vector2(0,510),"hit":Rect2(6,500,134,200),"goal":vat_goal,"r":85,"pts":5,"cost":3,"hint":"Lower into the right side of the vat"},
		{"kind":"tap","img":"h_oil","goal":timer,"pts":5,"cost":2,"hint":"Tap the far right timer"},
		{"kind":"tap","img":"h_timer","goal":Vector2(470,426),"hint":"Tap Fast Forward"},
		{"kind":"clock","img":"h_ff"},
		{"kind":"tap","img":"h_alarm","goal":timer,"pts":5,"cost":1,"hint":"Tap the flashing timer"},
		{"kind":"drain","img":"h_vat","spr":"h_fried","at":Vector2(330,500),"hit":Rect2(334,520,128,170),"goal":Vector2(404,620),"pts":10,"cost":3,"hint":"Touch and hold basket for 5-10s."},
		{"kind":"slide","img":"h_vat","spr":"h_fried","at":Vector2(330,500),"hit":Rect2(334,500,128,190),"dir":1,"hint":"Slide basket to the right."},
		{"kind":"tap","img":"h_table0","enter":1,"spr":"h_fried2","at":Vector2(0,470),"goal":Vector2(254,415),"pts":5,"cost":2,"hint":"Start the holding timer"},
		{"kind":"drag","img":"h_table","spr":"h_fried2","at":Vector2(0,470),"hit":Rect2(6,460,134,190),"goal":Vector2(175,625),"r":85,"pts":5,"cost":2,"hint":"Tip the basket into the left tray"},
		{"kind":"wait","img":"h_table","spr":"h_tip","at":Vector2(90,490),"time":0.7},
		{"kind":"slide","img":"h_pile","spr":"h_empty","at":Vector2(110,520),"hit":Rect2(118,520,120,186),"dir":-1,"carry":true,"hint":"Slide the empty basket left"},
		{"kind":"drag","img":"h_vat","enter":-1,"spr":"h_empty2","at":Vector2(390,490),"hit":Rect2(386,490,126,186),"goal":Vector2(403,500),"r":80,"pts":4,"cost":1,"hint":"Hang the basket on the bar"},
		{"kind":"edge","img":"h_hung","goal":Vector2(478,570),"hint":"Press right on the D-pad."}
	]
	for i in 3:
		var img = "h_s"+str(i+1)
		steps.append_array([
			{"kind":"drag","img":img,"n":i,"part":"sleeve","spr":"h_sleeve","at":Vector2(250+i*32-14,688),"hit":Rect2(240+i*32,680,350-240-i*32,88),"goal":sleeve_goal,"r":72,"pts":2,"cost":1,"hint":"Move a sleeve beside the hashbrowns"},
			{"kind":"drag","img":img,"n":i,"part":"tongs","spr":"h_tongs","at":Vector2(180,690),"hit":Rect2(176,684,72,84),"goal":grip_goal,"r":56,"pts":5,"cost":4,"hint":"Pick one up with the tongs and bring it to the sleeve"},
			{"kind":"drag","img":img,"n":i,"part":"grip","spr":"h_grip","at":Vector2(70,590),"hit":Rect2(56,580,120,120),"goal":Vector2(96,725),"r":70,"pts":5,"cost":3,"hint":"Pull the tongs down"},
			{"kind":"drag","img":img,"n":i,"part":"full","spr":"h_full","at":Vector2(60,590),"hit":Rect2(48,580,96,130),"goal":rack_goal,"r":44,"pts":5,"cost":3,"hint":"Place the hashbrown at the back of the rack"}
		])
	steps[16].enter = 1

func start():
	step = 0
	previous = ""
	hinted = false
	begin()

func begin():
	time = 0.0
	quiet = 0.0
	held = false
	active = false
	drained = 0.0
	gripped = false
	begun = false
	slip = 0

func now():
	return steps[step]

func advance():
	var s = now()
	g.earn(s.get("pts",0))
	if not s.has("carry"):
		if hinted:
			g.fault(s.get("cost",0))
		hinted = false
	g.fault(slip)
	previous = s.img
	step += 1
	if step==steps.size():
		g.go("finish")
	else:
		begin()

func right_key():
	if now().kind=="edge":
		advance()

func process(dt):
	time += dt
	if not (now().kind=="drain" and lifted()):
		quiet += dt
		if quiet>g.HINT_AFTER and not begun:
			hinted = true
	var s = now()
	if s.kind=="wait" and time>=s.time or s.kind=="clock" and time>=165/60.0+0.25:
		advance()
	elif s.kind=="drain" and lifted():
		drained += dt
		if drained>=5:
			advance()

func lifted():
	return held and origin.y-pos.y>40

func press(p):
	origin = p
	pos = p
	gripped = false
	active = true
	held = now().has("hit") and now().hit.has_point(p)
	if held and now().kind=="drain":
		begun = true

func move(p):
	pos = p
	# The tongs have to touch the pile before they can carry anything.
	if held and now().get("part","")=="tongs" and Rect2(112,590,130,110).has_point(p):
		gripped = true

func release(p):
	if not active:
		return
	move(p)
	var s = now()
	var had = held
	held = false
	match s.kind:
		"drag":
			if not had:
				g.message(s.hint)
			elif p.distance_to(s.goal)<=s.r and (s.get("part","")!="tongs" or gripped):
				advance()
			else:
				g.message(s.hint)
		"slide":
			if had and (p.x-origin.x)*s.dir>64:
				advance()
			else:
				g.message(s.hint)
		"tap":
			if p.distance_to(s.goal)<60:
				advance()
			else:
				g.message(s.hint)
		"drain":
			if had:
				slip = 4
			drained = 0.0
			g.message(s.hint)
		"edge":
			if p.x>400 and p.y>384:
				advance()
			else:
				g.message(s.hint)

func draw():
	var s = now()
	var shift = 0
	if s.has("enter") and time<0.25 and previous!="":
		shift = int(512*(1-smoothstep(0.0,0.25,time)))*s.enter
		g.scene(previous,Vector2(shift-512*s.enter,0))
	g.scene(s.img,Vector2(shift,0))
	if s.has("n"):
		# This sleeve has left the stack: show the stack from the next frame.
		g.part(["h_s2","h_s3","h_end"][s.n],240,684,112,84,Vector2(240+shift,684))
		if s.part!="tongs" and s.part!="sleeve" and s.part!="full" or s.part=="tongs":
			g.part("h_pile",186,692,50,72,Vector2(186,692))
		if s.part=="tongs" or s.part=="grip" and not held:
			g.draw_texture(g.picture("h_sleeve"),Vector2(60,600))
		if s.part=="grip" and held:
			g.draw_texture(g.picture("h_full"),Vector2(60,590))
	var delta = pos-origin if held else Vector2.ZERO
	if s.kind=="slide":
		delta.y = 0
	elif s.kind=="drain":
		delta = Vector2(0,clampf(delta.y,-84,0))
	if s.has("spr") and not (s.kind=="drain" and not lifted()):
		var key = s.spr
		if s.get("part","")=="tongs" and gripped:
			g.draw_texture(g.picture("h_grip"),pos-Vector2(44,52))
		elif s.get("part","")=="grip" and held:
			g.draw_texture(g.picture("h_tongs"),pos-Vector2(30,28))
		else:
			g.draw_texture(g.picture(key),s.at+delta+Vector2(shift,0))
	elif s.kind=="drain":
		g.part("h_oil",256,600,256,84,Vector2(256,600))
	if step==0 and held:
		patty(pos)
	if step==1:
		for i in 6:
			var f = clampf(time*2.2-i*0.24,0,1)
			if f>0 and f<1:
				patty(Vector2(330,650).lerp(Vector2(165,560),f)-Vector2(0,sin(f*PI)*90))
		g.draw_texture_rect(g.picture("h_basket"),Rect2(100,490,162,172),false,Color(1,1,1,smoothstep(0.35,1.0,time)))
	if s.kind=="clock":
		g.clock(maxi(0,165-int(time*60)))
	if s.kind=="drain" and lifted():
		g.banner(g.filled("Drain   %.1f / 5 s",drained))
		g.draw_rect(Rect2(0,365,512*drained/5,6),g.gold)
	elif s.has("hint") and not held and (quiet>g.HINT_AFTER or g.ttl>0):
		g.banner(s.hint)
		g.pulse(s.hit.get_center() if s.has("hit") and fmod(time,3.0)<1.5 else s.get("goal",Vector2(490 if s.get("dir",1)>0 else 22,560)))

func patty(at):
	# A single raw hashbrown, cropped from the loaded basket.
	g.draw_set_transform(at,0.5,Vector2(0.62,0.36))
	g.draw_circle(Vector2.ZERO,42,Color("d99a3c"))
	g.draw_circle(Vector2(-2,-4),38,Color("f7cf74"))
	g.draw_set_transform(Vector2.ZERO)
