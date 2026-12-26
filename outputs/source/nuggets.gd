extends "res://shift.gd"
# Chicken McNuggets in Modern. What is fact and what is ours: work/b31/nuggets/RESEARCH.md and NOTES.md.
# From the research: knock the frozen bag loose, pour it into a basket, shake it, cook 3:30, drain, wire tray, 20 minutes in the
# holding cabinet; 4, 6, 10 or 20 in a box, with one, one, two or three sauces.
# Ours: the gestures, the points, how many are in a batch.
const BATCH = 25 # five rows of five in the wire tray
const COOK = 210 # seconds
const DRAIN = 5.0
const KNOCKS = 3
const SHAKES = 6
const BASKET = Vector2(66,122) # places are the middle of the lower edge
const FEET = Vector2(29,82) # that point in the basket's picture
const BAG = Vector2(176,106) # its middle
const MOUTH = Vector2(66,58)
const COMING = Vector2(206,112) # the basket beside the frier
const VAT = Vector2(161,128)
const LIFTED = Vector2(168,112)
const SWITCH = [Vector2(48,168),Vector2(168,168)]
const SKIP = Vector2(215,3)
const BENCH = Vector2(166,120) # the wire tray beside the frier
const DESK = Vector2(118,166) # and in front of the cabinet
const SHELF = Vector2(118,108)
const TIMERS = [Vector2(42,84),Vector2(126,84)]
const WIRE = Vector2(6,54) # corner of the tray on the table
const FLOOR = 174 # lower edge of the box on the table
const MIDDLE = 194
const PILES = {4:Vector2(163,72),6:Vector2(217,72),10:Vector2(192,112),20:Vector2(192,156)}
const SIZE = {4:[48,42,2],6:[66,42,3],10:[104,42,5],20:[104,66,5]} # width and depth of the box, nuggets in a row
const SAUCES = {4:1,6:1,10:2,20:3}
const POTS = ["bbq","sour","mustard","honey"]
const NAMES = {"bbq":"Barbecue","sour":"Sweet & Sour","mustard":"Hot Mustard","honey":"Honey"}
const ASKS = {4:"4 McNuggets, please!",6:"6 McNuggets, please!",10:"10 McNuggets, please!",20:"20 McNuggets, please!"}
const CARDS = [["Customer's Expectations","Hot and crispy","The right number","The right sauce"],
	["How to Make It","Cook 3 minutes 30 seconds","Drain for 5 seconds","Hold up to 20 minutes"]]
const TELL = {"knock":"Knock the frozen bag on the table. Tap it 3 times","pour":"Hold the bag over the basket until it is empty","shake":"Shake the basket from side to side",
	"go":"Slide the basket left to the frier","lower":"Lower the basket into the oil","switch":"Tap the switch below the vat","fast":"Tap Fast Forward","alarm":"Tap the flashing switch",
	"lift":"Press the basket to lift it, and keep holding","back":"Slide the basket to the right","tip":"Tip the basket into the wire tray","next":"Slide the tray to the right",
	"shelf":"Push the tray up into the empty NUGG shelf","timer":"Tap the timer above your tray","box":"Tap the box of the right size","count":"Count the McNuggets into the box",
	"close":"The number is right! Swipe the lid down","less":"Too many. Tap the box to take one back","sauce":"Take the sauce from the back of the table","carry":"Slide the order to the counter","serve":"Put it on the tray"}
const OOPS = ["That is the other vat","Let it drain for 5 seconds","That is the other shelf","Check the order","Too few. Count again","Too many. Count again"]
const TALK = ["There are still some in the cabinet","The tray is empty. Cook a new batch"]
const SHAKING = "Shake   %d / %d"
const DRAINING = "Draining   %d"
const COUNTED = "McNuggets   %d / %d"
const NAME_ = "%d McNuggets"
var knocks = 0
var kick = 0.0 # the bag still moves
var fill = 0.0 # how much of the bag is in the basket
var shakes = 0
var turn = 0.0
var dir = 0
var place = Vector2.ZERO # what is being moved as a whole
var left = 0.0 # on the timer
var drained = 0.0
var lit = 0.0 # the cabinet's timer was started
var tray = [] # places that still have a nugget
var put = [] # nuggets in the box: [where it came from, when]
var open_ = false
var shut = false
var doing = "" # what the finger is doing while counting: pick or lid
var got = [] # sauces beside the box
var holding = ""

