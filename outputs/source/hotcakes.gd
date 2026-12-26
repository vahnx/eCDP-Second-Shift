extends "res://shift.gd"
# Hotcakes in Modern, the way crew made them from batter (sources: work/b30/hotcakes/RESEARCH.md).
# From the research: mix from a bag and measured water, stirred without lumps, made once when the shop opens; a dispenser that puts one
# round on the flat grill at a time; 60 seconds, a turn, 50 seconds, by a timer that says so; three for an order; turned once, when bubbles cover the top; a white tray with a lid; and syrup,
# butter, knife and fork sealed together in a clear bag. Ours: the clock runs twelve times as fast, the layout, the gestures and the points.
const S = 54 # a hotcake's picture, in DS pixels
const R = 25.0
const BOWL = Vector2(100,116)
const SACK = Vector2(32,60) # these by the middle of their lower edge
const JUG = Vector2(112,56)
const WHISK = Vector2(178,64)
const GUN = Vector2(219,162)
const LINE = [0.74,1.12] # how much water is right; the line on the jug is at 0.9
const STIR = 700.0 # pixels of stirring
const SHELF = Vector2(27,136) # the dispenser beside the grill
const REST = Vector2(196,172) # the turner's blade
const MARKS = [Vector2(84,122),Vector2(146,122),Vector2(208,122),Vector2(84,72),Vector2(146,72),Vector2(208,72)]
const FILL = 1.1 # seconds for one round of batter
const FAST = 12.0 # the grill's clock against ours
const READY = 60/FAST # until bubbles cover it
const DONE = 50/FAST # the second side
const CLOCK = Rect2(146,4,104,36)
const WAIT = 8.0 # how long a hotcake may wait after that; twice as long with six on the grill
const BOX = Vector2(95,111) # middle of the open tray
const KIT = Vector2(216,112) # and of the clear bag
const SPOT = Vector2(30,116) # where the turner with the hotcakes waits
const FOOD = ["sausage","eggs","muffin","hash"]
const BINS = ["syrup","butter","fork","jelly","ketchup"]
const SET = ["syrup","butter","fork"] # one bag of these for each order of hotcakes
const MENU = {"plain":["Hotcakes","Hotcakes, please!"],"sausage":["Hotcakes & Sausage","Hotcakes and sausage, please!"],"double":["Hotcakes for Two","Two orders of hotcakes, please!"]}
const CARDS = [["Customer's Expectations","Hot and golden brown","Three in every order","Syrup and butter"],
	["How to Make It","Pour three rounds of batter","Turn them when they bubble","Pack, seal and serve"]]
const TELL = {"powder":"Pour the hotcake mix into the bowl","water":"Hold the tap. Let go when the water is at the red line","add":"Pour all the water into the bowl","whisk":"Stir until there are no lumps. Do not whip it","fill":"Pour the batter into the dispenser",
	"timer":"Tap the timer to start it","pour":"Hold the dispenser still over a mark until it is full","wait":"Wait until bubbles cover the top","turn":"Swipe up under a hotcake to turn it","brown":"Wait until the other side is golden","lift":"Swipe up again to lift it off",
	"go":"Slide the hotcakes to the right","tray":"Put the hotcakes into the tray","side":"Add the sausage","shut":"Swipe down to close the lid","kit":"Put syrup, butter and cutlery into the bag","seal":"Pull the sealer down",
	"out":"Slide the tray to the counter","serve":"Put it on the tray"}
const OOPS = ["Check the order","Too much water! Try again","There are still lumps in it","Fill the whole mark","Wait for the bubbles","The other side is not done yet","Too dark! Turn it sooner","Too dark! Lift it sooner","That is enough of that"]
const SIGNS = ["Turn Hotcakes","Remove Hotcakes"]
const SMOOTH = "Smooth   %d / 100"
const POURED = "Batter   %d / %d"
const TURNED = "Turned   %d / %d"
const LIFTED = "Lifted   %d / %d"
static var looks = {} # painted hotcakes, by state
static var holes = [] # where the bubbles open: [offset, when, size]
var place = Vector2.ZERO # what is being moved
var water = 0.0
var stirred = 0.0
var cakes = [] # on the grill
var under = -1 # the hotcake the touch began on
var spent = -1 # and the one that has been dealt with in this stroke
var low = 0.0 # lowest point of the stroke
var tool = REST
var stack = [] # on the turner: how dark each one is
var tray = []
var meat = false
var shut = false
var kit = []
var sealed = false
var portion = 0
var holding = ""

func deal():
	var kinds = ["sausage","double"]
	kinds.shuffle()
	return [{"kind":"plain"},{"kind":kinds[0]},{"kind":kinds[1]}]

func title(): return "Hotcakes"
func icon(at): g.draw_texture(g.picture("r_icon_hotcakes"),at)
func cards(): return CARDS
func ask(): return MENU[now().kind][1]
func portions(): return 2 if now().kind=="double" else 1
func need(): return 3*portions()

