extends RefCounted
# The French Fries kitchen drawn live with the original's own props. It only shows what main.gd decides:
# the steps, touches and points stay there. Places are in pixels of the original's lower screen (256 x 192).
const HOME = [Vector2(72,78),Vector2(112,78),Vector2(152,78),Vector2(192,78)] # baskets on the counter
const HOOK = [Vector2(208,61),Vector2(208,20),Vector2(161,61),Vector2(161,20)]
const OIL = Vector2(200,134)
const OVER = Vector2(200,96) # out of the oil
const ENTER = 40 # where a basket comes in from the left
const TIP = Vector2(63,100)
const BAR = Vector2(202,56)
const BAG = Vector2(159,164)
const SALT = Vector2(207,172)
const SCOOP = Vector2(120,172)
const FILL = Vector2(92,120) # the scoop over the tray
const CARTON = [Vector2(144,174),Vector2(160,174),Vector2(176,174)]
const SLOT = [Vector2(210,126),Vector2(208,118),Vector2(180,126)]
const NET = [5,6,7,8,9,10] # everything of a basket that is under the oil
const live = ["freezer","fill","rack","slide","vat","lower","fast","clock","shake","lift","resume","finish_clock","alarm","drain","transfer","tray","tip","dump","returning","hang","right","salt","mix","bag","filled","finish"]
const oil = ["lower","fast","clock","shake","lift","resume","finish_clock","alarm","drain"]
const table = ["tray","tip","dump","returning","salt","mix","bag","filled","finish"]
var game
var kit
var bag; var baskets = []; var raw = []; var pile; var salt; var arrow; var scoop; var load_; var cartons = []
var state = ""
var carton = 0
var last = Vector2.ZERO # where the carried basket was
var hung = [] # which basket went on which hook
var filled = []
var poured = -1
var pour_left = 0.0
var stirred = 0.0
var strokes = 0
var shaken = 0.0
var clock = 0.0
var grains = []
var grain_wait = 0.0
var up = false # the basket was lifted out of the oil
var tip = 0.0 # how far the shaker is turned over
var joined = false # the carton has reached the scoop
var seen_at = Vector2.ZERO
func _init(g): game = g
func ds(p): return Vector2(p.x/2,(p.y-384)/2)
func turn(x): return x/16-8
func active(): return game.activity=="fries" and game.state in live
func build():
	kit = preload("res://kitchen3d.gd").new("res://fries3d.dat")
	game.add_child(kit)
	bag = kit.add(2,[10,11],[1],60)
	for i in 4:
		baskets.append(kit.add(1,range(2,10),[],20))
		raw.append([kit.add(5,[23],[],20),kit.add(5,[23],[],20)])
	pile = kit.add(3,range(12,23),[2,3,4,5],60)
	salt = kit.add(6,[27],[],0)
	arrow = kit.add(8,[],[],30)
	scoop = kit.add(7,[28,29,30],[],0)
	load_ = kit.add(3,[20,21],[3,4],0)
	for i in 3: cartons.append(kit.add(0,[0,1],[0],10-5*i))
func reset():
	for b in baskets: b.start(0,false); b.hide([])
	pile.start(0,false); pile.show = -1
	bag.start(1,false); bag.reveal(0,false)
	salt.start(0,false); salt.rotate(15,0,0)
	arrow.rotate(0,0,0)
	scoop.start(0,false); load_.start(0,false); load_.reveal(0,false)
	for c in cartons: c.start(0,false); c.reveal(0,false)
	hung = []
	filled = [0,0,0,0]
	poured = -1
	pour_left = 0
	grains.clear()
func put(i,at,fries=0,brown=false):
	# A basket with everything in it. fries: raw portions, brown: the cooked ones.
	at = at.round()
	var b = baskets[i]
	b.visible = true
	if b.hidden.size(): b.hide([])
	b.place(at.x,at.y); b.rotate(7,turn(at.x),0)
	for k in 2:
		raw[i][k].visible = fries>k
		raw[i][k].place(at.x,at.y-12*k); raw[i][k].rotate(7,turn(at.x),0)
	if brown:
		pile.visible = true
		pile.place(at.x,at.y,b.at.z); pile.rotate(7,turn(at.x),0)
	last = at
