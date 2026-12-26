extends "res://shift.gd"
# Drive-Thru Rush in Modern: one timed shift at the present window. The player is the runner: reads the orders, makes or fetches the
# food, bags it, checks it, hands it out, and sends a car with a slow order to a parking bay. Facts and links: work/b30/rush/RESEARCH.md.
# From the research: two order lanes that merge into one, pay window, present window, a picture of the car with every order, the clock
# that runs from the end of the order until the car leaves, 35 seconds at the window, two minutes in all, green, yellow and red,
# parking with a clock of its own, and the runner who decides about it. Ours: gestures, points, kitchen times, number of cars, wording.
#
# To add an item: a line in ITEMS, a picture en/r_rush_NAME.png (about 28 x 30 DS pixels), and put it into deal(). See NOTES.md.
const ITEMS = {
	"burger":{"name":"Big Mac"}, # no "at": comes ready from the kitchen and always stands on the shelf
	"cola":{"name":"Coca-Cola","apart":true}, # apart: in the carrier, not in the bag
	"flurry":{"at":"flurry","apart":true,"kinds":{"cookie":"Cookies","candy":"Candy","berry":"Strawberry","honey":"Honeycomb"}},
	"shaker":{"at":"shaker","kinds":{"pickle":"Dill Pickle","cheddar":"Cheddar","pepper":"Red Pepper"}},
	"pizza":{"at":"pizza","slow":true,"kinds":{"pepperoni":"Pepperoni","sausage":"Sausage","cheese":"Cheese"}}, # slow: worth parking for
}
const STATIONS = {"flurry":["r_small_flurry","Tap the McFlurry button below"],"shaker":["r_small_shaker","Tap the Shaker Fries button below"],"pizza":["r_small_pizza","Tap the pizza button below"]}
const LESSONS = 2 # cars that explain everything; no points, no clock
const RUSH = 8 # cars after that
const SHIFT = 300.0 # seconds
const WINDOW = 35.0 # at the present window (a worker in Australia, 2023)
const TOTAL = 120.0 # from the end of the order (crew in the US; trade press)
const PARKED = 210.0 # the slower goal that crew name, for a car in a bay
const NEAR = 0.75 # of a goal: from here on the clock is yellow
const PAY = 9.0 # seconds at the first window
const DRIVE = 1.1 # from one place to the next
const BAKE = 330.0 # as in Personal Pizza
const OVEN = 11.0 # the oven's clock runs this many times faster
const BAYS = 2
const WAIT = 8.0 # idle seconds before help
const STROKES = 6
const LOW = 0.72 # the line on the cup, as in McFlurry
const HIGH = 0.9
const NAV = 160 # the strip with the buttons starts here
const SHELF = 7 # places for finished food
const DRIVER = Vector2(184,62)
const BAG = Vector2(150,157)
const SIGN = Vector2(110,156)
const PAN = Vector2(150,112)
const SACK = Vector2(180,150)
const BOARD = Vector2(63,110) # on the board in the picture of Personal Pizza
const TILES = {"window":3,"flurry":37,"shaker":71,"pizza":105}
const PLACES = {"wait1":Vector2(-30,34),"wait2":Vector2(-30,82),"talk1":Vector2(66,34),"talk2":Vector2(66,82),"pay":Vector2(214,58),"window":Vector2(330,58),"bay1":Vector2(454,34),"bay2":Vector2(454,82),"away":Vector2(560,58)}
const GREEN = Color("5ee07a")
const YELLOW = Color("ffd83c")
const RED = Color("ff5a5a")
const BLUE = Color("6cb4ff")
const CARDS = [["Customer's Expectations","Fast at the window","Nothing forgotten","Fresh and hot"],
	["How to Work","Make what they order","Fill the bag and check it","Slide it to the car"],
	["Watch the Clock","35 seconds at the window","2 minutes after the order","Slow food? Park it!"]]
const TELL = {"fill":"Press and hold. Let go at the line","top":"Tap the topping on the order","pack":"Tap the packet on the order","shake":"Swipe left and right to shake the bag",
	"tops":"Tap the topping on the order","in":"Slide the pan to the right","cut":"Pull the cutter along the line","done":"The pizza is done! Tap its button","bag":"Tap the food for this car",
	"hand":"Check the order, then slide the bag to the car","park":"The pizza takes a while. Tap P to park the car","bay":"The rest is ready. Tap the parked car below","window":"Tap the window button below","wait":"Get ready for the next car"}
const OOPS = ["Check the order","Something is missing!","No need to park. It is quick to make","The parking bays are full","A little more","Too full!","Nobody ordered that","The oven is busy","Keep shaking","This car waited too long!","Stay on the line"]
const CAME = "This car came out of turn. Look at its picture!"
const PLEASE = "Sorry, this needs a little longer. Please park, we will bring it to you!"
const READY = "The pizza is done!"
const BLEND = "Blending..."
const NAMES = ["Order","Pay","Window","Bay"]
const FREE = "A lesson first. Mistakes are free!"
const RUSHES = ["Here comes the rush!","8 cars in 5 minutes","Work ahead while they pay","Match the picture"]
const BOARDS = ["Shift over","Time is up!","Cars served","On time","Average time"]
const LEFT = "Shift"
const ON = "Tap to continue"
const MISTAKES = {"wrong":5,"missing":5,"full":4,"late":6,"slow":3,"parked":2,"left":8}

var mcf # finished activities, used for their drawing only
var pza
var dice = RandomNumberGenerator.new()
var fixed = -1 # a seed, for the tests
var cars = []
var next = 0 # the car that arrives next
var rushing = false
var served = 0
var left = SHIFT
var since = 0.0 # since the rush began
var up_ = false # time is up
var focus = 0 # whose bag is on the counter: 0 the window, 1 and 2 the bays
var shelf = []
var cream = 0.0 # soft serve in the cup
var pouring = false
var blend = "" # flavour being blended
var pack = ""
var strokes = 0
var side = 0
var edge = 0.0
var raw = "" # topping on the pizza that is not in the oven yet
var pan = PAN
var baking = "" # the pizza in the oven
var oven = 0.0 # seconds left on its clock
var cuts = 0
var cutting = false
var from = 0
var along = 0.0
var faces = {}
var flying = [] # food on its way to the shelf or bag: [key, from, to, time]
var helps = 0

func title(): return "Drive-Thru Rush"
func icon(at): g.draw_texture(g.picture("r_icon_rush"),at)
func cards(): return CARDS
func lesson(): return not rushing
func right_key(): pass

