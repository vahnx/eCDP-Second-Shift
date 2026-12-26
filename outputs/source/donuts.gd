extends "res://shift.gd"
# Li'L Donuts in Modern: the small donuts McDonald's sells in Canada (sources: work/b31/donuts/RESEARCH.md).
# From the research: the name; the five flavours of 2020 and Double Glazed; what each is filled, iced and topped with; sold as 1, 2 and 6;
# a reviewer got them in a big bag with small bags in it. Ours, because nobody wrote down what the crew does: that the donuts are finished
# in the store at all, the filling machine, the bowls, which ones are rings, the display case, one donut to a small bag, gestures and points.
const KINDS = ["boston","maple","jelly","sprinkle","glazed","fritter"] # as they lie in the case
const NAMES = {"boston":"Boston Cream","maple":"Maple Caramel","jelly":"Strawberry Jelly","sprinkle":"Sprinkle","glazed":"Double Glazed","fritter":"Apple Fritter"}
const PARTS = {"boston":{"base":"round","fill":"custard","ice":"choc","top":"choc"},"maple":{"base":"round","fill":"caramel","ice":"maple","top":"white"},
	"jelly":{"base":"round","fill":"jam","ice":"sugar","top":""},"sprinkle":{"base":"ring","fill":"","ice":"pink","top":"sprinkles"}} # the ones the player finishes
const PAINT = {"custard":Color("ffe07c"),"caramel":Color("d08838"),"jam":Color("d81e3c"),"choc":Color("5a3018"),"maple":Color("d49848"),"pink":Color("f48cb8"),"sugar":Color("fafafa"),"white":Color("fffaf0")}
const SQUEEZE = {"choc":Color("c88858"),"white":Color("fffaf0")} # the drizzles, light enough to show on their icing
const SPOTS = [Vector2(62,143),Vector2(128,143),Vector2(194,143)] # middles of the donuts on the tray
const TANKS = ["custard","caramel","jam"]
const TANK_NAMES = ["Custard","Caramel","Strawberry"]
const BOWLS = ["choc","maple","pink","sugar"]
const BOWL_NAMES = ["Chocolate","Maple","Pink icing","Sugar"]
const BOTTLES = {"choc":Vector2(161,74),"white":Vector2(215,74)} # by the middle of their lower edge
const DISH = Vector2(64,48) # sprinkles
const SPEED = 0.6 # of the filling, in a second
const PLUMP = 0.78 # from here on it is full enough
const BURST = 1.2
const DIP = 0.45 # seconds in the icing
const RUB = 120.0 # pixels of rolling in sugar
const DRIZZLE = 90.0 # pixels of drizzle
const SPREAD = 14.0 # and how far down the donut it has to reach
const SMALL = Vector2(110,188) # the bags, by the middle of their lower edge
const BIG = Vector2(160,188)
const PILES = [Vector2(28,190),Vector2(228,190)]
const CARDS = [["Customer's Expectations","The right flavours","Fresh and neat on top","The right number"],
	["How to Make It","Fill, ice, then decorate","Put them in the display","Bag what was ordered"]]
const FILLING = {"boston":"Fill Boston Cream with custard. Let go in the green","maple":"Fill Maple Caramel with caramel. Let go in the green","jelly":"Fill it with strawberry jelly. Let go in the green"}
const ICING = {"boston":"Dip Boston Cream in the chocolate","maple":"Dip Maple Caramel in the maple icing","jelly":"Roll Strawberry Jelly in the sugar","sprinkle":"Dip Sprinkle in the pink icing"}
const TOPPING = {"boston":"Zigzag the chocolate over Boston Cream","maple":"Zigzag the vanilla over Maple Caramel","sprinkle":"Press Sprinkle into the sprinkles"}
const TELL = {"round":"This one gets a filling: take a round donut","ring":"Sprinkle has a hole: take a ring","case":"Put every donut on its own shelf","one":"One donut: take a small bag","more":"More than one: take a big bag",
	"pack":"Put each donut from the order in a small bag","close":"Swipe down to close the bag","out":"Slide the order to the counter","serve":"Put it on the tray"}