func words():
	var list = [title(),SMOOTH,POURED,TURNED,LIFTED]+TELL.values()+OOPS+SIGNS+CARDS[0]+CARDS[1]
	for m in MENU.values(): list += m
	return list

func begin():
	water = 0
	stirred = 0
	cakes = []
	for i in need(): cakes.append({"at":MARKS[i],"fill":0.0,"t":0.0,"side":0,"over":0.0,"dark":0.0,"turn":0.0,"gone":false})
	tool = REST
	stack = []
	portion = 0
	holding = ""
	empty_table()
	if n==0: # the opening crew mixes the batter once for the whole morning
		scene = "mix"
		place = SACK
		to("powder")
	else:
		scene = "grill"
		place = SHELF
		to("timer")

func empty_table():
	tray = []
	meat = false
	shut = false
	kit = []
	sealed = false

func good():
	super()
	g.ttl = 0 # an old remark does not stay into the next step

# --- the hotcakes --------------------------------------------------------------------------------------------
func look(fill,heat,side,dark):
	# The picture of a hotcake: side 0 is wet batter with its bubbles, side 1 is browned.
	var key = Vector4i(ceili(fill*14),ceili(heat*12),side,ceili(dark*6))
	if not looks.has(key):
		looks[key] = ImageTexture.create_from_image(paint(key.x/14.0,key.y/12.0,side,key.w/6.0))
	return looks[key]

static func paint(fill,heat,side,dark):
	var noise = RandomNumberGenerator.new()
	noise.seed = 11
	if holes.is_empty():
		for i in 110:
			var r = sqrt(noise.randf())*(R-3)
			holes.append([(Vector2.from_angle(i*2.39996)*r).round(),clampf(1.0-0.62*r/R+noise.randf_range(-0.15,0.1),0.2,0.97),noise.randi()%3])
	var image = Image.create(S,S,false,Image.FORMAT_RGBA8)
	var wide = R*sqrt(fill)
	for y in S:
		for x in S:
			var speck = noise.randf()
			var at = Vector2(x-S/2+0.5,y-S/2+0.5)
			var a = at.angle()
			var r = at.length()+0.35*sin(a*3+1)+0.25*sin(a*7)
			if r>wide: continue
			var light = (-at.x-at.y)/(at.length()+1)
			var c
			if side==0: # it dries from the edge
				c = Color("fdf0c8").lerp(Color("f4dca4"),heat*0.7)
				if r>wide-1-5*heat: c = c.lerp(Color("e8c484"),0.25+0.5*heat).lerp(Color("5c2c10"),dark*0.8)
				if r>wide-3: c = c.lightened(maxf(light,0)*0.25).darkened(maxf(-light,0)*0.18)
			else:
				c = Color("dc9c44") if speck<0.75 else Color("e4aa56")
				if at.length()<3.5: c = c.lerp(Color("b06c28"),0.5)
				elif r<wide-8: c = c.lerp(Color("cc8434"),0.3)
				if r>wide-4: c = c.lerp(Color("f4d49c"),(r-wide+4)/4.0)
				c = c.lerp(Color("4c200c"),dark*0.85)
				if r>wide-3: c = c.lightened(maxf(light,0)*0.2).darkened(maxf(-light,0)*0.2)
			if r>wide-1: c = Color("7c4c20") if side or heat>0.3 else Color("a88c5c")
			image.set_pixel(x,y,c)
	if side==0 and fill>=1:
		for h in holes:
			if heat<h[1]: continue
			var p = Vector2i(h[0])+Vector2i(S/2,S/2)
			image.set_pixelv(p,Color("a06c34"))
			if h[2]>0:
				image.set_pixelv(p+Vector2i(1,0),Color("b88448"))
				image.set_pixelv(p+Vector2i(0,1),Color("c89858"))
			if h[2]>1:
				image.set_pixelv(p+Vector2i(0,1),Color("a06c34"))
				image.set_pixelv(p+Vector2i(1,1),Color("b88448"))
				image.set_pixelv(p+Vector2i(1,2),Color("fff8e0"))
			image.set_pixelv(p+Vector2i(0,-1),Color("fff8e0"))
	return image

func golden(dark=0.0): return look(1.0,1.0,1,dark)
func ready_(c): return c.fill>=1 and c.turn<=0 and not c.gone and c.t>=(READY if c.side==0 else DONE)
func patience(): return WAIT*portions()
func poured(): return cakes.filter(func(c): return c.fill>=1).size()
func turned(): return cakes.filter(func(c): return c.side==1).size()

func cook(dt):
	for c in cakes:
		if c.fill<1 or c.gone: continue
		if c.turn>0:
			c.turn = maxf(0,c.turn-dt)
			continue
		var before = ready_(c)
		c.t += dt
		if ready_(c) and not before:
			g.bell(0x5a if c.side else 0x54)
		if ready_(c) and step=="cook": # nothing burns while batter is still being poured
			c.over += dt
			if c.over>patience(): c.dark = minf(1,(c.over-patience())/6.0+0.35)