func words():
	var all = [title(),FREE,CAME,PLEASE,READY,BLEND,LEFT,ON,HERE]+TELL.values()+OOPS+NAMES+RUSHES+BOARDS
	for c in CARDS: all.append_array(c)
	for i in ITEMS.values(): all.append_array(i.kinds.values() if i.has("kinds") else [i.name])
	for s in STATIONS.values(): all.append(s[1])
	return all

# --- the shift -----------------------------------------------------------------------------------------------
func thing(key): return ITEMS[key.get_slice(":",0)]
func flavour(key): return key.get_slice(":",1)
func family(key): return key.get_slice(":",0)
func label(key): return thing(key).kinds[flavour(key)] if thing(key).has("kinds") else thing(key).name

func any(name):
	# This item in a flavour that was not dealt lately.
	var pool = decks.get(name,[])
	if pool.is_empty():
		pool = ITEMS[name].kinds.keys()
		for i in range(pool.size()-1,0,-1):
			var k = dice.randi_range(0,i)
			var was = pool[i]
			pool[i] = pool[k]
			pool[k] = was
	var got = pool.pop_back()
	decks[name] = pool
	return name+":"+got

var decks = {}

func deal():
	if fixed>=0: dice.seed = fixed
	else: dice.randomize()
	decks = {}
	# The items, the lane, seconds at the speaker, and for the rush when it arrives. Cars 5 and 6 order side by side; the second one is
	# done first and drives ahead.
	var list = [[[any("shaker"),"cola"],1,5,0],[["pizza:pepperoni",any("flurry")],1,5,0]] # the lesson shows every station
	var small = [[any("flurry"),"burger"],[any("shaker"),"cola"],[any("shaker"),any("flurry"),"burger"]]
	var i = dice.randi_range(0,2)
	var a = small.pop_at(i)
	if dice.randi()%2: small.reverse()
	list.append([a,1,6,1])
	list.append([small[0],2,5,11])
	list.append([[any("pizza"),"cola"],1,5,24])
	list.append([[any("flurry"),any("shaker")],1,13,40])
	list.append([["burger","cola"],2,5,42])
	list.append([small[1],1,5,56])
	list.append([[any("pizza"),any("flurry")],2,5,68])
	list.append([[any("shaker"),"burger"],1,5,80])
	var paints = range(8)
	for k in range(7,0,-1):
		var j = dice.randi_range(0,k)
		var was = paints[k]
		paints[k] = paints[j]
		paints[j] = was
	var made = []
	for k in list.size():
		var e = list[k]
		made.append({"no":k,"items":e[0],"lane":e[1],"talk":float(e[2]),"due":float(e[3]),"paint":paints[k%8],"bag":[],"state":"home","t":0.0,"clock":0.0,"here":0.0,"bay":0,"from":Vector2.ZERO,"marks":{}})
	return made

func prepare():
	cars = orders
	if mcf==null:
		mcf = preload("res://flurry.gd").new(g)
		pza = preload("res://pizza.gd").new(g)
		pza.orders = []
		pza.prepare()
	mcf.orders = [{"kind":"cookie","size":0,"broken":-1}]
	mcf.n = 0
	mcf.classic = true
	next = 0
	rushing = false
	served = 0
	left = SHIFT
	since = 0
	up_ = false
	focus = 0
	shelf = []
	cream = 0
	pouring = false
	blend = ""
	pack = ""
	strokes = 0
	raw = ""
	pan = PAN
	baking = ""
	oven = 0
	cuts = 0
	cutting = false
	flying = []
	helps = 0
	scene = "window"
	from_scene = ""

func advance():
	time = 0
	if phase=="card":
		if page<cards().size()-1:
			page += 1
		else:
			phase = "work"
			g.message(FREE)
	elif phase=="rush":
		phase = "work"
		rushing = true
		quiet = 0
		g.ttl = 0
	elif phase=="board":
		g.go("finish")

func move_to(car,state):
	car.from = spot(car)
	car.state = state
	car.t = 0.0

func place_of(car):
	match car.state:
		"talk": return PLACES["talk%d" % car.lane]
		"bay": return PLACES["bay%d" % car.bay]
		"gone": return PLACES.away
		"home": return PLACES["wait%d" % car.lane]
	return PLACES[car.state]

func spot(car): return car.from.lerp(place_of(car),smoothstep(0,1,car.t/DRIVE)) if car.t<DRIVE else place_of(car)

func who(state):
	for c in cars:
		if c.state==state: return c
	return null

func heard(car):
	# What the car has ordered so far: it appears on the screen while they speak.
	if car.state=="home": return []
	if car.state!="talk": return car.items
	return car.items.slice(0,int(clampf((car.t-DRIVE)/(car.talk-1)*car.items.size()+0.01,0,car.items.size())))

func open():
	# Orders on the screen, in the order in which they were taken.
	return cars.filter(func(c): return not c.state in ["home","gone"])

func client():
	# The car whose bag is on the counter.
	var c = who("window") if focus==0 else in_bay(focus)
	return c if c!=null and c.t>=DRIVE else null

func in_bay(b):
	for c in cars:
		if c.state=="bay" and c.bay==b: return c
	return null

func missing(car):
	var rest = heard(car).duplicate()
	for k in car.bag: rest.erase(k)
	return rest

func stock(key): return not thing(key).has("at") or key in shelf

func wanted(key):
	# How many of this are still to be made.
	var many = 0
	for c in open(): many += missing(c).count(key)
	return many-shelf.count(key)-int(baking==key)-int(blend!="" and "flurry:"+blend==key)-int(pack!="" and "shaker:"+pack==key)

func colour(t,goal): return GREEN if t<goal*NEAR else YELLOW if t<=goal else RED
func total(car): return PARKED if car.state=="bay" else TOTAL

func process(dt):
	clock += dt
	time += dt
	slide = maxf(0,slide-dt)
	for f in flying: f[3] += dt*4
	flying = flying.filter(func(f): return f[3]<1)
	if phase!="work": return
	traffic(dt)
	if phase!="work": return
	if baking!="" and oven>0:
		oven = maxf(0,oven-dt*OVEN)
		if oven==0:
			g.bell(0x11)
			g.message(READY)
	if busy>0:
		busy -= dt
		if busy<=0:
			busy = 0
			var f = done
			done = Callable()
			f.call()
		return
	if pouring:
		cream += dt/1.7
		if cream>1.04: spill()
	var todo = plan()
	quiet = 0.0 if held or todo.do=="wait" else quiet+dt
	if quiet>WAIT and not helped:
		helped = true
		helps += 1
		if rushing: g.fault(HELP)

