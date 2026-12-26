extends "res://shift.gd"
# Personal Pizza in Modern: the early 1990s one, put together in the store (MENU-RESEARCH.md, "McPizza").
# From the research: crust, sauce, cheese, toppings; under 6 minutes in a quick oven with hot air; about 8 inches, cut in four,
# in a small square box; Cheese, Pepperoni, Sausage and Deluxe, and ham and pineapple in Canada.
# Ours, because nobody wrote it down: how many pieces, 5:30 on the timer, the gestures and the points.
const S = 88 # the pizza's picture, in DS pixels
const EDGE = 40.0 # radius of the crust
const FACE = 35.0 # and of what goes on it
const PAN = Vector2(150,114)
const STACK = Vector2(40,110)
const POT = Vector2(31,27)
const TUBS = ["cheese","pepperoni","sausage","peppers","mushrooms","onions","ham","pineapple"]
const MENU = {"pepperoni":["Pepperoni",{"pepperoni":7}],"cheese":["Cheese",{}],"sausage":["Sausage",{"sausage":9}],
	"deluxe":["Deluxe",{"sausage":5,"peppers":5,"mushrooms":5,"onions":5}],"canada":["Ham & Pineapple",{"ham":6,"pineapple":6}]}
const ENOUGH = 0.85 # of the crust covered; the rest is filled in
const BELT = 104 # height of the oven's belt
const MIDDLE = 128 # of the oven
const BAKE = 330 # seconds
const START = Rect2(66,4,124,42) # the panel with the timer
const SKIP = Vector2(217,2)
const BOARD = Vector2(63,113)
const REST = Vector2(30,34) # the cutter's wheel
const BOX = Vector2(196,132) # middle of the open box
const REACH = 46.0 # half a cut
const CARDS = [["Customer's Expectations","Hot from the oven","The right toppings","Cut in four slices"],
	["How to Make It","Sauce, cheese, toppings","Bake it for 5:30","Cut it and box it"]]
const TELL = {"crust":"Put a crust on the pan","sauce":"Take the ladle. Spread the sauce from the middle out","cheese":"Take cheese and sprinkle it all over",
	"tops":"Take a topping and move it over the marks","in":"Slide the pan to the right","load":"Slide the pizza into the oven","timer":"Tap the red button to start the timer","fast":"Tap Fast Forward",
	"alarm":"It is done! Tap the red button","out":"Slide the pizza to the right","cut":"Pull the cutter along the line","box":"Put the pizza into the box","shut":"Swipe down to close the box",
	"go":"Slide the box to the counter","serve":"Put it on the tray"}
const OOPS = ["Check the order","Sauce, then cheese, then toppings","Cover the whole pizza","Stay on the line","Cut all the way across","That is enough of that"]
const ASK = "One personal pizza, please!"
const SAUCE = "Sauce   %d / 100"
const CHEESE = "Cheese   %d / 100"
const SLICES = "Cuts   %d / 2"
static var grain = PackedFloat32Array() # the same speckles on every pizza
static var pools = PackedFloat32Array() # soft patches: where the melted cheese runs together
static var burns = PackedFloat32Array() # and where it browns
static var bits = {} # the pieces, raw and baked
var pie = {}
var face # its picture
var sheet
var bare # a crust alone, while it is carried
var shown = {} # the pizza of each order, as on the order card
var cover = 0 # pixels covered so far
var whole = 0 # pixels to cover
var holding = "" # the topping in the hand
var place = PAN # middle of the pizza, or of the closed box
var left = 0.0 # on the timer
var cuts = 0
var cutting = false
var from = 0 # the end where the cut began: -1 or 1
var along = 0.0 # how far it got, -REACH to REACH
var shut = false

func deal():
	var kinds = MENU.keys().slice(1)
	kinds.shuffle()
	return [{"kind":"pepperoni"},{"kind":kinds[0]},{"kind":kinds[1]}]

func title(): return "Personal Pizza"
func icon(at): g.draw_texture(g.picture("r_icon_pizza"),at)
func cards(): return CARDS
func ask(): return ASK

func words():
	return [title(),ASK,SAUCE,CHEESE,SLICES]+MENU.values().map(func(m): return m[0])+TELL.values()+OOPS+CARDS[0]+CARDS[1]

