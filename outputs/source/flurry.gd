extends "res://shift.gd"
# The McFlurry station in Modern: cup, soft serve up to the line, shots of topping, syrup, spoon, blend, hand over.
# From MENU-RESEARCH.md: 2 shots for a small one and 3 for a regular, 6 seconds of blending while the cup moves up and down,
# the hollow plastic spoon that is the mixer itself (1990s), or a metal mixer and a wooden spoon (today). The rest is ours.
const HEAD = [52,108] # the two soft serve heads
const NOZZLE = 57
const REST = 108 # where a cup stands in the machines
const MIXER = Vector2(180,108)
const TIP = 53 # end of the mixer's shaft
const RACK = Vector2(234,108) # the spoon holder
const LINE = 0.8
const LOW = 0.72
const HIGH = 0.9
const SECONDS = 6.0
const TALL = 33 # of the cup, and its width at the top and bottom
const WIDE = 28
const FOOT = 20
const WELLS = {"cookie":Vector2(154,43),"candy":Vector2(195,43),"berry":Vector2(234,43),"honey":Vector2(154,72),"nut":Vector2(195,72),"mint":Vector2(234,72)}
const CONES = {"choc":Vector2(22,60),"caramel":Vector2(66,60),"straw":Vector2(111,60)}
const FLAVOURS = {"cookie":["Cookies","choc"],"candy":["Candy","caramel"],"berry":["Strawberry","straw"],"honey":["Honeycomb","caramel"]}
const TINT = {"cookie":Color("cdbfb6"),"candy":Color("f4e2c4"),"berry":Color("fbc4d0"),"honey":Color("f6dca0")}
const SAUCE = {"choc":Color("4a2410"),"caramel":Color("d88820"),"straw":Color("e83058")}
const BITS = {"cookie":["2a1a16","54382e","f4eee2"],"candy":["e02424","2468d8","28a040","f0b020"],"berry":["d81838","f04058"],"honey":["e8961c","c87010"]}
const STATUS = ["READY","CLEANING"]
const SIZES = ["Small","Regular"]
const CARDS = [["Customer's Expectations","Cold and creamy","The right toppings","Mixed to the bottom"],
	["How to Make It","Fill the cup to the line","Small: 2 shots, regular: 3","Syrup, then blend"],
	["Which McFlurry?","1990s","Today",""]]
const TELL = {"cup":"Take a cup to the machine that is ready","fill":"Press and hold. Let go at the line","go":"Slide the cup to the right","tops":"Tap the topping on the order","syrup":"Now add the syrup",
	"return":"Slide the cup back to the left","mixer":"Put the cup under the mixer","spoon":"Clip the spoon onto the mixer","blend":"Hold the cup and move it up and down","wood":"Give them a wooden spoon",
	"out":"Slide the cup to the counter","serve":"Put it on the tray"}
const OOPS = ["This one is cleaning. Use the other!","A little more","Too full!","Check the order","That is too many","Not enough yet","Keep going"]
const ASK = "One McFlurry, please!"
const BLEND = "Blend   %.1f / 6 s"
var classic = true # the 1990s spoon
var cup = Vector2.ZERO
var head = 0
var level = 0.0
var pouring = false
var shots = 0
var syrup = false
var adding = "" # what is falling into the cup
var mixed = 0.0 # seconds
var stirring = 0.0 # seconds left in which the last movement still counts
var up = 1
var turn_y = 0.0
var clipped = false # the spoon is on the mixer
var spoon = "" # the spoon that stays in the cup

func deal():
	var kinds = FLAVOURS.keys().slice(1)
	kinds.shuffle()
	var broken = 1+randi()%2 # one of the later customers comes while a head is being cleaned
	var list = [{"kind":"cookie","size":1,"broken":-1}]
	for i in 2:
		list.append({"kind":kinds[i],"size":randi()%2,"broken":randi()%2 if broken==i+1 else -1})
	return list

func prepare():
	classic = g.records.get_value("settings","classic_spoon",true)

func title(): return "McFlurry"
func icon(at): g.draw_texture(g.picture("r_icon_flurry"),at)
func cards(): return CARDS
func ask(): return ASK

func words():
	var all = [title(),ASK,THANKS,MEH,HERE,FIRST,ORDER,BLEND]+STATUS+SIZES+TELL.values()+OOPS
	for f in FLAVOURS.values(): all.append(f[0])
	for c in CARDS: all.append_array(c.filter(func(s): return s!=""))
	return all

func begin():
	level = 0
	shots = 0
	syrup = false
	adding = ""
	mixed = 0
	stirring = 0
	pouring = false
	clipped = false
	spoon = ""
	scene = "machine"
	to("cup")