func traffic(dt):
	if rushing:
		since += dt
		left = maxf(0,left-dt)
		if left==0:
			for c in cars:
				if c.state!="gone": g.fault(MISTAKES.left)
			up_ = true
			end_shift()
			return
	if next<cars.size() and (rushing or next<LESSONS):
		var c = cars[next]
		var free = true
		for o in cars:
			if o.state=="talk" and o.lane==c.lane: free = false
		if rushing: free = free and since>=c.due and open().size()<4
		else: free = free and served==next
		if free:
			move_to(c,"talk")
			next += 1
			for i in c.lane: g.bell(99,i*14) # one beep for lane 1, two for lane 2
	for c in cars:
		if c.state in ["home","gone"]:
			c.t += dt
			continue
		c.t += dt
		if c.state!="talk": c.clock += dt
		if c.state=="window" and c.t>=DRIVE: c.here += dt
		if c.state=="pay" and c.t>=DRIVE+PAY and who("window")==null:
			move_to(c,"window")
			var early = open()
			if early.filter(func(o): return o.state!="bay")[0]!=c: g.message(CAME)
		if rushing:
			late(c,"here",c.here>WINDOW,MISTAKES.slow)
			late(c,"clock",c.clock>total(c),MISTAKES.late)
	if who("pay")==null: # whoever finished ordering first drives on, not whoever came first
		var first = null
		for c in cars:
			if c.state=="talk" and c.t>=c.talk+DRIVE and (first==null or c.t-c.talk>first.t-first.talk): first = c
		if first!=null: move_to(first,"pay")

func late(car,mark,yes,cost):
	if yes and not car.marks.has(mark):
		car.marks[mark] = true
		g.fault(cost)
		g.bell(3)
		g.message(OOPS[9])

func end_shift():
	phase = "board"
	time = 0
	held = false
	pouring = false
	g.hush()
	g.ttl = 0

func right():
	# Something went well: help is over.
	helped = false
	quiet = 0

func wrong(what,words_,key=""):
	g.sound.play(0,1,3)
	g.message(words_)
	quiet = 0
	var id = what+key+str(served)
	if rushing and not charged.has(id):
		charged[id] = true
		g.fault(MISTAKES[what])

func walk(to_,way_=0):
	held = false
	pouring = false
	cutting = false
	if to_==scene: return
	from_scene = scene
	var row = ["window","flurry","shaker","pizza"]
	way = way_ if way_ else 1 if row.find(to_)>row.find(scene) else -1
	scene = to_
	slide = SLIDE

func look_at(b):
	focus = b
	walk("window")

func fly(key,a,b): flying.append([key,a,b,0.0])

func finish_food(key,at):
	shelf.append(key)
	g.bell(8)
	right()
	walk("window")
	fly(key,at,shelf_at(shelf.size()-1))

# --- touches -------------------------------------------------------------------------------------------------
func press(p):
	pos = ds(p)
	old = pos
	if g.age<0.2 or p.x<85 and g.on_back(p.y): return
	if phase=="card": card_press(p)
	elif phase=="rush": card_press(p)
	elif phase=="board":
		if time>0.6:
			g.sound.play(0,1,1)
			advance()
	elif phase=="work" and pos.y>=0:
		if pos.y>=NAV-1: nav(pos)
		elif busy<=0 and slide<=0: touch(pos)

func nav(p):
	if busy>0: return
	for b in range(1,BAYS+1):
		if absf(p.x-bay_at(b).x)<20 and in_bay(b)!=null and in_bay(b).t>=DRIVE:
			g.sound.play(0,1,1)
			look_at(b)
			right()
			return
	for k in TILES:
		if absf(p.x-TILES[k]-15)<=17:
			g.sound.play(0,1,1)
			if k=="window": look_at(0)
			else: walk(k)
			quiet = 0
			return

func bay_at(b): return Vector2(186+42*(b-1),176)
func shelf_at(i): return Vector2(18+31*((i+2)%3),30+35*((i+2)/3))
func bin_at(i): return Vector2(18+31*i,30)
func bins(): return ITEMS.keys().filter(func(k): return not ITEMS[k].has("at"))

func touch(p):
	match scene:
		"window": at_window(p)
		"flurry":
			if blend!="": return
			if cream<LOW:
				if absf(p.x-mcf.HEAD[0])<34 and p.y<124:
					held = true
					pouring = true
					g.bell(104)
			else:
				for k in mcf.WELLS:
					if absf(p.x-mcf.WELLS[k].x)<20 and absf(p.y-mcf.WELLS[k].y)<14:
						if wanted("flurry:"+k)<=0:
							wrong("wrong",OOPS[0],k)
							return
						blend = k
						right()
						g.bell(101)
						g.bell(0x58,30)
						g.bell(0x59,60)
						animate(1.6,func():
							var key = "flurry:"+blend
							blend = ""
							cream = 0
							finish_food(key,Vector2(100,140)))
		"shaker":
			if pack=="":
				for i in 3:
					if absf(p.x-pack_at(i).x)<18 and absf(p.y-pack_at(i).y+17)<26:
						var k = ITEMS.shaker.kinds.keys()[i]
						if wanted("shaker:"+k)<=0:
							wrong("wrong",OOPS[0],k)
							return
						pack = k
						strokes = 0
						right()
						g.bell(0x45)
						g.bell(0x1f,16)
						animate(0.8,func(): pass)
			elif absf(p.x-SACK.x)<56 and p.y>50:
				held = true
				edge = p.x
				side = 0
		"pizza":
			if baking!="" and oven<=0:
				if p.distance_to(BOARD)<64:
					held = true
					cutting = false
					g.bell(99)
					cut()
			elif raw=="":
				for i in pza.TUBS.size():
					if absf(p.x-pza.tub(i).x)<24 and absf(p.y-pza.tub(i).y)<13:
						var k = pza.TUBS[i]
						if baking!="": g.message(OOPS[7])
						elif not k in ITEMS.pizza.kinds or wanted("pizza:"+k)<=0: wrong("wrong",OOPS[0],k)
						else:
							raw = k
							right()
							g.bell(101)
						return
			elif p.distance_to(pan)<50:
				held = true
				grip = pan-p

func pack_at(i): return Vector2(30+38*i,120)

func at_window(p):
	var car = client()
	if p.x<97 and p.y<107: # the shelf
		var key = ""
		var spot_ = Vector2.ZERO
		for i in bins().size():
			if near(p,bin_at(i)):
				key = bins()[i]
				spot_ = bin_at(i)
		for i in shelf.size():
			if near(p,shelf_at(i)):
				key = shelf[i]
				spot_ = shelf_at(i)
		if key=="" or car==null: return
		if not key in missing(car):
			wrong("wrong",OOPS[6] if key in car.bag else OOPS[0],key)
			return
		shelf.erase(key)
		car.bag.append(key)
		right()
		g.bell(105)
		fly(key,spot_,BAG+Vector2(56 if thing(key).get("apart",false) else 0,-8))
		return
	if car==null: return
	if focus==0 and absf(p.x-SIGN.x)<16 and p.y>108:
		park(car)
	elif p.y>106 and p.x>124:
		held = true
		grip = Vector2.ZERO
		g.bell(99)