func some(many):
	var list = []
	for i in many: list.append(POTS.pick_random())
	list.sort()
	return list

func deal():
	var second = [4,10].pick_random()
	var third = 20 if second==10 else [10,20].pick_random()
	return [{"size":6,"sauces":["bbq"]},{"size":second,"sauces":some(SAUCES[second])},{"size":third,"sauces":some(SAUCES[third])}]

func title(): return "Chicken McNuggets"
func icon(at): g.draw_texture(g.picture("r_icon_nuggets"),at)
func cards(): return CARDS
func size(): return now().size
func need(k): return now().sauces.count(k)
func ask(): return ASKS[size()]
func words(): return [title(),SHAKING,DRAINING,COUNTED,NAME_]+NAMES.values()+ASKS.values()+TELL.values()+OOPS+TALK+CARDS[0]+CARDS[1]

func begin():
	put = []
	got = []
	open_ = false
	shut = false
	holding = ""
	doing = ""
	if n==1: # the batch of the first customer is still warm
		if tray.size()!=BATCH or tray.count(false)!=6:
			full_tray()
			for i in 6: tray[i] = false
		scene = "table"
		to("box")
		g.message(TALK[0])
		return
	full_tray()
	knocks = 0
	kick = 0
	fill = 0
	shakes = 0
	drained = 0
	left = 0
	lit = 0
	scene = "bench"
	to("knock")
	if n==2: g.message(TALK[1])

func full_tray():
	tray = []
	for i in BATCH: tray.append(true)

func good():
	super()
	g.ttl = 0 # an old remark does not stay into the next step

# --- places ----------------------------------------------------------------------------------------------------
func lies(i): return WIRE+Vector2(19+22*(i%5)+(i*7)%5-2,19+22*(i/5)+(i*3)%5-2)
func form(i): return (i*i+i/5+i/3)%4 # ball, bell, boot or bow tie
func tub(i): return Vector2(35+62*i,20)
func base(): # the lower half of the open box
	var s = SIZE[size()]
	return Rect2(MIDDLE-s[0]/2,FLOOR-s[1],s[0],s[1])
func lid():
	var b = base()
	var h = minf(54,b.size.y)
	return Rect2(b.position-Vector2(0,h),Vector2(b.size.x,h))
func seat(i): # of a nugget in the box; those too many lie on top
	var s = SIZE[size()]
	var b = base()
	var k = i%size()
	return b.position+Vector2(15+18.5*(k%s[2]),17+13.4*(k/s[2]))-Vector2(0,5*(i/size()))
func beside(i): # of a sauce, behind the closed box
	return Vector2(MIDDLE+(i-(now().sauces.size()-1)/2.0)*34,82)

func near(at,x,y): return absf(pos.x-at.x)<=x and absf(pos.y-at.y)<=y

func hold(at):
	held = true
	grip = at-pos
	item = at
	place = at
	g.bell(99)