# --- touches -------------------------------------------------------------------------------------------------
func near(at,wide=30.0): return pos.distance_to(at)<wide

func pick(at,wide,high):
	# Like take, for the thing that is being moved.
	if take(at,wide,high,10):
		g.bell(99)

func touch(p):
	match step:
		"powder": pick(SACK,64,64)
		"water":
			if absf(p.x-JUG.x-8)<44 and p.y<64:
				held = true
				g.bell(0x0f)
		"add": pick(JUG,56,64)
		"timer":
			if CLOCK.grow(8).has_point(p):
				g.bell(0x0f)
				good()
				to("pour")
		"whisk":
			if take(WHISK,40,72,8) or near(BOWL,46):
				if not held: # straight into the bowl
					held = true
					grip = Vector2.ZERO
				g.bell(99)
		"fill":
			if near(BOWL,54):
				held = true
				grip = Vector2.ZERO
				g.bell(99)
		"pour":
			if take(SHELF,56,84,10):
				g.bell(99)
			else:
				for c in cakes:
					if c.fill<1 and near(c.at,26):
						held = true
						grip = Vector2.ZERO
						g.bell(99)
			if held: place = pos+grip
		"cook":
			under = -1
			spent = -1
			low = p.y
			for i in cakes.size():
				if not cakes[i].gone and near(cakes[i].at,27): under = i
			if p.y>46: # the turner comes to the finger
				held = true
				tool = p
				g.bell(99)
		"go":
			if near(tool,46): grab(tool)
		"tray":
			if near(place,46): grab(place)
		"side":
			if p.y<46: pick_from(FOOD,int((p.x-2)/63.0),["sausage"] if not meat else [])
		"kit":
			if p.y>146: pick_from(BINS,int(p.x/51.0),SET.filter(func(k): return not k in kit))
		"shut":
			if absf(p.x-BOX.x)<72 and p.y<110 and p.y>44:
				held = true
				grip = p
		"seal":
			if p.x>168 and p.y>38 and p.y<96:
				held = true
				grip = p
		"out":
			if absf(p.x-place.x)<72 and absf(p.y-place.y)<48: grab(place)
		"serve":
			if absf(p.x-place.x)<52 and absf(p.y-place.y)<44: grab(place)
	if not held and busy<=0 and not (step=="cook" and waiting()):
		quiet += 1.0

func grab(at):
	held = true
	grip = at-pos
	item = at
	g.bell(99)

func pick_from(list,i,wanted):
	if i<0 or i>=list.size(): return
	var k = list[i]
	if k in wanted:
		held = true
		holding = k
		g.bell(99)
	elif k in SET:
		g.message(OOPS[8])
	else:
		slip(5,OOPS[0])

func over_bowl(): return absf(item.x-BOWL.x)<44 and item.y>62

func drag():
	match step:
		"powder":
			follow(150)
			if over_bowl():
				g.bell(0x1f)
				g.bell(0x1f,25)
				animate(1.0,func():
					good()
					to("water"))
		"add":
			follow(150)
			if over_bowl():
				g.bell(0x55)
				g.bell(0x55,30)
				animate(1.2,func():
					good()
					to("whisk"))
		"whisk":
			if near(BOWL,46):
				var far = pos.distance_to(old)
				if int(stirred/90)!=int((stirred+far)/90): g.bell(0x1a)
				stirred += far
				quiet = 0
				if stirred>=STIR:
					good()
					to("fill")
		"fill":
			if pos.x>172:
				g.bell(0x55)
				animate(1.0,func():
					good()
					place = SHELF
					to("timer","grill",1))
		"pour": place = pos+grip
		"cook": stroke()
		"go":
			follow()
			tool = Vector2(maxf(item.x,60),item.y)
			if out(true):
				place = SPOT
				good()
				to("tray","table",1)
		"tray":
			follow()
			place = item
			if absf(place.x-BOX.x)<36 and absf(place.y-BOX.y)<36:
				tray = stack.slice(0,3)
				stack = stack.slice(3)
				place = SPOT
				g.bell(0x35)
				good()
				to("side" if now().kind=="sausage" else "shut")
		"side":
			if absf(pos.x-BOX.x)<62 and absf(pos.y-BOX.y)<36:
				meat = true
				holding = ""
				g.bell(0x3b)
				good()
				to("shut")
		"shut":
			if pos.y-grip.y>20:
				shut = true
				g.bell(0x47)
				good()
				to("kit")
		"kit":
			if absf(pos.x-KIT.x)<38 and absf(pos.y-KIT.y)<34:
				kit.append(holding)
				holding = ""
				held = false
				g.bell(101)
				good()
				if kit.size()==SET.size(): to("seal")
		"seal":
			if pos.y-grip.y>12:
				g.bell(0x0f)
				animate(0.8,func():
					sealed = true
					g.bell(0x46)
					good()
					portion += 1
					if portion<portions():
						empty_table()
						to("tray")
					else:
						place = BOX
						to("out"))
		"out":
			follow(BOX.y+10)
			place = Vector2(maxf(item.x,BOX.x-20),BOX.y)
			if out(true):
				place = Vector2(190,150)
				to("serve","counter",1)
		"serve":
			follow()
			place = item
			if absf(place.x-TRAY.x)<26 and absf(place.y-TRAY.y)<28:
				g.bell(106)
				serve()

