extends "res://shift.gd"
# McRib in Modern. What is fact and what is ours: work/b30/mcrib/RESEARCH.md and NOTES.md.
# From the research: six frozen patties, ribs down, on a clamshell grill for 163 seconds; then into a pan of warm sauce, which waits
# in the holding cabinet; bun toasted to order; onions, then two pickles on the top half, upside down in the lid of the box;
# the patty on the bottom half; folding the box closes the sandwich.
# Ours: the gestures, the points, the drip of a second, and what the customers change.
const MARKS = [Vector2(106,50),Vector2(163,50),Vector2(220,50),Vector2(106,86),Vector2(163,86),Vector2(220,86)]
const DRAWER = Vector2(35,70)
const KEYS = ["10:1","4:1","McRib"]
const COOK = 163 # seconds, Garland's own setting for the McRib
const FLAT = Vector2(6,146) # the tray in front of the grill
const TURNER = Vector2(194,154) # the spatula's blade
const SKIP = Vector2(214,146)
const DRY = Vector2(8,64) # the tray beside the sauce
const PAN = Vector2(132,64) # corners of the pans; what is in them begins at IN
const IN = Vector2(8,6)
const STEP = 13 # from one patty to the next
const W = 82
const H = 99 # six patties
const FORK = Vector2(243,150) # its tines
const ENOUGH = 0.85 # of the meat covered; the rest is filled in
const BUNS = [Vector2(45,68),Vector2(45,110)] # crown, heel
const SLOT = Vector2(174,10)
const CHUTE = [Vector2(140,166),Vector2(208,166)]
const PILE = [Vector2(50,88),Vector2(50,134)]
const BOX = Vector2(110,57) # the open box on the table
const NEAR = Vector2(10,66) # and beside the sauce
const CROWN = Vector2(54,30) # middle of each half, from the corner of the box
const HEEL = Vector2(54,90)
const TUBS = ["onion","pickle","lettuce","cheese"]
const DRIPS = 1.0 # seconds over the pan
const ORDERS_ = {"plain":["McRib","One McRib, please!",[8,12],2],
	"no_onion":["No onions","A McRib with no onions, please!",[0,0],2],"no_pickle":["No pickles","A McRib with no pickles, please!",[8,12],0],
	"more_onion":["Extra onions","A McRib with extra onions, please!",[16,22],2],"more_pickle":["Extra pickles","A McRib with extra pickles, please!",[8,12],3]}
const CARDS = [["Customer's Expectations","Sauce all over","Onions and two pickles","A warm, toasted bun"],
	["How to Make It","Grill six, ribs down","Cover them with sauce","Build it in the box"]]
const TELL = {"lay":"Take the frozen patties. Lay them on the marks, ribs down","key":"Tap the McRib button","fast":"Tap Fast Forward","alarm":"They are done! Tap the McRib button",
	"lift":"Take the spatula and go over all six","tray":"Slide the tray to the right","tip":"Tip the tray into the warm sauce","soak":"Take the fork and push the patties under the sauce",
	"in":"Push the pan up into the cabinet","toast":"Put both halves of the bun into the toaster","out":"Slide the buns to the right","buns":"Put the bun into the box, one half on each side",
	"onions":"Take onions and sprinkle them on the top half","pickles":"Put pickles on the onions, side by side","go":"Slide the box to the right","patty":"Lift a patty, let it drip, then put it on the bun",
	"shut":"Swipe down to close the box","carry":"Slide the box to the counter","serve":"Put it on the tray"}
const OOPS = ["Check the order","That is not the McRib button","Onions first, then pickles","That is too many onions","The pickles must not overlap","Let it drip over the pan first"]
const TALK = ["A few more onions","That is enough of that","The pan has more patties. Start with the bun","The pan is empty. Cook six more"]
const SAUCE = "Sauce   %d / 100"
const STOCK = "Patties in the cabinet   %d"
const DRIPPING = "Dripping..."
const READY = "Now put it on the bun"
var laid = [] # marks with a patty
var cooked = false
var down = false # the grill's upper plate
var left = 0.0 # on the timer
var lifted = [] # marks that are in the tray
var stock = 0 # patties in the sauce
var plain_ # pictures of the six patties, dry and in sauce
var saucy
var sheet
var face
var mask = PackedByteArray()
var whole = 0
var cover = 0
var pan_y = 0.0 # how far the pan is pushed up
var tray_at = DRY
var into = [false,false] # halves in the toaster
var carrying = 0
var toasted = false
var place = Vector2.ZERO # of whatever is being moved as a whole
var holding = "" # onion or pickle
var onions = [] # places on the top half, from its middle
var last = Vector2.INF
var pickles = []
var filled_ = false # the bun is in the box
var meat = false
var drip = 0.0
var shut = false