func prepare():
	if grain.is_empty():
		var noise = RandomNumberGenerator.new()
		noise.seed = 5
		for i in S*S: grain.append(noise.randf())
		pools = patches(5,0)
		burns = patches(6,3000)
		for k in TUBS.slice(1):
			var raw = g.picture("r_top_"+k).get_image()
			raw.convert(Image.FORMAT_RGBA8)
			raw.resize(raw.get_width()/2,raw.get_height()/2,Image.INTERPOLATE_NEAREST)
			var done_ = raw.duplicate()
			for y in raw.get_height():
				for x in raw.get_width():
					var c = raw.get_pixel(x,y)
					done_.set_pixel(x,y,Color(c.lerp(Color("7a3010"),0.24),c.a))
			bits[k] = [raw,done_]
	if whole==0:
		for y in S:
			for x in S:
				if spread_on(x,y): whole += 1
	if bare==null:
		var one = fresh()
		one.crust = true
		one.pan = false
		bare = ImageTexture.create_from_image(paint(one))
	for o in orders: finished(o.kind)

static func patches(size_,skip):
	# Soft patches of about this many pixels, made of the speckles.
	var list = PackedFloat32Array()
	for y in S:
		for x in S:
			var a = (0.8*x+0.6*y)/size_ # turned a little, so no straight edges show
			var b = (0.8*y-0.6*x+60)/size_
			var u = smoothstep(0,1,a-floorf(a))
			var v = smoothstep(0,1,b-floorf(b))
			var i = skip+int(b)*31+int(a)
			list.append(lerpf(lerpf(grain[i],grain[i+1],u),lerpf(grain[i+31],grain[i+32],u),v))
	return list

func finished(kind_):
	# The picture on the order card.
	if not shown.has(kind_):
		var one = fresh()
		one.crust = true
		one.pan = false
		one.sauce.fill(1)
		one.cheese.fill(1)
		one.bake = 1.0
		one.tops = marks(kind_)
		shown[kind_] = ImageTexture.create_from_image(paint(one))
	return shown[kind_]

func begin():
	pie = fresh()
	repaint()
	cover = 0
	holding = ""
	left = 0
	cuts = 0
	cutting = false
	shut = false
	place = PAN
	scene = "table"
	to("crust")

# --- the pizza -----------------------------------------------------------------------------------------------
func good():
	super()
	g.ttl = 0 # an old remark does not stay into the next step

func fresh():
	var a = PackedByteArray()
	a.resize(S*S)
	return {"crust":false,"pan":true,"sauce":a,"cheese":a.duplicate(),"tops":[],"bake":0.0,"cuts":0}

func spread_on(x,y): return Vector2(x-S/2+0.5,y-S/2+0.5).length()<=FACE

static func marks(kind_):
	# The pieces of an order, spread evenly like the seeds of a sunflower: [topping, offset from the middle].
	var need = MENU[kind_][1].duplicate()
	var many = 0
	for k in need: many += need[k]
	var list = []
	var kinds = need.keys()
	for i in many:
		var r = 30.0*sqrt((i+0.4)/many)
		list.append([kinds[i%kinds.size()],(Vector2.from_angle(i*2.39996+0.6)*r).round()])
	return list

func shade(one,x,y):
	var at = Vector2(x-S/2+0.5,y-S/2+0.5)
	var r = at.length()
	var n0 = grain[y*S+x]
	var hot = one.bake
	var light = (-at.x-at.y)/(r+1)*0.09 # from the upper left
	if r>EDGE or not one.crust:
		if not one.pan or r>43.5:
			return Color.TRANSPARENT
		if r>42.4: return Color.BLACK
		if r>EDGE: return Color("a8a8b4").lightened(maxf(light,0)*3).darkened(maxf(-light,0)*3)
		return Color("70707c") if (x+y)%2 else Color("666672")
	if r>39.2:
		return Color("8a6434").lerp(Color("5c3010"),hot)
	if r>FACE:
		var c = Color("f4dcae").lerp(Color("d8923c"),hot*(0.55+0.7*burns[y*S+x]))
		return c.lightened(maxf(light,0)*2).darkened(maxf(-light,0)*2)
	var i = y*S+x
	var c = Color("f8e8c0").lerp(Color("e8c080"),hot) if n0<0.93 else Color("e4c890")
	if one.sauce[i]:
		c = Color("d03a1c").lerp(Color("b02c10"),0.5+0.5*sin(r*1.1-at.angle())) if n0<0.95 else Color("7c2010")
	if one.cheese[i]:
		# Loose shreds first. In the oven they melt into a pale, smooth layer with brown blisters, and the sauce shows
		# at the edge and in a few gaps (after photos of the real one).
		var strand = grain[((x+y)/3*37+(x-y+S)*5)%(S*S)]
		var pool = pools[i]+maxf(0,r-29)*0.09
		if lerpf(strand,pool,hot)<lerpf(0.72,0.84,hot):
			var raw = Color("fff6cc") if strand<0.3 else Color("ffe898") if strand<0.55 else Color("e8c468")
			var melted = Color("fff2cc") if pool<0.45 else Color("fbe2a4") if pool<0.68 else Color("f0b868")
			var burn = burns[i]+0.08*n0
			if burn>0.81: melted = Color("a85420")
			elif burn>0.72: melted = Color("d4843c")
			elif burn>0.67: melted = Color("f0bc70")
			c = raw.lerp(melted,hot)
	return c

