extends "res://shift.gd"
# Shaker Fries in Modern. Starts where the DS's French Fries end, with three full cartons in the rack: tip one into the bag,
# take the packet that was ordered, tear it, fold the bag, shake it ten times and hand it over.
# The cartons are the DS's own 3D props (fries3d.dat). In a real store the customer shakes; points and gestures are ours.
const SLOT = [Vector2(212,126),Vector2(208,118),Vector2(180,126)]
const BAG = Vector2(72,176) # its foot
const MOUTH = 94
const PACKS = ["pickle","cheddar","pepper"]
const PACK = [Vector2(146,190),Vector2(180,190),Vector2(214,190)]
const NAMES = {"pickle":"Dill Pickle","cheddar":"Cheddar","pepper":"Red Pepper"}
const DUST = {"pickle":["7cc850","d8f0a0"],"cheddar":["ffb020","ffe080"],"pepper":["e03020","ff9070"]}
const LEAST = 10
const MOST = 14
const TEAR = Rect2(46,30,52,68) # the packet held up large, in front of the bag
const CARDS = [["Customer's Expectations","Hot, fresh fries","The right seasoning","Well shaken"],
	["How to Make It","Fries first, then the packet","Tear, pour and fold","Shake it 10 times"]]
const TELL = {"fries":"Tip the fries into the bag","pack":"Hold the packet from the order over the bag","tear":"Swipe across the top to tear it","fold":"Swipe down to fold the bag",
	"shake":"Shake the bag 10 times, then let go","out":"Slide the bag to the counter","serve":"Put it on the tray"}
const OOPS = ["Check the order","Keep shaking","Too much! The fries break"]
const ASK = "One bag of shaker fries, please!"
const SHAKE = "Shake   %d / 10"
var kit
var cartons = []
var bag = BAG
var shut = false
var pack = 0
var torn = false
var pouring = "" # fries or season
var strokes = 0
var side = 0
var edge = 0.0 # where the last stroke turned
var lean = 0.0

func deal():
	var list = PACKS.duplicate()
	list.shuffle()
	return list.map(func(k): return {"kind":k})

func title(): return "Shaker Fries"
func icon(at): g.draw_texture(g.picture("r_icon_shaker"),at)
func cards(): return CARDS
func ask(): return ASK

func words():
	return [title(),ASK,SHAKE]+NAMES.values()+TELL.values()+OOPS+CARDS[0]+CARDS[1]

func begin():
	scene = "table"
	bag = BAG
	shut = false
	torn = false
	pouring = ""
	strokes = 0
	lean = 0
	to("fries")

func right_pack(): return PACKS.find(now().kind)

func touch(p):
	match step:
		"fries":
			if take(SLOT[n]+Vector2(0,20),40,54,8):
				g.bell(99)
		"pack":
			for i in 3:
				if absf(p.x-PACK[i].x)<17 and p.y>150:
					pack = i
					held = true
					grip = Vector2(0,17)
					follow()
					g.bell(99)
		"tear":
			held = TEAR.grow(12).has_point(p)
			edge = p.x
		"fold":
			held = absf(p.x-bag.x)<40 and p.y<140
			edge = p.y
		"shake":
			if take(bag,60,90,8):
				edge = p.x
		"out","serve":
			take(bag,60,90,8)
	if not held:
		quiet += 1.0

func drag():
	match step:
		"fries":
			follow()
			if absf(pos.x-BAG.x)<28 and pos.y<136:
				pouring = "fries"
				g.bell(0x16)
				animate(1.2,func():
					pouring = ""
					good()
					to("pack"))
		"pack":
			follow()
			if absf(pos.x-BAG.x)<28 and pos.y<136:
				if pack!=right_pack():
					held = false
					slip(5,OOPS[0])
				else:
					good()
					to("tear")
		"tear":
			if absf(pos.x-edge)>30:
				torn = true
				pouring = "season"
				g.bell(0x45)
				g.bell(0x1f,20)
				g.bell(0x1f,45)
				animate(1.4,func():
					pouring = ""
					good()
					to("fold"))
		"fold":
			if pos.y-edge>22:
				shut = true
				g.bell(0x46)
				good()
				to("shake")
		"shake":
			bag = Vector2(clampf(pos.x+grip.x,40,128),clampf(pos.y+grip.y,140,182))
			lean = clampf((pos.x-old.x)*0.08+lean*0.8,-0.3,0.3)
			if side==0 and absf(pos.x-edge)>10 or (pos.x-edge)*side<-14: # a stroke the other way
				side = signi(int(pos.x-edge))
				edge = pos.x
				strokes += 1
				g.bell(0x20 if strokes%2 else 0x1a)
				if strokes==MOST+1:
					slip(4,OOPS[2])
			elif (pos.x-edge)*side>0:
				edge = pos.x
		"out":
			follow(BAG.y)
			bag = item
			if out(true):
				bag = Vector2(196,166)
				to("serve","counter",1)
		"serve":
			follow()
			bag = item
			if absf(bag.x-TRAY.x)<26 and absf(bag.y-TRAY.y)<30:
				g.bell(106)
				serve()