const OOPS = ["Check the list","Too much! Take a new donut","A little more filling","That is not its shelf","Small bag for one, big bag for more","Check the order","Something is missing"]
const ASKS = ["Two Li'L Donuts, please!","Six Li'L Donuts, please!","Three donuts, but one in its own bag, please!"]
const PACKED = "Packed   %d / %d"
var tray = [] # the three donuts being finished
var hand = -1 # which of them is held
var holding = "" # or what else
var dwell = 0.0 # how long it has been at the same place
var spot = -1 # and which place
var rubbed = 0.0
var fly = [] # a donut going back: [which, from, seconds left]
var shown = [] # flavours put in the case
var sold = [] # and what was taken from them
var bag = false # an empty bag stands ready
var part_ = 0 # which bag of the order
var packed = [] # what is in it
var ready_ = [] # closed bags: true for a big one
var pop = 0.0 # seconds left of a small bag dropping into the big one
var place = Vector2.ZERO
var from = Vector2.ZERO

func deal():
	var finish = ["boston","maple","jelly","sprinkle"]
	var a = finish.duplicate()
	a.shuffle()
	var six = a.slice(0,3)+["glazed","fritter",[a[3],"glazed","fritter"].pick_random()]
	six.sort_custom(func(x,y): return KINDS.find(x)<KINDS.find(y))
	var b = finish.duplicate()
	b.shuffle()
	var o = [{"made":a.slice(0,3),"packs":[six],"ask":1},{"made":b.slice(0,3),"packs":[[b[0],["glazed","fritter"].pick_random()],[b[1]]],"ask":2}]
	if randf()<0.5:
		o.reverse()
	return [{"made":["boston","jelly","sprinkle"],"packs":[["boston","sprinkle"]],"ask":0}]+o

func title(): return "Li'L Donuts"
func icon(at): g.draw_texture(g.picture("r_small_donuts"),at)
func cards(): return CARDS
func ask(): return ASKS[now().ask]
func words(): return [title(),PACKED]+ASKS+NAMES.values()+TANK_NAMES+BOWL_NAMES+["Round","Rings","Sprinkles","Vanilla"]+TELL.values()+FILLING.values()+ICING.values()+TOPPING.values()+OOPS+CARDS[0]+CARDS[1]

func good():
	super()
	g.ttl = 0 # an old remark does not stay into the next step

func begin():
	tray = []
	for k in now().made:
		tray.append({"kind":k,"base":false,"level":0.0,"fill":false,"ice":false,"top":false,"rub":0.0,"line":[],"long":0.0,"shown":false})
	hand = -1
	holding = ""
	dwell = 0
	spot = -1
	fly = []
	shown = []
	sold = []
	bag = false
	part_ = 0
	packed = []
	ready_ = []
	pop = 0
	place = Vector2.ZERO
	scene = "prep"
	to("base")

func wants(i): return PARTS[tray[i].kind].get(step,"") # what this donut gets at this station
func open_(i): return not tray[i][step] and wants(i)!="" # and whether it is still waiting for it

func following():
	# The first donut that still needs something here.
	for i in 3:
		if (not tray[i].shown) if step=="case" else open_(i):
			return i
	return -1

func onward():
	if following()>=0:
		return
	good()
	match step:
		"base": to("fill","fill",1)
		"fill": to("ice","ice",1)
		"ice": to("top","top",1)
		"top": to("case","case",1)
		"case": to("bag")

func pack(): return now().packs[part_]
func large(): return pack().size()>1
func section(k): return Vector2(48+80*(KINDS.find(k)%3),21+52*(KINDS.find(k)/3))
func section_at(p):
	return KINDS[clampi(int((p.x-8)/80),0,2)+(3 if p.y>55 else 0)] if p.y<112 and p.y>-20 else ""
func in_case(k): return shown.count(k)-sold.count(k) if k in now().made else 3
func bag_at(): return BIG if large() else SMALL
func tank(i): return Vector2(62+66*i,95) # where a donut sits under a nozzle
func bowl(i): return Vector2(33+(63.5*i),50)

func hold(at):
	held = true
	grip = at-pos
	item = at
	dwell = 0
	spot = -1
	g.bell(99)

func back_():
	# What is held goes back where it came from.
	if hand>=0:
		fly = [hand,shown_at(),0.16]
	hand = -1
	holding = ""
	held = false
	dwell = 0
	spot = -1

func wrong(cost,words_):
	back_()
	slip(cost,words_)

func shown_at():
	# A donut at work clicks into place.
	if spot>=0 and step=="fill": return tank(spot)
	return item

