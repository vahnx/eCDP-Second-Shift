extends "res://shift.gd"
# Apple Pies in Modern. What is fact and what is ours: work/b32/pies/RESEARCH.md and NOTES.md.
# From the research: the first four pies hold down the corners of the baking paper, a small tray bakes about 9 minutes and a larger one
# longer, 10 minutes to cool, a time on every carton and into the bin when it has passed; until 1992 the pies were fried, in a vat of their own.
# Ours: the gestures, the points, 5 minutes in the frier, and the lunch shift with its fast clock and its customers.
const BAKE = {4:9,8:12} # minutes for a tray
const COOL = 10
const GOOD_FOR = 180 # minutes in the warmer
const FRY = 300 # seconds
const DRAIN = 5.0
const SHEET = Vector2(180,98) # middle of the baking tray on the table
const WIRE = Vector2(68,108) # and where it cools
const CRATE = Vector2(52,100)
const START = Vector2(132,184) # the tray in front of the oven, by the middle of its lower edge
const INSIDE = Vector2(132,112)
const KEYS = {4:Vector2(132,22),8:Vector2(164,22),12:Vector2(196,22)}
const SKIP = Vector2(4,6) # beside the oven, and FRYSKIP beside the frier
const FRYSKIP = Vector2(215,3)
const DOOR = Vector2(55,42)
const BASKET = Vector2(66,122)
const FEET = Vector2(29,82) # that point in the basket's picture
const BOX = Vector2(174,83) # the freezer box beside the frier, its middle
const COMING = Vector2(206,112)
const VAT = Vector2(161,128)
const LIFTED = Vector2(168,112)
const SWITCH = [Vector2(48,168),Vector2(168,168)]
const MORNING = 660 # 11:00, when the pies of the lesson go into their cartons
const STICKERS = [720,840,1020]
const BIN = Vector2(36,158)
const NEWS = Vector2(138,158) # the new cartons in front of the warmer
const PLATE = Vector2(222,158)
# the lunch shift
const SPEED = 3.0 # minutes in a second
const QUICK = 4.0 # times as fast after Fast Forward
const TEAM = 870 # 2:30
const TEAMS = 6 # pies for the team
const PATIENCE = 30.0
const BURN = 21.0 # minutes too long in the oven
const AHEAD = 80 # how far help looks ahead
const SPARE = 8 # so many may be left over
const FAST = Rect2(212,142,44,44)
const TRASH = Vector2(228,110)
const CARDS = [["Customer's Expectations","Hot, with a crisp crust","Never past its time","No waiting in line"],
	["Baked Pies","Leave gaps on the tray","Cool for 10 minutes","Good for 3 hours"],
	["Bake Ahead","4 pies take 9 minutes","8 pies take 12 minutes","Oldest good pie first"]]
const ASKS = {0:"Two apple pies, please!",2:"Two fried apple pies, please! Like the old days.",3:"Three fried apple pies, please! Like the old days.",6:"I need 6 pies for my team at 2:30!"}
const TELL = {"lay":"Put a frozen pie in each corner, to hold the paper down","go":"Slide the tray to the right","in":"Push the tray up into the oven","key":"Tap the button for 4 pies",
	"fast":"Tap Fast Forward","alarm":"The bell! Tap the oven door","out":"Pull the tray out and slide it to the right","fold":"The pies have to cool. Tap the cartons to fold them",
	"cool":"Let the pies cool...","box":"Slide each pie into a carton","stamp":"It is 11:00 and pies are good for 3 hours. Which sticker?","away":"Slide the cartons to the right",
	"stock":"Put the new pies at the back, on the right","old":"This pie is past its time. Drag it into the bin","take":"Take the oldest pies first. Read the stickers","serve":"Put it on the tray",
	"fill":"Drag the pies for this order into the basket","send":"Slide the basket left to the frier","lower":"Lower the basket into the oil","switch":"Tap the switch below the vat","ring":"Tap the flashing switch",
	"lift":"Press the basket to lift it, and keep holding","back":"Slide the basket to the right","sleeve":"Tap the paper sleeves to open them","slip":"Careful, hot! Slide each pie into a sleeve"}
const BRIEF = ["Pick a tray, 4 or 8 pies, and it goes into the oven","Tap the oven when it rings. When the tray has cooled, tap it to fill the cartons",
	"Tap a pie to serve it. Pies past their time go into the bin","The clock runs fast! The list shows who is coming. Bake ahead"]
const DUTY = {"give":"A customer is waiting. Tap the oldest good pie","oven":"The oven is ringing. Take the pies out","pack":"These have cooled. Tap the tray","old":"A pie is past its time. Drag it into the bin","bake":"Bake some more. Look at the list"}
const OOPS = ["Leave a gap between the pies","The button says how many pies are on the tray","Let them cool first","Pies are good for 3 hours","New pies go behind the old ones","That pie is still good",
	"That pie is past its time","The older one goes first","Check the order","That is the vat for fish","Let it drain for 5 seconds","The pies are burnt!","A customer left without a pie","The team had to wait",
	"Old pies were left in the warmer","Too many pies were left over"]
const TALK = ["The oven is full","They are still baking","There is no room on the rack","The warmer is full","Nobody is waiting yet","Before 1992 the pies were fried!","Tap a tray of pies first"]
const COOLING = "Cooling   %s"
const DRAINING = "Draining   %d"
const NAME_ = "%d Apple Pies"
const BAKED = "Baked"
const FRIED = "Fried"
const NEXT = "Coming up"
const TEAM_ = "Team"
const GO_ON = "Tap to go on"
var laid = [] # corners with a pie
var place = Vector2.ZERO # what is moved as a whole
var left = 0.0 # seconds on the timer
var cooling = 0.0
var folded = [] # cartons: 0 flat, 1 open, 2 with a pie
var gone = [] # pies that left the rack
var carrying = -1
var away = 0.0 # how far the cartons were moved
var stuck = false # the stickers are on
var lane = [] # times on the cartons in the warmer, 0 is an empty place
var taken = 0
var drained = 0.0
var full = 0 # pies in the basket
var fly = [] # [picture, from, to, when, scale]: things that hop over
var clip = 0 # page of the explanation
var t = 0.0 # minutes
var oven = {}
var rack = [{},{}]
var warm = []
var queue = []
var plan = []
var quick = false
var served = 0
var lost = 0