func near(p,at): return absf(p.x-at.x)<16 and p.y<=at.y+3 and p.y>at.y-33

func park(car):
	var slow = missing(car).filter(func(k): return thing(k).get("slow",false) and not k in shelf)
	if slow.is_empty():
		wrong("parked",OOPS[2])
		return
	for b in range(1,BAYS+1):
		if in_bay(b)==null:
			car.bay = b
			move_to(car,"bay")
			g.bell(0x47)
			g.message(PLEASE)
			right()
			return
	g.message(OOPS[3])

func drag():
	match scene:
		"window":
			grip = pos
			if pos.y<92 and pos.x>98:
				held = false
				hand_out(client())
		"shaker":
			lean = clampf((pos.x-old.x)*0.08+lean*0.8,-0.3,0.3)
			if side==0 and absf(pos.x-edge)>9 or (pos.x-edge)*side<-12:
				side = signi(int(pos.x-edge))
				edge = pos.x
				strokes += 1
				quiet = 0
				g.bell(0x20 if strokes%2 else 0x1a)
				if strokes>=STROKES:
					var key = "shaker:"+pack
					pack = ""
					strokes = 0
					lean = 0
					finish_food(key,SACK)
			elif (pos.x-edge)*side>0: edge = pos.x
		"pizza":
			if baking!="" and oven<=0: cut()
			elif raw!="":
				pan = Vector2(maxf(PAN.x-10,pos.x+grip.x),PAN.y)
				if out(true):
					held = false
					baking = "pizza:"+raw
					oven = BAKE
					cuts = 0
					raw = ""
					pan = PAN
					right()
					g.bell(0x6d)
					g.bell(0x0f,30)
					animate(1.3,func(): walk("window"))

var lean = 0.0

func end(s): return BOARD+(Vector2(0,46*s) if cuts==0 else Vector2(46*s,0))

func cut():
	var d = pos-BOARD
	var t = d.y if cuts==0 else d.x
	if not cutting:
		for s in [-1,1]:
			if pos.distance_to(end(s))<18:
				cutting = true
				from = s
				along = 46.0*s
				g.bell(0x26)
		return
	if absf(d.x if cuts==0 else d.y)>18:
		held = false
		cutting = false
		g.message(OOPS[10])
		return
	if (t-along)*from<0: along = t
	if along*from<-34:
		cuts += 1
		cutting = false
		right()
		g.bell(0x45)
		if cuts==2:
			held = false
			var key = baking
			baking = ""
			g.bell(0x47,12)
			finish_food(key,BOARD)

func let_go():
	if scene=="flurry" and pouring:
		pouring = false
		g.hush()
		if cream<LOW: g.message(OOPS[4])
		elif cream<=HIGH:
			g.bell(8)
			right()
		else: spill()
	elif scene=="pizza":
		pan = PAN
		cutting = false
	elif scene=="shaker":
		lean = 0

func release(p):
	if phase=="work" and busy<=0 and held:
		move(p)
		if held:
			held = false
			let_go()
	held = false
	pouring = false

func spill():
	held = false
	pouring = false
	g.hush()
	wrong("full",OOPS[5])
	cream = 0.8 # wiped off

func hand_out(car):
	if car==null: return
	if missing(car).size()>0:
		wrong("missing",OOPS[1])
		return
	g.bell(106)
	g.message(HERE)
	car.marks["done"] = true
	move_to(car,"gone")
	served += 1
	right()
	if focus>0: focus = 0
	if served==LESSONS and not rushing:
		phase = "rush"
		time = 0
	elif served==cars.size():
		end_shift()

# --- what to do next -----------------------------------------------------------------------------------------
# One answer for the lesson, the help and the tests: what to do, where, and in which words.
func plan():
	var here = scene
	if here=="flurry" and (cream>0 or somebody("flurry")!="") and blend=="":
		if cream<LOW: return {"do":"fill","at":Vector2(mcf.HEAD[0],60),"say":TELL.fill}
		var k = somebody("flurry")
		if k!="": return {"do":"tap","at":mcf.WELLS[flavour(k)],"say":TELL.top}
	if here=="shaker":
		if pack!="": return {"do":"shake","at":SACK-Vector2(0,30),"say":TELL.shake}
		var k = somebody("shaker")
		if k!="": return {"do":"tap","at":pack_at(ITEMS.shaker.kinds.keys().find(flavour(k)))-Vector2(0,17),"say":TELL.pack}
	if here=="pizza":
		if baking!="" and oven<=0: return {"do":"cut","at":end(-1),"to":end(1),"say":TELL.cut}
		if raw!="": return {"do":"slide","at":PAN,"to":Vector2(246,PAN.y),"say":TELL.in}
		var k = somebody("pizza")
		if k!="" and baking=="": return {"do":"tap","at":pza.tub(pza.TUBS.find(flavour(k))),"say":TELL.tops}
	if baking!="" and oven<=0: return tile("pizza",TELL.done)
	if somebody("pizza")!="" and baking=="": return tile("pizza")
	for b in [1,2]: # a parked car whose food is all there
		var c = in_bay(b)
		if c!=null and c.t>=DRIVE and missing(c).all(stock):
			return serve_(c) if here=="window" and focus==b else {"do":"tap","at":bay_at(b),"say":TELL.bay}
	var car = who("window")
	if car!=null and car.t<DRIVE: car = null
	if car!=null:
		var rest = missing(car)
		var ready = rest.filter(stock)
		if ready.size()==rest.size() or ready.size()>0 and here=="window" and focus==0:
			return serve_(car) if here=="window" and focus==0 else tile("window",TELL.window)
		for k in rest:
			if not stock(k) and not thing(k).get("slow",false) and wanted(k)>0: return tile(thing(k).at)
		if rest.all(func(k): return thing(k).get("slow",false)) and (in_bay(1)==null or in_bay(2)==null):
			return {"do":"tap","at":SIGN-Vector2(0,24),"say":TELL.park} if here=="window" and focus==0 else tile("window",TELL.window)
	for c in open(): # work ahead
		for k in missing(c):
			if thing(k).has("at") and not thing(k).get("slow",false) and wanted(k)>0 and shelf.size()<SHELF: return tile(thing(k).at)
	return {"do":"wait","at":null,"say":TELL.wait}

