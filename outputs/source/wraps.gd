extends "res://shift.gd"
# Snack Wraps in Modern. What is fact and what is ours: work/b32/wraps/RESEARCH.md and NOTES.md.
# From the research: the paper is laid out first; sauce in one straight line, 16 g of lettuce, 10 g of cheese, one piece of chicken,
# crispy or grilled; fold the tortilla over it, roll it tightly, paper round it, a sticker for the kind of chicken.
# Ours: the look of the steamer and its times, the gestures, the points, how much is too much.
const PLATE = Vector2(180,118) # places are the middle, in pixels of the lower screen
const PILE = Vector2(52,153)
const STEAMER = Rect2(112,54,136,118)
const WARM = 6.0 # seconds from cold to dry
const GREEN = [0.5,0.9]
const C = Vector2(128,118) # middle of the tortilla on the table
const O = Vector2(78,68) # corner of its picture
const FOLD = 144 # height of the lower fold
const SIDE = 112 # and place of the one on the left
const PAPER = Vector2(72,58)
const PACK = Vector2(108,61)
const SEAL = Vector2(128,108)
const SAUCES = ["ranch","pepper","honey","chipotle"]
const STANDS = [Vector2(31,111),Vector2(31,175),Vector2(225,111),Vector2(225,175)] # lower edge of the bottles
const LINE = [82.0,130.0]
const CELLS = 14
const BINS = ["lettuce","cheese","crispy","grilled"]
const PORTION = {"lettuce":16.0,"cheese":10.0}
const RANGE = {"lettuce":[14.0,20.0],"cheese":[8.0,13.0]} # what is good enough
const FLOW = {"lettuce":8.0,"cheese":5.5} # grams a second
const MOST = {"lettuce":28.0,"cheese":20.0}
const STAMPS = {"crispy":Vector2(36,118),"grilled":Vector2(220,118)}
const PULL = {"fold":40.0,"side":40.0,"tuck":26.0,"roll":80.0,"paper":44.0} # how far the finger goes
const SPIN = 2.6 # rolls a second at most: 0.4 s for one
const NAMES = {"ranch":"Ranch","pepper":"Spicy Pepper","honey":"Honey Mustard","chipotle":"Chipotle BBQ","lettuce":"Lettuce","cheese":"Cheese","crispy":"Crispy","grilled":"Grilled"}
const ASKS = ["1 Snack Wrap, please!","2 Snack Wraps, please!"]
const CARDS = [["Customer's Expectations","A soft, warm tortilla","The right sauce and chicken","Rolled up tightly"],
	["How to Make It","Lettuce: 16 grams","Cheese: 10 grams","Too full won't close"]]
const TELL = {"load":"Put a tortilla into the steamer","lid":"Swipe the lid down","open":"Tap the steamer when the needle is in the green","go":"Slide the warm tortilla to the right",
	"sauce":"Take the sauce and draw a line down the middle","lettuce":"Hold lettuce over the tortilla. Let go in the green","cheese":"Now the cheese. Let go in the green","chicken":"Put the chicken on top",
	"fold":"Swipe the bottom of the tortilla up","less":"Tap the filling to take some out","side":"Swipe the left side over the filling","tuck":"Pull it back to the left to make it tight","roll":"Roll it to the right, not too fast",
	"paper":"Swipe the paper over from the left","sticker":"Tap the sticker for this chicken","carry":"Slide the wrap to the right","serve":"Put it on the tray"}
const OOPS = ["It is still cold. Wait for the green","Too long, it dried out. Take a new one","Check the order","Sauce, lettuce, cheese, then chicken","Too full! Take some out","Too fast! It came open","It came open. Roll it all the way"]
const TALK = "One done. Now the next one"
const GRAMS = "%s   %d / %d g"
const WRAP = "Wrap %d / %d"
var w = 0 # which wrap of the order
var loaded = 0 # tortillas in the steamer
var heat = 0.0
var place = Vector2.ZERO
var line = [] # where there is sauce
var amount = {"lettuce":0.0,"cheese":0.0}
var chicken = ""
var holding = "" # a bottle, a handful or a piece of chicken
var known = false # the player has seen that it is too full
var f = 0.0 # how far the fold or the roll is
var aim = 0.0 # and how far the finger is
var home = 0.0 # the finished roll goes back to the middle
var spill = 0 # rings while pouring