func deal():
	var kinds = ORDERS_.keys().slice(1)
	kinds.shuffle()
	return [{"kind":"plain"},{"kind":kinds[0]},{"kind":kinds[1]}]

func title(): return "McRib"
func icon(at): g.draw_texture(g.picture("r_icon_mcrib"),at)
func cards(): return CARDS
func order(): return ORDERS_[now().kind]
func ask(): return order()[1]

func words():
	return [title(),SAUCE,STOCK,DRIPPING,READY]+ORDERS_.values().map(func(o): return o[0])+ORDERS_.values().map(func(o): return o[1])+TELL.values()+OOPS+TALK+CARDS[0]+CARDS[1]

func prepare():
	if plain_!=null: return
	plain_ = six("r_mcrib_patty")
	saucy = six("r_mcrib_sauced")
	for y in H:
		for x in W:
			if plain_.get_pixel(x,y).a>0: whole += 1

func six(name):
	var one = g.picture(name).get_image()
	one.convert(Image.FORMAT_RGBA8)
	one.resize(W,one.get_height()/2,Image.INTERPOLATE_NEAREST)
	var all_ = Image.create(W,H,false,Image.FORMAT_RGBA8)
	for i in 6: all_.blend_rect(one,Rect2i(Vector2i.ZERO,one.get_size()),Vector2i(0,STEP*i))
	return all_

func begin():
	into = [false,false]
	toasted = false
	holding = ""
	onions = []
	pickles = []
	filled_ = false
	meat = false
	shut = false
	drip = 0
	down = false
	if n==1: # the batch of the first customer is still warm
		stock = 5
		scene = "toaster"
		to("toast")
		g.message(TALK[2])
		return
	stock = 0
	laid = []
	lifted = []
	cooked = false
	left = 0
	tray_at = DRY
	pan_y = 0
	cover = 0
	mask.resize(W*H)
	mask.fill(0)
	sheet = plain_.duplicate()
	show_it()
	scene = "grill"
	to("lay")
	if n==2: g.message(TALK[3])

func good():
	super()
	g.ttl = 0 # an old remark does not stay into the next step

func show_it():
	if face==null: face = ImageTexture.create_from_image(sheet)
	else: face.update(sheet)

# --- touches -------------------------------------------------------------------------------------------------
func key(i): return Rect2(128+41*i,118,38,18)
func corner(): return NEAR if scene=="sauce" else BOX
func box_mid(): return corner()+Vector2(54,60)
func tub(i): return Vector2(35+62*i,22)

func hold(at):
	held = true
	grip = at-pos
	item = at
	g.bell(99)

func near(at,x,y): return absf(pos.x-at.x)<=x and absf(pos.y-at.y)<=y

func touch(p):
	match step:
		"lay":
			if near(DRAWER,34,46): hold(p)
		"key","alarm":
			for i in 3:
				if key(i).grow(4 if i==2 else 0).has_point(p):
					if i!=2:
						slip(5,OOPS[1])
					elif step=="key":
						g.bell(0x0f)
						g.bell(0x31,8)
						good()
						down = true
						left = COOK
						to("fast")
					else:
						g.hush()
						good()
						to("lift")
					return
		"fast":
			if Rect2(SKIP-Vector2(6,6),Vector2(48,50)).has_point(p):
				g.bell(0x0f)
				good()
				to("clock")
		"lift":
			if near(TURNER+Vector2(0,10),22,36) or Rect2(76,26,176,86).has_point(p):
				hold(p)
				drag()
		"tray":
			if near(FLAT+Vector2(84,21),90,28): hold(FLAT)
		"tip":
			if near(DRY+Vector2(49,63),54,68): hold(DRY)
		"soak":
			if near(FORK-Vector2(0,30),24,50) or Rect2(PAN,Vector2(98,110)).has_point(p):
				hold(p)
				drag()
		"in":
			if near(PAN+Vector2(49,63),54,68): hold(PAN)
		"toast":
			for i in 2:
				if not into[i] and near(BUNS[i],44,22):
					carrying = i
					hold(BUNS[i])
					return
		"out":
			if near(Vector2(174,166),80,28): hold(Vector2(174,166))
		"buns":
			if near(Vector2(50,111),48,50): hold(PILE[0])
		"onions","pickles": rail(p)
		"go","carry":
			if near(box_mid(),60,66): hold(box_mid())
		"patty":
			if Rect2(PAN,Vector2(98,110)).has_point(p) or near(FORK-Vector2(0,30),24,50):
				drip = 0
				hold(p)
				g.bell(0x44)
		"shut":
			if near(corner()+Vector2(54,30),58,40):
				held = true
				grip = p # where the swipe began
		"serve":
			if near(place-Vector2(0,20),44,34): hold(place)
	if not held and busy<=0:
		quiet += 1.0