# --- touches -------------------------------------------------------------------------------------------------
func touch(p):
	match step:
		"knock":
			if near(BAG,42,38):
				knocks += 1
				kick = 0.25
				quiet = 0
				g.bell(0x32)
				if knocks==KNOCKS:
					good()
					to("pour")
				return
		"pour":
			if near(BAG,42,38): hold(BAG)
		"shake":
			if near(BASKET-Vector2(0,40),34,52):
				hold(BASKET)
				turn = p.x
				dir = 0
		"go":
			if near(BASKET-Vector2(0,40),34,52): hold(BASKET)
		"lower":
			if near(COMING-Vector2(0,40),36,54): hold(COMING)
		"switch","alarm":
			if near(SWITCH[0],34,18):
				slip(5,OOPS[0])
				return
			if near(SWITCH[1],38,18):
				good()
				if step=="switch":
					g.bell(0x0f)
					left = COOK
					to("fast")
				else:
					g.hush()
					g.bell(0x0f)
					to("lift")
				return
		"fast":
			if Rect2(SKIP-Vector2(8,4),Vector2(50,50)).has_point(p):
				g.bell(0x2c)
				good()
				to("clock")
				return
		"lift":
			if near(VAT-Vector2(0,8),36,30):
				hold(LIFTED)
				drained = 0
				g.bell(0x2c)
		"back":
			if near(LIFTED-Vector2(0,40),36,54): hold(LIFTED)
		"tip":
			if near(BASKET-Vector2(0,40),36,54): hold(BASKET)
		"next":
			if near(BENCH-Vector2(0,20),46,34): hold(BENCH)
		"shelf":
			if near(DESK-Vector2(0,20),46,34): hold(DESK)
		"timer":
			if near(TIMERS[1],30,16):
				g.bell(0x6b)
				good()
				lit = 0.001
				animate(0.8,func(): to("box","table",1))
				return
			elif p.y<106 and p.x<156:
				slip(4,OOPS[2])
				return
		"box":
			for k in PILES:
				var t = g.picture("r_nuggets_box%d" % k).get_size()/4
				if near(PILES[k],t.x+3,t.y+1):
					if k==size():
						open_ = true
						g.bell(0x47)
						good()
						to("count")
					else:
						slip(5,OOPS[3])
					return
		"count":
			if Rect2(WIRE,Vector2(128,126)).has_point(p):
				held = true
				doing = "pick"
				pick()
			elif base().grow(3).has_point(p) and p.y>base().position.y+2:
				if put.size()>0:
					tray[put.pop_back()[0]] = true
					g.bell(99)
					quiet = 0
				return
			elif lid().grow(8).has_point(p):
				held = true
				doing = "lid"
				grip = p # where the swipe began
				g.bell(99)
		"sauce":
			for i in 4:
				if absf(p.x-tub(i).x)<=31 and p.y<46:
					var k = POTS[i]
					if got.count(k)>=need(k):
						slip(5,OOPS[3])
					else:
						holding = k
						hold(p)
					return
		"carry":
			if near(Vector2(MIDDLE,120),58,66): hold(Vector2(MIDDLE,120))
		"serve":
			if near(place-Vector2(0,18),46,36): hold(place)
	if not held and busy<=0:
		quiet += 1.0

func pick():
	for i in BATCH:
		if tray[i] and near(lies(i),10,10) and put.size()<size()+4:
			tray[i] = false
			put.append([i,clock])
			g.bell(101)
			quiet = 0

func drag():
	match step:
		"pour":
			follow()
			place = item
		"shake":
			follow()
			place = Vector2(clampf(item.x,36,120),BASKET.y-absf(sin(pos.x*0.2))*4)
			var d = pos.x-turn
			if dir==0 or signf(d)!=dir:
				if absf(d)>=14:
					dir = signf(d)
					turn = pos.x
					shakes += 1
					quiet = 0
					g.bell(0x10)
					if shakes>=SHAKES:
						good()
						to("go")
			elif d*dir>0:
				turn = pos.x
		"go":
			follow(BASKET.y)
			place = item
			if out(false):
				g.bell(0x29)
				place = COMING
				to("lower","frier",-1)
		"lower":
			follow()
			place = Vector2(item.x,minf(item.y,VAT.y+6))
			if absf(place.x-VAT.x)<34 and place.y>VAT.y-3 and place.x<206:
				g.bell(0x2b)
				good()
				to("switch")
		"lift":
			follow()
			place = Vector2(clampf(item.x,146,200),clampf(item.y,90,114))
		"back":
			follow()
			place = Vector2(maxf(item.x,150),minf(item.y,114))
			if out(true):
				place = BASKET
				to("tip","bench",1)
		"tip":
			follow(BENCH.y)
			place = item
			if place.x>BENCH.x-34:
				g.bell(0x25)
				g.bell(0x1c,12)
				place = Vector2(BENCH.x-26,92)
				animate(0.7,func():
					g.bell(0x13)
					good()
					to("next"))
		"next":
			follow(BENCH.y)
			place = Vector2(maxf(item.x,BENCH.x-10),BENCH.y)
			if out(true):
				place = DESK
				to("shelf","cabinet",1)
		"shelf":
			follow(DESK.y)
			place = item
			if absf(place.x-SHELF.x)<24 and place.y<SHELF.y+10:
				g.bell(0x6d)
				good()
				to("timer")
		"count":
			if doing=="pick":
				pick()
			elif pos.y-grip.y>22:
				close_lid()
		"sauce": item = pos
		"carry":
			follow()
			place = Vector2(maxf(item.x,MIDDLE-16),120)
			if out(true):
				place = Vector2(190,164)
				to("serve","counter",1)
		"serve":
			follow()
			place = item
			if absf(place.x-TRAY.x)<30 and absf(place.y-TRAY.y)<32:
				g.bell(106)
				serve()