func piece(sauce_,meat): return {"sauce":sauce_,"meat":meat}

func deal():
	var all = []
	for s in SAUCES:
		for m in ["crispy","grilled"]:
			if s!="ranch" or m!="crispy": all.append(piece(s,m))
	all.shuffle()
	var third = [all[1]]
	for q in all.slice(2):
		if q.sauce!=all[1].sauce:
			third.append(q)
			break
	return [[piece("ranch","crispy")],[all[0]],third]

func title(): return "Snack Wraps"
func icon(at): g.draw_texture(g.picture("r_icon_wraps"),at)
func cards(): return CARDS
func ask(): return ASKS[now().size()-1]
func one(): return now()[mini(w,now().size()-1)]
func last(): return w==now().size()-1
func words(): return [title(),TALK,GRAMS,WRAP]+NAMES.values()+ASKS+TELL.values()+OOPS+CARDS[0]+CARDS[1]

func begin():
	w = 0
	loaded = 0
	heat = 0
	empty()
	scene = "warm"
	to("load")

func empty():
	line = []
	for i in CELLS: line.append(false)
	amount = {"lettuce":0.0,"cheese":0.0}
	chicken = ""
	holding = ""
	known = false
	f = 0
	aim = 0

func good():
	super()
	g.ttl = 0 # an old remark does not stay into the next step

func turn(next): # to a step on the table
	f = 0
	aim = 0
	holding = ""
	to(next)

func over():
	for k in amount:
		if amount[k]>RANGE[k][1]: return k
	return ""

func near(at,x,y): return absf(pos.x-at.x)<=x and absf(pos.y-at.y)<=y
func bin(i): return Vector2(33.5+63*i,22)

func hold(at):
	held = true
	grip = at-pos
	item = at
	place = at
	g.bell(99)

# --- touches -------------------------------------------------------------------------------------------------
func touch(p):
	match step:
		"load":
			if near(PILE,52,34): hold(PILE)
		"lid":
			if STEAMER.grow(6).has_point(p) and p.y<140:
				held = true
				grip = p
		"open":
			if STEAMER.grow(6).has_point(p):
				if heat<GREEN[0]:
					slip(3,OOPS[0])
				else: # too late is seen to in working
					g.bell(0x3f)
					good()
					to("go")
				return
		"go":
			if near(PLATE,60,34): hold(PLATE)
		"sauce":
			for i in 4:
				if near(STANDS[i]-Vector2(0,22),31,33):
					if SAUCES[i]!=one().sauce:
						slip(5,OOPS[2])
						return
					holding = SAUCES[i]
					held = true
					g.bell(99)
					return
			early(p)
			return
		"lettuce","cheese":
			var i = at_bin(p)
			if i>=0:
				if BINS[i]==step:
					holding = step
					held = true
					spill = 0
					g.bell(99)
				elif i>BINS.find(step): slip(4,OOPS[3])
				return
		"chicken":
			var i = at_bin(p)
			if i>=2:
				if BINS[i]==one().meat:
					holding = BINS[i]
					hold(p)
				else: slip(5,OOPS[2])
				return
		"fold","side","tuck","roll","paper":
			if step=="fold" and over()!="" and known and p.y<FOLD-14 and near(C,40,56): # take some out again
				var k = over()
				amount[k] = maxf(PORTION[k],amount[k]-3)
				g.bell(101)
				quiet = 0
				if over()=="": good()
				return
			if near(C,66,68):
				held = true
				grip = p
				aim = f
		"sticker":
			for k in STAMPS:
				if near(STAMPS[k],34,34):
					if k!=one().meat:
						slip(5,OOPS[2])
						return
					g.bell(105)
					animate(0.3,func():
						good()
						turn("carry"))
					return
		"carry":
			if near(PACK+Vector2(20,46),40,60): hold(PACK)
		"serve":
			if near(place,50,36): hold(place)
	if not held and busy<=0:
		quiet += 1.0

