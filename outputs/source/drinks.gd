extends "res://shift.gd"
# Drinks & Coffee in Modern. What is fact and what is ours: work/b31/drinks/RESEARCH.md and NOTES.md.
# From the research: ice up to the line printed on the cup; buttons on the lid tell the drinks apart; coffee is brewed at 195 to 205 °F
# in about four minutes and thrown away after 30; cream and sugar go into the cup before the coffee; a double double is two of each.
# Ours: the gestures, the points, how high the foam rises, and a clock that runs faster while coffee is brewing.
const TALL = [[32,39,46],[30,37,43]] # cold and hot cups, S M L, and their width at the top
const WIDE = [[26,30,34],[24,28,32]]
const RACK = [[26,66,110],[24,64,108]] # the cup holders
const LETTERS = ["S","M","L"]
const MAT = Vector2(80,114) # where a cup stands: beside the ice, in the drinks machine, under cream and sugar, beside the pots, on the table
const NOZZLE = Vector2(128,110)
const MIX = Vector2(42,113)
const POUR = Vector2(118,114)
const DESK = Vector2(66,160)
const BIN = Rect2(132,28,122,92)
const ICE = {"ice":[0.45,0.39,0.55],"light":[0.22,0.13,0.32],"none":[0.0,0.0,0.03]} # aim, least, most
const ICES = {"ice":"With ice","light":"Light ice","none":"No ice"}
const LINE = 0.86 # full
const LOW = 0.78
const HIGH = 0.97
const FLOW = 0.3
const KINDS = ["cola","diet","root","sprite","tea","fruit"]
const DRINKS = {"cola":["Coca-Cola","COLA",0.55,"4a1c10","e02020"],"diet":["Diet Coke","DIET",0.85,"4a1c10","b8bcc8"],"root":["Root Beer","OTHER",0.7,"5c2c10","8c5228"],
	"sprite":["Sprite","OTHER",0.4,"d8f0e4","30a850"],"tea":["Iced Tea","TEA",0.06,"b8641c","e0a020"],"fruit":["Fruitopia","OTHER",0.05,"f0506c","e050a0"]} # name, button on the lid, foam, colour, colour of its key
const BUTTONS = ["COLA","DIET","TEA","OTHER"]
const LID = Vector2(184,112) # the lid seen from above
const COFFEES = {"black":["Black Coffee",0,0],"regular":["Regular Coffee",1,1],"double":["Double Double",2,2],"triple":["Triple Triple",3,3]}
const RECIPE = "%d cream, %d sugar"
const CREAM = Rect2(8,26,34,26)
const SUGAR = Rect2(44,26,34,26)
const POTS = [188,231]
const STICKS = Vector2(152,98)
const STROKES = 6 # to stir
const BREWER = [Vector2(140,110),Vector2(224,112)] # the two warmers of the brewing station
const BASKET = Vector2(140,66) # its middle while it is pulled out
const KEY = Rect2(146,8,34,24)
const FILTERS = Vector2(44,164)
const PACKS = [Vector2(127,163),Vector2(210,163)] # coffee, decaf
const FOUR = 240.0 # seconds to brew
const HALF_HOUR = 1800.0
const CARRIER = Vector2(188,172)
const CARDS = [["Customer's Expectations","Cold, with the right ice","The right drink in each cup","Fresh, hot coffee"],
	["Cold Drinks","Ice up to the line","Press the button on the lid","Let the foam settle"],
	["Cream and Sugar","Double Double: 2 of each","Triple Triple: 3 of each","Regular: 1 of each"]]
const ASKS = {"lesson":"A Coke and a double double, please!","two":"Two cold drinks, please!","mixed":"A cold drink and a coffee, please!","three":"A cold drink and two coffees, please!"}
const TELL = {"old":"This pot is over 30 minutes old. Pour it into the sink","filter":"Put a fresh filter into the basket","grounds":"Now the bag of coffee","push":"Swipe up to push the basket in","key":"Tap BREW",
	"cup":"Take the right size of cup","ice":"Hold the scoop over the cup until the ice is at the line","go":"Good. Slide the cup to the right","soda":"Tap the drink to pour. Tap again before it foams over","foam":"Let the foam settle...","more":"Now top it up to the line",
	"lid":"Put the clear lid on","hotlid":"Put the coffee lid on","button":"Press the button for this drink","rack":"Put the cup into the carrier","straw":"Add a straw for each cold drink",
	"cream":"Tap CREAM","sugar":"Tap SUGAR","across":"Slide the cup to the coffee","wait":"The coffee is almost ready","pour":"Hold a pot over the cup. Further left pours faster","stir":"Take a stick and stir from side to side",
	"carry":"Slide the carrier to the counter","serve":"Put it on the tray"}
const LIGHT = "Light ice: stop halfway to the line"
const BARE = "No ice! Slide the cup to the right"
const OOPS = ["That coffee is still fresh","The filter goes in first","That one is decaf","Check the size on the order","Too much ice","Check the ice on the order","Check the order","It foamed over! Stop sooner",
	"That is the wrong lid","That is the wrong button","That is one too many","This pot is over 30 minutes old","Too full!"]
const TALK = ["A little more","Fresh coffee is ready!","The coffee can brew while you make the cold drink"]
const BREWING = "Coffee ready in   %s"
var cur = 0 # which drink of the order
var cup = Vector2.ZERO
var tool = "" # what the finger holds
var flowing = false # a drink runs into the cup
var since = 0.0 # when the finger went down on a key
var adding = "" # cream or sugar
var pots = [] # seconds they are still good, for both warmers
var fresh = -1 # the one that was brewed for this customer
var brewing = 0.0
var pot = 0 # which one is in the hand
var tilt = 0.0
var side_ = 1
var straws = 0
var place = Vector2.ZERO # of the carrier

func cold(size,kind_,ice): return {"hot":0,"size":size,"kind":kind_,"ice":ice,"cubes":0.0,"level":0.0,"foam":0.0,"lid":false,"button":""}
func warm(size,kind_): return {"hot":1,"size":size,"kind":kind_,"cream":0,"sugar":0,"level":0.0,"foam":0.0,"stir":0.0,"lid":false}
func size_(): return randi()%3