func close_lid():
	held = false
	doing = ""
	if put.size()!=size():
		slip(5,OOPS[4] if put.size()<size() else OOPS[5])
		return
	shut = true
	g.bell(0x47)
	good()
	to("sauce")

func let_go():
	doing = ""
	match step:
		"pour": place = BAG
		"lift":
			g.bell(0x2b)
			slip(3,OOPS[1])
			drained = 0
		"back": place = LIFTED
		"lower": place = COMING
		"shelf": place = DESK
		"sauce": # a tap on the bin is enough
			got.append(holding)
			holding = ""
			g.bell(105)
			quiet = 0
			if got.size()==now().sauces.size():
				good()
				to("carry")
		"serve": place = Vector2(190,164)

func working(dt):
	kick = maxf(0,kick-dt)
	if step=="clock":
		left = maxf(0,left-dt*70)
		if left<=0:
			g.bell(0x11)
			to("alarm")
		return true
	if step=="pour" and held and pouring():
		var before = fill
		fill = minf(1,fill+dt/1.4)
		if int(before*8)!=int(fill*8): g.bell(0x27)
		if fill>=1:
			place = BASKET
			good()
			to("shake")
	if step=="lift" and held:
		var before = drained
		drained += dt
		if drained>=DRAIN:
			var where = place
			var hand = grip
			good()
			to("back")
			held = true # the same finger can go on
			place = where
			grip = hand
		elif int(before*2)!=int(drained*2): g.bell(g.noises.DRIP)
	return held and step!="count"

func pouring(): return absf(place.x-MOUTH.x)<46 and place.y<92

func help():
	if step=="count":
		if put.size()==size(): return TELL.close
		if put.size()>size(): return TELL.less
	return TELL["fast" if step=="clock" else step]

func goal():
	var first = fmod(time,3)<1.5
	var f = fmod(time,1.5)/1.5
	match step:
		"knock": return BAG
		"pour": return BAG if first else MOUTH
		"shake": return BASKET-Vector2(24*sin(f*TAU),40)
		"go": return BASKET-Vector2(50*f,40)
		"lower": return COMING-Vector2(0,40) if first else VAT-Vector2(0,6)
		"switch","alarm": return SWITCH[1]
		"fast": return SKIP+Vector2(19,19)
		"lift": return VAT-Vector2(0,6)
		"back": return LIFTED+Vector2(50*f,-40)
		"tip": return BASKET-Vector2(0,40) if first else BENCH-Vector2(0,20)
		"next": return BENCH+Vector2(50*f,-20)
		"shelf": return DESK-Vector2(0,20) if first else SHELF-Vector2(0,8)
		"timer": return TIMERS[1]
		"box": return PILES[size()]
		"count":
			if put.size()==size(): return lid().get_center()+Vector2(0,40*f-10)
			if put.size()>size(): return base().get_center()
			return lies(tray.find(true))
		"sauce":
			for k in now().sauces:
				if got.count(k)<need(k): return tub(POTS.find(k))
		"carry": return Vector2(MIDDLE+40*f,130)
		"serve": return place-Vector2(0,18) if first else TRAY
	return null