func deal():
	var wants = [1,1,2,2,2,3]
	wants.shuffle()
	var who = [1,2,3,4,5]
	who.shuffle()
	var list = []
	for i in 6: list.append({"at":675+i*28+randi_range(-3,3),"want":wants[i],"who":who[i%5]})
	list.append({"at":TEAM,"want":TEAMS,"who":0})
	return [{"kind":"baked","many":2},{"kind":"fried","many":randi_range(2,3)},{"kind":"shift","many":TEAMS,"plan":list}]

func title(): return "Apple Pies"
func icon(at): g.draw_texture(g.picture("r_icon_pies"),at)
func cards(): return CARDS
func many(): return now().many
func fried(): return now().kind=="fried"
func ask():
	if phase=="work" and fried(): return help() # the frier is new, so the trainer explains it for nothing; only the ring costs points
	return ASKS[0 if now().kind=="baked" else many()]
func words(): return [title(),COOLING,DRAINING,NAME_,BAKED,FRIED,NEXT,TEAM_,GO_ON,"FISH","PIES"]+ASKS.values()+TELL.values()+BRIEF+DUTY.values()+OOPS+TALK+CARDS[0]+CARDS[1]+CARDS[2]

func good():
	super()
	g.ttl = 0 # an old remark does not stay into the next step

func begin():
	laid = [false,false,false,false]
	folded = []
	gone = []
	carrying = -1
	away = 0
	stuck = false
	taken = 0
	drained = 0
	full = 0
	fly = []
	left = 0
	cooling = 0
	lane = [MORNING-5,750,0,0,0,0]
	if now().kind=="baked":
		scene = "lay"
		to("lay")
	elif fried():
		scene = "bench"
		to("fill")
		g.message(TALK[5])
	else:
		open_shift()
		scene = "board"
		to("brief")

func open_shift():
	clip = 0
	t = MORNING
	oven = {}
	rack = [{},{}]
	warm = [680,700,735,735,770,0,0,0,0,0]
	queue = []
	plan = now().plan.duplicate(true)
	quick = false
	served = 0
	lost = 0

func hour(m):
	m = int(m)
	return "%d:%02d" % [(m/60+11)%12+1,m%60]

# --- places ----------------------------------------------------------------------------------------------------
func corner(i): return Vector2(-32 if i%2==0 else 32,-36 if i<2 else 36)
func cart(i): return Vector2(210,52+34*i)
func shelf(i): return Vector2(28+40*i,76)
func label(i): return Vector2(68,70+38*i)
func slot(i): return Vector2(24+38.6*(i%5),95 if i<5 else 122)
func spot(i): return Vector2(204,36 if i==0 else 73) # a tray on the rack
func stand(i): return Vector2(22+70*i,162)
func count(): return many() if fried() else 4
func near(at,x,y): return absf(pos.x-at.x)<=x and absf(pos.y-at.y)<=y
func hop(name,from,to_,scale=1.0): fly.append([name,from,to_,clock,scale])

func hold(at):
	held = true
	grip = at-pos
	item = at
	place = at
	g.bell(99)

# --- touches -------------------------------------------------------------------------------------------------
func touch(p):
	match step:
		"lay":
			if near(CRATE,50,58): hold(p)
		"go":
			if near(SHEET,72,68): hold(SHEET)
		"in":
			if near(START-Vector2(0,16),62,34): hold(START)
		"key":
			for k in KEYS:
				if near(KEYS[k],16,20):
					if k!=4:
						slip(4,OOPS[1])
						return
					g.bell(0x0f)
					good()
					left = BAKE[4]*60
					to("fast")
					return
		"fast":
			if Rect2((FRYSKIP if fried() else SKIP)-Vector2(8,8),Vector2(54,54)).has_point(p):
				g.bell(0x2c)
				good()
				to("clock")
				return
		"alarm":
			if near(Vector2(132,82),86,82):
				g.hush()
				g.bell(0x3f)
				good()
				to("out")
				return
		"out":
			if near(INSIDE-Vector2(0,14),70,36): hold(INSIDE)
		"fold":
			held = true
			fold()
			if near(WIRE,64,62) and not fried(): slip(3,OOPS[2])
			return
		"cool":
			if near(WIRE,64,62): slip(3,OOPS[2])
			return
		"box":
			for i in count():
				if not gone.has(i) and near(WIRE+corner(i),32,28):
					carrying = i
					hold(WIRE+corner(i))
					return
		"stamp":
			for i in 3:
				if near(label(i),56,19):
					if STICKERS[i]!=MORNING+GOOD_FOR:
						slip(5,OOPS[3])
						return
					stuck = true
					g.bell(0x6b)
					good()
					animate(0.6,func(): to("away"))
					return
		"away":
			if p.x>150: hold(p)
		"stock":
			if near(NEWS,64,36): hold(NEWS)
		"old","take":
			for i in 6:
				if lane[i]>0 and near(shelf(i),20,34):
					carrying = i
					hold(shelf(i))
					return
		"serve":
			if near(place-Vector2(0,16),56,38): hold(place)
		"fill","send":
			if near(BOX,42,46):
				if full<3:
					carrying = 0
					hold(p)
				return
			if near(BASKET-Vector2(0,40),36,54):
				carrying = -1
				hold(BASKET)
		"lower":
			if near(COMING-Vector2(0,40),36,54): hold(COMING)
		"switch","ring":
			if near(SWITCH[0],34,18):
				slip(5,OOPS[9])
				return
			if near(SWITCH[1],38,18):
				g.hush()
				good()
				g.bell(0x0f)
				if step=="switch":
					left = FRY
					to("fast")
				else: to("lift")
				return
		"lift":
			if near(VAT-Vector2(0,8),36,30):
				hold(LIFTED)
				drained = 0
				g.bell(0x2c)
		"back":
			if near(LIFTED-Vector2(0,40),36,54): hold(LIFTED)
		"brief":
			clip += 1
			g.sound.play(0,1,1)
			if clip==BRIEF.size():
				g.ttl = 0
				to("shift")
			return
		"shift":
			on_board(p)
			return
	if not held and busy<=0: quiet += 1.0