func deal():
	var ices = ["light","none"]
	ices.shuffle()
	var two = [cold(size_(),"cola","ice"),cold(size_(),"diet",ices[0])]
	two.shuffle()
	var first = {"ask":"two","drinks":two,"brew":false,"pots":[0.0,0.0]}
	var hots = COFFEES.keys()
	hots.shuffle()
	var late = randf()<0.5 # the coffee comes last, and has to be brewed again
	var list = [cold(size_(),KINDS.slice(2).pick_random(),["ice",ices[1]].pick_random()),warm(size_(),hots[0])]
	if not late: list.append(warm(size_(),hots[1]))
	var good_ = 60.0*randi_range(9,19)
	var pair = [0.0,good_]
	pair.shuffle()
	var other = {"ask":"mixed" if late else "three","drinks":list,"brew":late,"pots":pair}
	var one = {"ask":"lesson","drinks":[cold(1,"cola","ice"),warm(1,"double")],"brew":true,"pots":[0.0,240.0]}
	return [one,first,other] if late else [one,other,first]

func title(): return "Drinks & Coffee"
func icon(at): g.draw_texture(g.picture("r_icon_drinks"),at)
func cards(): return CARDS
func ask(): return ASKS[now().ask]
func d(): return now().drinks[mini(cur,now().drinks.size()-1)]
func colds(): return now().drinks.filter(func(q): return q.hot==0).size()

func words():
	var all = [title(),RECIPE,LIGHT,BARE,BREWING,"BREW","CREAM","SUGAR"]+ICES.values()+BUTTONS+ASKS.values()+TELL.values()+OOPS+TALK+LETTERS
	for k in DRINKS: all.append(DRINKS[k][0])
	for k in COFFEES: all.append(COFFEES[k][0])
	for c in CARDS: all.append_array(c)
	return all

func good():
	super()
	g.ttl = 0 # an old remark does not stay into the next step

func begin():
	cur = 0
	straws = 0
	tool = ""
	flowing = false
	adding = ""
	tilt = 0
	brewing = 0
	fresh = -1
	pots = now().pots.duplicate()
	for q in now().drinks: # as new
		q.level = 0.0
		q.foam = 0.0
		q.lid = false
		if q.hot: q.merge({"cream":0,"sugar":0,"stir":0.0},true)
		else: q.merge({"cubes":0.0,"button":""},true)
	scene = ""
	if now().brew:
		scene = "brew"
		to("old")
	else:
		next_drink(1)

func next_drink(way_):
	var station = "coffee" if d().hot else "ice"
	if scene=="": scene = station
	to("cup",station,way_)

# --- touches -------------------------------------------------------------------------------------------------
func near(at,x,y): return absf(pos.x-at.x)<=x and absf(pos.y-at.y)<=y
func tall(q): return TALL[q.hot][q.size]

func hold(at,what=""):
	held = true
	tool = what
	grip = at-pos
	item = at
	g.bell(99)

func grab():
	# The cup itself, with some room around it.
	if near(cup-Vector2(0,tall(d())/2),26,tall(d())/2+10):
		hold(cup,"cup")
		return true
	return false

func ice_ok(): return d().cubes>=ICE[d().ice][1] and d().cubes<=ICE[d().ice][2]
func cream_ok(): return d().cream==COFFEES[d().kind][1] and d().sugar==COFFEES[d().kind][2]
func key(i): return Rect2(46+55*(i%3),4+23*(i/3),54,21)
func lid_button(i): return LID+Vector2(-20 if i%2==0 else 20,-15 if i<2 else 15)

func touch(p):
	match step:
		"old":
			for i in 2:
				if near(BREWER[i]-Vector2(0,22),26,30):
					if pots[i]>0:
						slip(5,OOPS[0])
					else:
						pot = i
						hold(BREWER[i],"pot")
					return
		"filter","grounds":
			for i in 2:
				if near(PACKS[i],38,28):
					if step=="filter": slip(4,OOPS[1])
					elif i==1: slip(5,OOPS[2])
					else: hold(p,"pack")
					return
			if step=="filter" and near(FILTERS,40,30): hold(p,"filter")
		"push":
			if near(BASKET,52,32): hold(p,"basket")
		"key":
			if KEY.grow(5).has_point(p):
				g.bell(0x0f)
				g.bell(0x31,8)
				good()
				brewing = FOUR
				next_drink(1)
				g.message(TALK[2])
				return
		"cup":
			for i in 3:
				if near(Vector2(RACK[d().hot][i],160),20,32):
					if i!=d().size:
						slip(5,OOPS[3])
					else:
						hold(p+Vector2(0,20),"cup")
					return
		"ice":
			if BIN.has_point(p): hold(p,"scoop")
			else: grab()
		"soda":
			if flowing:
				stop()
				return
			for i in 6:
				if key(i).grow(1).has_point(p):
					if KINDS[i]!=d().kind:
						slip(5,OOPS[6])
					else:
						flowing = true
						held = true
						tool = "key"
						since = time
						g.bell(100)
					return
		"away","out": grab()
		"lid":
			for i in 2:
				if near(Vector2(42+76*i,28),36,28):
					if i!=d().hot: slip(4,OOPS[8])
					else: hold(p,"lid")
					return
		"button":
			for i in 4:
				if near(lid_button(i),19,14):
					if BUTTONS[i]!=DRINKS[d().kind][1]:
						slip(3,OOPS[9])
					else:
						d().button = BUTTONS[i]
						g.bell(0x0f)
						animate(0.6,func():
							good()
							to("rack"))
					return
		"rack": grab()
		"straw":
			if p.x>156 and p.y<58: hold(p,"straw")
		"mix":
			for k in ["cream","sugar"]:
				if (CREAM if k=="cream" else SUGAR).grow(1).has_point(p):
					if d()[k]>=COFFEES[d().kind][1 if k=="cream" else 2]:
						slip(4,OOPS[10])
					else:
						adding = k
						g.bell(104 if k=="cream" else 101)
						animate(0.45,func():
							d()[k] += 1
							adding = "")
					return
			grab()
		"pour":
			for i in 2:
				if near(Vector2(POTS[i],92),22,28):
					if pots[i]<=0:
						slip(5,OOPS[11])
					else:
						pot = i
						tilt = 0
						hold(p,"pot")
					return
		"stir":
			if near(STICKS,14,26) or near(cup-Vector2(0,24),24,38):
				hold(p,"stick")
				grip = Vector2.ZERO
				up_ = 1
				turn = p.x
		"carry": 
			if near(place-Vector2(0,22),64,42): hold(place,"carrier")
		"serve":
			if near(place-Vector2(0,22),64,42): hold(place,"carrier")
	if not held and busy<=0:
		quiet += 1.0