func need(): return 2+now().size
func right_syrup(): return FLAVOURS[now().kind][1]

func card_press(p):
	if page==2 and time>0.25:
		for i in 2:
			if side(i).has_point(p):
				classic = i==0
				g.records.set_value("settings","classic_spoon",classic)
				g.save_records()
				g.sound.play(0,1,2)
				return
	super(p)

func side(i): return Rect2(98+140*i,526,132,130)

func touch(p):
	match step:
		"cup":
			if p.y>134 and p.y<180 and p.x<130:
				held = true
				grip = Vector2(0,14)
				follow()
				g.bell(99)
		"fill":
			if absf(p.x-HEAD[head])<28 and p.y<122:
				held = true
				pouring = true
				g.bell(104)
		"go","return","mixer","out","serve":
			if take(cup,40,48,8):
				quiet = 0
		"tops": top(p)
		"spoon","wood":
			if absf(p.x-RACK.x)<22 and p.y>40 and p.y<122:
				held = true
				grip = Vector2.ZERO
				follow()
				g.bell(99)
		"blend":
			if take(cup,44,52,8):
				turn_y = p.y
				quiet = 0

func top(p):
	for k in WELLS:
		if absf(p.x-WELLS[k].x)<19 and absf(p.y-WELLS[k].y)<14:
			if k!=now().kind:
				slip(5,OOPS[3])
			elif shots>=need():
				slip(4,OOPS[4])
			else:
				adding = k
				g.bell(101)
				animate(0.55,func():
					shots += 1
					adding = "")
			return
	for k in CONES:
		if absf(p.x-CONES[k].x)<21 and absf(p.y-CONES[k].y)<30:
			if k!=right_syrup():
				slip(5,OOPS[3])
			elif shots<need():
				slip(4,OOPS[5])
			else:
				adding = k
				g.bell(0x44)
				animate(1.0,func():
					syrup = true
					adding = ""
					good()
					to("return"))
			return
	quiet += 1.0

func drag():
	match step:
		"cup":
			follow()
			for i in 2:
				if absf(item.x-HEAD[i])<18 and item.y>66 and item.y<124:
					if now().broken==i:
						held = false
						slip(4,OOPS[0])
						return
					head = i
					cup = Vector2(HEAD[i],REST)
					g.bell(105)
					good()
					to("fill")
					return
		"go","out":
			follow(REST if scene=="machine" else 150)
			cup = item
			if out(true):
				if step=="go":
					cup = Vector2(100,150)
					to("tops","tops",1)
				else:
					cup = Vector2(200,150)
					to("serve","counter",1)
		"return":
			follow(150)
			cup = item
			if out(false):
				cup = Vector2(HEAD[head],REST)
				to("mixer","machine",-1)
		"mixer":
			follow(REST+4)
			cup = item
			if absf(cup.x-MIXER.x)<16:
				cup = MIXER
				g.bell(105)
				good()
				to("spoon")
		"spoon":
			follow()
			if absf(pos.x-MIXER.x)<16 and pos.y<90:
				clipped = true
				g.bell(0x6b)
				good()
				to("blend")
		"blend":
			var before = cup.y
			cup.y = clampf(pos.y+grip.y,REST-20,REST)
			if absf(pos.y-turn_y)>7 and (pos.y-turn_y)*up>0: # a stroke the other way
				up = -up
				turn_y = pos.y
				stirring = 0.7
				g.bell(0x58 if up>0 else 0x59)
			elif (pos.y-turn_y)*up<0:
				turn_y = pos.y
			if cup.y!=before:
				quiet = 0
		"wood":
			follow()
			if absf(pos.x-cup.x)<20 and pos.y>30 and pos.y<REST:
				spoon = "wood"
				good()
				to("out")
		"serve":
			follow()
			cup = item
			if absf(cup.x-TRAY.x)<24 and absf(cup.y-TRAY.y)<26:
				g.bell(106)
				serve()

func let_go():
	match step:
		"fill":
			pouring = false
			g.hush()
			if level<LOW:
				g.message(OOPS[1])
			elif level<=HIGH:
				good()
				to("go")
			else:
				spill()
		"go","mixer":
			cup = Vector2(HEAD[head],REST)
		"out":
			cup = MIXER
		"return":
			cup = Vector2(100,150)
		"serve":
			cup = Vector2(200,150)
		"blend":
			cup = MIXER
			slip(3,OOPS[6])

func spill():
	held = false
	pouring = false
	g.hush()
	slip(4,OOPS[2])
	level = LINE # the trainer wipes off the rest
	to("go")

