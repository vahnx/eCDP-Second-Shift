extends RefCounted
# A short shift in Modern: three customers, one after the other. The first order is a lesson, where the trainer explains
# every step and mistakes are free. The other two are played from the order alone, with help after five idle seconds.
# flurry.gd, shaker.gd and pizza.gd hold what is made. Places are in pixels of the DS's lower screen (256 x 192) unless they say px.
# Our own design (facts in MENU-RESEARCH.md), so points are ours too: start at 100, every mistake takes some away.
const ORDERS = 3
const HELP = 2 # what help costs, once for each step
const SLIDE = 0.28 # seconds to move to the next station
const INK = Color("282828")
const PINK = Color("db2079")
const ORDER = "Order %d / 3"
const FIRST = "The first order is a lesson.\nMistakes are free!"
const THANKS = "Thank you! That looks great."
const MEH = "Thanks... close enough."
const HERE = "Here you are. Enjoy!"
const TRAY = Vector2(74,128)
var g
var kind = ""
var phase = "card" # card, ask, work, thanks
var page = 0
var n = 0 # which customer
var orders = []
var step = ""
var scene = ""
var from_scene = ""
var way = 1 # the station scrolls in from the right (1) or left (-1)
var slide = 0.0
var time = 0.0 # since the step began
var quiet = 0.0
var helped = false
var charged = {} # mistakes that were counted in this step already
var clean = true # no mistake for this customer
var busy = 0.0 # an animation runs; done is called after it
var done = Callable()
var held = false
var pos = Vector2.ZERO
var old = Vector2.ZERO
var item = Vector2.ZERO # what is being carried, by the middle of its lower edge
var grip = Vector2.ZERO
var clock = 0.0

func _init(game): g = game
func ds(p): return Vector2(p.x/2,(p.y-384)/2)
func lesson(): return n==0
func now(): return orders[n]

func start():
	g.points = 100
	phase = "card"
	page = 0
	n = 0
	busy = 0
	slide = 0
	held = false
	orders = deal()
	prepare()

func to(next,station="",side=1):
	step = next
	time = 0
	quiet = 0
	helped = false
	charged = {}
	held = false
	if station!="" and station!=scene:
		from_scene = scene
		scene = station
		way = side
		slide = SLIDE

func good():
	g.bell(g.noises.OK)

func slip(cost,words):
	# A mistake: say what is wrong, and count it once in each step.
	g.sound.play(0,1,3)
	g.message(words)
	quiet = 0
	if not lesson() and not charged.has(words):
		charged[words] = true
		clean = false
		g.fault(cost)

func animate(seconds,then):
	busy = seconds
	done = then
	held = false

func serve():
	good()
	phase = "thanks"
	time = 0
	held = false

func advance():
	if phase=="card":
		if page<cards().size()-1:
			page += 1
		else:
			phase = "ask"
		time = 0
	elif phase=="ask":
		phase = "work"
		clean = true
		g.ttl = 0
		begin()
	elif phase=="thanks":
		if n==ORDERS-1:
			g.go("finish")
			return
		n += 1
		phase = "ask"
		time = 0
		scene = ""

func right_key():
	if phase in ["ask","thanks"] and time>0.4:
		advance()

func process(dt):
	clock += dt
	time += dt
	if slide>0:
		slide = maxf(0,slide-dt)
	if phase=="ask" and time>5 or phase=="thanks" and time>2.6:
		advance()
		return
	if phase!="work":
		return
	if busy>0:
		busy -= dt
		if busy<=0:
			busy = 0
			var f = done
			done = Callable()
			quiet = 0
			f.call()
		return
	quiet = 0.0 if working(dt) else quiet+dt
	if quiet>g.HINT_AFTER and not helped:
		helped = true
		if not lesson():
			clean = false
			g.fault(HELP)

func press(p):
	pos = ds(p)
	old = pos
	if g.age<0.2 or p.x<85 and g.on_back(p.y):
		return
	if phase=="card":
		card_press(p)
	elif phase=="ask" or phase=="thanks":
		if time>0.4:
			g.sound.play(0,1,1)
			advance()
	elif busy<=0 and slide<=0:
		touch(pos)

func card_press(p):
	if time>0.25 and Rect2(384,626,80,80).has_point(p):
		g.sound.play(0,1,1)
		advance()

func move(p):
	old = pos
	pos = ds(p)
	if phase!="work" or busy>0 or slide>0 or not held:
		return
	# Look along the way too, so that a quick stroke does not jump over a small goal.
	var a = old
	var b = pos
	var parts = maxi(1,int(a.distance_to(b)/6))
	for i in parts:
		old = a.lerp(b,i/float(parts))
		pos = a.lerp(b,(i+1.0)/parts)
		drag()
		if not held:
			break
	old = b
	pos = b

func release(p):
	if phase=="work" and busy<=0 and held:
		move(p)
		if held:
			held = false
			let_go()
	held = false

func take(at,w,h,feet=0.0):
	# Picks up something that stands at `at`, if the finger is on it.
	if absf(pos.x-at.x)>w/2.0 or pos.y>at.y+feet or pos.y<at.y-h:
		quiet += 1.0
		return false
	held = true
	grip = at-pos
	item = at
	return true

func follow(low=300.0):
	item = Vector2(pos.x+grip.x,minf(pos.y+grip.y,low))

func out(right):
	return pos.x>234 if right else pos.x<22