var up_ = 1 # which way the stick goes
var turn = 0.0

func drag():
	match step:
		"old":
			follow()
			if item.x<86 and item.y<150:
				held = false
				g.bell(0x44)
				g.bell(0x44,18)
				animate(0.9,func():
					pots = [0.0,maxf(pots[0],pots[1])] # the empty one goes under the basket
					good()
					to("filter"))
		"filter","grounds":
			follow()
			if near(BASKET,46,34):
				held = false
				if step=="filter":
					g.bell(0x59)
					good()
					to("grounds")
				else:
					g.bell(101)
					g.bell(101,8)
					animate(0.6,func():
						good()
						to("push"))
		"push":
			if pos.y-(item.y-grip.y)<-12:
				g.bell(0x6d)
				good()
				to("key")
		"cup":
			follow()
			var spot = MIX if d().hot else MAT
			if absf(item.x-spot.x)<34 and item.y<140:
				cup = spot
				g.bell(105)
				good()
				to("mix" if d().hot else "ice")
		"ice":
			if tool=="scoop":
				item = pos
				return
			follow(MAT.y)
			cup = Vector2(maxf(item.x,60),MAT.y)
			if out(true):
				cup = MAT
				if not ice_ok():
					held = false
					slip(4,OOPS[5])
					return
				cup = NOZZLE
				good()
				to("soda","soda",1)
		"away","out":
			follow(cup.y)
			cup.x = maxf(item.x,(NOZZLE.x if step=="away" else POUR.x)-20)
			if out(true):
				cup = DESK
				to("lid","table",1)
		"lid":
			follow()
			if near(cup-Vector2(0,tall(d())),26,24):
				d().lid = true
				g.bell(0x6b)
				good()
				to("rack" if d().hot else "button")
		"rack":
			follow()
			cup = item
			if item.x>130 and item.y>112:
				held = false
				g.bell(105)
				good()
				cur += 1
				if cur<now().drinks.size(): next_drink(-1)
				elif colds()>0: to("straw")
				else: to("carry")
				place = CARRIER
		"straw":
			follow()
			if pos.x>126 and pos.y>112:
				held = false
				straws += 1
				quiet = 0
				g.bell(0x59)
				if straws>=colds():
					good()
					to("carry")
		"mix":
			follow(MIX.y)
			cup = Vector2(clampf(item.x,30,POUR.x),MIX.y)
			if item.x>POUR.x-22:
				if not cream_ok():
					held = false
					cup = MIX
					slip(4,OOPS[6])
					return
				cup = POUR
				d().level = 0.035*(d().cream+d().sugar)
				g.bell(105)
				good()
				to("wait" if brewing>0 else "pour")
		"pour":
			item = pos
			tilt = clampf((POUR.x+50-pos.x)/42,0,1) if pos.y<130 else 0.0
		"stir":
			item = pos
			if near(cup-Vector2(0,28),30,44):
				if (pos.x-turn)*up_>5:
					up_ = -up_
					turn = pos.x
					d().stir = minf(1,d().stir+1.0/STROKES)
					quiet = 0
					g.bell(0x58 if up_>0 else 0x59)
					if d().stir>0.99:
						d().stir = 1.0
						good()
						to("out")
				elif (pos.x-turn)*up_<0:
					turn = pos.x
		"carry":
			follow(CARRIER.y)
			place = Vector2(maxf(item.x,CARRIER.x-10),CARRIER.y)
			if out(true):
				place = Vector2(186,166)
				to("serve","counter",1)
		"serve":
			follow()
			place = item
			if absf(place.x-TRAY.x)<34 and absf(place.y-TRAY.y)<34:
				g.bell(106)
				serve()

func let_go():
	match step:
		"ice":
			if tool=="cup": cup = MAT
			elif d().cubes>0 and not ice_ok(): g.message(TALK[0])
		"soda":
			if flowing and time-since>0.35: stop() # held down instead of tapped
		"away": cup = NOZZLE
		"out": cup = POUR
		"rack": cup = DESK
		"mix": cup = MIX
		"carry": place = CARRIER
		"serve": place = Vector2(186,166)
		"pour":
			tilt = 0
			g.hush()
			if d().level>=LOW: poured()
			elif d().level>0.3: g.message(TALK[0])
	tool = ""

func stop():
	flowing = false
	held = false
	g.hush()
	if d().level>=LOW:
		good()
		to("away")

func poured():
	good()
	to("stir" if d().cream+d().sugar>0 else "out")

func process(dt):
	super(dt)
	if phase!="work": return
	for q in now().drinks:
		if not flowing: q.foam = maxf(0,q.foam-dt*0.25)
	for i in 2:
		if pots[i]>0: pots[i] = maxf(1,pots[i]-dt)
	if brewing>0: # the clock runs 16 times as fast, or faster if somebody waits for it
		brewing -= dt*(90 if step=="wait" else 16)
		if brewing<=0:
			brewing = 0
			pots[0] = HALF_HOUR
			fresh = 0
			g.bell(0x11)
			if step=="wait":
				good()
				to("pour")
			g.message(TALK[1])