func play(name):
	baskets[0].start(name)
	pile.start(name)
func enter():
	# The step changed: start the movement that belongs to it.
	var was = state
	state = game.state
	carton = game.carton
	up = false
	if state=="freezer": reset()
	if state=="vat" and was!="vat": last = Vector2(ENTER,min(last.y,96))
	if state=="shake": play(0)
	if state=="drain": play(0)
	if state=="transfer" and was!="transfer": play(4)
	if state=="dump": play(5)
	if state=="returning":
		baskets[0].start(7)
		pile.start(6)
	if state=="salt": pile.start(7,false)
	if state=="mix": pile.start(7,false)
	if state=="bag":
		if game.carton==1:
			pile.start(10,false); pile.reveal(3,false)
		scoop.start(2,false); load_.start(0,false); load_.reveal(0,false) # a full scoop again
		amount(game.carton)
		cartons[game.carton-1].start(0,false); cartons[game.carton-1].reveal(0,false)
		shaken = 0
	if state in ["filled","finish"]:
		if state=="filled" or was=="bag": amount(game.carton+1)
	strokes = game.strokes
func amount(n):
	# The heap gets smaller with every scoop.
	pile.seek(min(n,3)*30+10); pile.show_frame = min(n,3)*30+10
	pile.dirty = true
func process(dt):
	if not active():
		if kit: kit.render_target_update_mode = SubViewport.UPDATE_DISABLED
		state = "" if game.state!="done" else state
		return
	if kit==null: build(); reset()
	kit.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	if game.state!=state or game.carton!=carton: enter()
	clock += dt
	kit.advance(dt*60)
	pour_left -= dt
	layout()
	kit.update()
func layout():
	var p = ds(game.pos)
	var held = game.held
	var got = held and game.grab==5
	for q in kit.props: q.visible = false
	match state:
		"freezer","fill","rack","slide": rack(p,held)
		"vat":
			put(0,Vector2(p.x,min(p.y,96)) if got else last,2)
		"lower","fast","clock","resume","finish_clock","alarm": dip()
		"shake","lift":
			if got: up = true
			if up or state=="lift":
				out(p if got else OVER)
				if game.strokes>strokes: play(1)
				strokes = game.strokes
			else: dip()
		"drain":
			if got: up = true # once out of the oil it stays out
			if up:
				if baskets[0].joint!=2: play(2)
				out(Vector2(p.x if got else last.x,96))
			else: dip()
		"transfer":
			put(0,Vector2(p.x,min(p.y,96)) if got else last,0,true)
		"tray","tip":
			var hold_it = state=="tip" and held and game.origin.distance_to(Vector2(ENTER*2+4,531))<78
			props()
			put(0,p if hold_it else Vector2(ENTER,96),0,true)
		"dump":
			props(); put(0,TIP,0,true)
		"returning":
			props()
			heap()
			var go = held and game.origin.distance_to(Vector2(TIP.x*2,607))<78 and baskets[0].done()
			put(0,p if go else TIP)
		"hang":
			put(0,p if held and game.origin.distance_to(Vector2(440,547))<79 else Vector2(216,min(last.y,96)))
		"right": put(0,BAR)
		"salt","mix","bag","filled","finish":
			heap(); props(); work(p,held)