func fold():
	for i in count():
		if folded[i]==0 and near(cart(i),38,17):
			folded[i] = 1
			quiet = 0
			g.bell(0x47)
	if folded.count(0)==0:
		held = false
		good()
		if fried(): to("box")
		else: to("cool")

func drag():
	match step:
		"lay","box","old","take","shift": item = pos
		"fill","send":
			if carrying==0: item = pos
			else:
				follow(BASKET.y)
				place = item
				if out(false): send()
		"go":
			follow()
			place = Vector2(maxf(item.x,SHEET.x-12),SHEET.y)
			if out(true): to("in","oven",1)
		"in":
			follow(START.y)
			place = item
			if absf(place.x-INSIDE.x)<44 and place.y<INSIDE.y+14:
				g.bell(0x6d)
				good()
				to("key")
		"out":
			follow()
			place = Vector2(item.x,clampf(item.y,INSIDE.y,START.y))
			if out(true):
				g.bell(0x13)
				good()
				packing()
		"fold": fold()
		"away":
			away = maxf(0,pos.x+grip.x-item.x)
			if away>30:
				if fried():
					place = Vector2(190,168)
					to("serve","counter",1)
				else: to("stock","warmer",1)
		"stock":
			follow()
			place = item
			if place.y<118:
				if place.x<96:
					place = NEWS
					held = false
					slip(4,OOPS[4])
					return
				for i in 4: lane[2+i] = MORNING+GOOD_FOR
				g.bell(0x6d)
				good()
				to("old")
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
			if out(true): packing()
		"serve":
			follow()
			place = item
			if absf(place.x-TRAY.x)<32 and absf(place.y-TRAY.y)<34:
				g.bell(106)
				serve()

func packing():
	folded = []
	gone = []
	for i in count(): folded.append(0)
	cooling = 0.0 if fried() else COOL*60.0
	away = 0
	to("fold","pack",1)

func send():
	held = false
	if full!=many():
		place = BASKET
		slip(5,OOPS[8])
		return
	g.bell(0x29)
	good()
	to("lower","frier",-1)

func let_go():
	match step:
		"lay":
			var d = pos-SHEET
			if absf(d.x)<72 and absf(d.y)<70:
				var i = (1 if d.x>0 else 0)+(2 if d.y>0 else 0)
				if laid[i]:
					slip(3,OOPS[0])
					return
				laid[i] = true
				quiet = 0
				g.bell(0x27)
				if laid.count(false)==0:
					good()
					to("go")
		"box":
			var i = folded.find(1)
			gone.append(carrying)
			folded[i] = 2
			hop("fried" if fried() else "done",item,cart(i))
			carrying = -1
			quiet = 0
			g.bell(0x45)
			if folded.count(1)==0:
				good()
				to("away" if fried() else "stamp")
		"old":
			var i = carrying
			carrying = -1
			if lane[i]>MORNING:
				if near(BIN,40,40): slip(3,OOPS[5])
			elif near(BIN,40,44):
				lane[i] = 0
				g.bell(0x1c)
				good()
				to("take")
		"take":
			var i = carrying
			carrying = -1
			if near(BIN,30,30):
				slip(3,OOPS[5])
				return
			for k in i:
				if lane[k]>0:
					slip(3,OOPS[7])
					return
			hop("box_up",item,PLATE+Vector2(8*taken,0))
			lane[i] = 0
			taken += 1
			quiet = 0
			g.ttl = 0
			g.bell(105)
			if taken==many():
				good()
				animate(0.5,func():
					place = Vector2(190,168)
					to("serve","counter",1))
		"fill","send":
			if carrying==0:
				carrying = -1
				if absf(pos.x-BASKET.x)<52 and pos.y<150:
					full += 1
					quiet = 0
					g.bell(0x2a)
			elif item.distance_to(BASKET)<8 and full>0: # a tap takes one back
				full -= 1
				quiet = 0
				g.bell(99)
			place = BASKET
		"stock": place = NEWS
		"away": away = 0
		"lower": place = COMING
		"back": place = LIFTED
		"lift":
			g.bell(0x2b)
			slip(3,OOPS[10])
			drained = 0
		"serve": place = Vector2(190,168)
		"shift": drop()

func working(dt):
	fly = fly.filter(func(q): return clock-q[3]<0.3)
	match step:
		"clock":
			left = maxf(0,left-dt*(110 if fried() else 200))
			if left<=0:
				g.bell(0x11)
				to("ring" if fried() else "alarm")
			return true
		"fold": cooling = maxf(0,cooling-dt*120)
		"cool":
			cooling = maxf(0,cooling-dt*400)
			if cooling<=0:
				good()
				to("box")
			return true
		"lift":
			if held:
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
		"brief":
			g.note = BRIEF[clip]
			g.ttl = 0.5
			return true
		"shift":
			run_clock(dt*SPEED*(QUICK if quick else 1.0))
			return held or duty()==""
	return held

# --- the lunch shift -------------------------------------------------------------------------------------------
func fresh(i): return warm[i]>t
func done_(): return not oven.is_empty() and oven.left<=0
func burnt(): return done_() and oven.over>=BURN
func spare_shelf(): return 0 if rack[0].is_empty() else 1 if rack[1].is_empty() else -1
func ready(): # a tray that has cooled
	for i in 2:
		if not rack[i].is_empty() and rack[i].left<=0: return i
	return -1
func oldest(expired=false):
	var best = -1
	for i in warm.size():
		if warm[i]>0 and fresh(i)!=expired and (best<0 or warm[i]<warm[best]): best = i
	return best