func working(dt):
	if step=="fill" and pouring and held:
		level += dt/2.6
		if level>1.04:
			spill()
		return true
	if step=="blend" and held:
		stirring -= dt
		if stirring>0:
			mixed += dt
			if mixed>=SECONDS:
				cup = MIXER
				good()
				if classic: # the spoon lets go of the mixer and stays in the cup
					clipped = false
					spoon = "plastic"
				to("out" if classic else "wood")
			return true
	return held and step!="blend"

func help():
	return TELL["syrup" if step=="tops" and shots>=need() else step]

func goal():
	match step:
		"cup": return Vector2(26,152) if fmod(time,3)<1.5 else Vector2(HEAD[1 if now().broken==0 else 0],94)
		"fill": return Vector2(HEAD[head],44)
		"tops": return WELLS[now().kind] if shots<need() else CONES[right_syrup()]
		"spoon": return RACK-Vector2(0,30) if fmod(time,3)<1.5 else Vector2(MIXER.x,56)
		"wood": return RACK-Vector2(0,30) if fmod(time,3)<1.5 else cup-Vector2(0,20)
		"mixer": return cup-Vector2(0,16) if fmod(time,3)<1.5 else MIXER-Vector2(0,20)
		"serve": return cup-Vector2(0,16) if fmod(time,3)<1.5 else TRAY
	return cup-Vector2(0,16)

func status():
	if step=="blend":
		return g.filled(BLEND,[mixed])
	return ""

# --- drawing -------------------------------------------------------------------------------------------------
func ground(station,x):
	g.draw_texture(g.picture("r_machine" if station=="machine" else "r_tops"),Vector2(x*2,384))
	if station!="machine":
		return
	for i in 2:
		var cleaning = now().broken==i
		var blink = not cleaning or fmod(clock,1.0)<0.6
		say(STATUS[int(cleaning)],Rect2((x+HEAD[i]-19)*2,402,76,26),14,(Color("ff6a6a") if cleaning else Color("7dff9a")) if blink else Color("5a2a34"))
	var kind_ = "wood" if step in ["wood","out","serve"] and not classic else "plastic" if classic else "metal"
	for i in 3:
		if i==1 and held and step in ["spoon","wood"]:
			continue
		pic("r_spoon_"+kind_,x+222+7*i,64+2*(i%2))

func inner(row): # half the width of the cup, `row` pixels above its foot
	return FOOT/2.0-1+(WIDE-FOOT)/2.0*row/TALL

func cup_at(at):
	var x = roundf(at.x)
	var y = roundf(at.y)
	var stir = clampf(mixed/SECONDS,0,1)
	var kind_ = now().kind
	var tall = int(minf(level,1.0)*(TALL-1))
	dot(x-WIDE/2,y-TALL,WIDE,2,Color("9fb4c4"))
	for row in TALL:
		var half = roundf(inner(row))
		dot(x-half,y-1-row,half*2,1,Color("dfeaf2",0.75))
	if spoon!="": # behind the ice cream
		pic("r_spoon_"+spoon,x-3,y-TALL-24)
	var cream = Color("fffdf6").lerp(TINT[kind_],stir)
	for row in range(1,tall):
		var half = roundf(inner(row))-1
		dot(x-half,y-1-row,half*2,1,cream)
		dot(x+half-3,y-1-row,3,1,cream.darkened(0.08))
	if tall>8: # the swirl on top
		for i in 6:
			var half = [11,10,8,6,4,2][i]
			dot(x-half,y-1-tall-i,half*2,1,cream if i%3!=2 else cream.darkened(0.1))
	var noise = RandomNumberGenerator.new()
	noise.seed = 7+n
	var many = shots*12
	for i in many: # first on top, then all through it
		var row = lerpf(tall+noise.randf_range(-1,4),noise.randf_range(2,tall+3),smoothstep(0,1,clampf(stir*1.6-noise.randf()*0.6,0,1)))
		var half = inner(row)-3 if row<tall else 9-(row-tall)*1.5
		dot(x+noise.randf_range(-half,half-1),y-1-row,2,2 if i%2 else 1,Color(BITS[kind_][i%BITS[kind_].size()]))
	if syrup or adding==right_syrup():
		var part = 1.0 if syrup else 1-busy
		var c = Color(SAUCE[right_syrup()],1-0.75*stir)
		for i in int(22*part):
			dot(x-10+(i*7)%20,y-1-tall-3+int(3*sin(i*1.3)),3,1,c)
		for i in 4:
			dot(x-9+6*i,y-tall+1,1,int((3+i%2*4)*part*(1+stir)),c)
	for row in TALL: # the sides of the cup
		var half = roundf(inner(row))+1
		dot(x-half,y-1-row,1,1,Color.BLACK)
		dot(x+half-1,y-1-row,1,1,Color.BLACK)
	dot(x-FOOT/2,y-1,FOOT,1,Color.BLACK)
	for i in 3:
		var half = roundf(inner(7+i))
		dot(x-half,y-10+i,half*2,1,Color("e02020") if i<2 else Color("ffcb48"))
	dot(x-9,y-28,1,16,Color(1,1,1,0.8))
	dot(x-WIDE/2-1,y-TALL-1,WIDE+2,1,Color.BLACK)