func status():
	match step:
		"shake": return g.filled(SHAKING,[shakes,SHAKES])
		"lift": return g.filled(DRAINING,[ceili(DRAIN-drained)]) if held else ""
		"count": return g.filled(COUNTED,[put.size(),size()]) if lesson() or quiet>g.HINT_AFTER else "" # later you count yourself
	return ""

# --- drawing -------------------------------------------------------------------------------------------------
func mid(name,at,tint=Color.WHITE,scale=1.0):
	var t = g.picture("r_nuggets_"+name)
	var s = t.get_size()*scale
	g.draw_texture_rect(t,Rect2((at*2+Vector2(0,384)-s/2).round(),s),false,tint)

func low(name,at): # by the middle of its lower edge
	mid(name,Vector2(at.x,at.y-g.picture("r_nuggets_"+name).get_height()/4.0))

func basket(name,at): pic("r_nuggets_"+name,roundf(at.x-FEET.x),roundf(at.y-FEET.y))

func ground(station,x):
	var name = station
	if station=="frier" and step in ["switch","fast","clock","alarm","lift"] and not (step=="lift" and held): name = "frying"
	if station=="cabinet" and step=="shelf": name = "cabinet_gap"
	g.draw_texture(g.picture("r_nuggets_"+name),Vector2(x*2,384))

func props(x):
	g.draw_set_transform(Vector2.ZERO)
	var o = Vector2(roundf(x),0)
	match scene:
		"bench": at_bench(o)
		"frier": at_frier(o)
		"cabinet": at_cabinet(o)
		"table": at_table(o)
		"counter": parcel(place+o)

func at_bench(o):
	if step in ["tip","next"]:
		low("tray" if step=="next" else "tray_empty",(place if step=="next" and held else BENCH)+o)
		if step=="tip":
			if busy>0:
				var f = 1-busy/0.7
				basket("basket",place+o)
				for i in 14:
					var t = clampf(f*2-i*0.07,0,1)
					if t<1: mid("done%d" % (i%4),o+Vector2(place.x+6+(i*5)%22+8*t,place.y-20+(i*3)%9+t*30))
			else: basket("basket_done",(place if held else BASKET)+o)
		return
	var name = "basket_raw" if step=="go" else "basket_ice" if step=="shake" else "basket" if fill<=0 else "basket_fill%d" % mini(2,int(fill*3))
	if step=="shake" and shakes>=SHAKES/2: name = "basket_raw"
	basket(name,(place if step in ["shake","go"] and held else BASKET)+o)
	if step=="knock" or step=="pour" and not held:
		mid("bag",BAG+o-Vector2(0,8*sin(kick/0.25*PI)))
	elif step=="pour":
		if pouring():
			for i in 9:
				var f = fmod(clock*2.4+i*0.37,1.0)
				mid("raw%d" % (i%4),Vector2(lerpf(place.x-16,BASKET.x-1,f)+(i*7)%13-6,lerpf(place.y+10,BASKET.y-16,f*f)),Color.WHITE,0.5)
			basket("basket" if fill<=0 else "basket_fill%d" % mini(2,int(fill*3)),BASKET)
			mid("bag_tip",place+Vector2(sin(clock*30),-16))
		else: mid("bag",place)

