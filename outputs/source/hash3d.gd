extends RefCounted
# The Hashbrowns kitchen drawn live with the original's own props. It only shows what hash.gd decides:
# the steps, touches and points stay there. Places are in pixels of the original's lower screen (256 x 192).
const BASKET = Vector2(80,72) # open, on the freezer shelf
const BOX = Vector2(184,160)
const FAN = Vector2(128,102) # where the patties wait before they drop in
const IN = 40 # where a basket comes in from the left, and from the right
const BACK = 216
const OIL = Vector2(200,122)
const OVER = Vector2(198,84) # out of the oil
const TIP = Vector2(80,92)
const BAR = Vector2(198,70)
# The box and the sleeves lean 3 and 2 degrees: measured, ecdp-rust has 0.
const TONGS = Vector2(104,176)
const STACK = Vector2(136,182) # first sleeve; the next ones 12 further right
const BESIDE = Vector2(48,144) # the sleeve beside the pile
const RACK = [Vector2(212,138),Vector2(210,130),Vector2(182,138)]
const DROP = 15 # frames each patty needs to drop into the basket
const NET = [3,4] # everything of the basket that is under the oil
const FIRST = 3 # node of the first patty
var game
var kit
var basket; var raw; var box; var fan = []; var cooked; var tongs; var bite; var sleeves = []
var step = -1
var last = Vector2.ZERO # where the basket is
var from = 0.0 # where it was when the kitchen began to move, seen from the next place
var lean = 0.0 # its turn, kept while the kitchen moves and until it is touched again
var up = false # out of the oil
var tongs_at = TONGS
var clock = 0.0
func _init(g): game = g
func ds(p): return Vector2(p.x/2,(p.y-384)/2)
func turn(x): return x/16-8
func active(): return game.state=="hash" or game.state=="finish" and game.activity=="hash"
func now(): return game.browns.now() if game.state=="hash" else {"kind":"end","img":game.ends["hash"],"n":3,"part":"end"}
func build():
	kit = preload("res://kitchen3d.gd").new("res://hash3d.dat")
	kit.camera.position += Vector3(0.3,-0.4,0)*kit.UNIT # where in a pixel the DS looks; measured
	game.add_child(kit)
	basket = kit.add(1,range(1,9),[],30)
	raw = kit.add(4,[18,19],[],30)
	cooked = kit.add(3,range(10,18),[3],30)
	box = kit.add(2,[9],[],0)
	box.hide(range(5,51)) # the fries that share this model
	for k in 8:
		fan.append(kit.add(4,[18],[4],60-k))
		fan[k].start(0,false); fan[k].reveal(0,false)
	tongs = kit.add(5,[20,21],[],60)
	tongs.start(1,false)
	bite = kit.add(3,[11],[2],60)
	bite.start(0,false); bite.reveal(0,false)
	for i in 3: sleeves.append(kit.add(0,[0],[0],2-i))
func both(b,c):
	# The movement of the basket and of what is in it.
	basket.start(b); cooked.start(c)
func station(s): return "k_rack" if s.img in ["h_bag","h_freezer"] else "k_fryer" if s.img in ["h_vat","h_oil","h_timer","h_ff","h_alarm","h_hung"] else "k_table"
func enter():
	# The step changed, or was started again: begin the movement that belongs to it.
	var s = now()
	var was = step
	step = game.browns.step
	var jump = step!=was+1 # started in the middle: finish the movements before it
	up = s.kind=="slide" and step==9
	cooked.show = -1
	basket.hide([])
	match step:
		0: basket.start(1,false); raw.start(1,false); last = BASKET
		1: basket.start(1,false)
		8: both(5,5)
		9: both(7,7)
		12: both(3,3)
	if step==2 and jump: basket.start(2)
	if step in [3,4,5,6,7] and jump: basket.start(2)
	if step in [10,11] and jump: both(7,7)
	if step>12 and jump: both(4,4)
	if step in [3,10]: from = last.x-256
	if step==14: from = last.x+256
	if step in [3,10]: last = Vector2(IN,clampf(last.y,60,84))
	if step==14: last = Vector2(BACK,clampf(last.y,60,84))
	if jump:
		if step==11: last = Vector2(IN,84)
		if step in [8,9]: last = OVER
		if step in [3,10,11,14]: last.y = 84
		if step in [3,10,11]: lean = turn(248)
		if step==14: lean = turn(8)
		if not step in [0,1,8,12]: kit.advance(99)
	if s.get("part","") in ["sleeve","tongs"] or step<17: tongs_at = TONGS
	if s.get("part","")=="grip" and tongs_at==TONGS: tongs_at = Vector2(56,130)