func props(_x):
	var cream = Color("fffdf6")
	match step:
		"cup":
			if held:
				cup_at(item)
		"fill":
			if pouring:
				var top = REST-2-minf(level,1)*(TALL-1)
				dot(HEAD[head]-3,NOZZLE,6,top-NOZZLE,Color.BLACK)
				for y in range(NOZZLE,int(top)+1):
					dot(HEAD[head]-2+roundf(sin(y*0.5-clock*14)),y,4,1,cream if (y+int(clock*30))%5 else cream.darkened(0.12))
			cup_at(cup)
			var y = REST-1-LINE*(TALL-1)
			for i in 6: # the line to fill to
				dot(HEAD[head]-26+i*4 if i<3 else HEAD[head]+4+i*4,y,3,2,PINK)
		"tops":
			cup_at(cup)
			if adding in WELLS:
				var f = 1-busy/0.55
				pic("r_scoop_"+adding,cup.x-13,cup.y-68+4*sin(f*PI))
				for i in 7:
					dot(cup.x-8+(i*5)%16,cup.y-52+minf(24,f*42+(i%3)*4),2,2,Color(BITS[adding][i%BITS[adding].size()]))
			elif adding!="":
				var sway = roundf(7*sin(clock*12))
				pic("r_syrup_"+adding,cup.x-17+sway,cup.y-90)
				dot(cup.x-1+sway,cup.y-46,2,10,SAUCE[adding])
		"blend":
			stick("plastic" if classic else "metal",Vector2(MIXER.x,TIP),true)
			cup_at(cup)
		"spoon","wood":
			if clipped:
				stick("metal",Vector2(MIXER.x,TIP),false)
			cup_at(cup)
			if held:
				stick("wood" if step=="wood" else "plastic" if classic else "metal",item-Vector2(0,4),false)
		"out","serve":
			if clipped and scene=="machine":
				stick("metal",Vector2(MIXER.x,TIP),false)
			cup_at(cup)
		_:
			cup_at(cup)

func stick(which,at,spins):
	var t = g.picture("r_spoon_"+which)
	var w = 12.0
	if spins and held and stirring>0: # turning: it looks narrower and wider
		w = [12.0,7.0,3.0,7.0][int(clock*24)%4]
	g.draw_texture_rect(t,Rect2(roundf(at.x-w/2)*2,384+roundf(at.y)*2,w*2,t.get_height()),false)

func carried(at): cup_at(at+Vector2(0,4))

func swatch(name,at,k):
	# A piece of the topping table as a small picture.
	var from = WELLS.get(name,CONES.get(name))
	var r = Rect2(from-Vector2(13,7),Vector2(26,14)) if name in WELLS else Rect2(from-Vector2(13,18),Vector2(26,36))
	g.draw_rect(Rect2(at-Vector2(2,2),r.size*k+Vector2(4,4)),Color.BLACK)
	g.draw_texture_rect_region(g.picture("r_tops"),Rect2(at,r.size*k),Rect2(r.position*2,r.size*2))

func ticket():
	var o = now()
	say(FLAVOURS[o.kind][0],Rect2(290,100,212,36),24)
	say(SIZES[o.size],Rect2(290,132,212,30),20,PINK)
	swatch(o.kind,Vector2(306,184),2.0)
	say("× ?" if not lesson() and quiet<=g.HINT_AFTER else "× %d" % need(),Rect2(362,182,50,32),24,INK,1,"c",true)
	swatch(right_syrup(),Vector2(434,172),1.6)
	for i in need() if lesson() else shots: # shots so far
		g.draw_circle(Vector2(314+18*i,238),6,PINK if i<shots else Color("d8d8de"))
	if syrup:
		g.draw_circle(Vector2(455,246),6,PINK)