func at_bin(p):
	for i in 4:
		if absf(p.x-bin(i).x)<=31.5 and p.y<48: return i
	return -1

func early(p):
	if at_bin(p)>=0: slip(4,OOPS[3])
	else: quiet += 1.0

func drag():
	match step:
		"load":
			follow()
			place = item
			if near(PLATE-grip,38,34):
				loaded += 1
				g.bell(105)
				held = false
				quiet = 0
				if loaded==now().size():
					good()
					to("lid")
		"lid":
			if pos.y-grip.y>24:
				g.bell(0x3e)
				good()
				heat = 0
				to("open")
		"go":
			follow(PLATE.y+20)
			place = item
			if out(true):
				g.bell(0x29)
				to("sauce","table",1)
		"sauce":
			if absf(pos.x-C.x)<18:
				for i in CELLS:
					var y = lerpf(LINE[0],LINE[1],i/(CELLS-1.0))
					if not line[i] and absf(pos.y-y)<5:
						line[i] = true
						quiet = 0
						if line.count(true)%5==1: g.bell(0x44)
				if line.count(false)==0:
					good()
					turn("lettuce")
		"chicken": item = pos
		"fold": pull(grip.y-pos.y)
		"side","paper": pull(pos.x-grip.x)
		"tuck": pull(grip.x-pos.x)
		"roll":
			var before = aim
			aim = clampf((pos.x-grip.x)/PULL.roll,0,1)
			if aim>before: quiet = 0
			if aim-f>0.45: open_up(OOPS[5])
		"carry":
			follow()
			place = Vector2(maxf(item.x,PACK.x-14),PACK.y)
			if out(true): away()
		"serve":
			follow()
			place = item
			if absf(place.x-TRAY.x)<32 and absf(place.y-TRAY.y+8)<34:
				g.bell(106)
				serve()

func pull(far):
	f = clampf(far/PULL[step],0,1)
	if step=="fold" and f>0.6 and over()!="":
		held = false
		f = 0
		known = true
		g.bell(0x32)
		slip(5,OOPS[4])
	elif f>=1:
		match step:
			"fold":
				g.bell(101)
				good()
				turn("side")
			"side":
				g.bell(101)
				good()
				turn("tuck")
			"tuck":
				g.bell(101)
				good()
				turn("roll")
			"paper":
				g.bell(0x45)
				animate(0.35,func():
					good()
					turn("sticker"))

func open_up(words_):
	held = false
	f = 0
	aim = 0
	g.bell(0x32)
	slip(3,words_)

func rolled():
	held = false
	f = 1
	home = 0
	g.bell(101)
	animate(0.35,func():
		good()
		turn("paper"))

func away():
	g.bell(0x48)
	if last():
		place = Vector2(190,150)
		to("serve","counter",1)
		return
	w += 1
	empty()
	good()
	turn("sauce")
	g.message(TALK)

func let_go():
	match step:
		"lettuce","cheese":
			holding = ""
			if amount[step]>=RANGE[step][0]:
				if amount[step]<=RANGE[step][1]: good()
				turn("cheese" if step=="lettuce" else "chicken")
		"sauce": holding = "" # what is on the tortilla stays
		"chicken": # a tap on the pan is enough
			chicken = holding
			g.bell(105)
			good()
			turn("fold")
		"fold","side","tuck","paper": f = 0
		"roll":
			if aim>0.85:
				aim = 1
				held = false
			elif aim>0.15: open_up(OOPS[6])
			else:
				f = 0
				aim = 0
		"serve": place = Vector2(190,150)

func working(dt):
	match step:
		"open":
			var before = heat
			heat += dt/WARM
			if lesson(): heat = minf(heat,0.7) # the needle waits in the lesson
			if before<GREEN[0] and heat>=GREEN[0]: g.bell(0x41)
			if heat>=1:
				slip(3,OOPS[1])
				loaded = 0
				heat = 0
				to("load")
			return heat<GREEN[0]
		"lettuce","cheese":
			if held and above():
				amount[step] = minf(MOST[step],amount[step]+FLOW[step]*dt)
				if int(amount[step]/3)!=spill:
					spill = int(amount[step]/3)
					g.bell(101)
		"roll":
			if aim>f:
				var before = f
				f = minf(aim,f+SPIN*dt)
				if int(before*4)!=int(f*4): g.bell(0x27)
				if f>=1 or not held and f>=aim: rolled()
				return true
	return held