func run_clock(m):
	var was = t
	t += m
	for i in warm.size():
		if warm[i]>was and warm[i]<=t: quick = false
	if not oven.is_empty():
		if oven.left>0:
			oven.left -= m
			if oven.left<=0:
				g.bell(0x11)
				quick = false
		else:
			var before = oven.over
			oven.over += m
			if before<BURN and oven.over>=BURN:
				g.hush()
				slip(5,OOPS[11])
	for r in rack:
		if not r.is_empty() and r.left>0:
			r.left -= m
			if r.left<=0:
				g.bell(0x6b)
				quick = false
	while plan.size()>0 and plan[0].at<=t:
		var c = plan.pop_front()
		c.left = PATIENCE
		c.got = 0
		queue.append(c)
		g.bell(0x32)
		quick = false
	for c in queue.duplicate():
		c.left -= m
		if c.left>0: continue
		if c.who==0:
			if not charged.has(OOPS[13]): slip(5,OOPS[13])
			continue
		queue.erase(c)
		lost += 1 # every one counts
		clean = false
		g.fault(5)
		g.sound.play(0,1,3)
		g.message(OOPS[12])

func need():
	# Pies that will be missing before long, if every one in stock goes to the next customer it is still good for.
	var stock = []
	for i in warm.size():
		if fresh(i): stock.append(warm[i])
	for r in rack:
		if not r.is_empty():
			for i in r.n: stock.append(t+maxf(0,r.left)+GOOD_FOR)
	if not oven.is_empty() and not burnt():
		for i in oven.n: stock.append(t+maxf(0,oven.left)+COOL+GOOD_FOR)
	stock.sort()
	var missing = 0
	for c in queue+plan:
		var at = maxf(t,c.at)
		if at>t+AHEAD: break
		for i in c.want-c.get("got",0):
			while stock.size()>0 and stock[0]<=at: stock.pop_front()
			if stock.is_empty(): missing += 1
			else: stock.pop_front()
	return missing

func duty():
	# What should be done now, the most urgent first.
	if queue.size()>0 and oldest()>=0: return "give"
	if done_() and (burnt() or spare_shelf()>=0): return "oven"
	if ready()>=0 and warm.has(0): return "pack"
	if oldest(true)>=0: return "old"
	if oven.is_empty() and need()>0: return "bake"
	return ""

func on_board(p):
	if FAST.has_point(p):
		quick = not quick
		g.bell(0x2c)
	elif p.y<78 and p.x<60:
		if not oven.is_empty():
			g.message(TALK[0])
			return
		var n_ = 8 if p.y<39 else 4
		oven = {"n":n_,"left":float(BAKE[n_]),"over":0.0}
		quiet = 0
		g.bell(0x6d)
	elif p.y<78 and p.x<154:
		if oven.is_empty(): g.message(TALK[6])
		elif not done_(): g.message(TALK[1])
		elif burnt():
			oven = {}
			quiet = 0
			g.bell(0x1c)
		elif spare_shelf()<0: g.message(TALK[2])
		else:
			g.hush()
			rack[spare_shelf()] = {"n":oven.n,"left":float(COOL)}
			oven = {}
			quiet = 0
			g.bell(0x13)
	elif p.y<78:
		var i = 0 if p.y<39 else 1
		if rack[i].is_empty(): return
		if rack[i].left>0:
			slip(3,OOPS[2])
			return
		if not warm.has(0):
			g.message(TALK[3])
			return
		while rack[i].n>0 and warm.has(0):
			var k = warm.find(0)
			warm[k] = int(t)+GOOD_FOR
			rack[i].n -= 1
			hop("box_mini",spot(i)-Vector2(0,14),slot(k))
		if rack[i].n==0: rack[i] = {}
		quiet = 0
		g.bell(0x47)
	elif p.y<141 and p.x<202:
		var i = clampi(int((p.x-4)/38.6),0,4)+(5 if p.y>=109 else 0)
		if warm[i]>0:
			carrying = i
			hold(p)

func drop():
	var i = carrying
	carrying = -1
	if i<0 or warm[i]==0: return
	var tapped = slot(i).distance_to(pos)<24
	if not tapped and pos.y<141:
		if pos.x>198 and pos.y>70: # the bin
			if fresh(i): slip(3,OOPS[5])
			else:
				warm[i] = 0
				quiet = 0
				g.bell(0x1c)
		return
	if not fresh(i):
		slip(6,OOPS[6])
		return
	if queue.is_empty():
		g.message(TALK[4])
		return
	var k = 0
	if not tapped: k = clampi(int(pos.x/70),0,queue.size()-1)
	var c = queue[k]
	hop("box_mini",pos if not tapped else slot(i),stand(k))
	warm[i] = 0
	c.got += 1
	quiet = 0
	g.bell(105)
	if c.got<c.want: return
	queue.remove_at(k)
	served += 1
	good()
	if c.who==0: close_shift()

func close_shift():
	g.hush()
	var over = 0
	var old_ = 0
	for i in warm.size():
		if warm[i]>0:
			if fresh(i): over += 1
			else: old_ += 1
	for r in rack+[oven]: over += r.get("n",0)
	if old_>0: slip(4,OOPS[14])
	elif over>SPARE: slip(3,OOPS[15])
	place = Vector2(190,168)
	to("serve","counter",1)

# --- help ------------------------------------------------------------------------------------------------------
func help():
	match step:
		"clock": return TELL.fast
		"brief": return BRIEF[clip]
		"shift": return DUTY.get(duty(),ask())
		"fold": return TELL.sleeve if fried() else TELL.fold
		"box": return TELL.slip if fried() else TELL.box
		"fill": return TELL.send if full==many() else TELL.fill
	return TELL[step]