func working(dt):
	var q = d()
	if step=="ice" and held and tool=="scoop":
		if over_cup():
			var before = q.cubes
			q.cubes += dt*0.28
			if int(before*22)!=int(q.cubes*22): g.bell(101)
			if q.cubes>ICE[q.ice][2]:
				held = false
				tool = ""
				slip(4,OOPS[5] if q.ice=="none" else OOPS[4])
				q.cubes = ICE[q.ice][0] # the trainer takes out the rest
		return true
	if step=="soda":
		if flowing:
			q.level += dt*FLOW
			q.foam += dt*FLOW*DRINKS[q.kind][2]
			if q.level+q.foam>1.04 or q.level>HIGH:
				flowing = false
				held = false
				g.hush()
				slip(4,OOPS[7] if q.foam>0.1 else OOPS[12])
				q.level = minf(q.level,LINE)
				q.foam = minf(q.foam,0.14)
				if q.level>=LOW: to("away")
			return true
		return q.foam>0.1
	if step=="pour" and held:
		if tilt>0.1:
			var before = q.level
			q.level += dt*0.5*tilt
			if int(before*8)!=int(q.level*8): g.bell(0x44)
			if q.level>HIGH:
				held = false
				tool = ""
				tilt = 0
				g.hush()
				slip(4,OOPS[12])
				q.level = LINE
				to("stir" if q.cream+q.sugar>0 else "out")
		return true
	return step=="wait" or held and step!="stir"

func over_cup(): return absf(pos.x-MAT.x)<24 and pos.y<MAT.y-tall(d())+14

func hinting(): return lesson() or quiet>g.HINT_AFTER

func help():
	match step:
		"ice":
			if ice_ok(): return BARE if d().ice=="none" else TELL.go
			return LIGHT if d().ice=="light" else TELL.ice
		"soda":
			if not flowing and d().foam>0.1: return TELL.foam
			return TELL.more if not flowing and d().level>0.3 else TELL.soda
		"away","out": return TELL.go
		"lid": return TELL.hotlid if d().hot else TELL.lid
		"mix": return TELL.across if cream_ok() else TELL.cream if d().cream<COFFEES[d().kind][1] else TELL.sugar
	return TELL[step]

func goal():
	var first = fmod(time,3)<1.5
	var f = fmod(time,1.5)/1.5
	var body = cup-Vector2(0,tall(d())/2)
	match step:
		"old":
			var i = 0 if pots[0]<=0 else 1
			return BREWER[i]-Vector2(0,22) if first else Vector2(42,100)
		"filter": return FILTERS if first else BASKET
		"grounds": return PACKS[0] if first else BASKET
		"push": return BASKET-Vector2(0,24*f)
		"key": return KEY.get_center()
		"cup": return Vector2(RACK[d().hot][d().size],158) if first else (MIX if d().hot else MAT)-Vector2(0,20)
		"ice":
			if ice_ok(): return body
			return BIN.get_center() if first else MAT-Vector2(0,tall(d())+6)
		"soda": return null if not flowing and d().foam>0.1 else key(KINDS.find(d().kind)).get_center()
		"away","out": return body
		"lid": return Vector2(42+76*d().hot,28) if first else cup-Vector2(0,tall(d()))
		"button": return lid_button(BUTTONS.find(DRINKS[d().kind][1]))
		"rack": return body if first else CARRIER-Vector2(0,24)
		"straw": return Vector2(204,28) if first else CARRIER-Vector2(0,24)
		"mix": return body if cream_ok() else CREAM.get_center() if d().cream<COFFEES[d().kind][1] else SUGAR.get_center()
		"pour": return Vector2(POTS[0 if pots[0]>0 else 1],92) if first else Vector2(POUR.x+18,70)
		"stir": return STICKS if first else cup-Vector2(10*sin(f*TAU),24)
		"carry": return place-Vector2(0,20)
		"serve": return place-Vector2(0,20) if first else TRAY
	return null

func clock_(s): return "%d:%02d" % [int(ceilf(s))/60,int(ceilf(s))%60]
func status(): return g.filled(BREWING,[clock_(brewing)]) if brewing>0 else ""

# --- drawing -------------------------------------------------------------------------------------------------
func mid(name,at,tint=Color.WHITE):
	var t = g.picture(name)
	g.draw_texture(t,(at*2+Vector2(0,384)-t.get_size()/2).round(),tint)

func ground(station,x): g.draw_texture(g.picture("r_drinks_"+station),Vector2(x*2,384))

func half_(q,row,k): # half the width of a cup, row pixels above its foot
	var w = WIDE[q.hot][q.size]*k
	return w*0.36+w*0.14*row/(tall(q)*k)