func stroke():
	# The turner turns or lifts a hotcake when it is pushed up under it.
	tool = pos
	low = maxf(low,pos.y)
	if spent>=0 and not near(cakes[spent].at,30):
		spent = -1
		low = pos.y
	if low-pos.y<9: return
	for i in cakes.size():
		var c = cakes[i]
		if i==spent or c.gone or c.turn>0 or not near(c.at,27): continue
		if not ready_(c):
			if i==under: # going past it does not count
				held = false
				slip(4,OOPS[5] if c.side else OOPS[4])
				return
			continue
		if c.dark>0: slip(4,OOPS[7] if c.side else OOPS[6])
		else: g.ttl = 0
		spent = i
		under = -1
		low = pos.y
		quiet = 0
		if c.side==0:
			c.side = 1
			c.turn = 0.5
			c.t = 0
			c.over = 0
			g.bell(0x3a)
		else:
			c.gone = true
			stack.append(c.dark)
			g.bell(0x3b)
			if stack.size()==need():
				held = false
				good()
				to("go")
				return
		c.dark = c.dark if c.gone else 0.0
		if c.side==1 and not c.gone and g.ttl>0 and g.note==OOPS[6]: c.burnt = true

func let_go():
	match step:
		"water":
			if water>=LINE[0]:
				good()
				to("add")
		"whisk":
			if stirred>STIR*0.1: slip(3,OOPS[2])
		"pour":
			place = SHELF
			if cakes.any(func(c): return c.fill>0 and c.fill<1): slip(3,OOPS[3])
		"cook":
			if under>=0 and spent<0 and step=="cook" and near(cakes[under].at,30): g.message(help()) # only tapped
			tool = Vector2(clampf(tool.x,70,220),clampf(tool.y,70,176))
		"go": tool = Vector2(146,120)
		"tray": place = SPOT
		"side","kit": holding = ""
		"out": place = BOX
		"serve": place = Vector2(190,150)

func waiting(): return not cakes.any(func(c): return ready_(c))

func working(dt):
	match step:
		"water":
			if held:
				if int(water*5)!=int((water+dt*0.45)*5): g.bell(0x55)
				water += dt*0.45
				if water>LINE[1]:
					water = 0
					held = false
					slip(4,OOPS[1])
				return true
			return false
		"pour":
			if not held: return false
			for c in cakes:
				if c.fill<1 and place.distance_to(c.at)<13:
					if c.fill==0: g.bell(0x44)
					c.fill = minf(1,c.fill+dt/FILL)
					if c.fill>=1:
						good()
						g.bell(0x3a)
						if poured()==need():
							held = false
							place = SHELF
							to("cook")
					return true
			return false
		"cook": return waiting()
	return held and not step in ["whisk","side","kit"]

func process(dt):
	super(dt)
	if phase=="work" and scene=="grill": cook(dt)

func help():
	if step=="cook":
		var c = target()
		if c!=null: return TELL["lift" if c.side else "turn"]
		return TELL["brown" if turned()==need() else "wait"]
	return TELL[step]

func target():
	# The hotcake that has waited the longest.
	var best = null
	for c in cakes:
		if ready_(c) and (best==null or c.over>best.over): best = c
	return best

func goal():
	var first = fmod(time,3)<1.5
	var f = fmod(time,1.5)/1.5
	match step:
		"powder": return SACK-Vector2(0,30) if first else BOWL
		"water": return JUG+Vector2(25,-50)
		"add": return JUG-Vector2(0,26) if first else BOWL
		"timer": return CLOCK.get_center()
		"whisk": return BOWL+Vector2.from_angle(f*TAU)*26
		"fill": return BOWL if first else GUN-Vector2(0,56)
		"pour":
			for c in cakes:
				if c.fill<1: return SHELF-Vector2(0,30) if first else c.at
		"cook":
			var c = target()
			return null if c==null else c.at+Vector2(0,20-30*f)
		"go": return tool
		"tray": return place if first else BOX
		"side": return Vector2(33,22) if first else BOX
		"shut": return Vector2(BOX.x,62+36*f)
		"kit":
			for k in SET:
				if not k in kit: return Vector2(26+51*BINS.find(k),168) if first else KIT
		"seal": return Vector2(KIT.x,52+20*f)
		"out": return place
		"serve": return place if first else TRAY
	return null