# --- what the activities fill in --------------------------------------------------------------------------
func deal(): return []
func prepare(): pass
func cards(): return []
func ask(): return ""
func begin(): pass
func touch(_p): pass
func drag(): pass
func let_go(): pass
func working(_dt): return false # true while the player is busy without moving on
func help(): return ""
func goal(): return null
func ground(_station,_x): pass
func props(_x): pass
func ticket(): pass
func status(): return ""
func carried(_at): pass # what is handed to the customer

# --- drawing -------------------------------------------------------------------------------------------------
func pic(name,x,y,tint=Color.WHITE,scale=1.0):
	# From its upper left corner, in the lower screen.
	var t = g.picture(name)
	g.draw_texture_rect(t,Rect2(x*2,384+y*2,t.get_width()*scale,t.get_height()*scale),false,tint)

func plain(name):
	# The version of a picture that has no words on it.
	if not g.tex.has("3d/"+name):
		g.tex["3d/"+name] = load("res://blank/"+name+".png")
	return g.tex["3d/"+name]

func dot(x,y,w,h,color):
	g.draw_rect(Rect2(roundf(x)*2,384+roundf(y)*2,w*2,h*2),color)

func round_font():
	if not g.loaded_fonts.has("round"):
		g.loaded_fonts["round"] = load("res://fonts/round.ttf")
	return g.loaded_fonts["round"] if g.lang in g.drawn else g.rounded

func say(s,box,size=22,color=INK,rows=1,align="c",live=false,f=null):
	# Text wrapped into a box in px, in any language.
	if g.testing and s!="" and not live and g.lang!="en" and not g.strings.has(s) and not g.draft(s):
		g.problems[g.lang+" missing: "+s] = true
	if f==null:
		f = g.pixel
	var found = g.fit((s if live else g.translated(s)).replace("\n"," " if not g.lang in ["zh","zh-TW","ja"] else ""),box.size.x,rows,box.size.y/rows,size,12,f)
	var y = box.position.y+box.size.y/2-(found.lines.size()-1)*found.gap/2+found.size*0.36
	g.write(found,box.position.x,y,box.size.x,align,f,color)

func trainer(words,header,live=false):
	g.draw_texture_rect_region(plain("k_card0"),Rect2(0,0,512,384),Rect2(0,0,512,384))
	g.draw_rect(Rect2(284,97,222,186),Color("fbfbfb"))
	say(words,Rect2(16,30,240,68),22,Color.BLACK,3)
	say(header,Rect2(290,38,212,54),26,PINK,1,"c",live,round_font())

func bar(s,live=false):
	say(s,Rect2(16,320,480,38),23,Color("ff92fb"),1,"c",live)

func draw():
	if phase=="card":
		draw_card()
	elif phase=="ask" or phase=="thanks":
		draw_talk()
	else:
		draw_work()

func draw_card():
	g.draw_texture(plain("k_card0"),Vector2.ZERO)
	g.draw_rect(Rect2(284,97,222,186),Color("fbfbfb"))
	say(FIRST,Rect2(16,30,240,68),22,Color.BLACK,3)
	say(title(),Rect2(290,38,212,54),26,PINK,1,"c",false,round_font())
	icon(Vector2(347,142))
	say("Tap the check box to proceed.",Rect2(16,320,480,38),23,Color("ffa4cb"))
	say("Back",Rect2(11,733,56,26),20,Color("717171"))
	say(cards()[page][0],Rect2(166,474,280,42),24,Color.BLACK,1,"l")
	draw_page()
	if time>3:
		g.pulse(Vector2(423,667))

func draw_page():
	for i in 3:
		say(cards()[page][i+1],Rect2(170,522+40*i,276 if i<2 else 216,36),22,Color.BLACK,1,"l")

func title(): return ""
func icon(_at): pass

func draw_talk():
	var man = n%2==1
	g.draw_texture(g.picture("v_talk"),Vector2.ZERO)
	if man:
		g.counters.put("man")
	g.counters.shaded("You",154,12,88)
	g.counters.shaded("Customer",154,410,98)
	var mine = phase=="thanks" and time<1.0
	g.counters.put("left" if mine else "right")
	say(ask() if phase=="ask" else HERE if mine else THANKS if clean else MEH,Rect2(20 if mine else 184,26,318,72),22,Color.BLACK,2)
	bar(order_name(),true)
	g.draw_texture(g.picture("v_counter_b" if man else "v_counter_a"),Vector2(0,384))
	if phase=="thanks":
		carried(TRAY-Vector2(0,6*smoothstep(1.2,1.8,time)))

func order_name(): return g.filled(ORDER,[n+1])

func draw_work():
	if slide>0:
		var x = 256*(slide/SLIDE)*way
		room(from_scene,x-256*way)
		room(scene,x)
		g.draw_set_transform(Vector2(roundf(x)*2,0))
		props(x)
		g.draw_set_transform(Vector2.ZERO)
	else:
		room(scene,0)
		props(0)
	var show_help = lesson() or quiet>g.HINT_AFTER
	trainer(g.note if g.ttl>0 else help() if show_help else ask(),order_name(),true)
	ticket()
	var s = status()
	if s!="":
		bar(s,true)
	if show_help and busy<=0 and slide<=0 and not held and goal()!=null:
		var at = goal()*2+Vector2(0,384)
		g.pulse(at.clamp(Vector2(30,414),Vector2(482,738)))

func room(station,x):
	if station=="":
		return
	if station=="counter":
		g.draw_texture(g.picture("v_counter_b" if n%2==1 else "v_counter_a"),Vector2(roundf(x)*2,384))
	else:
		ground(station,roundf(x))