func rack(p,held):
	if state=="slide" or state=="rack" and held and game.grab in range(4): pour_left = 0.0
	for i in game.hung.size():
		if not hung.has(game.hung[i]): hung.append(game.hung[i])
	for i in 4:
		var at = HOOK[hung.find(i)] if hung.has(i) else HOME[i]
		baskets[i].at.z = 0 if hung.has(i) else 20
		if state=="rack" and held and game.grab==i:
			at = p; baskets[i].at.z = 60
		if state=="slide" and hung[0]==i and held and game.origin.x>265:
			at = HOOK[0]+p-ds(game.origin) if ds(game.origin).distance_to(HOOK[0])>40 else p
			baskets[i].at.z = 60
		for k in 2: raw[i][k].at.z = baskets[i].at.z
		var n = game.fills[i]
		if i==poured and pour_left>0: n -= 1 # the new portion is still falling
		put(i,at,n)
	if state in ["freezer","fill"] or pour_left>0:
		bag.visible = true
		if game.fills!=filled:
			for i in 4: if game.fills[i]>filled[i]: poured = i
			filled = game.fills.duplicate()
			pour_left = 87/60.0
			bag.start(1); bag.reveal(0)
		if pour_left>0:
			bag.at.z = 0
			bag.place(HOME[poured].x+58,60); tilt(0)
		else:
			if bag.playing or bag.frame>0: bag.start(1,false); bag.reveal(0,false)
			bag.at.z = 60
			if state=="fill" and poured>=0 and game.bag.y==470 and not (held and game.grab in [4,10]):
				bag.place(HOME[poured].x+58,60); tilt(0) # it waits where it poured
				return
			var f = 1.0
			var at = BAG
			if held and game.grab in [4,10]: at = p
			elif state=="fill": at = ds(game.bag)
			if state=="freezer" and held and game.grab==4 or state=="fill": f = clamp((at.y-100)/20,0,1)
			else: tilt(1); bag.place(at.x,at.y); return
			f = 1-f
			tilt(1-f); bag.place(at.x+int(28*f),at.y-int(4*f))
func arrived(p):
	# The original goes on as soon as a prop is where it belongs, without waiting for the pen to be lifted.
	match game.state:
		"rack": return game.grab in range(4) and p.distance_to(game.hooks[game.hung.size()])<32
		"slide": return game.origin.x>265 and game.origin.y>384 and p.x>=480 and p.x-game.origin.x>64
		"vat": return game.grab==5 and p.distance_to(game.targets.vat)<40
		"shake","lift": return game.grab==5 and game.strokes>=6 and p.y>592
		"transfer": return game.grab==5 and p.x>=480
		"tip": return game.origin.distance_to(Vector2(75,531))<78 and Rect2(80,612,160,108).has_point(p)
		"returning": return game.origin.distance_to(Vector2(128,607))<78 and p.x<32
		"hang": return game.origin.distance_to(Vector2(440,547))<79 and p.distance_to(game.targets.hang)<32
		"salt": return game.grab==6 and game.crossed>=7
		"mix": return game.grab==7 and game.strokes>=8 and p.y<656
		"bag","filled":
			var there = (ds(p)-SLOT[game.carton-1]).abs()
			return there.x<16 and there.y<16 and (game.grab==8 and game.strokes>=20 if game.state=="bag" else game.origin.distance_to(Vector2(143,629))<94)
	return false
func over_basket(p):
	p = ds(p)
	for i in 4:
		if abs(p.x-HOME[i].x)<16 and abs(p.y-HOME[i].y)<16: return i
	return -1
func tilt(f): bag.rotate(int(7*f),int(-62*f),int(-67*f))
func dip():
	put(0,OIL)
	baskets[0].hide(NET)
func out(at):
	put(0,at,0,true)
func heap():
	pile.visible = true
	pile.place(TIP.x,TIP.y,0); pile.rotate(7,turn(TIP.x),0)
func props():
	salt.visible = true
	salt.place(SALT.x,SALT.y,0); salt.rotate(15,0,0)
	scoop.visible = true
	if not state in ["bag","filled","finish"]:
		scoop.place(SCOOP.x,SCOOP.y,0); scoop.rotate(0,0,0)
	for i in 3:
		cartons[i].visible = true
		cartons[i].place(CARTON[i].x,CARTON[i].y,10-5*i)
