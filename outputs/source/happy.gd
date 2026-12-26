extends "res://shift.gd"
# Happy Meal in Modern: open the flat box, press its bottom flat, pack what was ordered, close it, add the drink outside, hand it over.
# From the research (work/b30/happy/RESEARCH.md): boxes come flat, and the bottom has to lock or the box falls apart; food and
# toy go inside in any order (crew do it differently each time), the drink stays outside; the sides fold outwards and their tips lock
# into slits, otherwise the box opens again; toys go by name or number, and there are special ones for children under three.
# Ours: the gestures, the points, the toys and which of the box's folds are played.
const FOLD = Vector2(94,62) # upper left corner of the box's picture (150 x 120) on the folding mat
const PACK = Vector2(82,68) # and at the packing table
const STACK = Vector2(43,152)
const MAT = Vector2(168,124)
const INSIDE = Vector2(100,58) # the look into the box (140 x 130)
const PULL = 44.0 # how far the side is pushed until the box stands
const PRESS = 0.7 # seconds until the bottom is flat
const OPENING = Rect2(82,76,94,108) # where things go into the box
const NAMES = {"burger":"Hamburger","cheese":"Cheeseburger","nuggets":"4 Nuggets","fries":"Fries","apple":"Apple Slices","yogurt":"Yogurt","sauce":"Sauce",
	"milk":"Milk","juice":"Apple Juice","water":"Water"}
const TOYS = ["Toy for age 2","1: Robot","2: Dinosaur","3: Rocket"]
const HOME = {"burger":Vector2(36,26),"cheese":Vector2(97,26),"nuggets":Vector2(159,25),"fries":Vector2(220,21),
	"apple":Vector2(40,81),"yogurt":Vector2(40,123),"sauce":Vector2(40,165),
	"toy1":Vector2(199,84),"toy2":Vector2(233,84),"toy3":Vector2(199,148),"toy0":Vector2(233,148)}
const PLACE = {"fries":Vector2(65,50),"apple":Vector2(26,53),"yogurt":Vector2(24,50),"burger":Vector2(46,58),"cheese":Vector2(46,58),"nuggets":Vector2(46,57),
	"sauce":Vector2(58,61),"toy0":Vector2(38,50),"toy1":Vector2(38,50),"toy2":Vector2(38,50),"toy3":Vector2(38,50)} # in the box's picture, back to front
const DRINKS = {"milk":56,"juice":129,"water":201} # their columns in the fridge
const SET = Vector2(112,176) # the finished meal, by the middle of its foot
const CARDS = [["Customer's Expectations","The right toy","Hot food, cold drink","Nothing missing"],
	["How to Make It","Fold the box first","Pack it, then close it","Add the drink"]]
const TELL = {"flat":"Put a flat box on the mat","open":"Push the side in to open the box","bottom":"Press and hold until the bottom is flat","pack":"Put everything from the order into the box",
	"handles":"Swipe up to bring the handles together","sides":"Push in both side tips to lock the box","go":"Slide the box to the right","drink":"Put the drink next to the box",
	"out":"Slide the meal to the counter","serve":"Put it on the tray"}
const YOUNG = "This child is 2: take the toy for under 3"
const OOPS = ["Check the order","Hold it until the bottom is flat","Something is missing","Lock both sides, or it opens again"]
const ASKS = ["One Happy Meal, please!","A Happy Meal with nuggets, please!","A Happy Meal for my two-year-old, please!"]
const UNDER = "Under 3"
const PACKED = "Packed   %d / %d"
var pull = 0.0 # how far the box is open, 0 to 1
var pressed = 0.0 # seconds on the bottom
var flat = false
var holding = ""
var inside = []
var tucked = [false,false]
var shut = false
var drink = false
var place = Vector2.ZERO # how far the box or the meal is moved
var from = Vector2.ZERO # where the stroke began