func paint(one,image=null,part=Rect2i(0,0,S,S)):
	if image==null:
		image = Image.create(S,S,false,Image.FORMAT_RGBA8)
	for y in range(part.position.y,part.end.y):
		for x in range(part.position.x,part.end.x):
			image.set_pixel(x,y,shade(one,x,y))
	for p in one.tops: drop(image,p,one.bake)
	for k in one.cuts:
		for t in range(-39,40):
			for w in 2:
				var x = S/2-1+w if k==0 else S/2+t
				var y = S/2+t if k==0 else S/2-1+w
				image.set_pixel(x,y,Color("6c3410") if w else Color("fff0c0"))
	return image

func drop(image,p,hot):
	var s = bits[p[0]][1 if hot>0.5 else 0]
	image.blend_rect(s,Rect2i(Vector2i.ZERO,s.get_size()),Vector2i(p[1])+Vector2i(S/2,S/2)-s.get_size()/2)

func repaint():
	sheet = paint(pie)
	show_it()

func show_it():
	if face==null:
		face = ImageTexture.create_from_image(sheet)
	else:
		face.update(sheet)

func spread(what,wide):
	# Covers what is under the ladle or the hand.
	var mask = pie[what]
	var at = Vector2i((pos-PAN).round())+Vector2i(S/2,S/2)
	var part = Rect2i(at-Vector2i(wide,wide),Vector2i(wide*2,wide*2)).intersection(Rect2i(0,0,S,S))
	var before = cover
	for y in range(part.position.y,part.end.y):
		for x in range(part.position.x,part.end.x):
			if not mask[y*S+x] and Vector2(x-at.x,y-at.y).length()<wide and spread_on(x,y):
				mask[y*S+x] = 1
				cover += 1
	pie[what] = mask
	if cover==before:
		return
	quiet = 0
	if before==0 or int(before*6.0/whole)!=int(cover*6.0/whole):
		g.bell(0x44 if what=="sauce" else 101)
	if cover>=whole*ENOUGH:
		mask.fill(1)
		pie[what] = mask
		cover = 0
		holding = ""
		repaint()
		good()
		if what=="sauce": to("cheese")
		else: to("tops" if waiting().size()>0 else "in")
	else:
		paint(pie,sheet,part)
		show_it()

func waiting():
	# The marks that have no piece yet.
	return marks(now().kind).filter(func(p): return not p in pie.tops)

func has(kind_): return pie.tops.filter(func(p): return p[0]==kind_).size()

# --- touches -------------------------------------------------------------------------------------------------
func tub(i): return Vector2(87+48*(i%4),14+26*(i/4))

func on_pizza(at,far=46.0): return pos.distance_to(at)<far

func hold(at):
	held = true
	grip = at-pos
	item = at