func tile(k,words_=""): return {"do":"tap","at":Vector2(TILES[k]+15,176),"say":words_ if words_!="" else STATIONS[k][1]}

func serve_(car):
	for k in missing(car):
		if stock(k):
			var i = shelf.find(k)
			return {"do":"tap","at":(shelf_at(i) if i>=0 else bin_at(bins().find(k)))-Vector2(0,14),"say":TELL.bag}
	return {"do":"slide","at":BAG-Vector2(0,20),"to":DRIVER,"say":TELL.hand}

func somebody(name):
	# The first thing of this station that is still to be made; the car at the window comes first.
	var list = open()
	var w = who("window")
	if w!=null:
		list.erase(w)
		list.push_front(w)
	for c in list:
		for k in missing(c):
			if family(k)==name and wanted(k)>0: return k
	return ""

# --- drawing: the upper screen -------------------------------------------------------------------------------
func pic2(name,at,scale=1.0,tint=Color.WHITE):
	# By the middle of its lower edge, in px of the whole screen.
	var t = g.picture(name)
	var size_ = t.get_size()*scale
	g.draw_texture_rect(t,Rect2((at-Vector2(size_.x/2,size_.y)).round(),size_),false,tint)

func food(key): return "r_rush_"+key.replace(":","_")
func mmss(t): return "%d:%02d" % [int(t)/60,int(t)%60]
func tiny(s,box,size_,color,align="c",live=false): say(s,box,size_,color,1,align,live)

func draw():
	if phase=="card": draw_card()
	elif phase=="rush": draw_rush()
	elif phase=="board": draw_board()
	else: draw_work()

func draw_work():
	g.draw_texture_rect_region(plain("k_card0"),Rect2(0,0,512,384),Rect2(0,0,512,20))
	g.draw_texture_rect_region(plain("k_card0"),Rect2(0,300,512,84),Rect2(0,300,512,84))
	lane()
	var list = open()
	for i in mini(4,list.size()): ticket_of(list[i],Rect2(79+108*i,122,104,188))
	if rushing:
		g.box(4,252,70,56,Color("14141c"))
		tiny(LEFT,Rect2(6,254,66,20),14,Color("b8c4d8"))
		tiny(mmss(ceilf(left)),Rect2(6,272,66,32),24,RED if left<30 else Color.WHITE,"c",true)
	var todo = plan()
	var show_help = busy<=0 and (lesson() or helped)
	var line = g.note if g.ttl>0 else BLEND if blend!="" else todo.say if show_help else ""
	if line!="": say(line,Rect2(14,316,484,48),22,Color("ff92fb") if g.ttl>0 else Color.WHITE,2)
	if slide>0:
		var x = 256*(slide/SLIDE)*way
		station(from_scene,x-256*way)
		station(scene,x)
	else: station(scene,0)
	for f in flying: # food on its way
		var at = f[1].lerp(f[2],smoothstep(0,1,f[3]))-Vector2(0,26*sin(f[3]*PI))
		pic2(food(f[0]),at*2+Vector2(0,384))
	strip()
	if show_help and slide<=0 and not held and todo.at!=null and not client_moving():
		var at = todo.at
		if todo.has("to"): at = at.lerp(todo.to,smoothstep(0.2,0.8,fmod(time,1.6)/1.6))
		if todo.do=="shake": at.x += 22*sin(clock*6)
		g.pulse((at*2+Vector2(0,384)).clamp(Vector2(30,414),Vector2(482,738)))

func client_moving(): return false

func lane():
	# After the lane map on the timers of today's drive-thrus: the cars, where they stand, and their clocks in green, yellow or red.
	g.draw_rect(Rect2(0,0,512,118),Color("0a0c14"))
	var road = Color("4a5060")
	for y in [34,82]:
		g.draw_line(Vector2(0,y),Vector2(110,y),road,34)
		g.draw_line(Vector2(104,y),Vector2(166,58),road,34)
		g.draw_line(Vector2(380,58),Vector2(420,y),road,34)
		g.draw_line(Vector2(414,y),Vector2(488,y),Color("28406c"),34)
	g.draw_line(Vector2(160,58),Vector2(512,58),road,34)
	for x in range(160,400,24): g.draw_line(Vector2(x,58),Vector2(x+10,58),Color("8890a0"),2)
	for e in [[0,Vector2(66,58)],[1,Vector2(214,86)],[2,Vector2(330,86)],[3,Vector2(454,58)]]:
		tiny(NAMES[e[0]],Rect2(e[1].x-46,e[1].y-9,92,18),14,Color("dfe6f2") if e[0]!=3 else BLUE)
	for c in cars:
		if c.state=="home" or c.state=="gone" and c.t>=DRIVE: continue
		var at = spot(c)
		var t = g.picture("r_rush_top%d" % c.paint)
		g.draw_texture(t,(at-t.get_size()/2).round())
		if c.state in ["pay","window","bay"]:
			var tint = BLUE if c.state=="bay" and c.clock<=PARKED else colour(c.clock,total(c))
			tiny(mmss(c.clock),Rect2(at.x-30,at.y-31,60,18),16,tint,"c",true)

func ticket_of(car,r):
	var mine = lesson() and car==client()
	g.box(r.position.x-2,r.position.y-2,r.size.x+4,r.size.y+4,PINK if mine else BLUE if car.state=="bay" else Color("30384c"))
	g.box(r.position.x,r.position.y,r.size.x,r.size.y,Color("fbfbfb"))
	g.draw_texture(g.picture("r_rush_side%d" % car.paint),r.position+Vector2(4,6))
	if car.state=="window" and car.t>=DRIVE: # its time at the window counts now
		tiny(mmss(car.here),Rect2(r.position+Vector2(54,6),Vector2(48,26)),18,dark(colour(car.here,WINDOW)),"c",true)
	elif car.state=="bay": tiny("P%d" % car.bay,Rect2(r.position+Vector2(54,6),Vector2(48,26)),20,Color("2468d8"),"c",true)
	elif car.state=="talk": tiny("...",Rect2(r.position+Vector2(54,6),Vector2(48,26)),20,INK,"c",true)
	else: tiny(mmss(car.clock),Rect2(r.position+Vector2(54,6),Vector2(48,26)),18,INK,"c",true)
	g.draw_rect(Rect2(r.position+Vector2(6,36),Vector2(r.size.x-12,2)),Color("cdcdcd"))
	var list = heard(car)
	var got = car.bag.duplicate()
	for i in list.size():
		var y = r.position.y+42+48*i
		pic2(food(list[i]),Vector2(r.position.x+18,y+42),0.5)
		say(label(list[i]),Rect2(r.position.x+36,y+2,r.size.x-39,44),16,INK,2,"l",false,round_font())
		if mine and list[i] in got: # ticked off, in the lesson only
			got.erase(list[i])
			var a = Vector2(r.position.x+20,y+30)
			g.draw_polyline(PackedVector2Array([a+Vector2(-8,-2),a+Vector2(-2,6),a+Vector2(12,-12)]),Color("e01020"),5)