func deal():
	var a = {"main":"nuggets","side":["apple","yogurt"].pick_random(),"drink":DRINKS.keys().pick_random(),"toy":randi_range(1,3),"ask":1}
	var b = {"main":["burger","cheese"].pick_random(),"side":["apple","yogurt"].pick_random(),"drink":DRINKS.keys().pick_random(),"toy":0,"ask":2}
	return [{"main":"burger","side":"apple","drink":"milk","toy":1,"ask":0}]+([a,b] if randf()<0.5 else [b,a])

func title(): return "Happy Meal"
func icon(at): g.draw_texture(g.picture("r_small_happy"),at+Vector2(4,4))
func cards(): return CARDS
func ask(): return ASKS[now().ask]
func words(): return [title(),YOUNG,UNDER,PACKED]+ASKS+NAMES.values()+TOYS+TELL.values()+OOPS+CARDS[0]+CARDS[1]

func good():
	super()
	g.ttl = 0 # an old remark does not stay into the next step

func begin():
	pull = 0
	pressed = 0
	flat = false
	holding = ""
	inside = []
	tucked = [false,false]
	shut = false
	drink = false
	place = Vector2.ZERO
	scene = "fold"
	to("flat")

func needs():
	# What belongs into the box, in the order the help shows it.
	var o = now()
	return [o.side,o.main]+(["sauce"] if o.main=="nuggets" else [])+["fries","toy%d" % o.toy]

func waiting(): return needs().filter(func(k): return not k in inside)

func size_of(k): return g.picture("r_happy_"+k).get_size()/2

func hold(at):
	held = true
	grip = at-pos
	item = at
	g.bell(99)

func drink_at(k): return Vector2(DRINKS[k],82)

# --- touches -------------------------------------------------------------------------------------------------
func touch(p):
	from = p
	match step:
		"flat":
			if Rect2(2,120,84,70).has_point(p): hold(STACK)
		"open": held = Rect2(FOLD+Vector2(60,40),Vector2(90,80)).has_point(p)
		"bottom": held = Rect2(INSIDE,Vector2(140,130)).has_point(p)
		"pack":
			for k in HOME:
				if absf(p.x-HOME[k].x)<maxf(17,size_of(k).x/2+4) and absf(p.y-HOME[k].y)<23:
					if k in inside:
						return # the box has one already
					holding = k
					hold(HOME[k])
					return
			held = OPENING.has_point(p)
		"sides","handles": held = OPENING.grow(14).has_point(p)
		"go": held = OPENING.grow(8).has_point(p)
		"drink":
			for k in DRINKS:
				if absf(p.x-DRINKS[k])<34 and p.y>4 and p.y<110:
					holding = k
					hold(Vector2(DRINKS[k],p.y))
		"out","serve": held = Rect2(SET+place-Vector2(44,64),Vector2(96,72)).has_point(p)
	if step=="serve": grip = place-p
	if not held:
		quiet += 1.0

func drag():
	match step:
		"flat":
			follow()
			if item.distance_to(MAT)<40:
				g.bell(105)
				good()
				to("open")
		"open":
			pull = clampf((from.x-pos.x)/PULL,0,1)
			if pull>=1:
				g.bell(0x46)
				animate(0.35,func():
					good()
					to("bottom"))
		"pack":
			if holding=="":
				if pos.distance_to(from)>18: # closing it too early
					held = false
					slip(5,OOPS[2])
				return
			follow()
			if OPENING.has_point(item):
				put_in()
		"sides":
			var way_ = pos-from
			var k = 0 if from.x<PACK.x+32 else 1 if from.x>PACK.x+60 else -1 # which tip, or the box itself
			if k<0 or tucked[k]:
				if way_.length()>18: # carried off too early
					held = false
					slip(4,OOPS[3])
			elif way_.y>12 or way_.x*(1 if k==0 else -1)>12:
				tucked[k] = true
				held = false
				quiet = 0
				g.bell(0x46)
				if tucked[0] and tucked[1]:
					good()
					to("go")
		"handles":
			if absf(pos.y-from.y)>18:
				shut = true
				held = false
				g.bell(0x47)
				animate(0.3,func():
					good()
					to("sides"))
		"go":
			place.x = maxf(pos.x-from.x,-10)
			if out(true):
				place = Vector2.ZERO
				to("drink","cold",1)
		"drink":
			follow()
			if item.distance_to(SET+Vector2(34,-22))<40:
				var right = holding==now().drink
				held = false
				holding = ""
				if right:
					drink = true
					g.bell(106)
					good()
					to("out")
				else:
					slip(5,OOPS[0])
		"out":
			place.x = maxf(pos.x-from.x,-10)
			if out(true):
				place = Vector2(84,-8)
				to("serve","counter",1)
		"serve":
			place = pos+grip
			var at = SET+place
			if absf(at.x-TRAY.x)<26 and absf(at.y-TRAY.y)<30:
				g.bell(106)
				serve()