func touch(p):
	match step:
		"crust":
			if on_pizza(STACK,44):
				held = true
				grip = Vector2.ZERO
				follow()
				g.bell(99)
		"sauce","cheese","tops": rail(p)
		"in":
			if on_pizza(PAN,48): hold(PAN)
		"load","out":
			if absf(p.x-place.x)<40 and absf(p.y-BELT)<30: hold(place)
		"timer","alarm":
			if START.has_point(p):
				g.bell(0x0f)
				good()
				if step=="timer":
					left = BAKE
					to("fast")
				else:
					g.hush()
					g.bell(0x18)
					animate(0.9,func():
						place = Vector2(223,BELT)
						to("out"))
		"fast":
			if Rect2(SKIP-Vector2(6,6),Vector2(46,48)).has_point(p):
				g.bell(0x0f)
				good()
				to("clock")
		"cut":
			if p.distance_to(REST-Vector2(0,14))<26 or p.distance_to(end(-1))<18 or p.distance_to(end(1))<18:
				held = true
				cutting = false
				g.bell(99)
				drag()
		"box":
			if on_pizza(BOARD): hold(BOARD)
		"shut":
			if absf(p.x-BOX.x)<56 and p.y<BOX.y:
				held = true
				grip = p # where the swipe began
		"go","serve":
			if absf(p.x-place.x)<54 and absf(p.y-place.y)<50: hold(place)
	if not held and busy<=0:
		quiet += 1.0

func rail(p):
	var want = holding_for()
	if p.distance_to(POT)<32 or step=="sauce" and cover>0 and on_pizza(PAN,FACE):
		if step=="sauce":
			held = true
			g.bell(99)
			drag()
		return
	if step=="cheese" and cover>0 and on_pizza(PAN,FACE):
		held = true
		drag()
		return
	for i in TUBS.size():
		if absf(p.x-tub(i).x)<24 and absf(p.y-tub(i).y)<13:
			var k = TUBS[i]
			if k in want:
				held = true
				holding = k
				g.bell(99)
			elif step=="sauce" or step=="cheese" and k!="cheese":
				slip(4,OOPS[1])
			elif k=="cheese" or k in MENU[now().kind][1]:
				g.message(OOPS[5])
			else:
				slip(5,OOPS[0])
			return

func holding_for():
	# What may be taken from the tubs now.
	if step=="cheese": return ["cheese"]
	if step=="tops": return waiting().map(func(p): return p[0])
	return []

func end(side): return BOARD+(Vector2(0,REACH*side) if cuts==0 else Vector2(REACH*side,0))

func drag():
	match step:
		"crust":
			follow()
			if item.distance_to(PAN)<26:
				pie.crust = true
				repaint()
				g.bell(105)
				good()
				to("sauce")
		"sauce": spread("sauce",10)
		"cheese": spread("cheese",12)
		"tops":
			for p in waiting():
				if p[0]==holding and pos.distance_to(PAN+p[1])<9:
					pie.tops.append(p)
					drop(sheet,p,0)
					show_it()
					g.bell(101)
					quiet = 0
					if waiting().size()==0:
						held = false
						good()
						to("in")
						return
			if not holding in holding_for(): # this one is finished
				held = false
				good()
		"in":
			follow()
			place = Vector2(maxf(item.x,PAN.x-20),PAN.y)
			if out(true):
				place = Vector2(34,BELT)
				to("load","oven",1)
		"load":
			follow()
			place = Vector2(clampf(item.x,30,80),BELT)
			if place.x>62:
				g.bell(0x6d)
				animate(0.9,func():
					place = Vector2(MIDDLE,BELT)
					good()
					to("timer"))
		"out":
			follow()
			place = Vector2(maxf(item.x,215),BELT)
			if out(true):
				place = BOARD
				pie.pan = false
				repaint()
				to("cut","cut",1)
		"cut": cut()
		"box":
			follow()
			place = item
			if item.distance_to(BOX)<24:
				place = BOX
				g.bell(105)
				good()
				to("shut")
		"shut":
			if pos.y-grip.y>22:
				shut = true
				g.bell(0x47)
				good()
				to("go")
		"go":
			follow()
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

func cut():
	var d = pos-BOARD
	var t = d.y if cuts==0 else d.x
	var off = absf(d.x if cuts==0 else d.y)
	if not cutting:
		for side in [-1,1]: # either end will do
			if pos.distance_to(end(side))<13:
				cutting = true
				from = side
				along = REACH*side
				g.bell(0x26)
		return
	if off>13:
		held = false
		cutting = false
		slip(4,OOPS[3])
		return
	if (t-along)*from<0:
		along = t
		quiet = 0
	if along*from<-38:
		cuts += 1
		pie.cuts = cuts
		cutting = false
		repaint()
		g.bell(0x45)
		good()
		if cuts==2:
			to("box")