func above(): return near(C,54,62)

func help():
	if step=="fold" and over()!="" and (known or not lesson()): return TELL.less
	return TELL[step]

func goal():
	var first = fmod(time,3)<1.5
	var t = fmod(time,1.5)/1.5
	match step:
		"load": return PILE-Vector2(0,10) if first else PLATE
		"lid": return Vector2(180,66+40*t)
		"open": return Vector2(180,116) if heat>=GREEN[0] else null
		"go": return PLATE+Vector2(50*t,0)
		"sauce": return STANDS[SAUCES.find(one().sauce)]-Vector2(0,24) if first else Vector2(C.x,lerpf(LINE[0],LINE[1],t))
		"lettuce","cheese": return bin(BINS.find(step)) if first else C
		"chicken": return bin(BINS.find(one().meat)) if first else C
		"fold": return C-Vector2(0,10) if known and over()!="" else Vector2(C.x,FOLD+16-40*t)
		"side","paper": return Vector2(92+44*t,C.y)
		"tuck": return Vector2(144-28*t,C.y)
		"roll": return Vector2(118+70*t,C.y)
		"sticker": return STAMPS[one().meat]
		"carry": return Vector2(C.x+60*t,C.y)
		"serve": return place if first else TRAY-Vector2(0,8)
	return null

func status():
	if step in ["lettuce","cheese"]:
		return g.filled(GRAMS,[g.translated(NAMES[step]),roundi(amount[step]),PORTION[step]])
	return g.filled(WRAP,[w+1,now().size()]) if now().size()>1 and scene=="table" else ""

# --- drawing -------------------------------------------------------------------------------------------------
func mid(name,at,tint=Color.WHITE):
	var t = g.picture("r_wraps_"+name)
	g.draw_texture_rect(t,Rect2((at*2+Vector2(0,384)-t.get_size()/2).round(),t.get_size()),false,tint)

func put(name,at): pic("r_wraps_"+name,roundf(at.x),roundf(at.y))
func low(name,at): mid(name,at-Vector2(0,g.picture("r_wraps_"+name).get_height()/4.0))

func bit(name,from_,to_): # a part of a picture, pressed into another size
	if to_.size.x<0.5 or to_.size.y<0.5: return
	g.draw_texture_rect_region(g.picture("r_wraps_"+name),Rect2(to_.position*2+Vector2(0,384),to_.size*2),Rect2(from_.position*2,from_.size*2))

func ground(station,x): g.draw_texture(g.picture("r_wraps_"+station),Vector2(x*2,384))

func props(x):
	g.draw_set_transform(Vector2.ZERO)
	var o = Vector2(roundf(x),0)
	match scene:
		"warm": at_steamer(o)
		"table": at_table(o)
		"counter": parcels(place+o)

func at_steamer(o):
	put("pile",Vector2(10,130)+o)
	var shut = step=="open"
	if shut:
		put("shut",Vector2(112,80)+o)
		for i in 7: # steam, more and more
			var t = fmod(clock*0.5+i*0.37,1.0)
			var at = o+Vector2(120+i*20+4*sin(clock*2+i),84-t*46)
			g.draw_circle(at*2+Vector2(0,384),10+t*16,Color(1,1,1,(1-t)*minf(0.55,0.15+heat*0.6)))
		dial(o)
	else:
		put("open",Vector2(112,54)+o)
	if not shut:
		for i in loaded:
			mid("flat",(place if step=="go" and held else PLATE)+o-Vector2(0,i*5))
			if step=="go":
				for k in 3:
					var t = fmod(clock*0.7+k*0.33,1.0)
					var at = (place if held else PLATE)+o+Vector2(-20+20*k,-10-t*26)
					g.draw_circle(at*2+Vector2(0,384),6+t*10,Color(1,1,1,(1-t)*0.4))
	if step=="load" and held: mid("flat",place)