# --- touches -------------------------------------------------------------------------------------------------
func touch(p):
	from = p
	match step:
		"base":
			if p.y<108:
				holding = "round" if p.x<128 else "ring"
				hold(p)
		"fill","ice","top","case":
			for i in 3:
				if absf(p.x-SPOTS[i].x)<33 and p.y>114 and p.y<192 and not (tray[i].shown if step=="case" else tray[i][step]):
					hand = i
					hold(SPOTS[i])
			if step=="top" and p.y<108 and p.x>132:
				holding = "choc" if p.x<188 else "white"
				hold(p)
		"bag":
			if p.y>112 and (p.x<62 or p.x>194):
				holding = "small" if p.x<62 else "big"
				hold(PILES[0 if p.x<62 else 1])
		"pack":
			var k = section_at(p)
			if k!="" and in_case(k)>0:
				holding = k
				hold(section(k))
			elif absf(p.x-bag_at().x)<40 and p.y>112:
				held = true
		"close": held = absf(p.x-bag_at().x)<44 and p.y>100
		"out","serve":
			var at = BIG+place
			held = Rect2(at-Vector2(76,78),Vector2(120,90)).has_point(p)
			grip = place-p
	if not held:
		quiet += 1.0

func drag():
	if hand>=0 or holding!="":
		follow()
	match step:
		"base":
			if item.y>116 and holding!="":
				var i = 0
				for k in 3:
					if absf(item.x-SPOTS[k].x)<absf(item.x-SPOTS[i].x): i = k
				if not tray[i].base and item.distance_to(SPOTS[i])<34:
					put_base(i)
		"fill":
			var k = near(TANKS.size(),tank,19)
			if spot>=0 and k!=spot:
				filled()
				return
			spot = k
		"ice":
			spot = near(BOWLS.size(),bowl,26)
			if spot==3 and wants(hand)=="sugar":
				tray[hand].rub += old.distance_to(pos)
				if tray[hand].rub>=RUB:
					finish_()
		"top":
			if hand>=0:
				spot = 0 if absf(item.x-DISH.x)<46 and absf(item.y-DISH.y)<30 else -1
			else:
				drizzle()
		"bag":
			if item.x>74 and item.x<186:
				var right = (holding=="big")==large()
				back_()
				if right:
					bag = true
					g.bell(0x46)
					good()
					to("pack")
				else:
					slip(4,OOPS[4])
		"pack":
			if holding=="":
				if pos.y-from.y>18: # closing it too early
					held = false
					slip(5,OOPS[6])
			elif item.y>124:
				put_in()
		"close":
			if pos.y-from.y>16:
				held = false
				ready_.append(large())
				g.bell(0x47)
				bag = false
				animate(0.35,func():
					good()
					packed = []
					if part_<now().packs.size()-1:
						part_ += 1
						to("bag")
					else:
						to("out"))
		"out":
			place.x = maxf(pos.x-from.x,-10)
			if out(true):
				place = Vector2(40,-8)
				to("serve","counter",1)
		"serve":
			place = pos+grip
			var at = BIG+place
			if absf(at.x-20*int(ready_.size()>1)-TRAY.x)<30 and absf(at.y-TRAY.y-10)<34:
				g.bell(106)
				serve()

func near(count,where,reach):
	for i in count:
		if item.distance_to(where.call(i))<reach:
			return i
	return -1

func put_base(i):
	if holding!=wants(i):
		wrong(5,OOPS[0])
		return
	tray[i].base = true
	held = false
	holding = ""
	quiet = 0
	g.bell(101)
	onward()

func finish_():
	# This donut has what it gets here.
	tray[hand][step] = true
	g.ttl = 0
	back_()
	quiet = 0
	g.bell(106)
	onward()

func filled():
	# Taken off the nozzle.
	var t = tray[hand]
	if t.level>=PLUMP:
		finish_()
		return
	var some = t.level>0
	back_()
	if some: g.message(OOPS[2]) # free: it keeps what it has