func status():
	match step:
		"whisk": return g.filled(SMOOTH,[mini(100,int(100*stirred/STIR))])
		"pour": return g.filled(POURED,[poured(),need()])
		"cook": return g.filled(TURNED,[turned(),need()]) if turned()<need() else g.filled(LIFTED,[stack.size(),need()])
	return ""

# --- drawing -------------------------------------------------------------------------------------------------
func disc(at,r,color,flat=1.0):
	for y in range(-int(r*flat),int(r*flat)+1):
		var w = roundf(sqrt(maxf(0,r*r-y*y/(flat*flat))))
		dot(at.x-w,at.y+y,2*w,1,color)

func cake(at,texture,squash=1.0,scale=1.0):
	var w = S*2*scale
	g.draw_texture_rect(texture,Rect2(roundf(at.x)*2-w/2,384+roundf(at.y)*2-w*squash/2,w,w*squash),false)

func pile(at,list):
	for i in list.size():
		cake(at-Vector2(0,4*i-3),golden(list[i]),0.96)
		cake(at-Vector2(0,4*i),golden(list[i]),0.96)

func stands(name,at): # by the middle of its lower edge
	var t = g.picture("r_hotcakes_"+name)
	pic("r_hotcakes_"+name,roundf(at.x-t.get_width()/4.0),roundf(at.y-t.get_height()/2.0))

func ground(station,x): g.draw_texture(g.picture("r_hotcakes_"+station),Vector2(x*2,384))

func props(x):
	g.draw_set_transform(Vector2.ZERO)
	match scene:
		"mix": at_bowl(x)
		"grill": at_grill(x)
		"table": at_table(x)
		"counter": bundle(place+Vector2(x,0))

func at_bowl(x):
	var o = Vector2(x,0)
	var tip = 1-busy/1.0 if busy>0 else 0.0
	stands("gun",GUN+o+Vector2(0,8))
	var bowl_at = BOWL+o
	if step=="fill":
		if busy>0: bowl_at = Vector2(182,84)+o
		elif held: bowl_at = Vector2(maxf(pos.x,BOWL.x-10),BOWL.y)+o
	if step=="fill" and busy>0: # tipped over the dispenser
		g.draw_set_transform(Vector2(bowl_at.x*2,384+bowl_at.y*2),0.5,Vector2(0.62,0.4))
		g.draw_texture(g.picture("r_hotcakes_bowl"),Vector2(-108,-108))
		g.draw_circle(Vector2(-4,-6),84,Color("f8e4b0"))
		g.draw_set_transform(Vector2.ZERO)
		dot(GUN.x-4+o.x,88,8,24,Color("fdf0c8"))
		dot(GUN.x-4+o.x,88,1,24,Color("e8c484"))
	else:
		pic("r_hotcakes_bowl",bowl_at.x-54,bowl_at.y-52)
		in_bowl(bowl_at)
	if step!="fill" or busy<=0:
		disc(Vector2(GUN.x+o.x,112),13,Color("55555f"),0.24) # still empty
	stands("whisk",(pos+Vector2(0,16) if held and step=="whisk" else WHISK)+o)
	var at = (item if held and step=="add" else JUG)+o
	if step=="add" and busy>0:
		at = Vector2(BOWL.x+34,62)+o
		dot(BOWL.x+11+o.x,48,4,60,Color("90ccf0"))
		dot(BOWL.x+12+o.x,48,1,60,Color("e0f4ff"))
	elif step=="water" and held:
		dot(113+o.x,11,3,43-26*water,Color("90ccf0"))
	jug(at)
	if step=="powder" and busy>0:
		g.draw_set_transform(Vector2(BOWL.x*2+30,384+104),2.3)
		g.draw_texture(g.picture("r_hotcakes_sack"),Vector2(-50,-58))
		g.draw_set_transform(Vector2.ZERO)
		for i in 40:
			dot(BOWL.x-9+(i*7)%17,74+fmod(clock*70+i*11,36),2,2,Color("fffdf4") if i%3 else Color("e8d8b0"))
	else:
		stands("sack",(item if held and step=="powder" else SACK)+o)

func jug(at):
	stands("jug",at)
	var level = 26*(water*(busy/1.2 if busy>0 else 1.0) if step in ["water","add"] else 0.0)
	if level>=1:
		dot(at.x-17,at.y-3-level,27,level,Color("70b8e8"))
		dot(at.x-17,at.y-3-level,27,1,Color("d8f0ff"))
	dot(at.x-18,at.y-3-26*0.9,28,2,Color("e02028"))