func dial(o):
	var r = Rect2((112+o.x)*2,384+28,272,36)
	g.draw_rect(r.grow(4),Color.BLACK)
	g.draw_rect(r,Color("5898e0"))
	g.draw_rect(Rect2(r.position.x+r.size.x*GREEN[0],r.position.y,r.size.x*(GREEN[1]-GREEN[0]),r.size.y),Color("40c048"))
	g.draw_rect(Rect2(r.position.x+r.size.x*GREEN[1],r.position.y,r.size.x*(1-GREEN[1]),r.size.y),Color("e04030"))
	needle(r,heat)

func needle(r,t):
	var x = roundf(r.position.x+r.size.x*clampf(t,0,1))
	g.draw_rect(Rect2(x-5,r.position.y-8,10,r.size.y+16),Color.BLACK)
	g.draw_rect(Rect2(x-3,r.position.y-6,6,r.size.y+12),Color.WHITE)

func at_table(o):
	for i in 4:
		say(NAMES[BINS[i]],Rect2((o.x+bin(i).x-25)*2,384+65,100,18),17,INK)
	if step in ["paper","sticker"]:
		for k in STAMPS:
			mid("sticker_"+k,STAMPS[k]+o)
			say(NAMES[k],Rect2((STAMPS[k]+o).x*2-46,384+STAMPS[k].y*2+4,92,24),19,Color.WHITE)
	else:
		for i in 4:
			var k = SAUCES[i]
			if holding!=k: low("b_"+k,STANDS[i]+o)
			say(NAMES[k],Rect2((STANDS[i]+o).x*2-60,384+STANDS[i].y*2+1,120,20),17,INK)
	whole(o+Vector2(-130*(1-smoothstep(0,0.25,time)),0) if step=="sauce" and w>0 else o)
	if step in ["lettuce","cheese"]: scale(o)
	if held and holding!="":
		if holding in SAUCES: low("u_"+holding,pos)
		elif holding in PORTION:
			for i in 3: mid(holding+str(i),pos+Vector2(-8+8*i,-14-4*(i%2)))
			if above():
				for i in 8:
					var t = fmod(clock*2.6+i*0.37,1.0)
					dot(pos.x-10+(i*7)%21,pos.y-8+t*22,4,2,Color("a8d858" if holding=="lettuce" else "ffb828"))
		else: mid(holding,pos)

func scale(o): # the kitchen scale: how much there is, and what is right
	var r = Rect2((79+o.x)*2,384+344,196,22)
	var most = MOST[step]
	g.draw_rect(r.grow(4),Color.BLACK)
	g.draw_rect(r,Color("e8e8f0"))
	g.draw_rect(Rect2(r.position,Vector2(r.size.x*amount[step]/most,r.size.y)),Color("a8d858" if step=="lettuce" else "ffb828"))
	var a = RANGE[step][0]/most
	var b = RANGE[step][1]/most
	g.draw_rect(Rect2(r.position+Vector2(r.size.x*a,0),Vector2(r.size.x*(b-a),r.size.y)),Color("20a030"),false,5)
	needle(r,amount[step]/most)

func heap(i): # where the handfuls lie; the first four are a neat line, the rest makes it wide
	return C+[Vector2(-3,-25),Vector2(4,-14),Vector2(-4,-3),Vector2(3,6),Vector2(-17,-14),Vector2(17,-4),Vector2(-16,4)][i]

func filling(o):
	var ink = {"ranch":["fffff8","a89868"],"pepper":["f07038","b84018"],"honey":["f4c030","b88810"],"chipotle":["9c4420","5c240c"]}[one().sauce]
	for layer in 2:
		for i in CELLS:
			if line[i]:
				var at = C.x+o.x+roundf(2*sin(i*1.9))
				var y = lerpf(LINE[0],LINE[1],i/(CELLS-1.0))
				if layer==0: dot(at-4,y-2,9,5,Color(ink[1]))
				else: dot(at-3,y-2,7,4,Color(ink[0]))
	var inside = Vector2(5,0) if step=="tuck" or step=="side" and f>0.5 else Vector2.ZERO # not past the fold on the left
	for k in amount:
		var many = ceili(amount[k]/PORTION[k]*4-0.4)
		for i in mini(many,7): mid(k+str((i+(1 if k=="cheese" else 0))%4),heap(i)+o+inside+(Vector2(1,3) if k=="cheese" else Vector2.ZERO))
	if chicken!="": mid(chicken,o+Vector2(C.x,102))