func drizzle():
	for i in 3:
		var t = tray[i]
		var at = item-SPOTS[i]
		if not PARTS[t.kind].top in ["choc","white"] or t.top or (at/Vector2(19,17)).length()>1:
			continue
		t.long += old.distance_to(pos)
		if holding!=PARTS[t.kind].top:
			if t.long>14:
				t.long = 0
				wrong(5,OOPS[0])
			return
		if t.line.is_empty() or t.line[-1].distance_to(at)>1:
			t.line.append(at)
		var ys = t.line.filter(func(q): return q!=Vector2.INF).map(func(q): return q.y)
		if t.long>=DRIZZLE and ys.max()-ys.min()>=SPREAD:
			t.top = true
			back_()
			quiet = 0
			g.bell(106)
			onward()
			return
	# a wrong bottle leaves nothing behind, and a new stroke starts a new line
	for i in 3:
		if not tray[i].line.is_empty() and tray[i].line[-1]!=Vector2.INF and (item-SPOTS[i]).length()>21:
			tray[i].line.append(Vector2.INF)

func put_in():
	var k = holding
	back_()
	if packed.count(k)>=pack().count(k):
		slip(5,OOPS[5])
		return
	packed.append(k)
	sold.append(k)
	quiet = 0
	g.bell(101)
	pop = 0.45
	if packed.size()==pack().size():
		animate(0.5,func():
			good()
			to("close"))

func let_go():
	match step:
		"fill":
			if hand>=0 and spot>=0:
				filled()
				return
		"top":
			for t in tray:
				if not t.line.is_empty() and t.line[-1]!=Vector2.INF: t.line.append(Vector2.INF)
		"case":
			var k = section_at(item)
			if k!="":
				if k!=tray[hand].kind:
					wrong(4,OOPS[3])
					return
				tray[hand].shown = true
				shown.append(k)
				hand = -1
				quiet = 0
				g.bell(106)
				onward()
				return
		"out": place = Vector2.ZERO
		"serve": place = Vector2(40,-8)
	back_()

func process(dt):
	super(dt)
	pop = maxf(0,pop-dt)
	if not fly.is_empty():
		fly[2] -= dt
		if fly[2]<=0: fly = []

func working(dt):
	if not held or hand<0 or spot<0:
		return held
	var t = tray[hand]
	dwell += dt
	var what = wants(hand)
	match step:
		"fill":
			if TANKS[spot]!=what:
				if dwell>0.35: wrong(5,OOPS[0])
			else:
				if t.level==0: g.bell(0x46)
				t.level += dt*SPEED
				if t.level>=BURST:
					t.level = 0
					wrong(3,OOPS[1])
		"ice":
			if BOWLS[spot]!=what:
				if dwell>0.35: wrong(5,OOPS[0])
			elif what!="sugar" and dwell>DIP:
				finish_()
		"top":
			if what!="sprinkles":
				if dwell>0.35: wrong(5,OOPS[0])
			elif dwell>0.3:
				finish_()
	return true

func missing():
	# What the bag still needs, in the order of the list.
	var have = packed.duplicate()
	var list = []
	for k in pack():
		if k in have: have.erase(k)
		else: list.append(k)
	return list

func help():
	var i = following() if step in ["base","fill","ice","top"] else -1
	match step:
		"base": return TELL[wants(i)]
		"fill": return FILLING[tray[i].kind]
		"ice": return ICING[tray[i].kind]
		"top": return TOPPING[tray[i].kind]
		"bag": return TELL["more" if large() else "one"]
	return TELL[step]

func goal():
	var first = fmod(time,2.6)<1.2
	var f = fmod(time,1.3)/1.3
	var i = following() if step in ["base","fill","ice","top","case"] else -1
	match step:
		"base": return (Vector2(66,54) if wants(i)=="round" else Vector2(190,54)) if first else SPOTS[i]
		"fill": return SPOTS[i] if first else tank(TANKS.find(wants(i)))
		"ice": return SPOTS[i] if first else bowl(BOWLS.find(wants(i)))+(Vector2(14*sin(time*9),0) if wants(i)=="sugar" else Vector2.ZERO)
		"top":
			if wants(i)=="sprinkles": return SPOTS[i] if first else DISH
			return BOTTLES[wants(i)]-Vector2(0,24) if first else SPOTS[i]+Vector2(14*sin(time*9),-12+24*f)
		"case": return SPOTS[i] if first else section(tray[i].kind)
		"bag": return PILES[int(large())]-Vector2(0,22) if first else bag_at()-Vector2(0,28)
		"pack": return (section(missing()[0]) if first else SMALL-Vector2(0,34)) if not missing().is_empty() else null
		"close": return bag_at()+Vector2(0,-54+30*f)
		"out": return BIG-Vector2(0,30)
		"serve": return BIG+place-Vector2(0,30) if first else TRAY-Vector2(0,14)
	return null

