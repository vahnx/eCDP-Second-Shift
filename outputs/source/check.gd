extends RefCounted
# Self Check: the list of twelve categories, START!, the countdown, ten questions against the clock, FINISH! and Your Score.
# Rules: ecdp-rust (selfcheck.rs) and the supplied game, which shows the icon, "Q1" and the UHC picture its own way.
# Places are DS pixels, 256 x 192 for each screen, as in crew.gd. Pictures: work/b18/assets.py.
const ART = preload("res://check_art.gd").SHEET
const DOWN = 192
const NAMES = ["French Fries","Hashbrowns","Lot & Lobby","Food Safety","Breakfast Stock","Breakfast Meat","Grilled Food","Assembly (Breakfast)","Assembly (Day)","Fried Food","Front Counter","Drive-Thru"]
const ROWS = [38,80,122,164]
const ANSWERS = [38,78,118,158]
const TOP = 8 # the last first row of the list
const STEP = 13.4 # the scroll knob moves this far for one row
const LIMIT = 1872 # frames for one question; the bar loses a pixel every 9
const HURRY = 1680 # from here on a tick every second
const PICTURED = [8,7] # the one question with a picture, the UHC
# Lengths in frames
const LEAD = 20 # START! or Try Again before the countdown
const COUNT = 60
const MARK = 180
const FINISH = 170
const FADE = 16
const SETTLE = 30 # Your Score before its words appear
const CHOOSE = "Select a category to test"
const ABOUT = "Test your knowledge with\na 10-question quiz."
const CHALLENGE = "Challenge the 10-Question Test!"
const GOOD = ["Here we go!","Let's challenge the next stage!"]
const BAD = ["Hmmm, sorry...","Let's study more and then try again!"]
const STARS = [[194,37],[59,21],[26,89],[106,166],[241,133]]
# Sounds of the original
const OK = 9
const SELECT = 2
const BACK = 3
const SCROLL = 5
const WRONG = 7
const RIGHT = 8
const SHOWN = 9
const TICK = 10
const FANFARE = 0x7a
const SORRY = 0xe
var g
var mode = "list" # list, start, lead, count, ask, mark, finish, result
var time = 0.0 # frames in this mode
var clock = 0.0 # frames since the screen opened, for the moving pictures
var white = 0.0 # frames left of the white fade: above FADE it is getting white, below it clears
var after = "" # what follows once the screen is white
var top = 0
var chosen = -1
var cat = 0
var asked = [] # numbers of the questions in the order of this round
var n = 0
var order = [] # the answers as shown; 0 is the right one
var picked = -1 # row of the answer given, -1 when time ran out
var used = 0 # frames the clock had run at the answer
var right = 0
var hand = "" # what the pen holds: knob, up, down, back

func _init(game):
	g = game

func words():
	return NAMES+[CHOOSE,ABOUT,CHALLENGE,"Q%d","Time","Try Again","Finish","Self Check"]+GOOD+BAD

# --- opening and leaving -------------------------------------------------------------------------------------

func open():
	mode = "list"
	top = 0
	chosen = -1
	white = 0.0
	clock = 0.0
	hand = ""

func open_test(which):
	# A row of the Recognition Chart leads straight to START!
	open()
	chosen = which
	cat = which
	top = clampi(which-3,0,TOP)
	enter("start")

func enter(next):
	mode = next
	time = 0.0
	match next:
		"list":
			g.tunes.music(9)
		"start":
			g.tunes.music(-1)
		"lead":
			g.sound.play(0,1,OK)
			deal()
		"count":
			g.sound.play(0,1,TICK)
		"ask":
			g.tunes.music(4)
			g.sound.play(0,1,SHOWN)
			order = [0,1,2,3]
			order.shuffle()
			picked = -1
			used = 0
		"finish":
			g.sound.play(0,1,OK)
		"result":
			g.tunes.music(-1)
			g.sound.play(0,1,FANFARE if right==10 else SORRY)
	g.queue_redraw()

func deal():
	asked = range(10)
	asked.shuffle()
	n = 0
	right = 0

func fade(next):
	if white<=0:
		after = next
		white = 2.0*FADE

func shown(row):
	# The words on an answer row; a question is stored as [question, right answer, three others].
	return g.questions[cat][asked[n]][order[row]+1]

func answer(row):
	used = mini(int(time),LIMIT)
	picked = row
	mode = "mark"
	time = 0.0
	if row>=0 and order[row]==0:
		right += 1
		g.sound.play(0,1,RIGHT)
	else:
		g.sound.play(0,1,WRONG)