func in_bowl(at):
	if step=="powder" and busy<=0: return
	var full = 1-busy/1.0 if step=="powder" else 1.0
	if step in ["powder","water","add"]:
		if step=="add" and busy>0: disc(at,42-18*busy/1.2,Color("cfe4e8"))
		disc(at,30*full,Color("f8ecd0"))
		disc(at-Vector2(3,4),18*full,Color("fffaf0"))
		return
	var s = clampf(stirred/STIR,0,1)
	disc(at,43,Color("e8d0a0"))
	disc(at,42,Color("ece0c4").lerp(Color("f8e4b0"),s))
	for i in 3: # the trace of the whisk
		var a = stirred*0.03+i*0.5
		for k in 14:
			var p = at+Vector2.from_angle(a+k*0.13)*(14+9*i)
			dot(p.x,p.y,2,1,Color("fff8dc"))
	for i in 30: # lumps
		if i/30.0<s*1.02: continue
		var p = at+Vector2.from_angle(i*2.4+stirred*0.012)*(5+5.8*sqrt(float(i)))
		disc(p,3 if i%3 else 2,Color("d8c090"))
		disc(p-Vector2(1,1),2 if i%3 else 1,Color("fffdf4"))

func at_grill(x):
	var o = Vector2(x,0)
	timer(x)
	for c in cakes: # where the batter goes
		if c.fill<1 and step=="pour":
			g.draw_arc((c.at+o)*2+Vector2(0,384),R*2,0,TAU,40,Color(1,1,1,0.55),3)
	if step in ["cook","go"]:
		pic("r_hotcakes_turner",roundf(tool.x+x)-24,roundf(tool.y)-18)
	else:
		pic("r_hotcakes_turner",REST.x+x-24,REST.y-18)
	for i in cakes.size():
		var c = cakes[i]
		if c.gone or c.fill<=0: continue
		var at = c.at+o
		if c.turn>0:
			var f = 1-c.turn/0.5
			disc(at+Vector2(2,6),R*0.9,Color(0,0,0,0.25),0.9)
			cake(at-Vector2(0,20*sin(f*PI)),golden(0.75 if c.has("burnt") else 0.0) if f>0.5 else look(1.0,1.0,0,0.0),maxf(0.08,absf(cos(f*PI))))
			continue
		var dark = maxf(c.dark,0.75 if c.has("burnt") and c.side else 0.0)
		cake(at,look(c.fill,minf(1,c.t/READY),0,dark) if c.side==0 else golden(dark))
		if c.side and c.t<DONE and fmod(clock+i*0.3,0.5)<0.25: # sizzling at the edge
			for k in 5:
				var p = at+Vector2.from_angle(k*1.26+i+floorf(clock*4))*(R+1)
				dot(p.x,p.y,2,1,Color("fff8e0"))
		if ready_(c): # steam
			for k in 3:
				var f = fmod(clock*0.7+k*0.33+i*0.21,1.0)
				var tint = Color(0.35,0.3,0.3,0.7*(1-f)) if dark>0 else Color(1,1,1,0.75*(1-f))
				for q in 4: dot(at.x-10+10*k+roundf(2*sin(f*9+q)),at.y-14-22*f-q*2,2,2,tint)
	if step in ["cook","go"] and stack.size()>0:
		pile(tool+o-Vector2(0,8),stack)
	if step=="pour":
		stands("gun",(place if held else SHELF)+o+Vector2(0,9))
	else:
		stands("gun",SHELF+o+Vector2(0,9))

func timer(x):
	# Says when to turn and when to take them off, and counts the seconds for the next one.
	pic("r_hotcakes_timer",CLOCK.position.x+x,CLOCK.position.y)
	var box = Rect2((CLOCK.position.x+x+8)*2,384+(CLOCK.position.y+5)*2,176,30)
	var c = target()
	if step=="cook" and c!=null:
		if fmod(clock,0.6)<0.42: say(SIGNS[c.side],box,20,Color("70f0ff"))
	elif step in ["pour","cook"]:
		var left = 60.0
		for k in cakes:
			if k.fill>=1 and not k.gone: left = minf(left,((READY if k.side==0 else DONE)-k.t)*FAST)
		say("0:%02d" % maxi(0,ceili(left)) if left<60 else "1:00",box,22,Color("70f0ff"),1,"c",true)

func beds(): return [Vector2(-32,0),Vector2(-20,0),Vector2(-8,0)] if meat or now().kind=="sausage" else [Vector2(-27,0),Vector2(0,0),Vector2(27,0)]