func status():
	if step=="pack":
		return g.filled(PACKED,[packed.size(),pack().size()])
	return ""

# --- drawing -------------------------------------------------------------------------------------------------
func mid(name,at,tint=Color.WHITE):
	var t = g.picture("r_donuts_"+name)
	pic("r_donuts_"+name,roundf(at.x-t.get_width()/4.0),roundf(at.y-t.get_height()/4.0),tint)

func foot(name,at):
	var t = g.picture("r_donuts_"+name)
	pic("r_donuts_"+name,roundf(at.x-t.get_width()/4.0),roundf(at.y-t.get_height()/2.0))

func sign_(s,x,y,w,h,rows=1): say(s,Rect2(x*2+4,384+y*2,w*2-8,h*2),18,INK,rows)

func donut(i,at):
	var t = tray[i]
	var p = PARTS[t.kind]
	if not t.base: return
	at = at.round()
	mid("ring" if p.base=="ring" else "round%d" % clampi(int(t.level*3.9),0,3),at)
	if t.ice or t.rub>0:
		mid("on_"+p.ice+(str(3 if t.ice else clampi(int(t.rub/RUB*3)+1,1,2)) if p.ice=="sugar" else ""),at)
	if t.top and p.top=="sprinkles": mid("on_sprinkles",at)
	var last = Vector2.INF
	for q in t.line: # as the player drew it
		if last!=Vector2.INF and q!=Vector2.INF:
			for k in maxi(1,ceili(last.distance_to(q))):
				var a = last.lerp(q,k/maxf(1,ceilf(last.distance_to(q))))
				if (a/Vector2(16,14)).length()<1:
					dot(at.x+a.x-1,at.y+a.y-1,2,2,SQUEEZE[p.top])
		last = q
	if t.fill: mid("dot_"+p.fill,at+Vector2(0,14))

func ground(station,x):
	g.draw_texture(g.picture("r_donuts_"+station),Vector2(x*2,384))
	match station:
		"prep":
			for k in 2:
				for i in 6:
					mid(["round3","ring"][k],Vector2(33+124*k+33*(i%3)+x,32+33*(i/3)))
				dot(38+124*k+x,86,56,16,INK)
				dot(39+124*k+x,87,54,14,Color.WHITE)
				sign_(["Round","Rings"][k],39+124*k+x,87,54,14)
		"fill":
			for k in 3: sign_(TANK_NAMES[k],35+66*k+x,42,54,15)
		"ice":
			for k in 4: sign_(BOWL_NAMES[k],roundf(3+63.5*k)+x,89,60,15)
		"top":
			sign_("Sprinkles",37+x,89,54,15)
			sign_("Chocolate",134+x,89,54,15)
			sign_("Vanilla",188+x,89,54,15)
			for k in BOTTLES:
				if holding!=k: foot("bottle_"+k,BOTTLES[k]+Vector2(x,0))
		"case":
			for k in KINDS:
				var at = section(k)+Vector2(x,0)
				var count = in_case(k)
				if k==holding: count -= 1
				for i in count: mid(k,at+Vector2(22*i-11*(count-1),0))
				sign_(NAMES[k],at.x-37,at.y+19,75,14)

func props(x):
	g.draw_set_transform(Vector2.ZERO)
	if scene=="counter":
		meal(BIG+place+Vector2(x,0))
		return
	if scene!="case" or step=="case":
		at_tray(x)
	else:
		at_bags(x)

func at_tray(x):
	pic("r_donuts_tray",20+x,114)
	for i in 3:
		sign_(NAMES[tray[i].kind],SPOTS[i].x-31+x,165,62,17)
		if i!=hand and not tray[i].shown and (fly.is_empty() or fly[0]!=i):
			donut(i,SPOTS[i]+Vector2(x,0))
	if not fly.is_empty() and not tray[fly[0]].shown:
		donut(fly[0],SPOTS[fly[0]].lerp(fly[1],clampf(fly[2]/0.16,0,1))+Vector2(x,0))
	if not held: return
	if holding in ["round","ring"]:
		mid("round3" if holding=="round" else "ring",item)
	elif holding!="":
		foot("squeeze_"+holding,item)
	elif hand>=0:
		var at = shown_at()
		if step in ["ice","top"] and spot>=0: at.y += 3
		donut(hand,at)
		if step=="fill" and spot>=0:
			gauge(at+Vector2(24,-19),tray[hand].level)
		if spot>=0 and (step=="top" or step=="ice" and spot<3):
			mid("dip_"+(BOWLS[spot] if step=="ice" else "sprinkles"),at+Vector2(0,11))