func rail(p):
	for i in 4:
		if absf(p.x-tub(i).x)>31 or p.y>44: continue
		var k = TUBS[i]
		if k==("onion" if step=="onions" else "pickle"):
			holding = k
			last = Vector2.INF
			hold(p)
		elif k=="pickle" and order()[3]>0:
			slip(4,OOPS[2])
		elif k=="onion" and order()[2][1]>0:
			g.message(TALK[1])
		else:
			slip(5,OOPS[0])
		return

func on_crown(p,inset=0.0):
	var d = p-corner()-CROWN
	return Vector2(maxf(0,absf(d.x)-19),d.y).length()<=20-inset

func top_done():
	g.ttl = maxf(g.ttl,0)
	to("pickles" if step=="onions" and order()[3]>0 else "go")

func drag():
	match step:
		"lay":
			item = pos
			for i in 6:
				if not i in laid and near(MARKS[i],20,14):
					laid.append(i)
					g.bell(0x34)
					quiet = 0
			if laid.size()==6:
				held = false
				good()
				to("key")
		"lift":
			item = pos
			for i in 6:
				if not i in lifted and near(MARKS[i],20,14):
					lifted.append(i)
					g.bell(0x35)
					quiet = 0
			if lifted.size()==6:
				held = false
				good()
				to("tray")
		"tray":
			follow()
			if out(true):
				to("tip","sauce",1)
		"tip":
			follow()
			tray_at = item
			if item.x>PAN.x-34:
				held = false
				g.bell(0x36)
				g.bell(0x44,10)
				animate(0.5,func():
					tray_at = DRY
					stock = 6
					good()
					to("soak"))
		"soak": soak()
		"in":
			follow()
			pan_y = clampf(PAN.y-item.y,0,122)
			if pan_y>70:
				g.bell(0x6d)
				var from_ = pan_y
				animate(0.35,func():
					pan_y = 122
					good()
					to("toast","toaster",1))
				pan_y = from_
		"toast":
			follow()
			if absf(item.x-SLOT.x)<46 and item.y<44:
				held = false
				into[carrying] = true
				g.bell(0x59)
				if into[0] and into[1]:
					animate(1.8,func():
						toasted = true
						g.bell(0x18)
						good()
						to("out"))
		"out":
			follow()
			place = Vector2(maxf(item.x,160),166)
			if out(true):
				to("buns","table",1)
		"buns":
			follow()
			if near(box_mid(),46,54):
				filled_ = true
				g.bell(105)
				good()
				to("onions" if order()[2][1]>0 else "pickles")
		"onions":
			if on_crown(pos) and pos.distance_to(last)>=8:
				last = pos
				quiet = 0
				if onions.size()>=order()[2][1]:
					held = false
					holding = ""
					slip(4,OOPS[3])
					top_done()
					return
				var k = onions.size()
				var at = pos-corner()-CROWN+Vector2((k*7)%9-4,(k*5)%11-5)
				onions.append(Vector2(clampf(at.x,-28,28),clampf(at.y,-11,11)).round())
				g.bell(101)
		"pickles": item = pos
		"go":
			follow()
			place = Vector2(maxf(item.x,box_mid().x-20),box_mid().y)
			if out(true):
				to("patty","sauce",1)
		"patty":
			item = pos
			if pos.x<118 and drip<DRIPS:
				held = false
				slip(3,OOPS[5])
			elif pos.distance_to(corner()+HEEL)<34:
				meat = true
				stock -= 1
				g.bell(105)
				good()
				to("shut")
		"shut":
			if pos.y-grip.y>24:
				shut = true
				g.bell(0x47)
				good()
				to("carry")
		"carry":
			follow()
			place = Vector2(maxf(item.x,box_mid().x-20),box_mid().y)
			if out(true):
				place = Vector2(190,160)
				to("serve","counter",1)
		"serve":
			follow()
			place = item
			if absf(place.x-TRAY.x)<28 and absf(place.y-TRAY.y)<30:
				g.bell(106)
				serve()