func goal():
	var first = fmod(time,3)<1.5
	var f = fmod(time,1.5)/1.5
	match step:
		"lay": return CRATE if first else SHEET+corner(laid.find(false))
		"go": return SHEET+Vector2(50*f,0)
		"in": return START-Vector2(0,14) if first else INSIDE-Vector2(0,14)
		"key": return KEYS[4]
		"fast": return (FRYSKIP if fried() else SKIP)+Vector2(18,18)
		"alarm": return Vector2(132,92)
		"out": return INSIDE+Vector2(90*f,-14)
		"fold": return cart(folded.find(0))
		"box":
			for i in count():
				if not gone.has(i): return WIRE+corner(i) if first else cart(folded.find(1))
		"stamp": return label(1)+Vector2(36,0)
		"away": return cart(1)+Vector2(30*f,0)
		"stock": return NEWS if first else shelf(3)+Vector2(20,0)
		"old": return shelf(0)+Vector2(0,14) if first else BIN
		"take":
			for i in 6:
				if lane[i]>0: return shelf(i)+Vector2(0,14)
		"serve": return place-Vector2(0,16) if first else TRAY
		"fill":
			if full==many(): return BASKET-Vector2(50*f,40)
			if full>many(): return BASKET-Vector2(0,40)
			return BOX if first else BASKET-Vector2(0,30)
		"lower": return COMING-Vector2(0,40) if first else VAT-Vector2(0,6)
		"switch","ring": return SWITCH[1]
		"lift": return VAT-Vector2(0,6)
		"back": return LIFTED+Vector2(50*f,-40)
		"shift":
			match duty():
				"give": return slot(oldest())+Vector2(0,9)
				"oven": return Vector2(107,48)
				"pack": return spot(ready())-Vector2(0,14)
				"old": return slot(oldest(true))+Vector2(0,9) if first else TRASH
				"bake": return Vector2(30,20 if need()>4 else 58)
	return null

func status():
	match step:
		"fold","cool": return "" if fried() else g.filled(COOLING,[led(cooling)])
		"lift": return g.filled(DRAINING,[ceili(DRAIN-drained)]) if held else ""
		"brief": return g.translated(GO_ON)
	return ""

func led(s): return "%d:%02d" % [ceili(s)/60,ceili(s)%60]

# --- drawing -------------------------------------------------------------------------------------------------
func mid(name,at,tint=Color.WHITE,scale=1.0):
	var q = g.picture("r_pies_"+name)
	var s = q.get_size()*scale
	g.draw_texture_rect(q,Rect2((at*2+Vector2(0,384)-s/2).round(),s),false,tint)

func low(name,at,scale=1.0): mid(name,Vector2(at.x,at.y-g.picture("r_pies_"+name).get_height()*scale/4.0),Color.WHITE,scale)
func basket(name,at): pic("r_pies_"+name,roundf(at.x-FEET.x),roundf(at.y-FEET.y))
func box(x,y,w,h): return Rect2(x*2,384+y*2,w*2,h*2)
func green(s,r,size=30,on=true): say(s,r,size,Color("6cff5c") if on else Color("1c4018"),1,"c",true,round_font())
func sticker(m,at,w,h,size): # the time on a carton
	dot(at.x-w/2.0,at.y-h/2.0,w,h,Color.BLACK)
	dot(at.x-w/2.0+1,at.y-h/2.0+1,w-2,h-2,Color.WHITE)
	say(hour(m),box(roundf(at.x-w/2.0)+1,roundf(at.y-h/2.0)+1,w-2,h-2),size,INK,1,"c",true)

func ground(station,x):
	var name = station
	if station=="oven": name = "oven_open" if step in ["in","out"] else "oven"
	if station=="frier" and (step in ["switch","fast","clock","ring"] or step=="lift" and not held): name = "frying"
	g.draw_texture(g.picture("r_pies_"+name),Vector2(x*2,384))

func props(x):
	g.draw_set_transform(Vector2.ZERO)
	var o = Vector2(roundf(x),0)
	match scene:
		"lay": at_lay(o)
		"oven": at_oven(o)
		"pack": at_pack(o)
		"warmer": at_warmer(o)
		"bench": at_bench(o)
		"frier": at_frier(o)
		"board": at_board(o)
		"counter": parcel(place+o)
	for q in fly:
		var f = clampf((clock-q[3])/0.28,0,1)
		if f<1: mid(q[0],q[1].lerp(q[2],f)-Vector2(0,18*sin(f*PI)),Color.WHITE,q[4])

func at_lay(o):
	var at = (place if step=="go" and held else SHEET)+o
	mid("sheet",at)
	for i in 4:
		if laid[i]: mid("raw",at+corner(i))
		elif step=="lay": g.draw_rect(box(at.x+corner(i).x-26,at.y+corner(i).y-14,52,28),Color(PINK,0.55),false,2)
	if step=="lay" and held: mid("raw",item)

func at_oven(o):
	var closed = step in ["key","fast","clock","alarm"]
	var at = (place if step in ["in","out"] and held else START if step=="in" else INSIDE)+o
	low("pan_raw4" if step in ["in","key","fast"] or step=="clock" and left>BAKE[4]*30 else "pan_done4",at)
	if closed:
		pic("r_pies_door",DOOR.x+o.x,DOOR.y)
		if step!="key": green(led(left),box(o.x+54,10,55,25),34,step!="alarm" or fmod(clock,0.6)<0.4)
	for k in KEYS:
		var c = KEYS[k]+o
		var on = k==4 and step in ["fast","clock","alarm"]
		dot(c.x-15,c.y-13,30,26,Color.BLACK)
		dot(c.x-14,c.y-12,28,24,Color("ffc828") if on else Color.WHITE)
		say(str(k),box(c.x-14,c.y-12,28,24),30,INK,1,"c",true,round_font())
	if step in ["fast","clock"]: pic("r_skip_on" if step=="clock" else "r_skip",o.x+SKIP.x,SKIP.y)