func gauge(at,level):
	const H = 36.0
	at = at.round()
	dot(at.x,at.y,10,H+2,INK)
	dot(at.x+1,at.y+1,8,H,Color.WHITE)
	dot(at.x+1,at.y+1,8,H*(1-PLUMP/BURST)-4,Color("f8b0b0"))
	dot(at.x+1,at.y+1+H*(1-PLUMP/BURST)-9,8,9,Color("60d060"))
	dot(at.x+3,at.y+1+H*(1-minf(1,level/BURST)),4,H*minf(1,level/BURST),PAINT[wants(hand)])

func at_bags(x):
	var m = Vector2(x+place.x,0)
	if step in ["bag","pack","close"]:
		foot("small_pile",PILES[0]+Vector2(x,0))
		foot("big_pile",PILES[1]+Vector2(x,0))
	for b in ready_:
		foot("big_shut" if b else "small_shut",(BIG if b else SMALL)+m)
	if bag:
		var k = clampf(pop/0.45,0,1)
		if large():
			foot("big_open",BIG+m)
			var n_ = packed.size()-(1 if pop>0 else 0)
			for i in n_: # the small bags stand in the big one
				foot("small_shut",BIG+m+Vector2([-10,10,0,-6,7][i%5],-39-2*(i%2)))
			if pop>0: # and the new one hops over
				var way_ = 1-k
				var at = SMALL.lerp(BIG-Vector2(0,39),way_)-Vector2(0,34*sin(way_*PI))
				foot("small_shut",at+m)
			foot("big_front",BIG+m)
			if step=="pack" and packed.size()<pack().size() and pop<=0.1: foot("small_open",SMALL+m)
		else:
			foot("small_open",SMALL+m)
			if not packed.is_empty():
				mid(packed[-1],SMALL+m+Vector2(0,-34-22*k*k))
				foot("small_front",SMALL+m)
	if held and holding!="":
		if step=="bag": foot(holding+"_shut",item)
		else:
			mid(holding,item)
			foot("tongs",item+Vector2(0,6))

func meal(at):
	at = at.round()
	var two = ready_.size()>1
	if two: foot("small_shut",at-Vector2(50,0))
	foot("big_shut" if ready_[0] else "small_shut",at)

func carried(at): meal(at+Vector2(24 if ready_.size()>1 else 0,8))

func ticket():
	if step in ["base","fill","ice","top","case"]:
		for i in 3:
			var y = 101+60*i
			var t = tray[i]
			var p = PARTS[t.kind]
			g.draw_texture(g.picture("r_donuts_"+t.kind),Vector2(290,y+2))
			say(NAMES[t.kind],Rect2(356,y+2,146,28),20,PINK if t.shown else INK,1,"l")
			var x = 366
			for k in ["fill","ice","top"]:
				if p[k]=="": continue
				g.draw_circle(Vector2(x,y+42),11,INK)
				if p[k]=="sprinkles":
					g.draw_circle(Vector2(x,y+42),9,Color.WHITE)
					for q in 5: g.draw_circle(Vector2(x,y+42)+Vector2(5.5,0).rotated(q*TAU/5),2.2,[Color("e8283c"),Color("2c78e0"),Color("38b048"),Color("f08020"),Color("db2079")][q])
				else:
					g.draw_circle(Vector2(x,y+42),9,PAINT[p[k if k!="top" else "ice"]])
					if k=="top": # a drizzle: a line on the icing
						g.draw_polyline([Vector2(x-6,y+37),Vector2(x+6,y+40),Vector2(x-6,y+44),Vector2(x+5,y+47)],SQUEEZE[p.top],2.5)
				if t[k]: # done
					g.draw_polyline([Vector2(x+9,y+40),Vector2(x+14,y+48),Vector2(x+23,y+32)],Color.WHITE,8)
					g.draw_polyline([Vector2(x+9,y+40),Vector2(x+14,y+48),Vector2(x+23,y+32)],PINK,4)
				x += 44
		return
	var rows = [] # [flavour, wanted, packed, which bag]
	for b in now().packs.size():
		var list = now().packs[b]
		for k in KINDS:
			if k in list:
				rows.append([k,list.count(k),list.count(k) if b<part_ or step in ["close","out","serve"] and b==part_ else packed.count(k) if b==part_ else 0,b])
	var gap = 14 if now().packs.size()>1 else 0
	var high = minf(44,(182.0-gap)/rows.size())
	var y0 = 100+(180-gap-high*rows.size())/2
	for i in rows.size():
		var r = rows[i]
		var y = y0+high*(i+0.5)+gap*r[3]
		var full = r[2]>=r[1]
		if i>0 and rows[i-1][3]!=r[3]: g.draw_line(Vector2(292,y-high/2-gap/2),Vector2(498,y-high/2-gap/2),Color("b0b0b8"),2)
		g.draw_texture(g.picture("r_donuts_"+r[0]+"_s"),Vector2(294,y-18))
		say(NAMES[r[0]],Rect2(344,y-15,128,30),20,PINK if full else INK,1,"l")
		say("x%d" % r[1],Rect2(470,y-15,34,30),22,PINK if full else INK,1,"c",true)