func soak():
	# The fork pushes what is under it into the sauce.
	item = pos
	var at = Vector2i((pos-PAN-IN).round())
	var before = cover
	for y in range(maxi(0,at.y-12),mini(H,at.y+12)):
		for x in range(maxi(0,at.x-13),mini(W,at.x+13)):
			if mask[y*W+x]==0 and Vector2(x-at.x,y-at.y).length()<13 and plain_.get_pixel(x,y).a>0:
				mask[y*W+x] = 1
				cover += 1
				sheet.set_pixel(x,y,saucy.get_pixel(x,y))
	if cover==before: return
	quiet = 0
	if int(before*7.0/whole)!=int(cover*7.0/whole): g.bell(0x44)
	if cover>=whole*ENOUGH:
		sheet = saucy.duplicate()
		held = false
		good()
		to("in")
	show_it()

func let_go():
	match step:
		"tip": tray_at = DRY
		"in": pan_y = 0
		"onions":
			holding = ""
			if onions.size()>=order()[2][0]:
				good()
				top_done()
			elif onions.size()>0:
				g.message(TALK[0])
		"pickles":
			holding = ""
			if on_crown(pos,3):
				var at = (pos-corner()-CROWN).round()
				if pickles.any(func(q): return q.distance_to(at)<17):
					slip(3,OOPS[4])
				else:
					pickles.append(at)
					g.bell(101)
					quiet = 0
					if pickles.size()==order()[3]:
						good()
						top_done()
		"serve": place = Vector2(190,160)

func working(dt):
	if step=="clock":
		left = maxf(0,left-dt*60)
		if left<=0:
			down = false
			cooked = true
			g.bell(0x30)
			g.bell(0x11)
			to("alarm")
		return true
	if step=="patty" and held:
		var before = drip
		drip += dt
		if before<DRIPS and drip>=DRIPS: g.bell(99)
		elif int(before*4)!=int(drip*4) and drip<DRIPS: g.bell(g.noises.DRIP)
	return held and not step in ["lay","lift","soak","onions"]

func help(): return TELL["fast" if step=="clock" else step]

func spots():
	# Where the pickles would go.
	return [Vector2(-24,0),Vector2(0,0),Vector2(24,0)] if order()[3]==3 else [Vector2(-15,0),Vector2(15,0)]

func free_spot():
	for q in spots():
		if not pickles.any(func(w): return w.distance_to(q)<17): return q
	return Vector2.ZERO

func goal():
	var first = fmod(time,3)<1.5
	var f = fmod(time,1.5)/1.5
	match step:
		"lay":
			for i in 6:
				if not i in laid: return DRAWER if first else MARKS[i]
		"key","alarm": return key(2).get_center()
		"fast": return SKIP+Vector2(17,18)
		"lift":
			for i in 6:
				if not i in lifted: return TURNER if first else MARKS[i]
		"tray": return FLAT+Vector2(84,21)
		"tip": return DRY+Vector2(49,56) if first else PAN+Vector2(49,56)
		"soak": return FORK-Vector2(0,8) if first else PAN+Vector2(49+26*sin(f*TAU*2),14+84*f)
		"in": return PAN+Vector2(49,100-60*f)
		"toast": return (BUNS[1] if into[0] else BUNS[0]) if first else SLOT+Vector2(0,8)
		"out": return Vector2(174,166)
		"buns": return Vector2(50,111) if first else box_mid()
		"onions": return tub(0) if first else corner()+CROWN+Vector2(24*sin(f*TAU),6*cos(f*TAU*2))
		"pickles": return tub(1) if first else corner()+CROWN+free_spot()
		"go","carry": return box_mid()
		"patty": return PAN+Vector2(49,60) if first else corner()+HEEL
		"shut": return corner()+Vector2(54,24+50*f)
		"serve": return place-Vector2(0,20) if first else TRAY
	return null

func status():
	match step:
		"lay","toast": return "" if lesson() else g.filled(STOCK,[stock])
		"soak": return g.filled(SAUCE,[mini(100,int(100*cover/(whole*ENOUGH)))])
		"patty": return "" if not held else g.translated(DRIPPING if drip<DRIPS else READY)
	return ""