func work(p,held):
	match state:
		"salt":
			arrow.visible = true
			arrow.place(78,190,30)
			if game.grab==6:
				# The shaker turns over on its way to the tray.
				salt.place(p.x,p.y,60)
				var want = 135.0 if game.crossed>0 and p.x<124 and p.y>87 else 135*clamp((76-p.x)/24,0,1)
				tip = move_toward(tip,want,8)
				salt.rotate(15,0,int(tip))
			else: tip = 0.0
		"mix":
			if game.grab==7:
				if scoop.joint!=1:
					scoop.start(1,false)
					pile.start(7)
				scoop.place(p.x-16,p.y-40,60)
				var inside = Rect2(36,98,44,80).has_point(p)
				scoop.rotate(30.0*clamp((178-p.y)/80,0,1) if inside else 0.0,0,0)
				if inside and p.y<seen_at.y-0.5 and (not pile.playing or pile.done()): pile.start(7)
			elif scoop.joint!=0: scoop.start(0,false)
			seen_at = p
		"bag","filled","finish":
			var now = game.carton-1
			var busy = state=="bag"
			for i in now if state!="finish" else 3: rest(i)
			if state!="finish" and (now<2 or busy):
				scoop.place(FILL.x,FILL.y,0); scoop.rotate(0,0,0)
				load_.visible = true
				load_.place(FILL.x,FILL.y,0); load_.rotate(0,0,0)
			else:
				if scoop.joint!=0: scoop.start(0,false)
				scoop.place(SCOOP.x,SCOOP.y,0); scoop.rotate(0,0,0)
			if state=="finish": return
			var c = cartons[now]
			if busy:
				if not held: joined = false
				if held and game.grab==8:
					c.place(p.x,p.y,60)
					joined = joined or game.last_x!=0 and (abs(p.x-58)<22 and abs(p.y-120)<18 or game.strokes>1)
					if joined: # the scoop rides on the carton
						c.place(p.x,p.y,60)
						if game.strokes<20:
							for q in [scoop,load_]: q.place(p.x,p.y,60)
						if c.joint!=1: c.start(1,false)
						var want = 100.0*min(game.strokes,20)/20
						shaken = move_toward(shaken,want,2)
						for q in [c,scoop,load_]:
							if q.joint!=2 and q==scoop: q.start(2,false)
							q.seek(shaken)
							q.show_frame = shaken
						if game.strokes>=20: full(c)
			else:
				full(c)
				c.place(77,126,60)
				if held and game.origin.distance_to(Vector2(143,629))<94: c.place(p.x,p.y,60)
func full(c):
	if c.joint!=0: c.start(0,false)
	c.show = -1 # all the fries in it
	c.dirty = true
func rest(i):
	full(cartons[i])
	cartons[i].place(SLOT[i].x,SLOT[i].y,10-5*i)
# --- drawing ------------------------------------------------------------------------------------------------
func still():
	# Our picture of this step, for the upper screen and the lamps.
	var s = state
	if s in ["freezer","fill","rack"]: return "freezer"
	if s=="finish": return game.ends["fries"]
	if s in ["bag","filled"]: return s+str(game.carton)
	if s=="salt": return "arches"
	if s=="finish_clock": return "clock"
	return s
func ground(s): return "k_rack" if s in ["freezer","fill","rack","slide"] else "k_table" if s in table else "k_fryer"
func picture(name):
	if not game.tex.has("3d/"+name): game.tex["3d/"+name] = load("res://blank/"+name+".png")
	return game.tex["3d/"+name]
func floor_(s,x=0.0): game.draw_texture_rect(picture(ground(s)),Rect2(x,384,512,384),false)
func bit(i,at): game.draw_texture_rect_region(picture("k_bits"),Rect2((at.x-16)*2,384+(at.y-16)*2,64,64),Rect2(i*32,0,32,32))
func strip(key,y,h): game.draw_texture_rect_region(game.picture(key),Rect2(0,y,512,h),Rect2(0,y,512,h))
func view(x=0.0): game.draw_texture_rect(kit.get_texture(),Rect2(x,384,512,384),false)
func draw():
	if kit==null or state=="": process(0)
	var key = still()
	game.scene(key)
	var from = {"vat":["slide",1],"tray":["transfer",1],"hang":["returning",-1],"salt":["right",1]}.get(state)
	if from and game.age<0.23:
		var t = smoothstep(0.0,0.23,game.age)
		floor_(from[0],-512*t*from[1])
		floor_(state,512*(1-t)*from[1])
		view(512*(1-t)*from[1])
		return
	floor_(state)
	if state in table: strip(key,384,66)
	elif ground(state)=="k_fryer":
		strip(key,696,72)
		if state in ["fast","clock","resume","finish_clock"]:
			game.draw_texture_rect_region(game.picture(key),Rect2(432,384,80,82),Rect2(432,384,80,82))
			if game.skips.has(key): game.text_line("Fast Fwd",447,16,game.skips[key],437,68,game.pixel)
	view()
	var tick = int(clock*60)
	if baskets[0].hidden.size() and state in oil: bit(2+tick/16%2,OIL+Vector2(0,3))
	if state=="drain" and game.grab==5: bit(4+tick/8%3,Vector2(last.x-4,122))
	if state=="salt" and game.grab==6 and tip>100:
		var p = ds(game.pos)
		for i in 3: # it falls from the shaker to the fries
			var y = p.y+10+(tick+i*5)%15
			if y<150: bit(i%2,Vector2(p.x,y))