func let_go():
	match step:
		"shake":
			bag = BAG
			lean = 0
			side = 0
			if strokes>=LEAST:
				good()
				to("out")
			elif strokes>0:
				slip(3,OOPS[1])
		"out": bag = BAG
		"serve": bag = Vector2(196,166)

func working(_dt): return held

func help(): return TELL[step]

func goal():
	var first = fmod(time,3)<1.5
	match step:
		"fries": return SLOT[n] if first else Vector2(BAG.x,MOUTH+6)
		"pack": return PACK[right_pack()]-Vector2(0,17) if first else Vector2(BAG.x,MOUTH+6)
		"tear": return Vector2(TEAR.position.x+4+48*fmod(time,1.2)/1.2,TEAR.position.y+11)
		"fold": return Vector2(BAG.x,MOUTH+34*fmod(time,1.2)/1.2)
		"shake": return Vector2(BAG.x+20*sin(time*7),BAG.y-34)
		"serve": return bag-Vector2(0,30) if first else TRAY
	return bag-Vector2(0,30)

func status():
	if step=="shake":
		return g.filled(SHAKE,[strokes])
	return ""

# --- drawing -------------------------------------------------------------------------------------------------
func build():
	kit = preload("res://kitchen3d.gd").new("res://fries3d.dat")
	g.add_child(kit)
	for i in 3:
		cartons.append(kit.add(0,[0,1],[0],10-5*i))
		cartons[i].start(0,false)

func process(dt):
	super(dt)
	if kit:
		kit.render_target_update_mode = SubViewport.UPDATE_ALWAYS if g.state=="shaker" and phase=="work" else SubViewport.UPDATE_DISABLED

func stand(x):
	# Puts the cartons where they belong in this moment; x is how far the station still has to scroll.
	if kit==null:
		build()
	for i in 3:
		var c = cartons[i]
		var mine = i==n
		c.visible = i>n or mine and step=="fries"
		c.at.z = 10-5*i
		var at = SLOT[i]
		var turn = 0.0
		var full = true
		if mine and c.visible:
			c.at.z = 60
			if pouring=="fries":
				var f = 1-busy/1.2
				at = Vector2(BAG.x+20,MOUTH-34)
				turn = 120*smoothstep(0,0.3,f)
				full = f<0.55
			elif held:
				at = item-Vector2(0,20)
			else:
				c.at.z = 10-5*i
		var hide_it = 0 if not full else -1
		if c.show!=hide_it:
			c.show = hide_it
			c.show_frame = 0
			c.dirty = true
		at = at.round()
		c.place(at.x+x,at.y)
		c.rotate(0,at.x/16-8,turn)
	kit.update()

func ground(_station,x):
	g.draw_texture_rect(plain("k_table"),Rect2(x*2,384,512,384),false)

func bag_at(at,closed,angle=0.0):
	var t = g.picture("r_bag_shut" if closed else "r_bag_open")
	g.draw_set_transform(Vector2(roundf(at.x)*2,384+roundf(at.y-30)*2),angle)
	g.draw_texture(t,Vector2(-t.get_width()/2.0,60-t.get_height()))
	g.draw_set_transform(Vector2.ZERO)