func back():
	# Leaves this step; true when Self Check itself is to be left.
	white = 0.0
	if mode=="list":
		return true
	if mode=="result":
		return true
	enter("list" if mode=="start" else "start")
	return false

func process(dt):
	var f = dt*60
	clock += f
	if white>0:
		var before = white
		white = maxf(0.0,white-f)
		if before>FADE and white<=FADE:
			if after=="leave":
				g.go("chart" if g.from_chart else "exercise")
				return
			enter(after)
		if white>FADE:
			return
	var last = time
	time += f
	match mode:
		"lead":
			if time>=LEAD:
				enter("count")
		"count":
			if time>=3*COUNT:
				fade("ask")
			elif int(time/COUNT)>int(last/COUNT):
				g.sound.play(0,1,TICK)
		"ask":
			if time>=LIMIT:
				answer(-1)
			elif time>=HURRY and floorf((time-30)/60)>floorf((last-30)/60):
				g.sound.play(0,1,TICK)
		"mark":
			if time>=MARK:
				n += 1
				if n<asked.size():
					enter("ask")
				else:
					enter("finish")
		"finish":
			if time>=FINISH and white<=0:
				g.crew.best("sec",cat,right*10)
				g.save_records()
				fade("result")

# --- touch ---------------------------------------------------------------------------------------------------

func near(p,x,y,w,h):
	return absf(p.x-x)<w/2.0 and absf(p.y-y)<h/2.0

func ds(p):
	return p/2-Vector2(0,DOWN)

func knob():
	return 45+top*STEP

func scroll(to):
	to = clampi(to,0,TOP)
	if to!=top:
		top = to
		g.sound.play(0,1,SCROLL)

func press(p):
	p = ds(p)
	hand = ""
	if mode in ["list","start"] and near(p,18,174,42,42):
		hand = "back"
	elif mode=="list" and near(p,242,knob(),24,16):
		hand = "knob"
	elif mode=="list" and p.x>=232 and p.y>=0:
		hand = "up" if p.y<96 and top>0 else "down" if p.y>=96 and top<TOP else "end"

func move(p):
	if hand=="knob" and mode=="list":
		scroll(roundi((ds(p).y-45)/STEP))

func release(p):
	p = ds(p)
	var held = hand
	hand = ""
	if white>0 or p.y<0:
		return
	match mode:
		"list":
			if held=="back" and near(p,18,174,42,42):
				g.sound.play(0,1,BACK)
				g.back()
			elif held in ["up","down"]:
				if p.x>=232:
					scroll(top+(-1 if held=="up" else 1))
			elif held=="":
				for r in 4:
					if near(p,130,ROWS[r],180,38):
						if chosen==top+r:
							g.sound.play(0,1,OK)
							cat = chosen
							enter("start")
						else:
							g.sound.play(0,1,SELECT)
							chosen = top+r
		"start":
			if held=="back" and near(p,18,174,42,42):
				g.sound.play(0,1,BACK)
				g.back()
			elif near(p,130,108,160,48):
				enter("lead")
		"ask":
			for r in 4:
				if near(p,132,ANSWERS[r],184,38):
					answer(r)
					return
		"result":
			if time<SETTLE:
				return
			if near(p,132,78,184,36):
				enter("lead")
			elif near(p,132,118,184,36):
				g.sound.play(0,1,OK)
				fade("leave")

# --- drawing -------------------------------------------------------------------------------------------------

func pic(name,x,y,lower=0,t=clock,once=false,tint=Color.WHITE):
	var frames = ART[name]
	var f = frames[0]
	if frames.size()>1:
		var length = 0
		for e in frames:
			length += e[2]
		t = minf(t,length-1) if once else fmod(t,length)
		for e in frames:
			f = e
			t -= e[2]
			if t<0:
				break
	if f[0].size.x>0:
		g.draw_texture_rect_region(g.picture("x_sheet"),Rect2(Vector2(x,y+lower)*2+f[1],f[0].size),f[0],tint)

func text(s,x,y,w,color,lower=0,live=false):
	# One centred line; y is its middle.
	g.crew.text(s,x,y-7,w,"c",color,lower,24,live)

func block(s,y,color,lower=0):
	var lines = g.translated(s).split("\n")
	if g.testing and g.lang!="en" and not g.strings.has(s):
		g.problems[g.lang+" missing: "+s] = true
	for i in lines.size():
		text(lines[i],128,y+13*i-6.5*(lines.size()-1),248,color,lower,true)