func let_go():
	match step:
		"sauce","cheese":
			holding = ""
			if cover>0:
				slip(3,OOPS[2])
		"tops": holding = ""
		"in": place = PAN
		"load": place = Vector2(34,BELT)
		"out": place = Vector2(223,BELT)
		"cut":
			if cutting:
				cutting = false
				slip(3,OOPS[4])
		"box": place = BOARD
		"go": place = BOX
		"serve": place = Vector2(190,150)

func working(dt):
	if step=="clock":
		left = maxf(0,left-dt*60)
		var hot = snappedf(1-left/BAKE,0.125)
		if hot!=pie.bake:
			pie.bake = hot
			repaint()
		if left<=0:
			g.bell(0x11)
			to("alarm")
		return true
	return held and not step in ["sauce","cheese","tops","cut"]

func help(): return TELL["fast" if step=="clock" else step]

func goal():
	var first = fmod(time,3)<1.5
	var f = fmod(time,1.5)/1.5
	match step:
		"crust": return STACK if first else PAN
		"sauce": return POT if first else PAN+Vector2.from_angle(f*TAU*2)*FACE*f
		"cheese": return tub(0) if first else PAN+Vector2(24*sin(f*TAU*2),50*f-25)
		"tops":
			var p = waiting()
			return null if p.is_empty() else tub(TUBS.find(p[0][0])) if first else PAN+p[0][1]
		"in": return PAN
		"load","out": return place
		"timer","alarm": return Vector2(163,25)
		"fast": return SKIP+Vector2(17,18)
		"cut": return end(-1).lerp(end(1),f)
		"box": return BOARD if first else BOX
		"shut": return Vector2(BOX.x,64+40*f)
		"serve": return place if first else TRAY
		"go": return place
	return null

func status():
	match step:
		"sauce": return g.filled(SAUCE,[mini(100,int(100*cover/(whole*ENOUGH)))])
		"cheese": return g.filled(CHEESE,[mini(100,int(100*cover/(whole*ENOUGH)))])
		"cut": return g.filled(SLICES,[cuts])
	return ""

# --- drawing -------------------------------------------------------------------------------------------------
func pizza_at(at):
	g.draw_texture_rect(face,Rect2((at.x-S/2)*2,384+(at.y-S/2)*2,S*2,S*2),false)

func on_belt(at):
	# Seen from the side: flat, with the rim of the pan below.
	var r = Rect2((at.x-32)*2,384+(at.y-12)*2,128,44)
	g.draw_texture_rect(face,Rect2(r.position+Vector2(0,6),r.size),false,Color(0.2,0.2,0.24))
	g.draw_texture_rect(face,r,false)

func ground(station,x):
	g.draw_texture(g.picture({"table":"r_pizza","oven":"r_oven","cut":"r_cut"}[station]),Vector2(x*2,384))
	if station=="oven":
		var at = place
		if step=="load" and busy>0: at.x = lerpf(MIDDLE,62,busy/0.9)
		if step=="alarm" and busy>0: at.x = lerpf(223,MIDDLE,busy/0.9)
		if scene=="oven": on_belt(at+Vector2(x,0))
		if step=="clock": # the hot air
			for k in 5:
				for y in 8:
					dot(x+90+18*k+roundf(3*sin(y*0.9+clock*9+k)),62+y*4,2,2,Color(1,0.8,0.4,0.45))
		g.draw_texture(g.picture("r_oven_front"),Vector2(x*2,384))
		var lit = step!="alarm" or fmod(clock,0.6)<0.4
		var t = int(ceilf(left))
		say("%d:%02d" % [t/60,t%60],Rect2((x+76)*2,384+26,124,48),40,Color("ff6a6a") if lit else Color("4a2028"),1,"c",true,round_font())
		if step in ["fast","clock"]:
			pic("r_skip_on" if step=="clock" else "r_skip",x+SKIP.x,SKIP.y)

func props(x):
	g.draw_set_transform(Vector2.ZERO)
	if scene=="table": at_table(x)
	elif scene=="cut": at_board(x)
	elif scene=="counter": pic("r_pbox_small",roundf(place.x+x)-38,roundf(place.y)-20)