func process(dt):
	if not active():
		if kit: kit.render_target_update_mode = SubViewport.UPDATE_DISABLED
		if game.state!="done": step = -1
		return
	if kit==null: build()
	kit.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	if game.state=="hash" and (game.browns.step!=step): enter()
	elif game.state=="finish" and step!=game.browns.step: enter()
	clock += dt
	kit.advance(dt*60)
	layout()
	kit.update()
	game.queue_redraw()
func way(): return clampf((game.browns.time*60-3)/16,0,1) if now().has("enter") and game.browns.previous!="" else 1.0
func scroll(old):
	# How far this station (or the one before) still is from its place, in pixels of the original.
	var s = now()
	var t = way()
	return roundi((-256*t if old else 256*(1-t))*s.get("enter",0)) if t<1 else 0
func carry(at,with=null,x=0,keep=false):
	at = at.round()
	if not keep: lean = turn(at.x)
	basket.visible = true
	basket.place(at.x+x,at.y); basket.rotate(20,lean,0)
	if with:
		with.visible = true
		with.place(at.x+x,at.y); with.rotate(20,lean,0)
	last = at
func layout():
	var s = now()
	var held = game.browns.held and s.kind!="end"
	var p = ds(game.browns.pos)
	for q in kit.props: q.visible = false
	var t = way()
	if station(s)=="k_table": table(s,p,held,scroll(false))
	elif t<1 and step==14: pile(0,scroll(true)); stack(0,scroll(true))
	match step:
		0,1: freezer(p,held)
		2: carry(p if held else BASKET,raw)
		3: slide_in(IN,raw,p,held)
		4,5,6,7: dip()
		8:
			up = up or held
			if up:
				if basket.joint!=5: both(5,5)
				if basket.hidden.size(): basket.hide([])
				carry(Vector2(p.x if held else last.x,84),cooked)
			else: dip()
		9: carry(Vector2(p.x,min(p.y,84)) if held else last,cooked)
		10,11:
			slide_in(IN,cooked,p,held)
		12:
			if game.browns.time>=1 and basket.joint!=4: basket.start(4) # it closes again
			carry(TIP,cooked)
		13: carry(p if held and basket.done() else TIP)
		14: slide_in(BACK,null,p,held)
		15: carry(BAR)
func slide_in(home,with,p,held):
	# Basket and kitchen move together: it stays in the hand and ends at its place.
	var t = way()
	if t<1:
		var y = last.y
		carry(Vector2(lerpf(from,home,t),y),with,scroll(false),true)
		last = Vector2(home,y)
	elif held:
		carry(Vector2(p.x,p.y if step==11 else min(p.y,84)),with)
		last = Vector2(home,clampf(p.y,60,84))
	else: carry(Vector2(home,last.y),with,0,true)
func freezer(p,held):
	var f = int(game.browns.time*60) if step==1 else -1
	var n = clampi(f/DROP,0,8) if step==1 else 0 # patties that have landed
	carry(BASKET,raw if n else null)
	raw.hide(range(FIRST,FIRST+8-n)) # they pile up from below
	if step==1 and n==8 and basket.joint!=2: basket.start(2)
	if n<8:
		box.visible = true
		box.place(BOX.x,BOX.y); box.rotate(3,turn(BOX.x),0)
	if step==0 and not held: return
	for k in range(n,8):
		var at = FAN if step==1 else p
		at = Vector2(at.x-k*(at.x-128)/32,at.y-3*k)
		if step==1 and k==n:
			var d = f%DROP
			at += Vector2(-d,(d-10)*(d-10)*0.1-8)
		fan[k].visible = true
		fan[k].place(int(at.x),int(at.y)); fan[k].rotate(20,turn(at.x)-90,-90)