func at_frier(o):
	var cooking = step in ["switch","fast","clock","alarm"] or step=="lift" and not held
	if cooking:
		g.draw_texture(g.picture("p_bub%d" % (int(clock*8)%4)),Vector2((126+o.x)*2,384+230))
	if step in ["fast","clock","alarm"]:
		var on = step!="alarm" or fmod(clock,0.6)<0.4
		dot(o.x+103,75,50,20,Color.BLACK)
		var t = ceili(left)
		say("%d:%02d" % [t/60,t%60],Rect2((o.x+103)*2,384+152,100,36),30,Color("6cff5c") if on else Color("1c4018"),1,"c",true,round_font())
	if step=="alarm" and fmod(clock,0.5)<0.3 or step in ["fast","clock"]:
		g.draw_rect(Rect2((o.x+152)*2,384+322,62,28),Color(1,0.2,1,0.9),false,6)
		if step=="alarm": g.draw_rect(Rect2((o.x+154)*2,384+328,54,16),Color.WHITE)
	if step in ["fast","clock"]: pic("r_skip_on" if step=="clock" else "r_skip",o.x+SKIP.x,SKIP.y)
	if step=="lower": basket("basket_raw",(place if held else COMING)+o)
	if step=="lift" and held or step=="back":
		var at = (place if held else LIFTED)+o
		basket("basket_done",at)
		for i in 5: # fewer and fewer drops
			var f = fmod(clock*1.8+i*0.37,1.0)
			if step=="lift" and i<6*(1-drained/DRAIN): dot(at.x-12+i*6,at.y-2+f*14,2,3,Color("ffb020"))

func at_cabinet(o):
	if step=="shelf":
		var at = (place if held else DESK)+o
		low("tray",at)
		if at.y-41<90: # the shelf hides what is behind it
			g.draw_texture_rect_region(g.picture("r_nuggets_cabinet_gap"),Rect2(o.x*2,384,336,178),Rect2(0,0,336,178))
	elif step=="timer" or lit>0:
		dot(o.x+110,80,28,8,Color.BLACK)
		say("20:00" if lit>0 else "NUGG",Rect2((o.x+110)*2,384+158,56,20),17,Color("6cff5c") if lit>0 or fmod(clock,0.6)<0.4 else Color("3c6c30"),1,"c",true)

func at_table(o):
	for i in 4:
		say(NAMES[POTS[i]],Rect2((o.x+tub(i).x-25)*2,384+61,100,19),17,INK)
	pic("r_nuggets_wire",WIRE.x+o.x,WIRE.y)
	for i in tray.size():
		if tray[i]: mid("done%d" % (form(i)),lies(i)+o)
	if step=="box":
		for k in PILES: mid("box%d" % k,PILES[k]+o)
		return
	if not shut:
		if not open_: return
		var top = lid().position
		pic("r_nuggets_open%d" % size(),top.x+o.x,top.y)
		for i in put.size():
			var f = clampf((clock-put[i][1])/0.18,0,1)
			var from_ = lies(put[i][0])
			if f>=1: mid("done%d" % (form(put[i][0])),seat(i)+o)
			else: mid("done%d" % (form(put[i][0])),from_.lerp(seat(i),f)-Vector2(0,20*sin(f*PI)))
		return
	var away = Vector2(place.x-MIDDLE,0) if step=="carry" and held else Vector2.ZERO
	low("shut%d" % size(),Vector2(MIDDLE,FLOOR)+o+away)
	for i in now().sauces.size():
		if i<got.size(): mid("pot_"+got[i],beside(i)+o+away)
		elif step=="sauce": g.draw_arc((beside(i)+o)*2+Vector2(0,384),24,0,TAU,24,PINK,2)
	if holding!="" and held: mid("pot_"+holding,pos)

func parcel(at):
	low("box%d" % size(),at)
	for i in now().sauces.size(): mid("pot_"+now().sauces[i],at+Vector2((i-(now().sauces.size()-1)/2.0)*26,4))

func carried(at): parcel(at+Vector2(0,2))

func draw_talk():
	super()
	if phase!="ask": return
	# The sauces stand in the balloon, below the words.
	g.draw_rect(Rect2(200,30,286,64),Color.WHITE)
	say(ask(),Rect2(190,20,306,30),22,Color.BLACK)
	var list = now().sauces
	for i in list.size():
		var x = 343+(i-(list.size()-1)/2.0)*98
		mid_px("pot_"+list[i],Vector2(x,62))
		say(NAMES[list[i]],Rect2(x-46,75,92,20),16,INK)