func at_pack(o):
	var hot = "fried" if fried() else "done"
	mid("wire",WIRE+o)
	if not fried(): mid("sheet",WIRE+o)
	if step=="stamp" and busy<=0:
		for i in 3: sticker(STICKERS[i],label(i)+o,92,32,34)
	for i in count():
		if not gone.has(i) and not (held and carrying==i): mid(hot,WIRE+corner(i)+o)
	if cooling>0:
		for i in 6: # steam
			var f = fmod(clock*0.7+i*0.31,1.0)
			g.draw_circle((WIRE+o+Vector2((i*37)%100-50+3*sin(clock*3+i),(i*23)%70-30-22*f))*2+Vector2(0,384),5+6*f,Color(1,1,1,0.55*(1-f)*minf(1,cooling/150)))
		dot(o.x+6,3,60,20,Color.BLACK)
		green(led(cooling),box(o.x+6,3,60,20))
	var kind_ = "sleeve_" if fried() else "box_"
	for i in folded.size():
		var c = cart(i)+o+Vector2(away,0)
		mid(kind_+["flat","open","shut"][folded[i]],c)
		if stuck: sticker(MORNING+GOOD_FOR,c+Vector2(13,-3),30,13,19)
	if step=="box" and held: mid(hot,item)

func at_warmer(o):
	for i in 6:
		if lane[i]>0 and not (held and carrying==i): upright(lane[i],shelf(i)+o)
	mid("bin",BIN+o)
	if step=="stock":
		var at = (place if held else NEWS)+o
		for i in 4: upright(MORNING+GOOD_FOR,at+Vector2(-51+34*i,0))
		if held or lesson(): # where they go
			g.draw_rect(box(o.x+90,48,158,56),Color(PINK,0.7),false,3)
	for i in taken: mid("box_up",PLATE+o+Vector2(8*i,0))
	if step in ["old","take"] and held and carrying>=0: upright(lane[carrying],item)

func upright(m,at):
	mid("box_up",at)
	sticker(m,at-Vector2(0,15),30,16,20)

func at_bench(o):
	mid("crate",BOX+o)
	var at = (place if held and carrying!=0 else BASKET)+o
	basket("basket" if full==0 else "basket_fraw%d" % full,at)
	if held and carrying==0: mid("fraw",item)

func at_frier(o):
	for k in [["FISH",44],["PIES",150]]:
		dot(o.x+k[1],54,62,15,Color.BLACK)
		dot(o.x+k[1]+1,55,60,13,Color("ffc828") if k[0]=="PIES" else Color.WHITE)
		say(k[0],box(o.x+k[1]+1,55,60,13),22,INK)
	if step in ["switch","fast","clock","ring"] or step=="lift" and not held:
		g.draw_texture(g.picture("p_bub%d" % (int(clock*8)%4)),Vector2((126+o.x)*2,384+230))
	if step in ["fast","clock","ring"]:
		dot(o.x+103,77,50,20,Color.BLACK)
		green(led(left),box(o.x+103,77,50,18),30,step!="ring" or fmod(clock,0.6)<0.4)
	if step=="ring" and fmod(clock,0.5)<0.3 or step in ["fast","clock"]:
		g.draw_rect(box(o.x+152,161,31,14),Color(1,0.2,1,0.9),false,6)
		if step=="ring": g.draw_rect(box(o.x+154,164,27,8),Color.WHITE)
	if step in ["fast","clock"]: pic("r_skip_on" if step=="clock" else "r_skip",o.x+FRYSKIP.x,FRYSKIP.y)
	if step=="lower": basket("basket_fraw%d" % many(),(place if held else COMING)+o)
	if step=="lift" and held or step=="back":
		var at = (place if held else LIFTED)+o
		basket("basket_fried%d" % many(),at)
		for i in 5: # fewer and fewer drops
			var f = fmod(clock*1.8+i*0.37,1.0)
			if step=="lift" and i<6*(1-drained/DRAIN): dot(at.x-12+i*6,at.y-2+f*14,2,3,Color("ffb020"))

func at_board(o):
	for k in [[8,2],[4,39]]:
		mid("pan_raw%d" % k[0],Vector2(30,k[1]+24)+o,Color.WHITE,0.6)
		say(str(k[0]),box(o.x+4,k[1]+1,30,17),28,INK,1,"c",true,round_font())
	if not oven.is_empty():
		var bad = burnt()
		mid(("pan_burnt%d" if bad else "pan_done%d" if oven.left<=4 else "pan_raw%d") % oven.n,Vector2(107,49)+o,Color.WHITE,0.8)
		green(led(maxf(0,oven.left)*60),box(o.x+86,6,41,13),20,oven.left>0 or fmod(clock,0.6)<0.35)
		if oven.left<=0: g.draw_rect(box(o.x+62,2,90,74),Color(PINK,0.4+0.5*absf(sin(clock*6))),false,6)
		if oven.over>BURN*0.4: # smoke
			for i in 4:
				var f = fmod(clock*0.8+i*0.27,1.0)
				g.draw_circle((Vector2(85+i*15,40-24*f)+o)*2+Vector2(0,384),8+8*f,Color(0.2,0.2,0.2,0.5*(1-f)))
	for i in 2:
		var r = rack[i]
		if r.is_empty(): continue
		var many_ = r.n
		if many_>4 and many_<8: low("pan_done4",spot(i)+o) # the warmer was full: some are still here
		else: low("pan_done%d" % many_,spot(i)+o)
		if r.left>0:
			dot(o.x+226,spot(i).y-34,24,12,Color.BLACK)
			green(led(r.left*60),box(o.x+226,spot(i).y-34,24,11),17)
		else: g.draw_rect(box(o.x+158,spot(i).y-33,92,33),Color(PINK,0.4+0.5*absf(sin(clock*5))),false,4)
	for i in 10:
		if warm[i]>0 and not (held and carrying==i): little(warm[i],slot(i)+o)
	mid("bin_board",TRASH+o)
	for i in queue.size():
		var c = queue[i]
		var at = stand(i)+o
		mid("head%d" % c.who,at-Vector2(0,1))
		dot(at.x+19,144,30,21,Color.BLACK)
		dot(at.x+20,145,28,19,Color.WHITE)
		say(str(c.want-c.got),box(at.x+20,145,28,19),32,PINK,1,"c",true,round_font())
		dot(at.x+19,169,30,7,Color.BLACK)
		if c.who==0 and c.left<=0: continue
		var f = clampf(c.left/PATIENCE,0,1)
		dot(at.x+20,170,roundf(28*f),5,Color("48c040") if f>0.5 else Color("f0b020") if f>0.25 else Color("e02828"))
	pic("r_skip_on" if quick else "r_skip",o.x+FAST.position.x+4,FAST.position.y+3)
	if held and carrying>=0: little(warm[carrying],item)
	if step=="brief":
		for r in [[[0,0,60,78]],[[60,0,94,78],[154,0,101,78]],[[0,77,202,65],[203,79,52,62]],[[212,142,43,42]]][clip]:
			g.draw_rect(box(r[0],r[1],r[2],r[3]),Color(PINK,0.55+0.45*sin(clock*5)),false,7)