func cup_at(at,q,k=1.0):
	var x = roundf(at.x)
	var y = roundf(at.y)
	var h = int(tall(q)*k)
	for row in h:
		var w = roundf(half_(q,row,k))
		dot(x-w,y-1-row,w*2,1,Color("f2f2ec",0.82))
	var top = int(q.level*(h-3))
	var dark = Color("3a1c0a")
	var base = Color(DRINKS[q.kind][3]) if not q.hot else dark
	if q.hot:
		var mixed = dark.lerp(Color("e8c8a0"),0.22*q.cream)
		if q.level<=0: # cream and sugar alone
			top = int(0.035*(q.cream+q.sugar)*(h-3))+(1 if q.cream+q.sugar>0 else 0)
			base = Color("fff6dc") if q.cream>0 else Color("ffffff")
		else: base = dark.lerp(mixed,q.stir)
		for row in range(1,top+1):
			var w = roundf(half_(q,row,k))-1
			var c = base
			if q.level>0 and q.cream>0 and q.stir<1: # not mixed yet: lighter at the bottom, in streaks
				c = base.lerp(Color("e8c8a0"),(1-q.stir)*clampf(0.8-row/float(h)*1.6+0.25*sin(row*1.7),0,0.8))
			dot(x-w,y-1-row,w*2,1,c)
			dot(x+w-3,y-1-row,3,1,c.darkened(0.12))
	else:
		for row in range(1,top+1):
			var w = roundf(half_(q,row,k))-1
			dot(x-w,y-1-row,w*2,1,base)
			dot(x+w-3,y-1-row,3,1,base.darkened(0.15))
		var noise = RandomNumberGenerator.new()
		noise.seed = 11
		var ice_top = int(q.cubes*(h-3))
		var lift = maxi(0,top-ice_top) if ice_top>0 else 0
		var s = maxi(2,int(5*k))
		for i in int(ice_top/float(s)+0.6)*5: # cubes, which float up with the drink
			var row = (i/5)*s+noise.randi_range(0,1)
			var w = half_(q,row+lift,k)-s-1
			var cx = x-w+w*2*((i%5)/4.0)-s/2.0
			dot(cx,y-1-row-lift-s,s,s,Color("6fa8cc",0.55 if top>row+lift else 0.95))
			dot(cx,y-1-row-lift-s,s-1,s-1,Color("d4ecfa",0.5 if top>row+lift else 1.0))
		var foam = int(q.foam*(h-3))
		for row in range(top+1,mini(top+foam+1,h+3)):
			var w = roundf(half_(q,mini(row,h),k))-1
			dot(x-w,y-1-row,w*2,1,base.lerp(Color("fff4e0"),0.75 if (row+int(x))%3 else 0.6))
		if top>6 and DRINKS[q.kind][2]>0.2 and not q.lid: # bubbles
			for i in 5:
				var f = fmod(clock*0.7+i*0.23,1.0)
				dot(x-7+(i*5)%15,y-3-f*(top-4),1,1,Color(1,1,1,0.7))
	for row in h: # the sides
		var w = roundf(half_(q,row,k))+1
		dot(x-w,y-1-row,1,1,Color.BLACK)
		dot(x+w-1,y-1-row,1,1,Color.BLACK)
	var foot = roundf(half_(q,0,k))
	dot(x-foot,y-1,foot*2,1,Color.BLACK)
	for i in 4: # what is printed on it
		var row = int(h*0.24)-i
		var w = roundf(half_(q,row,k))
		dot(x-w,y-1-row,w*2,1,(Color("8c5228") if q.hot else Color("e02020")) if i<3 else Color("ffcb48"))
	if not q.hot and not q.lid: # the line for the ice
		var row = int(ICE.ice[0]*(h-3))
		var w = roundf(half_(q,row,k))
		dot(x-w,y-2-row,6*k,1,Color("e02020"))
		dot(x+w-6*k,y-2-row,6*k,1,Color("e02020"))
	dot(x-half_(q,h*0.8,k)+3,y-h*0.9,1,h*0.5,Color(1,1,1,0.8))
	var w = roundf(half_(q,h,k))+1
	dot(x-w-1,y-h-1,w*2+2,1,Color.BLACK)
	if q.lid: lid_at(Vector2(x,y-h),q,k)

func lid_at(at,q,k=1.0):
	var w = roundf(WIDE[q.hot][q.size]*k/2)+2
	dot(at.x-w,at.y-4,w*2,5,Color.BLACK)
	dot(at.x-w+1,at.y-3,w*2-2,3,Color("6b4430") if q.hot else Color("dcebf5"))
	dot(at.x-w+3,at.y-7 if q.hot else at.y-6,w*2-6,3 if q.hot else 2,Color.BLACK)
	dot(at.x-w+4,at.y-6 if q.hot else at.y-5,w*2-8,3 if q.hot else 2,Color("8c6048") if q.hot else Color("ffffff"))

func marks(at,q,share):
	# Dashes on both sides of the cup: up to here.
	var y = roundf(at.y)-2-int(share*(tall(q)-3))
	var w = WIDE[q.hot][q.size]/2.0+3
	for i in 3:
		dot(at.x-w-4*i-3,y,3,2,PINK)
		dot(at.x+w+4*i,y,3,2,PINK)

func digits(s,r,lit=true): say(s,Rect2(r.position*2+Vector2(0,384),r.size*2),24,Color("6cff5c") if lit else Color("ff5a4a"),1,"c",true,round_font())

func timer(left,r):
	# How long a pot is still good. Zero blinks in red.
	if left>0: digits(clock_(left),r)
	elif fmod(clock,0.8)<0.5: digits("0:00",r,false)

func props(x):
	g.draw_set_transform(Vector2.ZERO)
	var o = Vector2(roundf(x),0)
	match scene:
		"brew": at_brew(o)
		"ice": at_ice(o)
		"soda": at_soda(o)
		"coffee": at_coffee(o)
		"table": at_table(o)
		"counter": carrier(place+o)

func glass(kind_,at): pic("r_drinks_pot_"+kind_,at.x-22,at.y-45)

func at_brew(o):
	digits("200 °F" if fmod(clock,4)<2 else "93 °C",Rect2(o+Vector2(100,6),Vector2(42,15)))
	var k = KEY
	var lit = step=="key" and fmod(clock,0.8)<0.5
	g.box((k.position.x+o.x)*2,384+k.position.y*2,k.size.x*2,k.size.y*2,Color.BLACK)
	g.box((k.position.x+o.x)*2+3,384+k.position.y*2+3,k.size.x*2-6,k.size.y*2-6,Color("ff5060") if lit else Color("b01830"))
	say("BREW",Rect2((k.position.x+o.x)*2+4,384+k.position.y*2+4,k.size.x*2-8,k.size.y*2-8),20,Color.WHITE)
	pic("r_drinks_pack",PACKS[0].x-19+o.x,PACKS[0].y-13)
	pic("r_drinks_decaf",PACKS[1].x-19+o.x,PACKS[1].y-13)
	say("DECAF",Rect2((PACKS[1].x-30+o.x)*2,384+274,120,24),16,Color("ffd8a0"))
	if step=="old":
		for i in 2:
			var tipping = i==pot and pots[i]<=0
			if tipping and busy>0:
				pic("r_drinks_pour_%s%d" % ["full" if busy>0.45 else "low",3],44-30+o.x,56-30)
				dot(43+o.x,58,3,46,Color("3a1c0a"))
			elif not (tipping and held): glass("full" if pots[i]<=0 else "low",BREWER[i]+o)
		pic("r_drinks_basket",101+o.x,42)
		timer(pots[0],Rect2(o+Vector2(100,24),Vector2(42,14)))
		timer(pots[1],Rect2(o+Vector2(205,60),Vector2(39,14)))
		if held: glass("full",item)
		return
	glass("empty",BREWER[0]+o)
	glass("low",BREWER[1]+o)
	timer(pots[1],Rect2(o+Vector2(205,60),Vector2(39,14)))
	var pushed = step in ["key"] or scene!="brew" or slide>0 and step=="cup"
	var y = 42 if pushed else 60
	if not pushed and step!="filter": pic("r_drinks_filter",BASKET.x-29+o.x,y-7)
	if step=="push" or step=="grounds" and busy>0:
		for i in 5: dot(BASKET.x-22+4*i+o.x,y-4-i%2,24-4*i if i<3 else 12,4,Color("4a2410"))
	pic("r_drinks_basket",101+o.x,y)
	if step=="grounds" and busy>0:
		mid("r_drinks_pack",BASKET-Vector2(6,36)+o)
		for i in 14: dot(BASKET.x-14+(i*7)%20,BASKET.y-22+fmod(i*5+clock*60,18),2,2,Color("54300f"))
	if held and tool in ["filter","pack"]: mid("r_drinks_"+tool,item)