func props(x):
	if scene=="counter":
		g.draw_set_transform(Vector2.ZERO)
		bag_at(bag+Vector2(x,0),true)
		return
	stand(x)
	g.draw_set_transform(Vector2.ZERO)
	bag_at(bag+Vector2(x,0),shut,lean)
	if not shut and step!="fries": # the fries looking out of the bag
		for i in 9:
			var px = BAG.x-17+i*4
			dot(px,MOUTH-6-(i*5)%7,3,12+(i*5)%7,Color("b86c10"))
			dot(px,MOUTH-6-(i*5)%7,2,11+(i*5)%7,Color("ffc848") if i%2 else Color("f0b030"))
			if step in ["tear","fold"] and (torn and busy<0.7):
				dot(px,MOUTH-4-(i*5)%7,1,1,Color(DUST[now().kind][0]))
				dot(px+1,MOUTH-1-(i*3)%5,1,1,Color(DUST[now().kind][1]))
	for i in 3:
		if step=="pack" and held and pack==i or i==right_pack() and not step in ["fries","pack"]:
			continue
		pic("r_pack_"+PACKS[i],PACK[i].x-13,PACK[i].y-34)
	g.draw_texture_rect(kit.get_texture(),Rect2(0,384,512,384),false)
	if step=="pack" and held:
		pic("r_pack_"+PACKS[pack],item.x-13,item.y-34)
	if step=="tear":
		if not torn:
			pic("r_pack_"+PACKS[pack],TEAR.position.x,TEAR.position.y,Color.WHITE,2.0)
		else:
			# Upside down over the bag, tapped twice.
			var t = g.picture("r_pack_"+PACKS[pack]+"_torn")
			var tap_ = roundf(3*absf(sin(busy*9)))
			g.draw_set_transform(Vector2(BAG.x*2,384+(TEAR.position.y+26+tap_)*2),PI)
			g.draw_texture(t,-t.get_size()/2)
			g.draw_set_transform(Vector2.ZERO)
			for i in 26:
				var f = fmod(clock*1.8+i*0.137,1.0)
				dot(BAG.x-9+(i*7)%19,TEAR.position.y+42+f*24,1+i%2,1+i%2,Color(DUST[now().kind][i%2]))
	if pouring=="fries":
		var f = 1-busy/1.2
		for i in 14:
			var a = (f-0.2-i*0.035)*3.2
			if a>0 and a<1:
				var at = Vector2(BAG.x+9-12*a+(i*5)%9-4,MOUTH-32+34*a*a)
				dot(at.x-1,at.y-1,4,11,Color("b86c10"))
				dot(at.x,at.y,2,9,Color("ffc848") if i%2 else Color("f0b030"))

func carried(at): bag_at(at+Vector2(0,10),true)

func ticket():
	var k = now().kind
	say(NAMES[k],Rect2(290,100,212,36),24)
	g.draw_texture(g.picture("r_pack_"+k),Vector2(369,144))
	for i in LEAST:
		g.draw_circle(Vector2(308+19.5*i,246),7,PINK if i<strokes else Color("d8d8de"))

# --- test ----------------------------------------------------------------------------------------------------
func run(shakes=11):
	var way_ = func(points):
		g.press(points[0]*2+Vector2(0,384))
		for i in range(1,points.size()):
			for k in 6: g.move_pointer(points[i-1].lerp(points[i],(k+1)/6.0)*2+Vector2(0,384))
		g.release(points[-1]*2+Vector2(0,384))
	var wait = func(s):
		for i in ceili(s*60): g._process(1/60.0)
	g.go("shaker")
	wait.call(0.3)
	for i in 2:
		wait.call(0.3)
		g.tap(423,667)
	for k in ORDERS:
		assert(phase=="ask" and n==k)
		wait.call(0.5)
		g.tap(256,600)
		assert(step=="fries")
		way_.call([SLOT[k],Vector2(74,100)])
		wait.call(1.3)
		assert(step=="pack")
		way_.call([PACK[right_pack()]-Vector2(0,15),Vector2(74,100)])
		assert(step=="tear")
		way_.call([Vector2(48,40),Vector2(96,42)])
		wait.call(1.5)
		assert(step=="fold")
		way_.call([Vector2(72,90),Vector2(72,125)])
		assert(step=="shake" and shut)
		var points = [Vector2(72,140)]
		for i in shakes: points.append(Vector2(92 if i%2==0 else 56,140))
		way_.call(points)
		assert(step=="out" and strokes==shakes)
		way_.call([Vector2(72,140),Vector2(240,140)])
		wait.call(0.4)
		assert(step=="serve")
		way_.call([Vector2(196,140),Vector2(74,104)])
		assert(phase=="thanks")
		wait.call(0.5)
		g.tap(256,600)
	assert(g.state=="finish")

func test():
	g.activity = "shaker"
	run()
	assert(g.final_score()==100)
	run(MOST+2) # too hard: free for the first customer, then 4 each
	assert(g.final_score()==92)
	n = 1
	phase = "work"
	g.state = "shaker"
	begin()
	step = "pack"
	g.age = 1
	var wrong = PACK[(right_pack()+1)%3]
	var before = g.faults
	g.press(Vector2(wrong.x*2,730))
	g.move_pointer(Vector2(144,580))
	assert(step=="pack" and not held and g.faults==before+5)
	return true