func at_table(x):
	pizza_at(place+Vector2(x,0))
	if step=="tops":
		for p in waiting(): # where the pieces go
			if holding=="": # a faint piece shows which one
				var t = g.picture("r_top_"+p[0])
				g.draw_texture(t,((PAN+p[1])*2+Vector2(0,384)-t.get_size()/2).round(),Color(1,1,1,0.5))
			elif p[0]==holding:
				var at = (PAN+p[1])*2+Vector2(0,384)
				g.draw_arc(at,9,0,TAU,16,Color(1,1,1,0.9),4)
				g.draw_arc(at,9,0,TAU,16,PINK,2)
	if not held:
		return
	if step=="crust":
		g.draw_texture_rect(bare,Rect2((item.x-S/2)*2,384+(item.y-S/2)*2,S*2,S*2),false)
	elif step=="sauce":
		pic("r_ladle",pos.x-11,pos.y-30)
	elif step=="cheese":
		for i in 16:
			dot(pos.x-10+(i*7)%19,pos.y-12+(i*5)%13+fmod(clock*40+i*3,8),3,1,Color("fff6cc") if i%3 else Color("e8b850"))
	elif step=="tops" and holding!="":
		for v in [Vector2(-9,-14),Vector2(1,-17),Vector2(-4,-9)]:
			pic("r_top_"+holding,pos.x+v.x,pos.y+v.y)

func at_board(x):
	if shut:
		pic("r_pbox_shut",roundf(place.x+x)-50,place.y-47)
		pic("r_cutter",x+REST.x-10,REST.y-44)
		return
	pic("r_pbox_open",x+BOX.x-50,BOX.y-86)
	pizza_at(place+Vector2(x,0))
	if step=="cut":
		for i in range(-REACH,REACH+1,6): # the line to follow
			var at = BOARD+(Vector2(0,i) if cuts==0 else Vector2(i,0))
			dot(at.x-1+x,at.y-1,3,3,Color.WHITE)
			dot(at.x+x,at.y,2,2,PINK)
		if cutting:
			for i in range(-39,40):
				if i*from>along*from:
					var at = BOARD+(Vector2(0,i) if cuts==0 else Vector2(i,0))
					dot(at.x-1+x,at.y-1,2,2,Color("6c3410"))
	var tool = REST
	if step=="cut" and held:
		tool = pos
		if cutting: tool = BOARD+(Vector2(0,along) if cuts==0 else Vector2(along,0))
	pic("r_cutter",x+roundf(tool.x)-10,roundf(tool.y)-44)

func carried(at): pic("r_pbox_small",at.x-38,roundf(at.y)-20)

func ticket():
	var o = MENU[now().kind]
	say(o[0],Rect2(290,100,212,36),24)
	var many = o[1].size()
	g.draw_texture_rect(finished(now().kind),Rect2(299 if many else 351,152,88,88),false)
	var row_ = 0
	for k in o[1]:
		var y = 196+(row_-(many-1)/2.0)*32
		var t = g.picture("r_top_"+k)
		g.draw_texture(t,(Vector2(415,y)-t.get_size()/2).round())
		var n_ = has(k) if phase=="work" else 0
		say("%d / %d" % [n_,o[1][k]],Rect2(432,y-15,66,30),20,PINK if n_==o[1][k] else INK,1,"c",true)
		row_ += 1

# --- test ----------------------------------------------------------------------------------------------------
func px(p): return p*2+Vector2(0,384)

func way_(points,lift=true):
	g.press(px(points[0]))
	for i in range(1,points.size()):
		for k in 5: g.move_pointer(px(points[i-1].lerp(points[i],(k+1)/5.0)))
	if lift: g.release(px(points[-1]))

func wait(s):
	for i in ceili(s*60): g._process(1/60.0)

func spiral(start_):
	var list = [start_]
	for i in 70: list.append(PAN+Vector2.from_angle(i*0.32)*minf(31,i*0.55))
	return list

func rows(start_):
	var list = [start_]
	for i in 5:
		var s = 1 if i%2 else -1
		list.append(PAN+Vector2(-32*s,-30+15*i))
		list.append(PAN+Vector2(32*s,-30+15*i))
	return list

func lay(kind_):
	way_([tub(TUBS.find(kind_))]+waiting().filter(func(p): return p[0]==kind_).map(func(p): return PAN+p[1]))