func at_ice(o):
	if step=="cup":
		if held: cup_at(item,d())
		elif hinting(): marks(MAT+o,d(),0)
	elif step!="soda": cup_at(cup+o,d())
	if step=="ice" and hinting() and not (held and tool=="cup") and d().ice!="none": marks(MAT+o,d(),ICE[d().ice][0])
	if step=="ice" and held and tool=="scoop":
		var at = pos-Vector2(0,6)
		if over_cup():
			at = Vector2(MAT.x+15,minf(pos.y,MAT.y-tall(d())-12))
			var from_ = at.y+4
			var to_ = MAT.y-3-d().cubes*(tall(d())-3)
			for i in 5:
				var f = fmod(clock*2.6+i*0.2,1.0)
				var c = Vector2(MAT.x-6+(i*5)%13,lerpf(from_,to_,f*f))
				dot(c.x,c.y,5,5,Color("86b4d4"))
				dot(c.x,c.y,4,4,Color("f0f9ff"))
		pic("r_drinks_scoop_full",at.x-14,at.y-14)
	else: pic("r_drinks_scoop",178+o.x,54)

func at_soda(o):
	for i in 6:
		var r = key(i)
		var on = flowing and KINDS[i]==d().kind
		var at = Vector2((r.position.x+o.x)*2,384+r.position.y*2)
		g.box(at.x,at.y,r.size.x*2-2,r.size.y*2-2,Color.BLACK)
		g.box(at.x+3,at.y+3,r.size.x*2-8,r.size.y*2-8,Color("fff0a0") if on else Color("fbfbfb"))
		g.draw_rect(Rect2(at+Vector2(6,6),Vector2(10,r.size.y*2-14)),Color(DRINKS[KINDS[i]][4]))
		say(DRINKS[KINDS[i]][0],Rect2(at+Vector2(18,4),Vector2(r.size.x*2-26,r.size.y*2-10)),17,INK)
	if not step in ["soda","away"]: return
	if flowing:
		var c = Color(DRINKS[d().kind][3])
		var end = cup.y-2-(d().level+d().foam)*(tall(d())-3)
		dot(cup.x-3,61,6,end-61,Color.BLACK)
		dot(cup.x-2,61,4,end-61,c)
		dot(cup.x-1+int(clock*20)%2,61,1,end-61,c.lightened(0.4))
	cup_at(cup+o,d())
	if step=="soda": marks(cup+o,d(),LINE)

func at_coffee(o):
	for k in [[CREAM,"CREAM","cream",Color("fff6dc")],[SUGAR,"SUGAR","sugar",Color("ffffff")]]:
		var r = k[0]
		var at = Vector2((r.position.x+o.x)*2,384+r.position.y*2)
		g.box(at.x,at.y,r.size.x*2,r.size.y*2,Color.BLACK)
		g.box(at.x+3,at.y+3,r.size.x*2-6,r.size.y*2-6,Color("fff0a0") if adding==k[2] else k[3])
		say(k[1],Rect2(at+Vector2(4,6),Vector2(r.size.x*2-8,24)),17,INK)
		if step=="mix":
			for i in d()[k[2]]: g.draw_circle(at+Vector2(r.size.x+(i-(d()[k[2]]-1)/2.0)*14,38),5,PINK)
	for i in 2:
		var r = Rect2(o+Vector2(POTS[i]-18,30),Vector2(36,17))
		if brewing>0 and i==0:
			digits(clock_(brewing),r)
			glass("empty",Vector2(POTS[0],111)+o)
			dot(POTS[0]-3+o.x,58,2,50,Color("3a1c0a"))
			dot(POTS[0]-14+o.x,107-12*(1-brewing/FOUR),25,2+12*(1-brewing/FOUR),Color("3a1c0a",0.9))
			continue
		timer(pots[i],r)
		if not (step=="pour" and held and pot==i): glass("full" if i==fresh else "low",Vector2(POTS[i],111)+o)
	if pots[0]>0 or pots[1]>0: # steam
		for i in 6:
			var f = fmod(clock*0.6+i*0.37,1.0)
			var from_ = POTS[0 if pots[0]>0 else 1]
			dot(o.x+from_-8+(i*7)%18+2*sin(f*8+i),66-f*8,2,2,Color(1,1,1,0.5*(1-f)))
	if step=="cup" or cup.x>240:
		if held: cup_at(item,d())
		return
	if adding!="":
		var end = cup.y-3
		if adding=="cream": dot(cup.x-5,69,3,end-69,Color("fff6dc"))
		else:
			for i in 10: dot(cup.x+3+(i%3),69+fmod(i*9+clock*90,end-69),1,2,Color.WHITE)
	if not step in ["mix","wait","pour","stir","out"]: return
	var stick = step=="stir" and held
	if stick: pic("r_drinks_stick",item.x-2,minf(item.y,cup.y-22)-26)
	cup_at(cup+o,d())
	if step in ["pour","wait"]: marks(cup+o,d(),LINE)
	if step=="pour" and held:
		var full = "full" if pot==fresh else "low"
		if pos.x<POUR.x+60 and pos.y<130:
			var lip = Vector2(cup.x+4,cup.y-tall(d())-10)
			pic("r_drinks_pour_%s%d" % [full,clampi(int(tilt*4),0,3)],lip.x-30,lip.y-30)
			if tilt>0.1:
				var w = 1+int(tilt*3)
				dot(lip.x-w/2,lip.y+1,w,cup.y-2-d().level*(tall(d())-3)-lip.y,Color("3a1c0a"))
		else: glass(full,pos+Vector2(0,22))