# --- drawing -------------------------------------------------------------------------------------------------
func mid(name,at,tint=Color.WHITE):
	var t = g.picture(name)
	g.draw_texture(t,(at*2+Vector2(0,384)-t.get_size()/2).round(),tint)

func ground(station,x):
	if station!="table":
		g.draw_texture(g.picture({"grill":"r_mcrib_grill","sauce":"r_mcrib_cabinet","toaster":"r_mcrib_toaster"}[station]),Vector2(x*2,384))
	else:
		g.draw_texture(g.picture("r_mcrib_table"),Vector2(x*2,384))

func props(x):
	g.draw_set_transform(Vector2.ZERO)
	var o = Vector2(roundf(x),0)
	match scene:
		"grill": at_grill(o)
		"sauce": at_sauce(o)
		"toaster": at_toaster(o)
		"table": at_table(o)
		"counter": small_box(place+o)

func at_grill(o):
	for i in 6:
		var at = MARKS[i]+o
		if i in laid and not i in lifted:
			mid("r_mcrib_done" if cooked else "r_mcrib_raw",at)
			if cooked and (int(clock*8)+i)%4==0: # it sizzles
				dot(at.x-18+(i*11+int(clock*8)*7)%36,at.y+11,2,1,Color("ffe8b0"))
		elif step=="lay" or step=="lift" and lifted.size()==0 and not i in laid:
			outline(Rect2(at-Vector2(21,11),Vector2(42,22)))
	if step=="clock" or step=="alarm" and time<0.8: # steam
		for i in 12:
			var f = fmod(clock*0.9+i*0.29,1.0)
			dot(o.x+84+(i*37)%160+4*sin(f*9+i),26-f*22,3,3,Color(1,1,1,0.55*(1-f)))
	if down: pic("r_mcrib_platen_down",o.x+77,24)
	else: pic("r_mcrib_platen_up",o.x+77,0)
	var lit = step!="alarm" or fmod(clock,0.6)<0.4
	var t = int(ceilf(left))
	say("%d:%02d" % [t/60,t%60],Rect2((o.x+78)*2,384+238,90,34),30,Color("6cff5c") if lit else Color("1c4018"),1,"c",true,round_font())
	for i in 3:
		var r = key(i)
		var on = i==2 and (down or step=="alarm" and lit)
		pic("r_mcrib_key_on" if on else "r_mcrib_key",r.position.x+o.x,r.position.y)
		say(KEYS[i],Rect2((r.position.x+o.x)*2+4,384+r.position.y*2+2,68,32),20,INK,1,"c",true)
	var at = FLAT+o
	if step=="tray" and held: at = Vector2(maxf(item.x,FLAT.x-10)+o.x,FLAT.y)
	pic("r_mcrib_tray_flat",at.x,at.y)
	for i in lifted.size(): pic("r_mcrib_done",at.x+14+19*i,at.y+9)
	if step in ["fast","clock"]: pic("r_skip_on" if step=="clock" else "r_skip",o.x+SKIP.x,SKIP.y)
	if step=="lift" and held:
		pic("r_mcrib_spatula",pos.x-15,pos.y-12)
	else:
		pic("r_mcrib_spatula",o.x+TURNER.x-15,TURNER.y-12)
	if step=="lay" and held: pic("r_mcrib_stack",pos.x-25,pos.y-20)

func outline(r):
	# A dashed frame: here goes something.
	for i in range(0,int(r.size.x),6):
		dot(r.position.x+i,r.position.y,3,1,Color("ffe0a0"))
		dot(r.position.x+i,r.end.y,3,1,Color("ffe0a0"))
	for i in range(0,int(r.size.y),6):
		dot(r.position.x,r.position.y+i,1,3,Color("ffe0a0"))
		dot(r.end.x,r.position.y+i,1,3,Color("ffe0a0"))