func dip():
	carry(OIL)
	basket.hide(NET)
	last = OVER
func pile(taken,x):
	cooked.visible = true
	cooked.place(TIP.x+x,TIP.y); cooked.rotate(20,turn(TIP.x),0)
	if cooked.joint!=4: cooked.start(4,false)
	if step>12:
		cooked.playing = false
		if cooked.show<0: cooked.reveal(0,false)
		cooked.seek(taken*10); cooked.show_frame = taken*10
func sleeve(i,at,z,full,x=0):
	at = at.round()
	var q = sleeves[i]
	q.visible = true
	q.place(at.x+x,at.y,z); q.rotate(2,turn(at.x),0)
	if q.joint!=0: q.start(0,false)
	if full!=(q.show<0) or q.joint<0:
		q.show = -1 if full else 0
		q.dirty = true
func stack(from,x):
	for i in range(from,3): sleeve(i,STACK+Vector2(12*i,0),2-i,false,x)
func table(s,p,held,x):
	if step<13:
		stack(0,x)
		return
	var n = s.get("n",0)
	var part = s.get("part","")
	var grabbed = part=="tongs" and game.browns.gripped or part in ["grip","full"]
	pile(n+(1 if grabbed else 0),x)
	for i in n: sleeve(i,RACK[i],30-i,true)
	if part=="end": stack(3,x)
	else: stack(n+(1 if part!="" else 0),x)
	if part=="": return
	var item = p if held else tongs_at
	tongs.visible = true
	if part=="tongs" and not held: item = TONGS
	if part in ["sleeve","full","end"]: item = TONGS
	elif held: tongs_at = p
	item = item.round()
	tongs.at.z = 60.0 if part in ["tongs","grip"] else 30.0
	tongs.place(item.x+x,item.y); tongs.rotate(20,turn(item.x),0)
	bite.visible = grabbed and part!="full"
	if bite.visible: bite.place(item.x+x,item.y); bite.rotate(20,turn(item.x),0)
	match part:
		"sleeve": sleeve(n,p+Vector2(0,12) if held else STACK+Vector2(12*n,0),60 if held else 2-n,false,x)
		"tongs","grip": sleeve(n,BESIDE,31,false)
		"full": sleeve(n,p+Vector2(0,12) if held else BESIDE,60 if held else 31,true)
func arrived(p):
	# The original goes on as soon as a prop is where it belongs, without waiting for the pen to be lifted.
	var s = game.browns.now()
	match s.kind:
		"drag": return p.distance_to(s.goal)<=s.r and (s.get("part","")!="tongs" or game.browns.gripped)
		"slide":
			if step==13 and kit and not basket.done(): return false
			return (game.browns.carried or (p.x-game.browns.origin.x)*s.dir>64) and (p.x>472 if s.dir>0 else p.x<40)
	return false
# --- drawing ------------------------------------------------------------------------------------------------
func picture(name):
	if not game.tex.has("3d/"+name): game.tex["3d/"+name] = load("res://blank/"+name+".png")
	return game.tex["3d/"+name]
func bit(i,at): game.draw_texture_rect_region(picture("k_bits"),Rect2((at.x-16)*2,384+(at.y-16)*2,64,64),Rect2(i*32,0,32,32))
func strip(key,x,y,h): game.draw_texture_rect_region(game.picture(key),Rect2(x,y,512,h),Rect2(0,y,512,h))
func ground(s,x):
	# An empty kitchen with the lamps and clocks of this step.
	var k = station(s)
	game.draw_texture_rect(picture(k),Rect2(x,384,512,384),false)
	if k=="k_table": strip(s.img,x,384,66)
	elif k=="k_fryer": strip(s.img,x,696,72)