func at_table(o):
	if not step in ["lid","button","rack","straw","carry"]:
		carrier(CARRIER+o)
		return
	carrier((place if step=="carry" else CARRIER)+o)
	if cur<now().drinks.size(): cup_at(cup+o,d())
	if held and tool=="lid": lid_at(item,d())
	if held and tool=="straw": mid("r_drinks_straw",item)
	if step=="button":
		pic("r_drinks_lid",LID.x-47+o.x,LID.y-47)
		for i in 4:
			var c = (lid_button(i)+o)*2+Vector2(0,384)
			var on = d().button==BUTTONS[i]
			g.box(c.x-37,c.y-22,74,44,Color("4a6478"))
			g.box(c.x-34,c.y-19 if not on else c.y-14,68,38 if not on else 28,Color("ff9cc4") if on else Color.WHITE)
			say(BUTTONS[i],Rect2(c-Vector2(33,18),Vector2(66,36)),18,INK)

func carrier(at):
	# The carton carrier with the drinks that are done.
	pic("r_drinks_back",roundf(at.x)-56,at.y-24)
	for i in mini(cur,now().drinks.size()): cup_at(at+Vector2(-35+35*i,-4),now().drinks[i],0.9)
	for i in straws:
		dot(at.x-20+35*i,at.y-46,5,40,Color("70707c"))
		dot(at.x-19+35*i,at.y-45,3,38,Color("fdfdfd"))
		dot(at.x-18+35*i,at.y-42,1,34,Color("f0a0a8"))
	pic("r_drinks_front",roundf(at.x)-56,at.y-19)

func carried(at): carrier(at+Vector2(0,8))

func ticket():
	var list = now().drinks
	var pitch = 62 if list.size()>2 else 84
	for i in list.size():
		var q = list[i]
		var y = 97+(186-pitch*list.size())/2+pitch*i
		var done_ = i<cur
		if i==cur and phase=="work" and not step in ["old","filter","grounds","push","key"]:
			g.draw_rect(Rect2(286,y+1,218,pitch-3),Color("ffe4f0"))
		g.draw_texture(g.picture("r_drinks_mini_hot" if q.hot else "r_drinks_mini_cold"),Vector2(290,y+pitch/2-22),Color(1,1,1,0.45 if done_ else 1.0))
		var c = Color("a0a0a8") if done_ else INK
		say(LETTERS[q.size],Rect2(324,y+4,30,pitch-10),30,c if done_ else PINK,1,"c",false,round_font())
		say(DRINKS[q.kind][0] if not q.hot else COFFEES[q.kind][0],Rect2(356,y+pitch/2-30,146,32),20,c,1,"l")
		if q.hot:
			if hinting() and not done_: say(g.filled(RECIPE,[COFFEES[q.kind][1],COFFEES[q.kind][2]]),Rect2(356,y+pitch/2,146,26),16,PINK,1,"l",true)
		else: say(ICES[q.ice],Rect2(356,y+pitch/2,146,26),17,c if q.ice=="ice" or done_ else PINK,1,"l")
		if done_: g.draw_polyline(PackedVector2Array([Vector2(476,y+pitch/2+10),Vector2(482,y+pitch/2+17),Vector2(495,y+pitch/2)]),Color("28a048"),4)

# --- test ----------------------------------------------------------------------------------------------------
func px(p): return p*2+Vector2(0,384)

func way_(points,lift=true):
	g.press(px(points[0]))
	for i in range(1,points.size()):
		for k in 6: g.move_pointer(px(points[i-1].lerp(points[i],(k+1)/6.0)))
	if lift: g.release(px(points[-1]))

func wait(s):
	for i in ceili(s*60): g._process(1/60.0)

func tap_(p): g.tap(px(p).x,px(p).y)

func until_(f):
	for i in 900:
		if f.call(): return
		g._process(1/60.0)
	assert(false,"waited too long")

func pour_soda():
	var at = key(KINDS.find(d().kind)).get_center()
	var q = d()
	tap_(at)
	until_(func(): return q.level>=LINE or q.level+q.foam>0.95)
	tap_(at)
	if step=="soda": until_(func(): return q.foam<0.08)

func scoop(to_):
	var q = d()
	way_([BIN.get_center(),MAT-Vector2(0,tall(q)+4)],false)
	until_(func(): return q.cubes>=to_ or not held)
	g.release(px(pos))

func pour_coffee(to_):
	var q = d()
	way_([Vector2(POTS[0 if pots[0]>0 else 1],92),Vector2(POUR.x+25,70)],false)
	until_(func(): return q.level>=to_ or not held)
	g.release(px(pos))

func body(): return cup-Vector2(0,tall(d())/2)

func one():
	# The next thing to do, without a mistake.
	match step:
		"old":
			way_([BREWER[0 if pots[0]<=0 else 1]-Vector2(0,20),Vector2(44,80)])
			wait(1)
		"filter": way_([FILTERS,BASKET])
		"grounds":
			way_([PACKS[0],BASKET])
			wait(0.7)
		"push": way_([BASKET,BASKET-Vector2(0,30)])
		"key": tap_(KEY.get_center())
		"cup": way_([Vector2(RACK[d().hot][d().size],160),(MIX if d().hot else MAT)-Vector2(0,20)])
		"ice":
			if ice_ok(): way_([body(),Vector2(246,90)])
			else: scoop(ICE[d().ice][0])
		"soda": pour_soda()
		"away","out": way_([body(),Vector2(246,90)])
		"lid": way_([Vector2(42+76*d().hot,28),cup-Vector2(0,tall(d()))])
		"button":
			tap_(lid_button(BUTTONS.find(DRINKS[d().kind][1])))
			wait(0.7)
		"rack": way_([body(),CARRIER-Vector2(0,20)])
		"straw": way_([Vector2(204,28),CARRIER-Vector2(0,20)])
		"mix":
			if cream_ok(): way_([body(),POUR-Vector2(0,20)])
			else:
				tap_((CREAM if d().cream<COFFEES[d().kind][1] else SUGAR).get_center())
				wait(0.5)
		"wait": wait(0.5)
		"pour": pour_coffee(LINE)
		"stir":
			var c = cup-Vector2(0,24)
			way_([STICKS]+range(9).map(func(i): return c+Vector2(-9 if i%2==0 else 9,0)))
		"carry": way_([place-Vector2(0,20),Vector2(250,150)])
		"serve": way_([place-Vector2(0,20),TRAY-Vector2(0,20)])