func at_sauce(o):
	var building = step in ["go","patty","shut","carry"]
	var up = pan_y if not building else 0.0
	if step=="in" and busy>0: up = lerpf(122,pan_y,busy/0.35)
	pic("r_mcrib_pan",PAN.x+o.x,PAN.y-up)
	if building:
		for i in stock-(1 if step=="patty" and held else 0): pic("r_mcrib_sauced",PAN.x+IN.x+o.x,PAN.y+IN.y+STEP*i)
	elif stock>0:
		g.draw_texture_rect(face,Rect2((PAN+IN+o-Vector2(0,up))*2+Vector2(0,384),Vector2(W,H)*2),false)
	# The cabinet's front hides what is in the slot; the shelf itself stays below the pan.
	g.draw_texture_rect_region(g.picture("r_mcrib_cabinet"),Rect2(o.x*2,384,512,52),Rect2(0,0,512,52))
	dot(PAN.x+o.x+29,8,40,9,Color("0c140c"))
	say("MRIB",Rect2((PAN.x+o.x+29)*2,384+14,80,22),18,Color("6cff5c"),1,"c",true)
	if building:
		open_box(NEAR+o if step!="carry" or not held else Vector2(place.x-54+o.x,NEAR.y))
	else:
		var a = tray_at+o
		pic("r_mcrib_tray",a.x,a.y)
		if stock==0:
			var gone = 6*(1-busy/0.5) if step=="tip" and busy>0 else 0.0
			for i in 6:
				if i>=gone: pic("r_mcrib_patty",a.x+IN.x,a.y+IN.y+STEP*i)
				else: pic("r_mcrib_patty",PAN.x+IN.x+o.x,PAN.y+IN.y+STEP*i)
	var tool = FORK+o
	if step=="soak" and held: tool = pos
	if step=="patty" and held:
		var high = pos-Vector2(0,10) # above the pan, with its shadow below
		mid("r_mcrib_sauced",pos+Vector2(3,8),Color(0,0,0,0.45))
		for v in [Vector2(-1,0),Vector2(1,0),Vector2(0,-1),Vector2(0,1)]: mid("r_mcrib_sauced",high+v,Color(9,7,4))
		mid("r_mcrib_sauced",high,Color(1.25,1.2,1.15))
		tool = high+Vector2(6,2)
		for i in 7: # fewer and fewer drops
			var f = fmod(clock*2.2+i*0.31,1.0)
			if i<7*(1-drip/DRIPS): dot(pos.x-34+i*11,pos.y+6+f*30,3,4+i%2,Color("f07840"))
	pic("r_mcrib_fork",tool.x-13,tool.y-66)

func at_toaster(o):
	for i in 2:
		if not into[i] and not toasted and not (step=="toast" and held and carrying==i):
			mid("r_mcrib_crown" if i==0 else "r_mcrib_cut",BUNS[i]+o)
	pic("r_mcrib_toaster_front",104+o.x,0)
	if step=="toast":
		var hot = busy>0
		for i in 2:
			if into[i]: dot(o.x+124+4*i,5 if i==0 else 3,100-8*i,2,Color("e8a850"))
		if hot:
			dot(o.x+116,111,120,9,Color(1,0.45,0.1,0.35+0.25*sin(clock*9)))
			for i in 8:
				var f = fmod(clock*0.8+i*0.37,1.0)
				dot(o.x+124+(i*29)%100,2-f*2,3,2,Color(1,1,1,0.5*(1-f)))
		elif held:
			mid("r_mcrib_crown" if carrying==0 else "r_mcrib_cut",item)
	if toasted and step=="out":
		var dx = place.x-174 if held else 0.0
		for i in 2: mid("r_mcrib_toasted",CHUTE[i]+o+Vector2(dx,0))

func small_box(at): pic("r_mcrib_box_small",roundf(at.x)-38,roundf(at.y)-38)

func open_box(at):
	if shut:
		pic("r_mcrib_box_shut",roundf(at.x),at.y+56)
		return
	pic("r_mcrib_box_open",roundf(at.x),at.y)
	if not filled_: return
	var c = at.round()+CROWN
	mid("r_mcrib_toasted",c)
	mid("r_mcrib_toasted",at.round()+HEEL)
	for i in onions.size(): mid("r_mcrib_onion%d" % (i%3),c+onions[i])
	for p in pickles: mid("r_mcrib_pickle",c+p)
	if meat: mid("r_mcrib_sauced",at.round()+HEEL)

func at_table(o):
	var at = BOX+o
	if step=="go" and held: at.x = place.x-54+o.x
	open_box(at)
	if step=="buns":
		var p = item if held else PILE[0]+o
		mid("r_mcrib_toasted",p+Vector2(0,46))
		mid("r_mcrib_toasted",p)
	if step=="pickles" and (lesson() or quiet>g.HINT_AFTER):
		for q in spots():
			if not pickles.any(func(w): return w.distance_to(q)<17):
				g.draw_arc((at+CROWN+q)*2+Vector2(0,384),17,0,TAU,24,PINK,2)
	if held and holding=="onion":
		for i in 5: mid("r_mcrib_onion%d" % (i%3),pos+Vector2((i*9)%17-8,(i*7)%11-12))
	elif held and holding=="pickle":
		mid("r_mcrib_pickle",pos)