# --- test ----------------------------------------------------------------------------------------------------
func px(p): return p*2+Vector2(0,384)

func way_(points,lift=true):
	g.press(px(points[0]))
	for i in range(1,points.size()):
		for k in 6: g.move_pointer(px(points[i-1].lerp(points[i],(k+1)/6.0)))
	if lift: g.release(px(points[-1]))

func up(): g.release(px(pos))

func wait(s):
	for i in ceili(s*60): g._process(1/60.0)

func zigzag(i): # from side to side, down the donut
	var list = []
	for k in 7: list.append(SPOTS[i]+Vector2(14 if k%2 else -14,-9+3*k))
	return list

func rub_(): # through the sugar
	return [bowl(3),bowl(3)+Vector2(18,0),bowl(3)-Vector2(18,0),bowl(3)+Vector2(18,6),bowl(3)-Vector2(18,6),bowl(3)+Vector2(18,0)]

func do(i,seconds=1.6):
	# What donut i needs at this station.
	match step:
		"base": way_([Vector2(66,54) if wants(i)=="round" else Vector2(190,54),SPOTS[i]])
		"fill":
			way_([SPOTS[i],tank(TANKS.find(wants(i)))],false)
			wait(seconds)
			up()
		"ice":
			if wants(i)=="sugar": way_([SPOTS[i]]+rub_())
			else:
				way_([SPOTS[i],bowl(BOWLS.find(wants(i)))],false)
				wait(0.6)
				up()
		"top":
			if wants(i)=="sprinkles":
				way_([SPOTS[i],DISH],false)
				wait(0.5)
				up()
			else: way_([BOTTLES[wants(i)]-Vector2(0,24)]+zigzag(i))
		"case": way_([SPOTS[i],section(tray[i].kind)])

func put(k): way_([section(k),SMALL-Vector2(0,34)])

func act_():
	match step:
		"bag": way_([PILES[int(large())]-Vector2(0,22),bag_at()-Vector2(0,28)])
		"pack": put(missing()[0])
		"close": way_([bag_at()-Vector2(0,50),bag_at()-Vector2(0,20)])
		"out": way_([BIG-Vector2(20,30),Vector2(245,150)])
		"serve": way_([BIG+place-Vector2(0,20),TRAY-Vector2(0,10)])
		_: do(following())

func make(until=""):
	# Plays one customer up to the step named, without a mistake.
	for i in 60:
		if phase!="work" or step==until: return
		var was = [phase,step,following() if step in ["base","fill","ice","top","case"] else -1,packed.size()]
		act_()
		wait(0.6)
		if was==[phase,step,following() if step in ["base","fill","ice","top","case"] else -1,packed.size()]:
			print("stuck at ",step," ",now())
			return

func run(late=false):
	g.go("donuts")
	wait(0.3)
	for i in cards().size():
		wait(0.3)
		g.tap(423,667)
	for k in ORDERS:
		assert(phase=="ask" and n==k)
		wait(0.5)
		g.tap(256,600)
		assert(phase=="work" and step=="base")
		if late and k==2: wait(5.1)
		make()
		assert(phase=="thanks" and ready_.size()==now().packs.size())
		wait(0.2)
		if phase=="thanks" and time>0.4: g.tap(256,600)
	assert(g.state=="finish")