func mid_px(name,at): # half as large, in the upper screen
	var t = g.picture("r_nuggets_"+name)
	g.draw_texture_rect(t,Rect2((at-t.get_size()/4).round(),t.get_size()/2),false)

func ticket():
	var t = g.picture("r_nuggets_box%d" % size())
	g.draw_texture_rect(t,Rect2((Vector2(328,130)-t.get_size()/4).round(),t.get_size()/2),false)
	say(g.filled(NAME_,[size()]),Rect2(370,108,130,44),20,INK,2,"l",true)
	var y = 180
	for k in POTS:
		if need(k)==0: continue
		mid_px("pot_"+k,Vector2(308,y))
		say(NAMES[k],Rect2(328,y-17,112,34),18,INK,1,"l")
		var many = got.count(k) if phase=="work" else 0
		say("%d / %d" % [many,need(k)],Rect2(444,y-17,56,34),20,PINK if many==need(k) else INK,1,"c",true)
		y += 36

# --- test ----------------------------------------------------------------------------------------------------
func px(p): return p*2+Vector2(0,384)
func tap_(p): g.tap(px(p).x,px(p).y)

func way_(points,lift=true):
	g.press(px(points[0]))
	for i in range(1,points.size()):
		for k in 5: g.move_pointer(px(points[i-1].lerp(points[i],(k+1)/5.0)))
	if lift: g.release(px(points[-1]))

func wait(s):
	for i in ceili(s*60): g._process(1/60.0)

func shut_it(): way_([lid().get_center(),lid().get_center()+Vector2(0,34)])

func grab(many):
	for i in many: tap_(lies(tray.find(true)))

func wag(): # to and fro, often enough
	var a = BASKET-Vector2(0,40)
	return [a,a+Vector2(20,0),a-Vector2(20,0),a+Vector2(20,0),a-Vector2(20,0),a+Vector2(20,0),a-Vector2(20,0)]

func make(until=""):
	# Plays one order, from where it is to the step named, without a mistake.
	var up = Vector2(0,40)
	var play = {"knock":func(): tap_(BAG),"pour":func(): way_([BAG,MOUTH+Vector2(10,-10)],false); wait(1.6); g.release(px(pos)),"shake":func(): way_(wag()),
		"go":func(): way_([BASKET-up,Vector2(12,80)]),"lower":func(): way_([COMING-up,VAT-up+Vector2(0,4)]),"switch":func(): tap_(SWITCH[1]),"fast":func(): tap_(SKIP+Vector2(19,19)),
		"clock":func(): wait(3.2),"alarm":func(): tap_(SWITCH[1]),"lift":func(): way_([VAT-Vector2(0,6),VAT-Vector2(0,24)],false); wait(5.1); g.move_pointer(px(Vector2(246,100))); g.release(px(Vector2(246,100))),
		"back":func(): way_([LIFTED-up,Vector2(246,70)]),"tip":func(): way_([BASKET-up,BENCH-up]); wait(0.8),"next":func(): way_([BENCH-Vector2(0,20),Vector2(246,100)]),
		"shelf":func(): way_([DESK-Vector2(0,20),SHELF-Vector2(0,20)]),"timer":func(): tap_(TIMERS[1]); wait(0.9),"box":func(): tap_(PILES[size()]),
		"count":func(): grab(size()-put.size()); shut_it(),
		"sauce":func():
			for k in now().sauces.duplicate():
				if got.count(k)<need(k): way_([tub(POTS.find(k)),beside(0)]),
		"carry":func(): way_([Vector2(MIDDLE,130),Vector2(250,130)]),"serve":func(): way_([place-Vector2(0,18),TRAY-Vector2(0,18)])}
	for i in 60:
		if phase!="work" or step==until: return
		var was = [phase,step,knocks]
		play[step].call()
		wait(0.35)
		if was==[phase,step,knocks]:
			print("stuck at ",step," ",now()," place ",place," put ",put.size())
			return