func dark(c): return {GREEN:Color("108830"),YELLOW:Color("b07800"),RED:Color("d81818")}[c]

# --- drawing: the lower screen -------------------------------------------------------------------------------
func station(name,x):
	if name=="": return
	x = roundf(x)
	if name=="window": draw_window(x)
	elif name=="flurry": draw_flurry(x)
	elif name=="shaker": draw_shaker(x)
	else: draw_pizza(x)

func draw_window(x):
	pic("r_rush_back" if focus==0 else "r_rush_lot",x,0)
	var view = [who("window"),in_bay(1),in_bay(2)][focus]
	for c in cars: # the one that was just served drives off
		if c.state=="gone" and c.t<0.7 and (view==null or view.t<0.2) and focus==0: car_at(c,x,60*c.t/0.7,1-c.t/0.7)
	if view!=null: car_at(view,x,-160*(1-smoothstep(DRIVE-0.7,DRIVE,view.t)) if focus==0 else 0.0,1)
	pic("r_rush_front",x,0)
	if focus>0:
		var c = Vector2((x+118)*2,384+34)
		g.box(c.x-24,c.y-20,48,40,Color("2468d8"))
		tiny("P%d" % focus,Rect2(c-Vector2(24,20),Vector2(48,40)),26,Color.WHITE,"c",true)
	for i in bins().size(): pic2(food(bins()[i]),(bin_at(i)+Vector2(x,0))*2+Vector2(0,384))
	for i in shelf.size():
		if not flying.any(func(f): return f[2]==shelf_at(i)): pic2(food(shelf[i]),(shelf_at(i)+Vector2(x,0))*2+Vector2(0,384))
	if focus==0: pic("r_rush_park",x+SIGN.x-15,SIGN.y-42,Color.WHITE if client()!=null else Color(1,1,1,0.35))
	var car = client()
	if car==null: return
	var off = Vector2(x,0)
	if held and scene=="window": off += (grip-(BAG-Vector2(0,20))).clamp(Vector2(-24,-90),Vector2(70,2))
	bagged(car,BAG+off,held and scene=="window" and pos.y<130)

func bagged(car,at,closed=false):
	# The bag stays open until it is handed out, so that it can be checked. What is in it shows through its paper, as in the DS's own Drive-Thru.
	var apart = car.bag.filter(func(k): return thing(k).get("apart",false))
	var bag_ = car.bag.filter(func(k): return not thing(k).get("apart",false))
	var where = at*2+Vector2(0,384)
	for i in apart.size(): pic2(food(apart[i]),where+Vector2(88+52*i,-8))
	if car.items.any(func(k): return thing(k).get("apart",false)): pic2("r_rush_carrier",where+Vector2(114,0))
	pic2("r_rush_bag_shut" if closed else "r_rush_bag",where)
	for i in bag_.size(): pic2(food(bag_[i]),where+Vector2(-24+46*i if bag_.size()>1 else 0,-10),0.75,Color(1,1,1,0.85))

func car_at(car,x,off,alpha):
	# The car, cut off at the edges of the window.
	var r = Rect2(Vector2(96+off,4),Vector2(160,100))
	var c = r.intersection(Rect2(96,4,160,100))
	if c.size.x<=0: return
	g.draw_texture_rect_region(g.picture("r_rush_car%d" % car.paint),Rect2((c.position.x+x)*2,384+c.position.y*2,c.size.x*2,c.size.y*2),Rect2((c.position-r.position)*2,c.size*2),Color(1,1,1,alpha))

func draw_flurry(x):
	var o = mcf.orders[0]
	o.kind = blend if blend!="" else "cookie"
	mcf.level = cream
	mcf.shots = 0
	mcf.mixed = 0
	mcf.syrup = false
	mcf.adding = ""
	mcf.spoon = ""
	mcf.step = "cup"
	mcf.clock = clock
	var top_ = blend!="" or cream>=LOW and not pouring
	pic("r_tops" if top_ else "r_machine",x,0)
	g.draw_set_transform(Vector2(x*2,0))
	if top_:
		var at = Vector2(100,140)
		if blend!="":
			var f = 1-busy/1.6
			mcf.shots = 2 if f>0.2 else 1
			mcf.mixed = 6*smoothstep(0.35,1,f)
			if f<0.3: pic("r_scoop_"+blend,at.x-13,at.y-66)
			else: at.y -= roundf(4*absf(sin(f*22)))
		mcf.cup_at(at)
	else:
		var h = mcf.HEAD[0]
		if pouring:
			var y1 = mcf.REST-2-minf(cream,1)*(mcf.TALL-1)
			dot(h-3,mcf.NOZZLE,6,y1-mcf.NOZZLE,Color.BLACK)
			dot(h-2,mcf.NOZZLE,4,y1-mcf.NOZZLE+1,Color("fffdf6"))
		mcf.cup_at(Vector2(h,mcf.REST))
		var y = mcf.REST-1-0.8*(mcf.TALL-1)
		for i in 6: dot(h-26+i*4 if i<3 else h+4+i*4,y,3,2,PINK)
	g.draw_set_transform(Vector2.ZERO)

func draw_shaker(x):
	g.draw_texture_rect(plain("k_table"),Rect2(x*2,384,512,384),false)
	for i in 3: pic("r_pack_"+ITEMS.shaker.kinds.keys()[i],x+pack_at(i).x-13,pack_at(i).y-34,Color(1,1,1,0.4) if pack!="" else Color.WHITE)
	var shut = pack!="" and busy<=0.2
	var t = g.picture("r_bag_shut" if shut else "r_bag_open")
	g.draw_set_transform(Vector2((SACK.x+x)*2+(roundf(lean*60) if held else 0.0),384+(SACK.y-30)*2),lean if held else 0.0)
	g.draw_texture(t,Vector2(-t.get_width()/2.0,60-t.get_height()))
	g.draw_set_transform(Vector2.ZERO)
	var mouth = SACK.y-t.get_height()/2.0+4
	if not shut:
		for i in 9: dot(x+SACK.x-17+i*4,SACK.y-82-(i*5)%7,3,12+(i*5)%7,Color("ffc848") if i%2 else Color("e0a028"))
	if pack!="" and busy>0.2: # the packet, upside down over the bag
		pic("r_pack_"+pack+"_torn",x+SACK.x-13,mouth-46+2*sin(clock*30))
		for i in 18: dot(x+SACK.x-9+(i*7)%19,mouth-10+fmod(clock*40+i*5,16),2,1,Color(preload("res://shaker.gd").DUST[pack][i%2]))
	if pack!="" and busy<=0:
		for i in STROKES: g.draw_circle(Vector2((x+30+16*i)*2,384+146*2),9,PINK if i<strokes else Color("c8c8d0"))