func start_at(o,until):
	g.go("donuts")
	g.age = 1
	n = 1
	orders[1] = o
	phase = "ask"
	advance()
	slide = 0
	make(until)
	return step==until and g.faults==0

func test():
	g.activity = "donuts"
	run()
	assert(g.final_score()==100)
	run(true)
	assert(g.final_score()==100-HELP)
	for i in 40: # what is dealt can always be made
		var o = deal()
		assert(o.size()==ORDERS and o[0].packs==[["boston","sprinkle"]])
		assert(o.map(func(q): return q.packs.reduce(func(a,b): return a+b.size(),0)).slice(1).max()==6 and o[1].packs.size()+o[2].packs.size()==3)
		for q in o:
			assert(q.made.size()==3)
			for k in q.made:
				var count = 0
				for b in q.packs: count += b.count(k)
				assert(count<=1 and q.made.count(k)==1)
	var six = {"made":["maple","sprinkle","boston"],"packs":[["boston","maple","sprinkle","glazed","glazed","fritter"]],"ask":1}
	assert(start_at(six,"serve"))
	make()
	assert(phase=="thanks" and clean and g.faults==0)
	assert(start_at(six,"base"))
	way_([Vector2(190,54),SPOTS[0]]) # a ring cannot be filled
	assert(not tray[0].base and g.faults==5)
	way_([Vector2(190,54),SPOTS[2]]) # the same mistake counts once in a step
	assert(g.faults==5)
	way_([Vector2(66,54),Vector2(66,104)]) # let go on the way: free
	do(2) # any order will do
	assert(tray[2].base and g.faults==5)
	make("fill")
	do(0,0.8) # too little is free, and stays in
	assert(not tray[0].fill and tray[0].level>0.3 and g.faults==5)
	do(0,0.9)
	assert(tray[0].fill and g.faults==5)
	do(2,2.4) # until it bursts
	assert(not tray[2].fill and tray[2].level==0 and g.faults==8)
	way_([SPOTS[2],tank(2)],false) # wrong filling
	wait(0.5)
	up()
	assert(tray[2].level==0 and g.faults==13)
	way_([SPOTS[1],tank(0)],false) # the ring gets none
	wait(0.5)
	up()
	assert(g.faults==13)
	make("ice")
	way_([SPOTS[0],bowl(1)]) # too quick: nothing happens
	assert(not tray[0].ice and g.faults==13)
	way_([SPOTS[0],bowl(0)],false)
	wait(0.5)
	up()
	assert(not tray[0].ice and g.faults==18)
	make("top")
	way_([BOTTLES.choc-Vector2(0,24)]+zigzag(0)) # chocolate on maple
	assert(not tray[0].top and tray[0].line.is_empty() and g.faults==23)
	way_([BOTTLES.white-Vector2(0,24)]+zigzag(0).slice(0,3)) # half a drizzle stays
	assert(not tray[0].top and tray[0].long>40)
	for k in 4: way_([BOTTLES.white-Vector2(0,24),SPOTS[0]-Vector2(14,9),SPOTS[0]+Vector2(14,-9)]) # only at the top: not finished
	assert(not tray[0].top and g.faults==23)
	way_([BOTTLES.white-Vector2(0,24)]+zigzag(0).slice(2))
	assert(tray[0].top and g.faults==23)
	make("case")
	way_([SPOTS[0],section("boston")])
	assert(not tray[0].shown and g.faults==27)
	way_([SPOTS[0],Vector2(100,130)]) # back on the tray: free
	make("bag")
	assert(g.faults==27)
	way_([PILES[0]-Vector2(0,22),bag_at()-Vector2(0,28)])
	assert(step=="bag" and g.faults==31)
	make("pack")
	put("jelly") # not ordered
	assert(packed.is_empty() and g.faults==36)
	put("glazed")
	wait(0.5)
	put("glazed")
	wait(0.5)
	put("maple")
	wait(0.5)
	put("maple") # there was only one: nothing happens
	assert(packed==["glazed","glazed","maple"] and g.faults==36)
	way_([BIG-Vector2(0,50),BIG-Vector2(0,20)]) # closing it half full
	assert(step=="pack" and g.faults==41)
	make()
	assert(phase=="thanks" and not clean)
	n = 0 # mistakes are free for the first customer
	phase = "ask"
	advance()
	slide = 0
	g.faults = 0
	way_([Vector2(190,54),SPOTS[0]])
	assert(g.faults==0 and not tray[0].base)
	return true