func draw_page():
	if page<2:
		super()
		return
	g.draw_rect(Rect2(132,524,50,120),Color("fbfbfb")) # no check marks here
	for i in 2:
		var b = side(i)
		var on = classic==(i==0)
		g.box(b.position.x,b.position.y,b.size.x,b.size.y,PINK if on else Color("cdcdcd"))
		g.box(b.position.x+4,b.position.y+4,b.size.x-8,b.size.y-8,Color("ffe4f0") if on else Color.WHITE)
		say(CARDS[2][i+1],Rect2(b.position+Vector2(6,4),Vector2(b.size.x-12,34)),22,PINK if on else INK)
		var at = (b.position-Vector2(0,384))/2+Vector2(27,19)
		if i==0:
			pic("r_spoon_plastic",at.x,at.y-1)
		else:
			pic("r_spoon_metal",at.x-9,at.y-1)
			pic("r_spoon_wood",at.x+9,at.y-1)

# --- test ----------------------------------------------------------------------------------------------------
func run(late=false):
	# Plays all three customers without a mistake; late waits for help once with every step of the last one.
	var stroke = func(a,b):
		g.press(a*2+Vector2(0,384))
		for i in 8: g.move_pointer(a.lerp(b,(i+1)/8.0)*2+Vector2(0,384))
		g.release(b*2+Vector2(0,384))
	var wait = func(s):
		for i in ceili(s*60): g._process(1/60.0)
	g.go("flurry")
	wait.call(0.3)
	for i in cards().size():
		wait.call(0.3)
		g.tap(423,667)
	for k in ORDERS:
		assert(phase=="ask" and n==k)
		wait.call(0.5)
		g.tap(256,600)
		assert(phase=="work" and step=="cup")
		if late and k==2: wait.call(5.1)
		stroke.call(Vector2(26,152),Vector2(HEAD[1 if now().broken==0 else 0],94))
		assert(step=="fill")
		g.press(Vector2(HEAD[head]*2,480))
		wait.call(2.1)
		g.release(Vector2(HEAD[head]*2,480))
		assert(step=="go")
		stroke.call(cup-Vector2(0,10),Vector2(240,100))
		assert(step=="tops")
		wait.call(0.4)
		for i in need():
			var p = WELLS[now().kind]
			g.tap(p.x*2,p.y*2+384)
			wait.call(0.6)
		assert(shots==need())
		var q = CONES[right_syrup()]
		g.tap(q.x*2,q.y*2+384)
		wait.call(1.1)
		assert(step=="return")
		stroke.call(cup-Vector2(0,10),Vector2(15,140))
		wait.call(0.4)
		stroke.call(cup-Vector2(0,10),MIXER-Vector2(0,10))
		assert(step=="spoon")
		stroke.call(Vector2(234,80),Vector2(182,60))
		assert(step=="blend")
		g.press(Vector2(360,570))
		for i in 60:
			g.move_pointer(Vector2(360,540 if i%2 else 570))
			wait.call(0.15)
			if step!="blend": break
		g.release(Vector2(360,570))
		if not classic:
			assert(step=="wood")
			stroke.call(Vector2(234,80),Vector2(180,90))
		assert(step=="out" and spoon==("plastic" if classic else "wood"))
		stroke.call(cup-Vector2(0,10),Vector2(240,100))
		wait.call(0.4)
		stroke.call(cup-Vector2(0,10),TRAY-Vector2(0,10))
		assert(phase=="thanks")
		wait.call(0.5)
		g.tap(256,600)
	assert(g.state=="finish")

func test():
	g.activity = "flurry"
	for old_way in [true,false]:
		g.records.set_value("settings","classic_spoon",old_way)
		run()
		assert(g.final_score()==100 and classic==old_way)
	run(true)
	assert(g.final_score()==100-HELP)
	g.records.erase_section_key("settings","classic_spoon")
	# Mistakes: free in the lesson, and counted once for each step after it.
	g.go("flurry")
	phase = "ask"
	advance()
	slide = 0
	step = "tops"
	touch(WELLS.mint)
	assert(g.faults==0)
	n = 1
	begin()
	step = "tops"
	touch(WELLS.mint)
	touch(WELLS.mint)
	assert(g.faults==5 and shots==0 and not clean)
	touch(CONES[right_syrup()]) # the syrup before all the shots
	assert(g.faults==9 and not syrup)
	begin()
	now().broken = 0
	g.age = 1
	g.press(Vector2(52,690))
	g.move_pointer(Vector2(104,570))
	assert(step=="cup" and g.faults==13)
	g.release(Vector2(104,570))
	now().broken = -1
	head = 0 # the run before may have ended at the other one
	to("fill")
	g.press(Vector2(104,480))
	for i in 180: g._process(1/60.0)
	assert(step=="go" and level==LINE and g.faults==17)
	g.release(Vector2(104,480))
	return true