func draw():
	if kit==null or step<0: process(0)
	var s = now()
	game.scene(s.img)
	if way()<1: ground(game.browns.steps[step-1],scroll(true)*2)
	ground(s,scroll(false)*2)
	if s.img in ["h_timer","h_ff"]:
		game.draw_texture_rect_region(game.picture(s.img),Rect2(432,384,80,82),Rect2(432,384,80,82))
		game.text_line("Fast Fwd",447,16,game.skips[s.img],437,68,game.pixel)
	game.draw_texture_rect(kit.get_texture(),Rect2(0,384,512,384),false)
	if station(s)=="k_table": game.draw_texture_rect(picture("k_bars"),Rect2(scroll(false)*2,384,512,384),false) # in front of the sleeves
	var tick = int(clock*60)
	if basket.visible and basket.hidden.size(): bit(2+tick/16%2,OIL+Vector2(0,16))
	if s.kind=="drain" and game.browns.held: bit(4+tick/8%3,Vector2(last.x-10,118))
# --- test ---------------------------------------------------------------------------------------------------
func drag(points_):
	# One touch that is never lifted: the station has to go on by itself.
	game.press(points_[0])
	for i in range(1,points_.size()):
		for k in range(1,9):
			game.move_pointer(points_[i-1].lerp(points_[i],k/8.0))
			game._process(1/60.0)
func wait(n):
	for i in n: game._process(1/60.0)
func test():
	game.activity = "hash"
	game.go("hash")
	var b = game.browns
	var landed = game.rung.count(0x27)
	drag([Vector2(368,632),Vector2(300,600),Vector2(160,588)])
	assert(b.step==1 and game.points==5 and not raw.visible)
	wait(50)
	assert(game.rung.count(0x27)==landed+3)
	assert(raw.visible and raw.hidden.size()==5 and fan[3].visible and not fan[2].visible)
	wait(105)
	assert(game.rung.count(0x27)==landed+8)
	assert(b.step==2 and game.points==10 and basket.joint==2 and basket.done() and not box.visible)
	game.release(Vector2(160,588)) # lifting the finger afterwards does nothing
	assert(b.step==2 and game.faults==0)
	drag([Vector2(160,560),Vector2(500,560)])
	assert(b.step==3)
	wait(20)
	assert(basket.at.x==IN and raw.visible)
	drag([Vector2(70,560),Vector2(400,625)])
	assert(b.step==4 and basket.hidden==NET and not raw.visible)
	game.tap(438,730)
	game.tap(468,421)
	wait(190)
	game.tap(438,730)
	assert(b.step==8 and game.points==25)
	drag([Vector2(404,640),Vector2(404,545)])
	assert(cooked.visible and basket.hidden.is_empty())
	wait(305)
	assert(b.step==9 and game.points==35)
	assert(b.held and last.x==202) # still in the hand
	game.move_pointer(Vector2(440,560))
	game._process(1/60.0)
	assert(b.step==9 and last.x==220)
	game.move_pointer(Vector2(480,560))
	assert(b.step==10 and game.faults==0)
	wait(20)
	game.tap(254,415)
	assert(b.step==11 and game.points==40)
	drag([Vector2(70,560),Vector2(176,626)])
	assert(b.step==12 and game.points==45 and basket.joint==3)
	wait(125)
	assert(b.step==13 and basket.joint==4)
	drag([Vector2(180,600),Vector2(20,600)])
	assert(b.step==14)
	wait(20)
	assert(basket.at.x==BACK)
	drag([Vector2(440,580),Vector2(403,497)])
	assert(b.step==15 and game.points==49 and basket.at.x==BAR.x)
	game.tap(499,573)
	assert(b.step==16)
	wait(20)
	for n in 3:
		drag([Vector2(290+24*n,726),Vector2(92,650)])
		assert(b.now().part=="tongs" and sleeves[n].at.x==BESIDE.x)
		drag([Vector2(208,736),Vector2(170,650),Vector2(112,645),Vector2(96,725)]) # both steps of the tongs in one touch
		assert(b.now().part=="full" and sleeves[n].show==-1 and tongs.at.x==TONGS.x)
		drag([Vector2(92,680),Vector2(414,632)])
	assert(game.state=="finish" and game.points==100 and game.faults==0)
	game._process(1/60.0)
	assert(sleeves[2].visible and sleeves[2].at.x==RACK[2].x and sleeves[2].show==-1)
	game.activity = "fries"
	game.go("home")
	game._process(0.01)
	assert(kit.render_target_update_mode==SubViewport.UPDATE_DISABLED)
	return true