# --- test ---------------------------------------------------------------------------------------------------
func drag(points_):
	# One touch that is never lifted: the station has to go on by itself.
	game.press(points_[0])
	for i in range(1,points_.size()):
		for k in range(1,9):
			game.move_pointer(points_[i-1].lerp(points_[i],k/8.0))
			game._process(1/60.0)
func test():
	game.activity = "fries"
	game.go("freezer")
	drag([Vector2(316,700),Vector2(230,620),Vector2(146,540)])
	assert(game.state=="fill" and game.fills==[1,0,0,0] and pour_left>0)
	for i in 100: game._process(1/60.0)
	game.move_pointer(Vector2(150,540))
	assert(game.fills==[1,0,0,0]) # not twice into the same basket
	for i in [1,2,3,0,1,2,3]:
		game.move_pointer(Vector2(146+78*i,540))
		for k in 100: game._process(1/60.0)
	assert(game.fills==[2,2,2,2] and game.state=="rack" and game.points==6)
	for i in 4: drag([Vector2(146+78*i,540),game.hooks[i]])
	assert(game.state=="slide")
	drag([Vector2(416,500),Vector2(500,500)])
	assert(game.state=="vat")
	drag([Vector2(80,520),Vector2(402,644)])
	assert(game.state=="lower" and baskets[0].hidden==NET)
	game.release(Vector2(402,644))
	assert(game.state=="lower")
	game.go("shake")
	var up_ = Vector2(404,540)
	var down = Vector2(404,650)
	drag([down,up_,down,up_,down,up_,down])
	assert(game.state=="resume")
	game.go("transfer")
	drag([Vector2(400,560),Vector2(490,560)])
	assert(game.state=="tray")
	game.tap(254,415)
	assert(game.state=="tip")
	drag([Vector2(80,531),Vector2(133,644)])
	assert(game.state=="dump")
	for i in 50: game._process(1/60.0)
	assert(game.state=="returning")
	drag([Vector2(128,590),Vector2(20,560)])
	assert(game.state=="hang")
	drag([Vector2(430,540),game.targets.hang])
	assert(game.state=="right" and baskets[0].at.x==BAR.x)
	game.release(game.targets.hang) # lifting the finger afterwards does nothing
	assert(game.state=="right")
	game.go("salt")
	var a = Vector2(140,600)
	var b = Vector2(140,680)
	drag([Vector2(415,725),a,b,a,b,a,b,a,b])
	assert(game.state=="mix" and tip>100)
	drag([Vector2(215,715),b,a,b,a,b,a,b,a,b,a])
	assert(game.state=="bag" and game.carton==1)
	for n in 3:
		var from = Vector2(251+34*game.carton,730)
		var way = [from]
		for i in 11: way += [Vector2(150,629),Vector2(100,629)]
		drag(way+[SLOT[n]*2+Vector2(0,384)])
		game._process(1/60.0)
		assert(game.state==("finish" if n==2 else "bag"))
		assert(pile.frame==[70,100,100][n] and scoop.frame==0) # a smaller heap and a full scoop
	assert(cartons[2].at.x==SLOT[2].x and scoop.at.x==SCOOP.x)
	game.activity = "fries"
	game.go("home")
	game._process(0.01)
	assert(kit.render_target_update_mode==SubViewport.UPDATE_DISABLED)
	return true