func carried(at): small_box(at+Vector2(0,8))

func ticket():
	var o = order()
	say(o[0],Rect2(290,100,212,36),24)
	g.draw_texture(g.picture("r_mcrib_side"),Vector2(331,134))
	var lo = o[2][0]
	var hi = o[2][1]
	var playing = phase=="work"
	for r in [["r_mcrib_onion1",onions.size() if playing else 0,"%d - %d" % [lo,hi] if hi>0 else "0",lo,hi],["r_mcrib_pickle",pickles.size() if playing else 0,str(o[3]),o[3],o[3]]]:
		var y = 222 if r[0]=="r_mcrib_onion1" else 258
		var t = g.picture(r[0])
		g.draw_texture(t,(Vector2(314,y)-t.get_size()/2).round())
		if r[4]==0: # crossed out
			g.draw_line(Vector2(298,y+14),Vector2(330,y-14),PINK,4)
		say("%d  /  %s" % [r[1],r[2]],Rect2(338,y-17,156,34),22,PINK if r[1]>=r[3] and r[1]<=r[4] else INK,1,"c",true)

# --- test ----------------------------------------------------------------------------------------------------
func px(p): return p*2+Vector2(0,384)

func way_(points,lift=true):
	g.press(px(points[0]))
	for i in range(1,points.size()):
		for k in 5: g.move_pointer(px(points[i-1].lerp(points[i],(k+1)/5.0)))
	if lift: g.release(px(points[-1]))

func wait(s):
	for i in ceili(s*60): g._process(1/60.0)

func rub():
	# With the fork over the whole pan.
	var list = [FORK]
	for i in 7:
		var s = 1 if i%2 else -1
		list.append(PAN+Vector2(49-34*s,12+16*i))
		list.append(PAN+Vector2(49+34*s,12+16*i))
	return list

func sprinkle(many):
	# A stroke that drops about this many onions.
	var list = [tub(0)]
	var c = corner()+CROWN
	for i in many: list.append(c+Vector2(-27+18*(i%4) if (i/4)%2==0 else 27-18*(i%4),-8+4*(i/4)))
	return list

func push_button(i): g.tap(px(key(i).get_center()).x,px(key(i).get_center()).y)

func make(until=""):
	# Plays one order, from where it is to the step named, without a mistake.
	var play = {"lay":func(): way_([DRAWER,MARKS[0],MARKS[1],MARKS[2],MARKS[5],MARKS[4],MARKS[3]]),"key":func(): push_button(2),"fast":func(): g.tap(468,712),
		"clock":func(): wait(3),"alarm":func(): push_button(2),"lift":func(): way_([TURNER,MARKS[3],MARKS[4],MARKS[5],MARKS[2],MARKS[1],MARKS[0]]),
		"tray":func(): way_([Vector2(80,166),Vector2(245,166)]),"tip":func(): way_([DRY+Vector2(49,60),PAN+Vector2(49,60)]); wait(0.6),"soak":func(): way_(rub()),
		"in":func(): way_([PAN+Vector2(49,90),PAN+Vector2(49,5)]); wait(0.4),
		"toast":func(): way_([BUNS[0],SLOT]); way_([BUNS[1],SLOT]); wait(2),"out":func(): way_([Vector2(174,166),Vector2(245,166)]),
		"buns":func(): way_([PILE[0],BOX+CROWN]),
		"onions":func():
			var before = onions.size()
			way_(sprinkle(20),false) # stops in time
			g.release(px(pos))
			assert(onions.size()>before),
		"pickles":func(): way_([tub(1),corner()+CROWN+free_spot()]),
		"go":func(): way_([box_mid(),Vector2(250,box_mid().y)]),"patty":func(): way_([PAN+Vector2(49,50),PAN+Vector2(49,20)],false); wait(1.1); g.move_pointer(px(NEAR+HEEL)); g.release(px(NEAR+HEEL)),
		"shut":func(): way_([NEAR+Vector2(54,20),NEAR+Vector2(54,70)]),"carry":func(): way_([box_mid(),Vector2(250,box_mid().y)]),"serve":func(): way_([place-Vector2(0,20),TRAY-Vector2(0,20)])}
	for i in 40:
		if phase!="work" or step==until: return
		var was = [phase,step,pickles.size()]
		if step=="onions": careful()
		else: play[step].call()
		wait(0.35)
		if was==[phase,step,pickles.size()]:
			print("stuck at ",step," ",now()," cover ",cover," / ",whole," onions ",onions.size())
			return