func at_table(x):
	var o = Vector2(x,0)
	var box = (place if step=="out" else BOX)+o
	if step=="out" or shut:
		pic("r_hotcakes_shut",roundf(box.x)-65,box.y-40)
	else:
		pic("r_hotcakes_open",box.x-65,box.y-62)
		for i in tray.size(): cake(box+beds()[i]+Vector2(0,1),golden(tray[i]),0.92)
		if meat: pic("r_hotcakes_sausage",box.x+21,box.y-13)
	if step=="tray":
		pic("r_hotcakes_turner",roundf(place.x+x)-24,roundf(place.y)-10)
		pile(place+o,stack)
	elif stack.size()>0: # the second order keeps warm on the turner
		pic("r_hotcakes_turner",SPOT.x-50+x,SPOT.y-10)
		pile(SPOT+o-Vector2(26,0),stack)
	var down = 0.0
	if step=="seal": down = 20.0 if busy>0 else clampf(pos.y-grip.y,0,18) if held else 0.0
	var bag = (KIT if step!="out" else Vector2(place.x,place.y-6))+o
	if step!="out" or sealed:
		for k in kit:
			var at = bag+{"syrup":Vector2(-28,-2),"butter":Vector2(0,-2),"fork":Vector2(-17,-20)}[k]
			pic("r_hotcakes_"+k,roundf(at.x),roundf(at.y))
		pic("r_hotcakes_bag_shut" if sealed else "r_hotcakes_bag",roundf(bag.x)-30,roundf(bag.y)-34)
	pic("r_hotcakes_arm",178+x,46+down)
	if step=="seal" and busy>0 and fmod(clock,0.2)<0.12: dot(184+x,80,64,1,Color("ff6040"))
	if holding!="":
		var t = g.picture("r_hotcakes_"+holding)
		pic("r_hotcakes_"+holding,roundf(pos.x-t.get_width()/4.0),roundf(pos.y-t.get_height()/4.0))

func bundle(at):
	# The closed trays with their bags on top, as they are handed over.
	for i in portions():
		var y = roundf(at.y)-16-12*i
		pic("r_hotcakes_small",roundf(at.x)-38,y)
		if i==portions()-1:
			pic("r_hotcakes_bag_shut",roundf(at.x)-15,y-14,Color.WHITE,0.5)
			pic("r_hotcakes_syrup",roundf(at.x)-14,y+3,Color.WHITE,0.45)
			pic("r_hotcakes_butter",roundf(at.x)+1,y+3,Color.WHITE,0.45)

func carried(at): bundle(at)

func ticket():
	var k = now().kind
	say(MENU[k][0],Rect2(290,100,212,34),24)
	var many = portions()
	var got = {"cakes":3*portion+(tray.size() if portion<many else 0) if scene in ["table","counter"] else stack.size()}
	for s in SET: got[s] = portion+(1 if s in kit and portion<many else 0)
	var rows = [["cakes"]+(["sausage"] if k=="sausage" else []),SET]
	for j in 2:
		for i in rows[j].size():
			var what = rows[j][i]
			var cx = 395+(i-(rows[j].size()-1)/2.0)*72
			var top = 136+74*j
			var full = many
			if what=="cakes":
				full = need()
				for q in 3: g.draw_texture_rect(golden(),Rect2(cx-26,top+2-6*q+4,52,40),false)
				got[what] = mini(full,got[what])
			else:
				var t = g.picture("r_hotcakes_"+what)
				var size_ = t.get_size()*(0.75 if t.get_height()>40 else 1.0)
				g.draw_texture_rect(t,Rect2((Vector2(cx,top+23)-size_/2).round(),size_),false)
			if what=="sausage": got[what] = 1 if meat or phase=="work" and scene=="counter" or step=="out" else 0
			var n_ = got[what] if phase=="work" else 0
			say("%d / %d" % [n_,full],Rect2(cx-34,top+46,68,24),20,PINK if n_==full else INK,1,"c",true)

# --- test ----------------------------------------------------------------------------------------------------
func px(p): return p*2+Vector2(0,384)

func way_(points,lift=true):
	g.press(px(points[0]))
	for i in range(1,points.size()):
		for k in 5: g.move_pointer(px(points[i-1].lerp(points[i],(k+1)/5.0)))
	if lift: g.release(px(points[-1]))

func wait(s):
	for i in ceili(s*60): g._process(1/60.0)

func push(c): way_([c.at+Vector2(0,20),c.at-Vector2(0,2)])

func pour(first=0):
	for i in range(first,cakes.size()):
		if step!="pour": return
		way_([SHELF-Vector2(0,20),cakes[i].at-Vector2(0,20)],false)
		wait(FILL+0.1)
		g.release(px(cakes[i].at-Vector2(0,20)))