func title():
	g.crew.title("Self Check",func(): pic("title",256,192))

func word(key):
	# START! and FINISH!; their origin is (130, 108) of the lower screen
	g.paint(key,Vector2(110,528))

func draw():
	if mode=="result":
		draw_result()
	elif mode in ["ask","mark"]:
		draw_question()
	else:
		draw_menu()
	if white>0:
		var how = (2*FADE-white)/FADE if white>FADE else white/FADE
		g.draw_rect(Rect2(0,0,512,768),Color(1,1,1,how))

func draw_menu():
	g.draw_texture(g.picture("w_top"),Vector2.ZERO)
	if mode=="list":
		for i in STARS.size():
			pic("star%d" % i,STARS[i][0],STARS[i][1])
	var which = chosen if mode=="list" else cat
	if which<0:
		text(CHOOSE,128,96,240,Color.WHITE)
	else:
		pic("icon%d" % which,128,96)
		text(NAMES[which],128,120,240,Color.WHITE)
	title()
	if mode in ["lead","count"]:
		g.draw_rect(Rect2(0,384,512,384),Color.BLACK)
		if mode=="count" and time<3*COUNT:
			var step = int(time/COUNT)
			pic("n%d" % (3-step),128,100,DOWN,time-step*COUNT,true)
		return
	g.draw_texture(g.picture("w_low"),Vector2(0,384))
	if mode=="finish":
		word("stop_word")
		return
	if mode=="start":
		text(CHALLENGE,128,60,248,Color.WHITE,DOWN)
		word("start_word")
	else:
		draw_list()
	g.crew.back_button("back")
	if hand=="back" and g.lang=="en":
		pic("back_on",16,169,DOWN)

func draw_list():
	for r in 4:
		var on = chosen==top+r
		pic("row_on" if on else "row",130,ROWS[r],DOWN)
		text(NAMES[top+r],130,ROWS[r],134 if on else 164,Color("626262"),DOWN)
		if on:
			pic("frame",131,ROWS[r]-1,DOWN)
			pic("pen",211,ROWS[r],DOWN)
	pic("up_on" if hand=="up" else "down_on" if hand=="down" else "bar_top" if top==0 else "bar_end" if top==TOP else "bar",242,102,DOWN)
	pic("knob_on" if hand=="knob" else "knob",242,knob(),DOWN)

func draw_question():
	var q = g.questions[cat][asked[n]]
	var pictured = [cat,asked[n]]==PICTURED
	g.draw_texture(g.picture("x_card"),Vector2.ZERO)
	if g.lang!="en":
		g.draw_rect(Rect2(4,300,74,34),Color.BLACK)
		text("Time",20.5,158,36,Color.WHITE)
	pic("icon%d" % cat,33,38)
	text(g.filled("Q%d",n+1),30,61.5,46,Color("bd2073"),0,true)
	if pictured:
		pic("uhc",176,81)
	var w = 144 if pictured else 354
	var found = g.fit(q[0],w,7,32,24,12 if pictured else 15,g.pixel)
	var x = 118.0
	if g.rtl():
		x += w-g.widest_of(found)
	g.write(found,x,72,w,"l",g.pixel,Color.BLACK)
	# The bar gets shorter from the right.
	var gone = (used if mode=="mark" else mini(int(time),LIMIT))/9
	for i in gone/8:
		pic("gone8",240-8*i,160)
	if gone%8>0:
		pic("gone%d" % (gone%8),248-gone,160)
	g.draw_texture(g.picture("w_low"),Vector2(0,384))
	for r in 4:
		var on = mode=="mark" and picked==r
		pic("row_on" if on else "row",132,ANSWERS[r],DOWN)
		text(shown(r),132,ANSWERS[r],168,Color("de3983") if on else Color("626262"),DOWN,true)
		if on and int(time/16)%2==0:
			pic("right" if order[r]==0 else "wrong",22,ANSWERS[r]+2,DOWN)

func draw_result():
	g.draw_score(right*10,right==10,GOOD if right==10 else BAD,time/60.0,SETTLE/60.0)

# --- the tile on the eCDP Exercise menu ------------------------------------------------------------------------

const TILE = Rect2(138,610,222,144)

func draw_tile():
	g.draw_texture_rect_region(g.picture("exercise"),TILE,TILE,Color("eec6de"))
	g.words_on("exercise",TILE.position,TILE)
	pic("t_frame",121,146,DOWN,g.age*60)
	pic("t_pen",152,157,DOWN,g.age*60)
	block(ABOUT,95,Color.WHITE)