func careful():
	# Sprinkles until there are enough, and lets go.
	var list = sprinkle(20)+sprinkle(20).slice(1)
	g.press(px(list[0]))
	for i in range(1,list.size()):
		for k in 5:
			g.move_pointer(px(list[i-1].lerp(list[i],(k+1)/5.0)))
			if onions.size()>=order()[2][0]:
				g.release(px(pos))
				return
	g.release(px(pos))

func run(late=false):
	g.go("mcrib")
	wait(0.3)
	for i in cards().size():
		wait(0.3)
		g.tap(423,667)
	for k in ORDERS:
		assert(phase=="ask" and n==k)
		wait(0.5)
		g.tap(256,600)
		assert(phase=="work" and step==("toast" if k==1 else "lay"))
		if late and k==2: wait(5.1)
		make()
		assert(phase=="thanks" and shut and meat and pickles.size()==order()[3] and stock==[5,4,5][k])
		assert(onions.size()>=order()[2][0] and onions.size()<=order()[2][1])
		wait(0.2)
		if phase=="thanks" and time>0.4: g.tap(256,600)
	assert(g.state=="finish")

func start_at(kind_,until,who=1):
	g.go("mcrib")
	g.age = 1
	n = who
	orders[who] = {"kind":kind_}
	phase = "ask"
	advance()
	slide = 0
	make(until)
	slide = 0
	return step==until and g.faults==0

func test():
	g.activity = "mcrib"
	run()
	assert(g.final_score()==100)
	run(true)
	assert(g.final_score()==100-HELP)
	for k in ORDERS_: # every order, with a new batch and from the cabinet
		for who in [1,2]:
			assert(start_at(k,"serve",who))
			make()
			assert(phase=="thanks" and clean and g.faults==0)
	assert(start_at("plain","key",2))
	push_button(0)
	push_button(1) # one mistake, counted once
	assert(g.faults==5 and step=="key" and not down)
	push_button(2)
	assert(down and step=="fast")
	assert(start_at("plain","lay",2))
	way_([DRAWER,MARKS[0],MARKS[1]]) # letting go early is no mistake
	assert(laid.size()==2 and g.faults==0 and step=="lay")
	way_([DRAWER,MARKS[2],MARKS[5],MARKS[4],MARKS[3]])
	assert(step=="key")
	assert(start_at("plain","onions"))
	g.tap(px(tub(1)).x,px(tub(1)).y) # pickles too early
	assert(g.faults==4 and pickles.is_empty())
	g.tap(px(tub(3)).x,px(tub(3)).y) # cheese is not on it
	assert(g.faults==9)
	way_([tub(0),BOX+CROWN]) # too few: only a remark, and they stay
	assert(step=="onions" and onions.size()>0 and onions.size()<8 and g.faults==9)
	way_(sprinkle(20)+sprinkle(20).slice(1)) # too many
	assert(step=="pickles" and onions.size()==12 and g.faults==13)
	way_([tub(1),BOX+CROWN])
	way_([tub(1),BOX+CROWN+Vector2(8,2)]) # on the other one
	assert(pickles.size()==1 and g.faults==16)
	way_([tub(1),Vector2(30,150)]) # beside the box: nothing happens
	assert(pickles.size()==1 and g.faults==16)
	way_([tub(1),BOX+CROWN+Vector2(22,0)])
	assert(pickles.size()==2 and step=="go")
	assert(start_at("no_onion","pickles"))
	g.tap(px(tub(0)).x,px(tub(0)).y)
	assert(g.faults==5 and onions.is_empty())
	assert(start_at("no_pickle","go") and pickles.is_empty())
	assert(start_at("plain","patty"))
	way_([PAN+Vector2(49,50),NEAR+HEEL]) # without letting it drip
	assert(g.faults==3 and not meat and stock==5)
	make("shut")
	assert(meat and stock==4 and g.faults==3)
	assert(start_at("plain","soak",2))
	way_([FORK,PAN+Vector2(49,50)]) # what is covered stays covered
	assert(step=="soak" and cover>0 and g.faults==0)
	way_(rub().slice(1)) # without fetching the fork
	assert(step=="in")
	n = 0 # and the lesson is free
	phase = "ask"
	advance()
	slide = 0
	make("key")
	push_button(0)
	assert(g.faults==0 and step=="key")
	return true