func whole(o):
	var at = O+o
	var turn_ = cos(f*PI) # from lying open (1) to lying folded over (-1)
	if step in ["sticker","carry"]:
		var there = (place if step=="carry" and held else PACK)+o
		put("done_"+one().meat if step=="carry" else "parcel",there)
		if step=="sticker" and busy>0: mid("seal_"+one().meat,STAMPS[one().meat].lerp(SEAL,1-busy/0.3)+o)
		return
	if step=="paper":
		var p = PAPER+o
		var shrink = busy/0.35 if busy>0 else 1.0 # then the right side goes under
		bit("paper",Rect2(36,0,40,122),Rect2(p.x+36,p.y,40,122))
		bit("paper",Rect2(76,0,36,122),Rect2(p.x+76,p.y,36*shrink,122))
		if turn_>0: bit("paper",Rect2(0,0,36,122),Rect2(p.x+36-36*turn_,p.y,36*turn_,122))
		put("roll1",Vector2(C.x-15,61)+o)
		if turn_<0: bit("paper_left",Rect2(0,0,40,122),Rect2(p.x+36,p.y+20,-40*turn_,lerpf(102,72,1-shrink)))
		return
	put("paper",PAPER+o)
	match step:
		"fold":
			put("cut",at)
			if turn_>0: bit("tort",Rect2(0,76,101,25),Rect2(at.x,FOLD,101,25*turn_))
			filling(o)
			if turn_<0: bit("flap",Rect2(0,0,101,25),Rect2(at.x,FOLD+1+25*turn_,101,-25*turn_))
		"side","tuck":
			bit("cut",Rect2(34,0,67,77),Rect2(at.x+34,at.y,67,77))
			if step=="side" and turn_>0: bit("cut",Rect2(0,0,34,77),Rect2(SIDE+o.x-34*turn_,at.y,34*turn_,77))
			filling(o)
			bit("flap",Rect2(34,0,67,25),Rect2(at.x+34,FOLD-24,67,25))
			if step=="side" and turn_>0: bit("flap",Rect2(0,0,34,25),Rect2(SIDE+o.x-34*turn_,FOLD-24,34*turn_,25))
			elif step=="side": bit("left",Rect2(0,0,35,77),Rect2(SIDE+o.x,at.y,-35*turn_,77))
			else: bit("left",Rect2(0,0,35,77),Rect2(SIDE+o.x,at.y,35-6*f,77))
		"roll":
			var x = C.x-1+36*f
			if busy>0: x = lerpf(C.x,C.x+35,busy/0.35)
			else:
				var from_ = x-O.x
				bit("cut",Rect2(from_,0,101-from_,77),Rect2(x+o.x,at.y,101-from_,77))
				bit("flap",Rect2(from_,0,101-from_,25),Rect2(x+o.x,FOLD-24,101-from_,25))
			put("roll%d" % (int(f*8)%3 if busy<=0 else 1),Vector2(x-15,61)+o)
		_:
			put("tort",at)
			filling(o)

func parcels(at):
	var many = now().size()
	for i in many: mid("small_"+now()[i].meat,at+(Vector2(-6+12*i,-14+20*i) if many>1 else Vector2(0,-6)))

func carried(at): parcels(at)