func pizza_face(k,baked):
	if not faces.has([k,baked]):
		if baked: faces[[k,baked]] = pza.finished(k)
		else:
			var one = pza.fresh()
			one.crust = true
			one.sauce.fill(1)
			one.cheese.fill(1)
			if k!="": one.tops = pza.marks(k)
			faces[[k,baked]] = ImageTexture.create_from_image(pza.paint(one))
	return faces[[k,baked]]

func draw_pizza(x):
	if baking!="" and oven>0: # the oven, with its own clock
		pic("r_oven",x,0)
		var f = pizza_face(flavour(baking),oven<BAKE/2)
		var at = lerpf(128,20,clampf(busy/1.3*1.6-0.3,0,1)) if busy>0 else 128.0
		g.draw_texture_rect(f,Rect2((x+at-32)*2,384+92*2,128,44),false)
		pic("r_oven_front",x,0)
		tiny(mmss(ceilf(oven)),Rect2((x+76)*2,384+26,124,48),40,Color("ff6a6a"),"c",true)
	elif baking!="":
		pic("r_cut",x,0)
		g.draw_texture_rect(pizza_face(flavour(baking),true),Rect2((x+BOARD.x-44)*2,384+(BOARD.y-44)*2,176,176),false)
		for i in range(-46,47,6):
			var p = BOARD+(Vector2(0,i) if cuts==0 else Vector2(i,0))
			dot(x+p.x-1,p.y-1,3,3,Color.WHITE)
			dot(x+p.x,p.y,2,2,PINK)
		if cuts>0: dot(x+BOARD.x-1,BOARD.y-39,2,79,Color("6c3410"))
		if cutting:
			for i in range(-39,40):
				if i*from>along*from:
					var p = BOARD+(Vector2(0,i) if cuts==0 else Vector2(i,0))
					dot(x+p.x-1,p.y-1,2,2,Color("6c3410"))
		var tool_ = BOARD+(Vector2(0,along) if cuts==0 else Vector2(along,0)) if cutting else pos if held else Vector2(30,34)
		pic("r_cutter",x+roundf(tool_.x)-10,roundf(tool_.y)-44)
	else:
		pic("r_pizza",x,0)
		g.draw_texture_rect(pizza_face(raw,false),Rect2((x+pan.x-44)*2,384+(pan.y-44)*2,176,176),false)

func strip():
	g.draw_rect(Rect2(0,384+NAV*2,512,64),Color("23273a"))
	g.draw_rect(Rect2(0,384+NAV*2,512,2),Color.BLACK)
	g.draw_rect(Rect2(0,386+NAV*2,512,2),Color("6a7290"))
	for k in TILES:
		var r = Rect2(TILES[k]*2,384+NAV*2+6,58,56)
		var on = k==scene and focus==0 or k==scene and k!="window"
		var hot = k=="pizza" and baking!="" and oven<=0 and fmod(clock,0.6)<0.35
		if on or hot: g.box(r.position.x-3,r.position.y-3,r.size.x+6,r.size.y+4,PINK if on else YELLOW)
		if k=="window":
			g.box(r.position.x,r.position.y,58,54,Color("4b6fa6"))
			pic2("r_rush_bag",r.position+Vector2(29,48),0.42)
		else: g.draw_texture_rect(g.picture(STATIONS[k][0]),Rect2(r.position+Vector2(2,0),Vector2(54,54)),false)
		if k=="pizza" and baking!="" and oven>0:
			g.box(r.position.x+1,r.position.y+28,56,26,Color("14141c"))
			tiny(mmss(ceilf(oven)),Rect2(r.position+Vector2(1,28),Vector2(56,26)),18,Color("ff6a6a"),"c",true)
	for b in range(1,BAYS+1):
		var r = Rect2(bay_at(b).x*2-38,384+NAV*2+6,76,56)
		var c = in_bay(b)
		g.box(r.position.x-2,r.position.y-2,r.size.x+4,r.size.y+2,PINK if c!=null and focus==b and scene=="window" else Color("5a78b0"))
		g.box(r.position.x+1,r.position.y+1,r.size.x-2,r.size.y-4,Color("2468d8") if c!=null else Color("23304c"))
		if c==null: tiny("P%d" % b,r,24,Color("5a78b0"),"c",true)
		else:
			g.draw_texture(g.picture("r_rush_side%d" % c.paint),r.position+Vector2(13,2))
			tiny("P%d  " % b+mmss(c.clock),Rect2(r.position+Vector2(2,30),Vector2(72,22)),16,Color.WHITE if c.clock<=PARKED else RED,"c",true)

func back_picture():
	g.draw_texture(plain("k_card0"),Vector2.ZERO)
	g.draw_rect(Rect2(284,97,222,186),Color("fbfbfb"))

func draw_rush():
	back_picture()
	say(RUSHES[0],Rect2(16,30,240,68),22,Color.BLACK,3)
	say(title(),Rect2(290,38,212,54),26,PINK,1,"c",false,round_font())
	icon(Vector2(347,142))
	say("Tap the check box to proceed.",Rect2(16,320,480,38),23,Color("ffa4cb"))
	say(RUSHES[0],Rect2(166,474,280,42),24,Color.BLACK,1,"l")
	for i in 3: say(RUSHES[i+1],Rect2(170,522+40*i,276 if i<2 else 216,36),22,Color.BLACK,1,"l")
	say("Back",Rect2(11,733,56,26),20,Color("717171"))
	if time>1.5: g.pulse(Vector2(423,667))

func draw_card():
	back_picture()
	say(FREE,Rect2(16,30,240,68),22,Color.BLACK,3)
	say(title(),Rect2(290,38,212,54),26,PINK,1,"c",false,round_font())
	icon(Vector2(347,142))
	say("Tap the check box to proceed.",Rect2(16,320,480,38),23,Color("ffa4cb"))
	say("Back",Rect2(11,733,56,26),20,Color("717171"))
	say(CARDS[page][0],Rect2(166,474,280,42),24,Color.BLACK,1,"l")
	draw_page()
	if time>3: g.pulse(Vector2(423,667))