func put_in():
	var k = holding
	held = false
	holding = ""
	if not k in needs():
		slip(5,YOUNG if now().toy==0 and k.begins_with("toy") else OOPS[0])
	else:
		inside.append(k)
		quiet = 0
		g.bell(101)
		if waiting().is_empty():
			good()
			to("handles")

func let_go():
	match step:
		"open": pull = 0
		"bottom":
			if pressed>0.12: # a mere tap does not count
				slip(3,OOPS[1])
			pressed = 0
		"go","out": place = Vector2.ZERO
		"serve":
			place = Vector2(84,-8)
	holding = ""

func working(dt):
	if step=="bottom" and held:
		pressed += dt
		if pressed>=PRESS:
			flat = true
			held = false
			g.bell(0x47)
			animate(0.6,func():
				good()
				to("pack","pack",1))
		return true
	return held

func help():
	if step=="pack" and now().toy==0 and waiting()==["toy0"]:
		return YOUNG
	return TELL[step]

func goal():
	var first = fmod(time,3)<1.5
	var f = fmod(time,1.5)/1.5
	var mouth = PACK+Vector2(46,46)
	match step:
		"flat": return STACK if first else MAT
		"open": return FOLD+Vector2(130-PULL*f,90)
		"bottom": return INSIDE+Vector2(70,64)
		"pack": return HOME[waiting()[0]] if first else mouth
		"sides": return PACK+(Vector2(-2+18*f,46+8*f) if not tucked[0] else Vector2(94-18*f,46+8*f))
		"handles": return PACK+Vector2(46,64-36*f)
		"go": return PACK+Vector2(46,86)
		"drink": return drink_at(now().drink) if first else SET+Vector2(34,-22)
		"out": return SET-Vector2(0,24)
		"serve": return SET+place-Vector2(0,20) if first else TRAY-Vector2(0,14)
	return null

func status():
	if step=="pack":
		return g.filled(PACKED,[inside.size(),needs().size()])
	return ""

# --- drawing -------------------------------------------------------------------------------------------------
func thing(k,at,tint=Color.WHITE):
	# A picture by its middle.
	var s = size_of(k)
	pic("r_happy_"+k,roundf(at.x-s.x/2),roundf(at.y-s.y/2),tint)

func ground(station,x):
	g.draw_texture(g.picture("r_happy_"+station),Vector2(x*2,384))
	if station=="pack":
		for k in HOME:
			var gone = k in inside or k==holding # then the front one is missing
			if k in ["burger","cheese","nuggets"]:
				thing(k,HOME[k]+Vector2(x-11,-5),Color(0.8,0.75,0.75))
				if not gone: thing(k,HOME[k]+Vector2(x+7,1))
			elif k=="yogurt":
				for i in 3 if gone else 4: thing(k,HOME[k]+Vector2(x-18+12*i,0))
			elif k=="sauce":
				for i in 3 if gone else 4: thing(k,HOME[k]+Vector2(x-13+26*(i%2),-9+16*(i/2)))
			elif not gone: thing(k,HOME[k]+Vector2(x,0))
		for i in 4:
			var at = HOME["toy%d" % i]
			say(UNDER if i==0 else str(i),Rect2((at.x-16+x)*2,384+(at.y+19)*2,64,30),18 if i==0 else 26,PINK if i==0 else INK,1,"c",i>0,round_font())
	elif station=="cold":
		for k in DRINKS:
			for i in 6:
				if i==4 and k==holding: continue
				var s = size_of(k)
				thing(k,Vector2(DRINKS[k]+x+(i%3-1)*22,(55 if i<3 else 105)-s.y/2))