func make(until=""):
	# Plays one pizza, from the order to the step named, without a mistake.
	var play = {"crust":func(): way_([STACK,PAN]),"sauce":func(): way_(spiral(POT)),"cheese":func(): way_(rows(tub(0))),
		"tops":func():
			for k in MENU[now().kind][1]: lay(k),
		"in":func(): way_([PAN,Vector2(245,114)]),"load":func(): way_([place,Vector2(90,BELT)]); wait(1),
		"timer":func(): g.tap(326,434),"fast":func(): g.tap(468,424),"clock":func(): wait(5.7),"alarm":func(): g.tap(326,434); wait(1),
		"out":func(): way_([place,Vector2(250,BELT)]),"cut":func(): way_([end(-1),end(1)]),"box":func(): way_([BOARD,BOX]),
		"shut":func(): way_([Vector2(BOX.x,66),Vector2(BOX.x,110)]),"go":func(): way_([BOX,Vector2(250,132)]),"serve":func(): way_([place,TRAY])}
	for i in 30:
		if phase!="work" or step==until: return
		var was = [phase,step,cuts]
		play[step].call()
		wait(0.35)
		if was==[phase,step,cuts]:
			print("stuck at ",step," ",now()," ",cover," / ",whole)
			return

func run(late=false):
	g.go("pizza")
	wait(0.3)
	for i in cards().size():
		wait(0.3)
		g.tap(423,667)
	for k in ORDERS:
		assert(phase=="ask" and n==k)
		wait(0.5)
		g.tap(256,600)
		assert(phase=="work" and step=="crust")
		if late and k==2: wait(5.1)
		make()
		assert(phase=="thanks" and pie.cuts==2 and pie.bake==1 and shut)
		wait(0.2)
		if phase=="thanks" and time>0.4: g.tap(256,600)
	assert(g.state=="finish")

func start_at(kind_,until):
	g.go("pizza")
	g.age = 1
	n = 1
	orders[1] = {"kind":kind_}
	phase = "ask"
	advance()
	slide = 0
	make(until)
	return step==until and g.faults==0

func test():
	g.activity = "pizza"
	prepare()
	var began = Time.get_ticks_msec()
	for i in 10: paint(fresh())
	print("pizza picture: %.1f ms" % ((Time.get_ticks_msec()-began)/10.0))
	run()
	assert(g.final_score()==100)
	run(true)
	assert(g.final_score()==100-HELP)
	for k in MENU: # every pizza can be made without a mistake
		assert(start_at(k,"serve"))
		assert(pie.tops.size()==marks(k).size())
		make()
		assert(phase=="thanks" and clean and g.faults==0)
	assert(start_at("deluxe","sauce"))
	g.tap(px(tub(0)).x,px(tub(0)).y) # cheese before the sauce
	g.tap(px(tub(1)).x,px(tub(1)).y)
	assert(g.faults==4 and step=="sauce")
	way_([POT,PAN,PAN+Vector2(12,0)]) # let go too early: what is spread stays
	assert(g.faults==7 and cover>0 and step=="sauce")
	way_(spiral(PAN)) # and it goes on from there, without the ladle's pot
	assert(step=="cheese" and g.faults==7)
	assert(start_at("deluxe","tops"))
	g.tap(px(tub(1)).x,px(tub(1)).y) # pepperoni is not on it
	assert(g.faults==5 and holding=="" and not held)
	lay("onions")
	assert(has("onions")==5 and step=="tops")
	g.tap(px(tub(5)).x,px(tub(5)).y) # enough of them: only a remark
	assert(g.faults==5 and not held)
	assert(start_at("cheese","cut"))
	way_([end(-1),BOARD,BOARD+Vector2(25,0)])
	assert(cuts==0 and g.faults==4)
	way_([end(1),BOARD])
	assert(cuts==0 and g.faults==7)
	way_([REST-Vector2(0,10),end(-1),end(1)]) # from where the cutter lies
	assert(cuts==1)
	way_([end(1),end(-1)]) # and from the other side
	assert(cuts==2 and step=="box" and g.faults==7)
	n = 0
	phase = "ask"
	advance()
	slide = 0
	g.faults = 0
	step = "tops"
	touch(tub(7))
	assert(g.faults==0 and not held)
	return true