func run(late=false):
	g.go("nuggets")
	wait(0.3)
	for i in cards().size():
		wait(0.3)
		g.tap(423,667)
	for k in ORDERS:
		assert(phase=="ask" and n==k)
		wait(0.5)
		g.tap(256,600)
		assert(phase=="work" and step==("box" if k==1 else "knock"))
		if late and k==2: wait(5.1)
		make()
		var a = got.duplicate()
		a.sort()
		assert(phase=="thanks" and shut and put.size()==size() and a==now().sauces)
		assert(tray.count(true)==BATCH-size()-(6 if k==1 else 0))
		wait(0.2)
		if phase=="thanks" and time>0.4: g.tap(256,600)
	assert(g.state=="finish")

func start_at(size_,sauces_,until,who=1):
	g.go("nuggets")
	g.age = 1
	n = who
	orders[who] = {"size":size_,"sauces":sauces_}
	phase = "ask"
	advance()
	slide = 0
	make(until)
	slide = 0
	return step==until and g.faults==0

func test():
	g.activity = "nuggets"
	run()
	assert(g.final_score()==100)
	run(true)
	assert(g.final_score()==100-HELP)
	for i in 40: # what is dealt
		var o = deal()
		assert(o.size()==ORDERS and o[0].size==6 and o[1].size!=o[2].size and o[1].size in [4,10] and o[2].size in [10,20])
		for q in o: assert(q.sauces.size()==SAUCES[q.size])
	for k in SAUCES: # every size, with a new batch and from the cabinet
		for who in ([1,2] if k<20 else [2]):
			assert(start_at(k,some(SAUCES[k]),"serve",who))
			make()
			assert(phase=="thanks" and clean and g.faults==0)
	assert(start_at(10,["bbq","honey"],"pour",2))
	way_([BAG,MOUTH],false) # letting go early is no mistake
	wait(0.4)
	g.release(px(MOUTH))
	assert(step=="pour" and fill>0 and fill<1 and g.faults==0)
	make("switch")
	tap_(SWITCH[0])
	tap_(SWITCH[0]) # one mistake, counted once
	assert(g.faults==5 and step=="switch")
	make("lift")
	way_([VAT-Vector2(0,6),VAT-Vector2(0,24)],false) # not drained
	wait(2)
	g.release(px(pos))
	assert(g.faults==8 and step=="lift" and drained==0)
	way_([VAT-Vector2(0,6),VAT-Vector2(0,24)],false)
	wait(5.1)
	g.release(px(pos)) # drained, and let go: nothing is lost
	assert(step=="back" and g.faults==8)
	make("timer")
	tap_(TIMERS[0])
	assert(g.faults==12 and step=="timer")
	make("box")
	tap_(PILES[4])
	assert(g.faults==17 and step=="box")
	make("count")
	shut_it() # empty
	assert(g.faults==22 and not shut)
	grab(12)
	assert(put.size()==12 and help()==TELL.less)
	shut_it() # too many
	assert(g.faults==27 and not shut)
	tap_(base().get_center())
	tap_(base().get_center())
	assert(put.size()==10 and tray.count(true)==BATCH-10 and help()==TELL.close)
	shut_it()
	assert(shut and step=="sauce" and g.faults==27)
	tap_(tub(1)) # not ordered
	assert(g.faults==32 and got.is_empty())
	tap_(tub(0)) # a tap is enough
	assert(got==["bbq"])
	tap_(tub(0)) # only one of it; the same mistake in the same step
	assert(got==["bbq"] and g.faults==32)
	tap_(tub(3))
	assert(step=="carry" and g.faults==32)
	assert(start_at(4,["sour"],"count"))
	way_([lies(10)-Vector2(14,0),lies(14)]) # a stroke along a row takes all five
	assert(put.size()==5 and put.all(func(q): return q[0]/5==2))
	assert(start_at(10,["bbq","bbq"],"box",2)) # the lesson is free
	n = 0
	tap_(PILES[4])
	assert(g.faults==0 and step=="box")
	return true