func props(x):
	g.draw_set_transform(Vector2.ZERO)
	match scene:
		"fold": at_mat(x)
		"pack": at_table(x)
		"cold","counter":
			meal(SET+place+Vector2(x,0))
			if scene=="cold" and holding!="" and held: thing(holding,item)

func at_mat(x):
	var at = FOLD+Vector2(x,0)
	if step=="flat":
		if held: pic("r_happy_tube0",roundf(item.x)-68,roundf(item.y)-60)
	elif step=="open":
		var k = 0 if pull<0.15 else 1 if pull<0.4 else 2 if pull<0.7 else 3
		if pull<1:
			pic("r_happy_tube%d" % k,at.x,at.y)
		else:
			pic("r_happy_back",at.x,at.y)
			pic("r_happy_front",at.x,at.y)
	else:
		pic("r_happy_in%d" % (2 if flat else 1 if pressed>0.25 else 0),INSIDE.x+x,INSIDE.y)

func at_table(x):
	var at = PACK+Vector2(x+roundf(place.x),0)
	if shut:
		pic("r_happy_ear_l"+("_in" if tucked[0] else ""),at.x-10,at.y+34)
		pic("r_happy_ear_r"+("_in" if tucked[1] else ""),at.x+77,at.y+34)
		pic("r_happy_shut",at.x,at.y)
		return
	pic("r_happy_back",at.x,at.y)
	for k in PLACE:
		if k in inside: thing(k,at+PLACE[k])
	pic("r_happy_front",at.x,at.y)
	if holding!="" and held: thing(holding,item)

func meal(at):
	at = at.round()
	pic("r_happy_small",at.x-23,at.y-52)
	if drink:
		var s = size_of(now().drink)
		pic("r_happy_"+now().drink,at.x+34-roundf(s.x/2),at.y-s.y)

func carried(at): meal(at+Vector2(-10,8))

func ticket():
	var list = needs()+[now().drink]
	var high = 180.0/list.size()
	for i in list.size():
		var k = list[i]
		var toy = k.begins_with("toy")
		var y = 100+high*(i+0.5)
		var done_ = phase!="ask" and (k in inside or k==now().drink and drink)
		var t = g.picture("r_happy_"+k)
		if k=="toy0": # which toy that is, the player has to know
			say("?",Rect2(293,y-15,32,30),26,PINK,1,"c",true,round_font())
		else:
			var s = t.get_size()*minf(0.5,(high-1)/t.get_height())
			g.draw_texture_rect(t,Rect2((Vector2(309,y)-s/2).round(),s),false)
		say(TOYS[now().toy] if toy else NAMES[k],Rect2(334,y-15,138,30),20,PINK if done_ else INK,1,"l")
		g.draw_circle(Vector2(488,y),7,PINK if done_ else Color("d8d8de"))

# --- test ----------------------------------------------------------------------------------------------------
func way_(points,lift=true):
	g.press(points[0]*2+Vector2(0,384))
	for i in range(1,points.size()):
		for k in 6: g.move_pointer(points[i-1].lerp(points[i],(k+1)/6.0)*2+Vector2(0,384))
	if lift: g.release(points[-1]*2+Vector2(0,384))

func wait(s):
	for i in ceili(s*60): g._process(1/60.0)

func put(k): way_([HOME[k],PACK+Vector2(46,46)])