func little(m,at):
	mid("box_mini",at)
	sticker(m,at-Vector2(0,4),34,15,23)

func parcel(at):
	var q = many()
	var name = "sleeve_front" if fried() else "box_front"
	if q==TEAMS:
		for i in 6: low(name,at+Vector2((i%3-1)*33,-(1-i/3)*17-(i/3)*0+2),0.7)
	elif q==3:
		low(name,at+Vector2(0,-20))
		for i in 2: low(name,at+Vector2(-24+48*i,2))
	else:
		for i in q: low(name,at+Vector2(-24+48*i,0))

func carried(at): parcel(at)

func mid_px(name,at,scale=0.5): # in the upper screen
	var q = g.picture("r_pies_"+name)
	g.draw_texture_rect(q,Rect2((at-q.get_size()*scale/2).round(),q.get_size()*scale),false)

func ticket():
	if step in ["brief","shift"]:
		g.draw_rect(Rect2(292,102,206,44),Color.BLACK)
		green(hour(t),Rect2(292,102,206,42),42)
		say(NEXT,Rect2(292,148,206,24),17,INK,1,"l")
		var y = 172
		for c in plan.slice(0,4):
			if c.who==0: g.draw_rect(Rect2(288,y,214,26),Color("ffd8e8"))
			mid_px("head%d" % c.who,Vector2(304,y+13),0.33)
			say(hour(c.at),Rect2(322,y,60,26),20,INK,1,"l",true)
			say(TEAM_ if c.who==0 else "",Rect2(388,y,52,26),18,PINK,1,"l")
			mid_px("done",Vector2(478,y+13),0.3)
			say(str(c.want),Rect2(442,y,18,26),22,INK,1,"r",true)
			y += 27
		return
	mid_px("fried" if fried() else "done",Vector2(394,132),0.8)
	say(g.filled(NAME_,[many()]),Rect2(292,160,206,36),24,INK,1,"c",true)
	say(FRIED if fried() else BAKED,Rect2(292,194,206,30),20,PINK)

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

func act(what):
	# Does one duty of the lunch shift.
	match what:
		"give": tap_(slot(oldest()))
		"oven": tap_(Vector2(107,48))
		"pack": tap_(spot(ready())-Vector2(0,14))
		"old": way_([slot(oldest(true)),TRASH])
		"bake": tap_(Vector2(30,20 if need()>4 else 58))
		_: if not quick: tap_(FAST.get_center())

func work_shift(until=9999.0):
	# Plays the lunch shift the way help would.
	for i in 3000:
		if step!="shift" or t>=until: return
		act(duty())
		wait(0.05)
	print("the shift does not end")

func make(until=""):
	# Plays one order, from where it is to the step named, without a mistake.
	var up = Vector2(0,40)
	var play = {"lay":func(): way_([CRATE,SHEET+corner(laid.find(false))]),"go":func(): way_([SHEET,Vector2(248,98)]),"in":func(): way_([START-Vector2(0,14),INSIDE-Vector2(0,14)]),
		"key":func(): tap_(KEYS[4]),"fast":func(): tap_((FRYSKIP if fried() else SKIP)+Vector2(18,18)),"clock":func(): wait(3),"alarm":func(): tap_(Vector2(132,90)),"out":func(): way_([INSIDE-Vector2(0,14),Vector2(180,140),Vector2(250,150)]),
		"fold":func(): tap_(cart(folded.find(0))),"cool":func(): wait(1.6),"box":func():
			for i in count():
				if not gone.has(i):
					way_([WIRE+corner(i),cart(folded.find(1))])
					return,
		"stamp":func(): tap_(label(1)); wait(0.7),"away":func(): way_([cart(1),cart(1)+Vector2(40,0)]),"stock":func(): way_([NEWS,Vector2(170,80)]),"old":func(): way_([shelf(0),BIN]),
		"take":func():
			for i in 6:
				if lane[i]>0:
					tap_(shelf(i))
					break
			wait(0.55),
		"serve":func(): way_([place-Vector2(0,16),TRAY-Vector2(0,16)]),
		"fill":func():
			if full<many(): way_([BOX,BASKET-Vector2(0,30)])
			else: way_([BASKET-up,Vector2(12,80)]),
		"lower":func(): way_([COMING-up,VAT-up+Vector2(0,4)]),"switch":func(): tap_(SWITCH[1]),"ring":func(): tap_(SWITCH[1]),
		"lift":func(): way_([VAT-Vector2(0,6),VAT-Vector2(0,24)],false); wait(5.1); g.move_pointer(px(Vector2(246,100))); g.release(px(Vector2(246,100))),
		"back":func(): way_([LIFTED-up,Vector2(246,70)]),"brief":func(): tap_(Vector2(120,100)),"shift":func(): work_shift()}
	for i in 60:
		if phase!="work" or step==until: return
		var was = [phase,step,laid.duplicate(),folded.duplicate(),full,taken,clip]
		play[step].call()
		wait(0.35)
		if was==[phase,step,laid,folded,full,taken,clip]:
			print("stuck at ",step," ",now())
			return