func make(until="",which=-1):
	# Plays one order, from where it is to the step named (of that drink), without a mistake.
	for i in 90:
		if phase!="work" or step==until and (which<0 or which==cur): return
		one()
		wait(0.35)
	print("stuck at ",step," ",now())

func start_at(order,until="",who=1):
	g.go("drinks")
	g.age = 1
	n = who
	orders[who] = order
	phase = "ask"
	advance()
	slide = 0
	if until!="": make(until)
	slide = 0
	return (until=="" or step==until) and g.faults==0

func order_(list,brew=false,pair=[600.0,0.0]): return {"ask":"mixed","drinks":list,"brew":brew,"pots":pair}

func run(late=false):
	g.go("drinks")
	wait(0.3)
	for i in cards().size():
		wait(0.3)
		g.tap(423,667)
	for k in ORDERS:
		assert(phase=="ask" and n==k)
		wait(0.5)
		g.tap(256,600)
		assert(phase=="work" and step==("old" if now().brew else "cup"))
		if late and k==2: wait(5.1)
		make()
		assert(phase=="thanks" and straws==colds() and now().drinks.all(func(q): return q.lid and q.level>=LOW))
		wait(0.2)
		if phase=="thanks" and time>0.4: g.tap(256,600)
	assert(g.state=="finish")

func test():
	g.activity = "drinks"
	for i in 3:
		run()
		assert(g.final_score()==100)
	run(true)
	assert(g.final_score()==100-HELP)
	for i in 40: # what is dealt: both sides, a carrier with both, look-alikes with different buttons
		var o = deal()
		assert(o.size()==ORDERS and o[0].ask=="lesson" and o[0].brew)
		assert(o.slice(1).any(func(q): return q.ask=="two" and q.drinks.all(func(w): return not w.hot)) and o.slice(1).any(func(q): return q.drinks.any(func(w): return w.hot) and q.drinks.any(func(w): return not w.hot)))
		assert(o.all(func(q): return q.ask=="two" or q.brew or q.pots.max()>0))
	for k in KINDS: # every drink, size, ice and coffee can be made without a mistake
		for s in 3:
			assert(start_at(order_([cold(s,k,ICE.keys()[(s+KINDS.find(k))%3])])))
			make()
			assert(phase=="thanks" and clean and g.faults==0)
	for k in COFFEES:
		for s in 3:
			assert(start_at(order_([warm(s,k)],s==1,[0.0,300.0] if s else [0.0,900.0])))
			make()
			assert(phase=="thanks" and clean and g.faults==0 and straws==0)
	# Mistakes, each counted once in its step.
	assert(start_at(order_([warm(1,"double")],true,[0.0,300.0])))
	tap_(BREWER[1]-Vector2(0,20)) # the fresh pot
	tap_(BREWER[1]-Vector2(0,20))
	assert(step=="old" and g.faults==5)
	make("filter")
	tap_(PACKS[0]) # coffee before the filter
	assert(step=="filter" and g.faults==9)
	make("grounds")
	tap_(PACKS[1]) # decaf
	assert(step=="grounds" and g.faults==14)
	make("cup")
	assert(brewing>0)
	way_([Vector2(RACK[1][2],160),MIX])
	assert(step=="cup" and g.faults==19)
	make("mix")
	way_([body(),POUR-Vector2(0,20)]) # nothing in it yet
	assert(step=="mix" and cup==MIX and g.faults==23)
	for i in 3:
		tap_(CREAM.get_center())
		wait(0.5)
	assert(d().cream==2 and g.faults==27)
	make("pour")
	assert(brewing==0 and pots[0]>1700 and g.faults==27)
	pour_coffee(0.5) # letting go early is no mistake
	assert(step=="pour" and g.faults==27)
	pour_coffee(2.0) # too full
	assert(step=="stir" and d().level==LINE and g.faults==31)
	way_([STICKS,cup-Vector2(9,24),cup-Vector2(-9,24)])
	assert(step=="stir" and d().stir>0 and g.faults==31)
	make("lid")
	tap_(Vector2(42,28)) # the lid for cold drinks
	assert(step=="lid" and g.faults==35)
	assert(start_at(order_([warm(0,"black")],false,[0.0,600.0]),"pour"))
	tap_(Vector2(POTS[0],92)) # the old pot
	assert(step=="pour" and g.faults==5 and not held)
	make("out") # black: nothing to stir
	assert(step=="out" and g.faults==5)
	assert(start_at(order_([cold(1,"diet","light")]),"ice"))
	way_([body(),Vector2(246,90)]) # without the ice
	assert(step=="ice" and cup==MAT and g.faults==4)
	scoop(2.0) # too much
	assert(step=="ice" and ice_ok() and g.faults==8)
	make("soda")
	tap_(key(0).get_center()) # Coca-Cola instead of Diet Coke
	assert(step=="soda" and d().level==0 and g.faults==13)
	tap_(key(1).get_center())
	wait(3) # nobody stops it
	assert(step=="soda" and not flowing and d().level<LOW and g.faults==17)
	make("button")
	tap_(lid_button(0))
	assert(step=="button" and g.faults==20)
	make()
	assert(phase=="thanks" and not clean and g.faults==20)
	assert(start_at(order_([cold(2,"cola","none")]),"ice"))
	scoop(2.0)
	assert(d().cubes==0 and g.faults==4)
	assert(start_at(order_([cold(1,"tea","ice")]),"soda")) # holding the key down works as well
	g.press(px(key(4).get_center()))
	until_(func(): return d().level>=LINE)
	g.release(px(key(4).get_center()))
	assert(step=="away" and g.faults==0)
	assert(start_at(order_([warm(1,"double")],true,[0.0,300.0]),"",0)) # and the lesson is free
	tap_(BREWER[1]-Vector2(0,20))
	assert(g.faults==0 and step=="old")
	return true