func make(until=""):
	# Plays one meal, from the order to the step named, without a mistake.
	var mid = PACK+Vector2(46,56)
	var play = {"flat":func(): way_([STACK,MAT]),"open":func(): way_([FOLD+Vector2(130,90),FOLD+Vector2(70,90)]); wait(0.4),
		"bottom":func(): way_([MAT,MAT],false); wait(1.4); g.release(MAT*2+Vector2(0,384)),
		"pack":func(): for k in needs(): put(k),
		"sides":func(): way_([PACK+Vector2(0,48),PACK+Vector2(20,54)]); way_([PACK+Vector2(92,48),PACK+Vector2(72,54)]),"handles":func(): way_([mid,mid-Vector2(0,30)]); wait(0.4),
		"go":func(): way_([mid,Vector2(245,130)]),"drink":func(): way_([drink_at(now().drink),SET+Vector2(34,-22)]),
		"out":func(): way_([SET-Vector2(0,20),Vector2(245,150)]),"serve":func(): way_([SET+place-Vector2(0,20),TRAY-Vector2(0,20)])}
	for i in 30:
		if phase!="work" or step==until: return
		var was = [phase,step]
		play[step].call()
		wait(0.35)
		if was==[phase,step]:
			print("stuck at ",step," ",now()," ",inside)
			return

func run(late=false):
	g.go("happy")
	wait(0.3)
	for i in cards().size():
		wait(0.3)
		g.tap(423,667)
	for k in ORDERS:
		assert(phase=="ask" and n==k)
		wait(0.5)
		g.tap(256,600)
		assert(phase=="work" and step=="flat")
		if late and k==2: wait(5.1)
		make()
		assert(phase=="thanks" and shut and tucked==[true,true] and drink and waiting().is_empty())
		wait(0.2)
		if phase=="thanks" and time>0.4: g.tap(256,600)
	assert(g.state=="finish")

func start_at(o,until):
	g.go("happy")
	g.age = 1
	n = 1
	orders[1] = o
	phase = "ask"
	advance()
	slide = 0
	make(until)
	return step==until and g.faults==0

func test():
	g.activity = "happy"
	run()
	assert(g.final_score()==100)
	run(true)
	assert(g.final_score()==100-HELP)
	for main_ in ["burger","cheese","nuggets"]: # every order can be made without a mistake
		for toy in 4:
			for d in DRINKS:
				assert(start_at({"main":main_,"side":"apple" if toy%2 else "yogurt","drink":d,"toy":toy,"ask":0},"serve"))
				make()
				assert(phase=="thanks" and clean and g.faults==0)
	for i in 30: # what is dealt: one with nuggets, one for a small child
		var o = deal()
		assert(o.size()==ORDERS and o[0].toy==1 and o.filter(func(q): return q.toy==0).size()==1 and o.filter(func(q): return q.main=="nuggets").size()==1)
	var small = {"main":"cheese","side":"yogurt","drink":"juice","toy":0,"ask":2}
	assert(start_at(small,"open"))
	way_([FOLD+Vector2(130,90),FOLD+Vector2(110,90)]) # not far enough: it falls flat again, free
	assert(step=="open" and pull==0 and g.faults==0)
	make("bottom")
	way_([MAT,MAT],false)
	wait(0.3)
	g.release(MAT*2+Vector2(0,384)) # let go too early
	assert(step=="bottom" and not flat and g.faults==3)
	make("pack")
	put("fries") # any order will do
	assert(inside==["fries"] and g.faults==3)
	put("burger") # not ordered
	assert(g.faults==8)
	put("toy2") # not for a child of two
	assert(g.faults==13 and inside==["fries"])
	put("cheese")
	put("cheese") # one is enough: nothing happens
	assert(inside==["fries","cheese"] and g.faults==13)
	way_([PACK+Vector2(8,50),PACK+Vector2(46,50)]) # closing it half empty
	assert(step=="pack" and g.faults==18)
	put("toy0")
	put("yogurt")
	assert(step=="handles" and g.faults==18)
	make("sides")
	way_([PACK+Vector2(0,48),PACK+Vector2(20,54)])
	way_([PACK+Vector2(46,80),PACK+Vector2(90,80)]) # away with one side still open
	assert(step=="sides" and shut and tucked==[true,false] and g.faults==22)
	make("drink")
	way_([drink_at("milk"),SET+Vector2(34,-22)])
	assert(step=="drink" and not drink and g.faults==27)
	make()
	assert(phase=="thanks" and not clean)
	n = 0 # mistakes are free for the first customer
	phase = "ask"
	advance()
	slide = 0
	g.faults = 0
	make("pack")
	put("cheese")
	assert(g.faults==0 and inside.is_empty())
	return true