# Called by test_modern in main.gd: plays the whole activity without a mistake and ends in the state "finish".
func run(late=false):
	g.go("pies")
	wait(0.3)
	for i in cards().size():
		wait(0.3)
		g.tap(423,667)
	for k in ORDERS:
		assert(phase=="ask" and n==k)
		wait(0.5)
		g.tap(256,600)
		assert(phase=="work" and step==["lay","fill","brief"][k])
		if late and k==1: wait(5.1)
		make()
		assert(phase=="thanks")
		if k==2: assert(lost==0 and served==7 and plan.is_empty())
		wait(0.2)
		if phase=="thanks" and time>0.4: g.tap(256,600)
	assert(g.state=="finish")

func start_at(who,until,q=0):
	g.go("pies")
	g.age = 1
	n = who
	if q>0: orders[who].many = q
	phase = "ask"
	advance()
	slide = 0
	make(until)
	slide = 0
	return step==until and g.faults==0

func test():
	g.activity = "pies"
	run()
	assert(g.final_score()==100)
	run(true)
	assert(g.final_score()==100-HELP)
	assert(hour(660)=="11:00" and hour(720)=="12:00" and hour(870)=="2:30")
	for i in 30: # what is dealt
		var p = deal()[2].plan
		assert(p.size()==7 and p[-1].at==TEAM and p[-1].want==TEAMS)
		for k in 6: assert(p[k+1].at-p[k].at>=20)
	# the lesson: everything wrong, and free
	assert(start_at(0,"lay"))
	way_([CRATE,SHEET+corner(0)])
	way_([CRATE,SHEET+corner(0)+Vector2(8,8)])
	assert(laid.count(true)==1 and step=="lay" and g.note==OOPS[0])
	way_([CRATE,Vector2(110,20)]) # beside the tray: nothing happens
	assert(laid.count(true)==1)
	make("key")
	tap_(KEYS[8])
	assert(step=="key")
	make("fold")
	way_([WIRE,WIRE+Vector2(20,0)])
	way_([cart(0),cart(3)]) # one stroke folds them all
	assert(step=="cool")
	make("stamp")
	tap_(label(0))
	assert(step=="stamp" and not stuck)
	make("stock")
	way_([NEWS,Vector2(40,80)]) # in front of the old ones
	assert(step=="stock" and lane[2]==0)
	make("old")
	way_([shelf(1),BIN])
	assert(step=="old" and lane[1]>0)
	make("take")
	tap_(shelf(4))
	assert(taken==0)
	make()
	assert(phase=="thanks" and g.faults==0)
	# the fried pies
	for q in [2,3]:
		assert(start_at(1,"serve",q))
		make()
		assert(phase=="thanks" and clean and g.faults==0)
	assert(start_at(1,"fill",2))
	way_([BASKET-Vector2(0,40),Vector2(12,80)]) # empty
	assert(g.faults==5 and step=="fill")
	for i in 3: way_([BOX,BASKET-Vector2(0,30)])
	assert(full==3)
	tap_(BASKET-Vector2(0,40)) # one back
	assert(full==2)
	make("switch")
	tap_(SWITCH[0])
	tap_(SWITCH[0]) # one mistake, counted once
	assert(g.faults==10 and step=="switch")
	make("lift")
	way_([VAT-Vector2(0,6),VAT-Vector2(0,24)],false)
	wait(2)
	g.release(px(pos))
	assert(g.faults==13 and step=="lift")
	make()
	assert(phase=="thanks" and g.faults==13 and not clean)
	# the lunch shift: always possible, with leftovers in bounds
	for i in 6:
		assert(start_at(2,"serve") and lost==0 and clean)
	assert(start_at(2,"shift"))
	tap_(slot(0)) # nobody there
	assert(warm[0]==680 and g.faults==0)
	way_([slot(4),TRASH]) # still good
	assert(warm[4]==770 and g.faults==3)
	tap_(Vector2(30,58))
	assert(oven.n==4)
	wait(3.2)
	assert(done_())
	tap_(Vector2(107,48))
	assert(oven.is_empty() and rack[0].n==4)
	tap_(spot(0)-Vector2(0,14)) # too hot
	assert(rack[0].n==4 and g.faults==6)
	wait(3.4)
	tap_(spot(0)-Vector2(0,14))
	assert(rack[0].is_empty() and warm.count(0)==1 and warm[5]==int(t)+GOOD_FOR)
	assert(warm[0]<=t and queue.size()==1)
	tap_(slot(0)) # past its time
	assert(g.faults==12 and warm[0]==680)
	var c = queue[0]
	for i in c.want: way_([slot(oldest()),stand(0)]) # dragging works too
	assert(queue.is_empty() and served==1)
	tap_(Vector2(30,20)) # 8 pies, forgotten in the oven
	wait(4.2+BURN/SPEED)
	assert(burnt() and g.faults>=17)
	tap_(Vector2(107,48))
	assert(oven.is_empty())
	assert(start_at(2,"shift")) # doing nothing: help once, six customers gone, the team waits
	wait(80)
	assert(lost==6 and g.faults==HELP+30+5 and step=="shift" and queue.size()==1)
	work_shift()
	assert(step=="serve" and g.ttl>=0)
	assert(start_at(2,"shift")) # a full warmer keeps the rest on the rack
	for i in 10: warm[i] = 900 if i<7 else 0
	rack[0] = {"n":8,"left":0.0}
	tap_(spot(0)-Vector2(0,14))
	assert(rack[0].n==5 and warm.count(0)==0)
	for k in [[[900,900,900,900,900,900,680],{},4],[[900,900,900,900,900,900],{"n":8,"left":0.0},0],[[900,900,900,900,900,900,900],{"n":8,"left":0.0},3]]: # what is left when the team goes
		assert(start_at(2,"shift"))
		t = TEAM+1
		warm = k[0].duplicate()
		warm.resize(10)
		for i in range(k[0].size(),10): warm[i] = 0
		rack[0] = k[1]
		queue = [{"at":TEAM,"want":TEAMS,"who":0,"left":PATIENCE,"got":0}]
		plan = []
		for i in TEAMS: tap_(slot(oldest()))
		assert(step=="serve" and g.faults==k[2] and clean==(k[2]==0))
	return true