func row(i,y): # one wrap of the order, in the upper screen
	var q = now()[i]
	var made = phase=="thanks" or phase=="work" and (i<w or scene=="counter")
	if phase=="work" and i==w and now().size()>1 and not made: g.draw_rect(Rect2(288,y-28,214,56),Color("ffe4f0"))
	var t = g.picture("r_wraps_b_"+q.sauce)
	g.draw_texture_rect(t,Rect2(296,y-27,30,54),false)
	say(NAMES[q.sauce],Rect2(334,y-26,132,26),19,INK,1,"l")
	say(NAMES[q.meat],Rect2(334,y,132,26),19,Color("c01c24") if q.meat=="crispy" else Color("1c7c2c"),1,"l")
	if made: g.draw_polyline(PackedVector2Array([Vector2(472,y),Vector2(480,y+9),Vector2(494,y-11)]),PINK,5)

func ticket():
	for i in now().size(): row(i,132+62*i)
	var y = 258
	for k in PORTION:
		var x = 292 if k=="lettuce" else 398
		var t = g.picture("r_wraps_"+k+"0")
		g.draw_texture_rect(t,Rect2(x,y-17,30,34),false)
		say("%d g" % PORTION[k],Rect2(x+34,y-16,60,32),19,INK,1,"l",true)

func draw_talk():
	super()
	if phase!="ask": return
	# The wraps stand in the balloon, below the words.
	g.draw_rect(Rect2(200,30,286,64),Color.WHITE)
	say(ask(),Rect2(190,18,306,28),22,Color.BLACK)
	var many = now().size()
	for i in many:
		var x = 343+(i-(many-1)/2.0)*146
		var t = g.picture("r_wraps_b_"+now()[i].sauce)
		g.draw_texture_rect(t,Rect2(x-68,45,28,50),false)
		say(NAMES[now()[i].sauce],Rect2(x-36,46,106,24),17,INK,1,"l")
		say(NAMES[now()[i].meat],Rect2(x-36,70,106,24),17,INK,1,"l")

# --- test ----------------------------------------------------------------------------------------------------
func px(p): return p*2+Vector2(0,384)
func tap_(p): g.tap(px(p).x,px(p).y)

func way_(points,lift=true,seconds=0.0):
	g.press(px(points[0]))
	for i in range(1,points.size()):
		for k in 6:
			g.move_pointer(px(points[i-1].lerp(points[i],(k+1)/6.0)))
			if seconds>0: wait(seconds/6)
	if lift: g.release(px(points[-1]))

func wait(s):
	for i in ceili(s*60): g._process(1/60.0)

func pour(k,grams): # holds a handful until there is that much
	way_([bin(BINS.find(k)),C],false)
	for i in 600:
		if amount[k]>=grams: break
		wait(0.01)
	g.release(px(C))

func make(until=""):
	# Plays one order, from where it is to the step named, without a mistake.
	var play = {"load":func(): way_([PILE,PLATE]),"lid":func(): way_([Vector2(180,66),Vector2(180,110)]),"open":func(): wait(WARM*0.6-0.35); tap_(PLATE),"go":func(): way_([PLATE,Vector2(248,118)]),
		"sauce":func(): way_([STANDS[SAUCES.find(one().sauce)]-Vector2(0,24),Vector2(C.x,80),Vector2(C.x,140)]),"lettuce":func(): pour("lettuce",16),"cheese":func(): pour("cheese",10),
		"chicken":func(): way_([bin(BINS.find(one().meat)),C]),"fold":func(): way_([Vector2(C.x,160),Vector2(C.x,110)]),"side":func(): way_([Vector2(90,118),Vector2(140,118)]),
		"tuck":func(): way_([Vector2(140,118),Vector2(106,118)]),"roll":func(): way_([Vector2(118,118),Vector2(204,118)],true,0.6),"paper":func(): way_([Vector2(84,118),Vector2(140,118)]),
		"sticker":func(): tap_(STAMPS[one().meat]),"carry":func(): way_([C,Vector2(248,118)]),"serve":func(): way_([place,TRAY-Vector2(0,8)])}
	for i in 80:
		if phase!="work" or step==until: return
		var was = [phase,step,w,loaded]
		play[step].call()
		wait(0.4)
		if was==[phase,step,w,loaded]:
			print("stuck at ",step," ",now()," f ",f," ",amount)
			return