func result():
	# The rush only: how many cars got their order, how many of them in time, and the average time.
	var done_ = cars.slice(LESSONS).filter(func(c): return c.state=="gone")
	var sum = 0.0
	for c in done_: sum += c.clock
	return [done_.size(),done_.filter(func(c): return not c.marks.has("clock") and not c.marks.has("here")).size(),sum/maxi(1,done_.size())]

func draw_board():
	back_picture()
	var r = result()
	say(BOARDS[1 if up_ else 0],Rect2(16,30,240,68),24,Color.BLACK,2)
	say(title(),Rect2(290,38,212,54),26,PINK,1,"c",false,round_font())
	icon(Vector2(347,142))
	g.draw_texture_rect_region(plain("k_card0"),Rect2(0,690,84,78),Rect2(90,712,84,56)) # nothing to go back to
	g.box(68,440,398,270,Color("0a0c14"))
	var rows = [["%d / %d" % [r[0],RUSH],GREEN if r[0]==RUSH else RED],["%d / %d" % [r[1],RUSH],GREEN if r[1]==RUSH else YELLOW if r[1]>=RUSH/2 else RED],[mmss(r[2]) if r[0] else "-",colour(r[2],TOTAL) if r[0] else RED]]
	for i in 3:
		say(BOARDS[i+2],Rect2(94,474+72*i,220,56),24,Color("dfe6f2"),1,"l")
		say(rows[i][0],Rect2(314,474+72*i,130,56),32,rows[i][1],1,"c",true,round_font())
	say(ON,Rect2(16,320,480,38),23,Color("ffa4cb"))

# --- test ----------------------------------------------------------------------------------------------------
func px(p): return p*2+Vector2(0,384)

func wait(s):
	for i in ceili(s*30): g._process(1/30.0)

func path(points):
	g.press(px(points[0]))
	for i in range(1,points.size()):
		for k in 6: g.move_pointer(px(points[i-1].lerp(points[i],(k+1)/6.0)))
	g.release(px(points[-1]))

func act():
	# Does what the help says, with the finger.
	var todo = plan()
	match todo.do:
		"tap": g.tap(px(todo.at).x,px(todo.at).y)
		"slide","cut": path([todo.at,todo.to])
		"shake":
			var points = [todo.at]
			for i in STROKES+1: points.append(todo.at+Vector2(22 if i%2==0 else -22,0))
			path(points)
		"fill":
			g.press(px(todo.at))
			wait(0.8*1.7)
			g.release(px(todo.at))
	return todo

func play(until=Callable(),pause_=0.6,limit=1500):
	# Follows the help until the shift ends or `until` says so.
	for i in limit:
		if g.state!="rush" or phase=="board" or until.is_valid() and until.call(): return true
		if phase=="rush":
			wait(0.7)
			g.tap(423,667)
			continue
		if busy<=0 and slide<=0: act()
		wait(pause_)
	print("stuck at ",scene," ",plan()," ",cars.map(func(c): return [c.state,c.items,c.bag])," shelf ",shelf," oven ",baking,oven)
	return false

func begin_test(seed_=1):
	fixed = seed_
	g.go("rush")
	fixed = -1
	wait(0.4)
	for i in cards().size():
		wait(0.3)
		g.tap(423,667)
	assert(phase=="work")

func run(seed_=1,pause_=0.6):
	begin_test(seed_)
	assert(play(Callable(),pause_))
	assert(phase=="board" and served==cars.size() and not up_)
	wait(0.7)
	g.tap(423,667)
	assert(g.state=="finish")

func perfect(seed_):
	# Every shuffle can be done without a mistake.
	run(seed_)
	var ok = g.final_score()==100 and result()[1]==RUSH
	if not ok: print("seed ",seed_," score ",g.final_score()," ",cars.map(func(c): return [c.marks,c.clock,c.here]))
	return ok

func to_rush(seed_=1):
	begin_test(seed_)
	assert(play(func(): return rushing))
	assert(g.faults==0)

func test():
	g.activity = "rush"
	for s in 2: assert(perfect(s)) # work/b30/rush/sweep.sh plays many more
	run(3,1.6) # an unhurried player gets through too
	print("unhurried: ",g.final_score()," ",result())
	assert(result()[0]==RUSH and g.final_score()>=70)
	# The lesson is free, even for a wrong packet and a bag with nothing in it.
	begin_test(2)
	assert(play(func(): return client()!=null and missing(client()).size()>0))
	hand_out(client())
	assert(g.faults==0 and served==0)
	assert(play(func(): return rushing) and g.faults==0)
	# Two lanes: the seventh car overtakes the sixth.
	assert(play(func(): return cars[6].state=="window"))
	assert(cars[5].state in ["talk","pay"] and open().find(cars[5])<open().find(cars[6]))
	# Wrong food, wrong flavour, an unfinished bag, a needless park: counted once for each car.
	to_rush()
	assert(play(func(): return client()!=null and client().no==2 and missing(client()).size()>0))
	var car = client()
	walk("window")
	slide = 0
	var no = bins().filter(func(k): return not k in car.items)[0]
	var before = g.faults
	touch(bin_at(bins().find(no))-Vector2(0,14))
	touch(bin_at(bins().find(no))-Vector2(0,14))
	assert(g.faults==before+5 and car.bag.size()<car.items.size())
	path([BAG-Vector2(0,20),DRIVER])
	path([BAG-Vector2(0,20),DRIVER])
	assert(g.faults==before+10 and car.state=="window")
	touch(SIGN-Vector2(0,20))
	assert(g.faults==before+12 and car.state=="window")
	walk("pizza")
	slide = 0
	if baking=="":
		touch(pza.tub(3)) # peppers: no pizza has them today
		assert(g.faults==before+17 and raw=="")
	walk("flurry")
	slide = 0
	cream = 0
	held = true
	pouring = true
	for i in 90: process(1/30.0)
	assert(g.faults>=before+16 and cream==0.8 and not pouring)
	# Parking: the bay has its own clock, the lane moves on, and the pizza is brought out.
	to_rush()
	assert(play(func(): return cars[4].state=="bay"))
	assert(who("window")==null and in_bay(1)==cars[4] and total(cars[4])==PARKED)
	assert(play(func(): return cars[4].state=="gone") and g.faults==0)
	# Nobody works: help, late cars, and in the end the time is up. The shift always ends.
	to_rush()
	for i in 9400:
		if phase!="work": break
		g._process(1/30.0)
	assert(phase=="board" and up_ and result()[0]==0 and g.final_score()==40)
	wait(0.7)
	g.tap(256,600)
	assert(g.state=="finish")
	return true