func make(until=""):
	# Plays one order, up to the step named, without a mistake.
	var play = {"powder":func(): way_([SACK-Vector2(0,20),BOWL]); wait(1.1),
		"water":func(): way_([JUG-Vector2(0,20)],false); wait(2.0); g.release(px(JUG-Vector2(0,20))),
		"add":func(): way_([JUG-Vector2(0,20),BOWL-Vector2(0,20)]); wait(1.3),"timer":func(): g.tap(px(CLOCK.get_center()).x,px(CLOCK.get_center()).y),
		"whisk":func():
			var list = [WHISK-Vector2(0,20)]
			for i in 60: list.append(BOWL+Vector2.from_angle(i*0.6)*28)
			way_(list),
		"fill":func(): way_([BOWL,GUN-Vector2(0,40)]); wait(1.1),
		"pour":func(): pour(),
		"cook":func():
			var c = target()
			if c==null: wait(0.25)
			else: push(c),
		"go":func(): way_([tool,Vector2(250,120)]),"tray":func(): way_([place,BOX]),"side":func(): way_([Vector2(33,22),BOX]),"shut":func(): way_([Vector2(BOX.x,62),Vector2(BOX.x,100)]),
		"kit":func():
			for k in SET:
				if not k in kit: way_([Vector2(26+51*BINS.find(k),168),KIT]),
		"seal":func(): way_([Vector2(KIT.x,54),Vector2(KIT.x,76)]); wait(0.9),
		"out":func(): way_([BOX,Vector2(250,BOX.y)]),"serve":func(): way_([place,TRAY])}
	for i in 200:
		if phase!="work" or step==until: return
		play[step].call()
		wait(0.3 if step!="cook" else 0.05)
	print("stuck at ",step," ",now()," ",cakes)

func run(late=false):
	g.go("hotcakes")
	wait(0.3)
	for i in cards().size():
		wait(0.3)
		g.tap(423,667)
	for k in ORDERS:
		assert(phase=="ask" and n==k)
		wait(0.5)
		g.tap(256,600)
		assert(phase=="work" and step==("powder" if k==0 else "timer"))
		if late and k==2: wait(5.1)
		make()
		assert(phase=="thanks" and portion==portions() and stack.is_empty())
		wait(0.2)
		if phase=="thanks" and time>0.4: g.tap(256,600)
	assert(g.state=="finish")

func start_at(kind_,until):
	g.go("hotcakes")
	g.age = 1
	n = 1
	orders[1] = {"kind":kind_}
	phase = "ask"
	advance()
	slide = 0
	make(until)
	slide = 0
	return step==until and g.faults==0

func test():
	g.activity = "hotcakes"
	run()
	assert(g.final_score()==100)
	run(true)
	assert(g.final_score()==100-HELP)
	for k in MENU: # every order can be made without a mistake
		assert(start_at(k,"serve"))
		make()
		assert(phase=="thanks" and clean and g.faults==0)
	assert(start_at("plain","pour"))
	way_([SHELF-Vector2(0,20),cakes[0].at-Vector2(0,20)],false)
	wait(FILL/2)
	g.release(px(cakes[0].at)) # let go too early: 3, and it can be filled up
	assert(g.faults==3 and cakes[0].fill>0.3 and cakes[0].fill<1)
	pour()
	assert(step=="cook" and g.faults==3)
	push(cakes[2]) # no bubbles yet
	assert(g.faults==7 and cakes[2].side==0)
	wait(READY)
	push(cakes[0])
	assert(cakes[0].side==1 and g.faults==7)
	wait(0.6)
	push(cakes[0]) # the other side is not done
	assert(g.faults==11 and not cakes[0].gone)
	way_([cakes[0].at+Vector2(0,20),Vector2(146,150),cakes[1].at-Vector2(0,2),cakes[1].at+Vector2(0,28),cakes[2].at+Vector2(0,20),cakes[2].at-Vector2(0,2)])
	assert(turned()==3 and g.faults==11) # several in one go
	assert(start_at("plain","cook"))
	wait(READY+WAIT+1) # turned too late, and the trainer had to help
	push(cakes[1])
	assert(cakes[1].side==1 and g.faults==4+HELP)
	assert(start_at("plain","cook"))
	wait(READY)
	g.tap(px(cakes[0].at).x,px(cakes[0].at).y) # a tap only explains
	assert(cakes[0].side==0 and g.note==TELL.turn and g.faults==0)
	way_([Vector2(146,178),Vector2(146,120)]) # from the front of the grill
	assert(cakes[1].side==1 and g.faults==0)
	assert(start_at("double","cook")) # six wait for longer
	wait(READY+4)
	assert(cakes.all(func(c): return c.dark==0))
	assert(start_at("sausage","side"))
	g.tap(px(Vector2(95,22)).x,px(Vector2(95,22)).y) # eggs were not ordered
	assert(g.faults==5 and holding=="")
	make("kit")
	g.tap(px(Vector2(230,168)).x,px(Vector2(230,168)).y) # nor ketchup
	assert(g.faults==10)
	way_([Vector2(26,168),KIT])
	g.tap(px(Vector2(26,168)).x,px(Vector2(26,168)).y) # one syrup is enough: only a remark
	assert(g.faults==10 and kit==["syrup"] and not held)
	n = 0
	phase = "ask"
	advance()
	slide = 0
	g.faults = 0
	make("water")
	way_([JUG-Vector2(0,20)],false)
	wait(2.7) # too much water: free in the lesson, and it starts again
	assert(step=="water" and water==0 and g.faults==0)
	g.release(px(JUG))
	make()
	assert(phase=="thanks" and g.faults==0)
	return true