func run(late=false):
	g.go("wraps")
	wait(0.3)
	for i in cards().size():
		wait(0.3)
		g.tap(423,667)
	for k in ORDERS:
		assert(phase=="ask" and n==k)
		wait(0.5)
		g.tap(256,600)
		assert(phase=="work" and step=="load")
		if late and k==2: wait(5.1)
		make()
		assert(phase=="thanks" and last() and loaded==now().size() and chicken==one().meat)
		wait(0.2)
		if phase=="thanks" and time>0.4: g.tap(256,600)
	assert(g.state=="finish")

func start_at(order,until,who=1):
	g.go("wraps")
	g.age = 1
	n = who
	orders[who] = order
	phase = "ask"
	advance()
	slide = 0
	make(until)
	slide = 0
	return step==until and g.faults==0

func test():
	g.activity = "wraps"
	run()
	assert(g.final_score()==100)
	run(true)
	assert(g.final_score()==100-HELP)
	for i in 40: # what is dealt
		var o = deal()
		assert(o.size()==ORDERS and o[0]==[piece("ranch","crispy")] and o[1].size()==1 and o[2].size()==2 and o[2][0].sauce!=o[2][1].sauce and not o[1][0] in o[2])
	for s in SAUCES: # every sauce and chicken
		for m in ["crispy","grilled"]:
			assert(start_at([piece(s,m)],"serve"))
			make()
			assert(phase=="thanks" and clean and g.faults==0)
	assert(start_at([piece("honey","grilled")],"open"))
	tap_(PLATE) # still cold
	assert(g.faults==3 and step=="open")
	wait(WARM+0.2) # dried out: a new one
	assert(g.faults==6 and step=="load" and loaded==0)
	make("sauce")
	assert(g.faults==6 and loaded==1)
	tap_(STANDS[0]-Vector2(0,20)) # wrong sauce, twice, counted once
	tap_(STANDS[3]-Vector2(0,20))
	assert(g.faults==11 and holding=="")
	tap_(bin(2)) # out of turn
	assert(g.faults==15)
	way_([STANDS[2]-Vector2(0,24),Vector2(C.x,80),Vector2(C.x,105)]) # half a line stays, and costs nothing
	assert(step=="sauce" and line[0] and not line[-1] and g.faults==15)
	make("lettuce")
	pour("lettuce",6) # too little: go on
	assert(step=="lettuce" and g.faults==15)
	pour("lettuce",25) # too much shows when it is folded
	assert(step=="cheese" and over()=="lettuce" and g.faults==15)
	pour("cheese",16)
	assert(step=="chicken")
	tap_(bin(2)) # crispy
	assert(g.faults==20 and chicken=="")
	tap_(bin(3)) # a tap is enough
	assert(step=="fold" and chicken=="grilled")
	way_([Vector2(C.x,160),Vector2(C.x,110)])
	assert(step=="fold" and g.faults==25 and known and help()==TELL.less)
	for i in 4:
		if over()!="": tap_(C)
	assert(over()=="" and g.faults==25)
	way_([Vector2(C.x,160),Vector2(C.x,140)]) # half a fold springs back
	assert(step=="fold" and f==0 and g.faults==25)
	make("roll")
	way_([Vector2(118,118),Vector2(204,118)]) # a flick
	assert(step=="roll" and f==0 and g.faults==28)
	way_([Vector2(118,118),Vector2(160,118)],true,0.6) # let go halfway
	wait(0.3)
	assert(step=="roll" and f==0 and g.faults==31)
	make("sticker")
	tap_(STAMPS.crispy)
	assert(g.faults==36 and step=="sticker")
	make()
	assert(phase=="thanks" and not clean and g.faults==36)
	assert(start_at([piece("ranch","grilled")],"roll"))
	way_([Vector2(118,118),Vector2(204,118)],true,0.3) # quick, but not too quick
	wait(0.8)
	assert(step=="paper" and g.faults==0)
	assert(start_at([piece("ranch","crispy")],"sauce",0)) # the lesson is free, and the steamer waits
	tap_(STANDS[1]-Vector2(0,20))
	assert(g.faults==0 and step=="sauce")
	assert(start_at([piece("ranch","crispy")],"open",0))
	wait(20)
	assert(step=="open" and heat<GREEN[1])
	return true
