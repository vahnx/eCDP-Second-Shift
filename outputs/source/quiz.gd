extends "res://ui.gd"
# Challenge the McDonald's: two courses of 50 questions, ten to a round.
# Rules, sounds and wording: overlay 4 of the supplied game; steps: ecdp-rust (challenge.rs); times and places were
# measured frame by frame on the supplied game (work/b22). Times are in 1/60 s.
const SELECT = 116
const START = 114
const TICK = 117
const GO = 11
const RIGHT = 119
const WRONG = 120
const NEXT = 118
const LAST = 110
const HURRY = 111
const FINISH = 112
const SCORE = 12
const BACK = 3
const LIMIT = 1280.0
const STEP = 64.0 # one number of the countdown
const SIGN = 19.0 # O or X
const BLINK = 20.0 # the right answer, shown 8 and hidden 12, three times
const LETTER = 10/3.0
const FADE = 6.0
const WHITE = 24.0
const SHADE = Color(0,0,0,0.74)
const BARS = [53,103,153]
const TITLE = "Challenge the McDonald's"
const CHOOSE = "Please choose a quiz course."
const ABOUT = ["McDonald's Trivia\nAim for 100 points!","Food Safety Quiz\nHow many can you get right?"]
const TAKE = "Take a 10-Question Quiz!"
# By course, then 40 points or less, less than 80, less than 100, and 100.
const COMMENTS = [["Hmmm, sorry. Let's drink\na McShake and try again.","Tsk-tsk... Let's eat some\nfrench fries and try again.","So close!\nEat a double cheeseburger\nand power up!","You did it!\nLet's celebrate your 100pts\nwith a Big Mac!"],
	["Holy cow! Let's refresh\nourselves with a cold soda.","Not there yet... Let's eat\nan apple pie and try again!","So close!\nEat some chicken McNuggets\nand get revenge next time!","Perfect!\nToday let's celebrate with\na quarter-pounder & cheese!"]]
# Buttons: middle and size.
const SPOTS = {"choose":{"beginner":[71,91,100,104],"advance":[186,91,100,104],"back":[19,172,34,34]},"dialog":{"start":[83,123,56,32],"quit":[184,124,34,34]},
	"ask":{"0":[126,53,196,30],"1":[126,103,196,30],"2":[126,153,196,30]},"result":{"retry":[130,92,100,90],"back":[19,172,34,34]}}
const DOOR = Rect2(10,12,38,40) # on the upper screen
var mode = "choose"
var course = 0
var round_ = [] # question, picture, answers in the order shown, place of the right one
var marks = []
var picked = -1
var hand = ""
var t = 0.0 # since this mode began
var slide = 0.0 # since the course screen opened
var blink = 0.0 # since the line above changed
var veil = 0.0 # white between two screens: 0 none, up to FADE going, then WHITE, then coming back
var goal = ""
var pixels = null

func _init(game):
	super(game,"quiz_sheet",preload("res://quiz_art.gd"))

func words():
	var out = [TITLE,CHOOSE,TAKE,"Beginner\nCourse","Advance\nCourse","Start","Retry","Back","Time","Score"]+ABOUT
	return out+COMMENTS[0]+COMMENTS[1]

func play(n):
	g.sound.play(0,1,n)

func enter():
	veil = FADE+WHITE
	goal = ""
	begin("choose")

func leave(to):
	# Through white to the next screen.
	if veil==0:
		veil = 0.001
		goal = to

func begin(to):
	mode = to
	t = 0.0
	hand = ""
	if to=="choose":
		slide = 0.0
		blink = 0.0
		g.tunes.music(5)
	elif to=="count":
		play(TICK)
		g.tunes.music(6)
		deal()
	elif to=="start":
		play(GO)
	elif to=="finish":
		play(FINISH)
	elif to=="result":
		g.tunes.music(8)

func deal():
	var order = range(50)
	order.shuffle()
	round_.clear()
	marks.clear()
	picked = -1
	for i in 10:
		var q = g.quizzes[course][order[i]]
		var a = [q[2],q[3],q[4]]
		a.shuffle()
		round_.append([q[0],int(q[1]),a,a.find(q[2])])

func now():
	return round_[mini(marks.size(),9)]

func score():
	return marks.count(true)*10

func answer(i):
	picked = i
	var good = i==now()[3]
	play(RIGHT if good else WRONG)
	mode = "sign"
	clock = t # the time bar stands still
	t = 0.0

func process(dt):
	dt *= 60
	slide += dt
	blink += dt
	if veil>0:
		var was = veil
		veil += dt
		if was<FADE+WHITE and veil>=FADE+WHITE and goal!="":
			begin(goal)
			slide = 0.0
			veil = FADE+WHITE
		if veil>=2*FADE+WHITE:
			veil = 0.0
			slide = 0.0 if mode=="choose" else slide
			t = 0.0
		return
	var was = t
	t += dt
	match mode:
		"count":
			if int(was/STEP)<int(t/STEP) and t<3*STEP:
				play(TICK)
			if t>=3*STEP:
				leave("start")
		"start":
			if t>=48:
				begin("ask")
		"ask":
			if t>=LIMIT:
				answer(-1)
			elif LIMIT-t<=320 and int(ceilf((LIMIT-was)/64))!=int(ceilf((LIMIT-t)/64)):
				play(HURRY)
		"sign":
			if t>=SIGN:
				mode = "blink"
				t = 0.0
		"blink":
			if t>=3*BLINK:
				marks.append(picked==now()[3])
				picked = -1
				if marks.size()>9:
					begin("finish")
				else:
					play(LAST if marks.size()==9 else NEXT)
					begin("ask")
		"finish":
			if t>=100:
				leave("result")
		"result":
			if was<30 and t>=30:
				play(SCORE)
			if was<80 and t>=80:
				play(14 if score()<=40 else 113 if score()<80 else 13)

func back_key():
	if veil>0:
		return
	match mode:
		"choose":
			play(BACK)
			g.go("main")
		"dialog":
			play(BACK)
			mode = "choose"
			blink = 0.0
		_:
			play(BACK)
			leave("choose")
	g.queue_redraw()

func under(p):
	for k in SPOTS.get(mode,{}):
		var s = SPOTS[mode][k]
		if near(p,s[0],s[1],s[2],s[3]):
			return k
	return "door" if mode in ["start","ask","sign","blink"] and DOOR.has_point(p+Vector2(0,DOWN)) else ""

func press(p):
	hand = under(ds(p)) if veil==0 else ""

func move(_p):
	pass

func release(p):
	var held = hand
	hand = ""
	if held=="" or veil>0 or under(ds(p))!=held:
		return
	match held:
		"beginner","advance":
			play(SELECT)
			course = 0 if held=="beginner" else 1
			mode = "dialog"
			blink = 0.0
		"start":
			play(START)
			hand = "start"
			leave("count")
		"retry":
			play(SELECT)
			hand = "retry"
			leave("count")
		"back","quit","door":
			back_key()
		_:
			answer(int(held))

# --- drawing ---------------------------------------------------------------------------------------------------

func draw():
	match mode:
		"choose","dialog":
			draw_choose()
		"count":
			for low in [0,DOWN]:
				back("quiz_three",low)
				if t>=STEP:
					pic("n2" if t<2*STEP else "n1",128,92,low)
		"result":
			draw_result()
		_:
			draw_question()
	if veil>0:
		var how = veil/FADE if veil<FADE else 1.0 if veil<FADE+WHITE else (2*FADE+WHITE-veil)/FADE
		g.draw_rect(Rect2(0,0,512,768),Color(1,1,1,how))

func star(x,y,late):
	# A spark now and then, elsewhere each time.
	var n = int((slide+late)/70)
	var f = fmod(slide+late,70)
	if f<10:
		pic("star%d" % (0 if f<5 else 1 if f<7 else 2),x+hash(n*7+late)%200,y+hash(n*13+late)%150)

func button(name,s,x,y,box,size,rows=1,color=PINK):
	var on = "_on" if hand==name or name=="back" and hand=="quit" else ""
	pic(("" if g.lang=="en" else "b_")+name+on,x,y,DOWN)
	if g.lang!="en":
		word(s,box,size,color,rows,DOWN,"c" if rows==1 else "l",Color.WHITE)

func arrow(x,y,on):
	pic("back"+("_on" if on else ""),x,y,DOWN)
	if g.lang!="en":
		g.draw_rect(Rect2(x*2+3,(y+20+DOWN)*2-1,58,20),Color("f6b4d5") if on else Color.WHITE)
		text("Back",x+16,y+26,27,WINE if on else Color("5b5b5b"),DOWN)

func draw_choose():
	back("quiz_up")
	back("quiz_low",DOWN)
	star(25,20,0)
	if fmod(blink,64)<41:
		lines(ABOUT[course] if mode=="dialog" else CHOOSE,128,82 if mode=="dialog" else 89,250,Color.WHITE,0,15,Color.BLACK)
	var off = maxf(0,256-2*maxf(0,slide-34))
	if off<256:
		g.draw_set_transform(Vector2(off*2,0))
		g.crew.title(TITLE,func(): pic("title",2,152))
		g.draw_set_transform(Vector2.ZERO)
	if slide>=34 or mode=="dialog":
		button("beginner","Beginner\nCourse",21,38,Rect2(25,40,72,36),32,2)
		button("advance","Advance\nCourse",136,38,Rect2(140,40,76,36),32,2)
		arrow(3,156,hand=="back")
	star(25,212,35)
	if mode=="dialog":
		g.draw_rect(Rect2(0,384,512,384),SHADE)
		back("quiz_box",DOWN)
		lines(TAKE,135,77,170,Color.WHITE,DOWN,15,Color.BLACK)
		button("start","Start",56,108,Rect2(60,111,46,24),28,1,GREY)
		arrow(168,108,hand=="quit")

func time_bar(left):
	pic("time",24,5,DOWN)
	if g.lang!="en":
		g.draw_rect(Rect2(52,400,70,28),Color.BLACK)
		word("Time",Rect2(26,8,34,14),24,Color.WHITE,1,DOWN,"c",Color("008b8b"))
	var w = int(ceilf(left/16))*2
	for k in 20:
		var n = clampi(w-k*8,0,8)
		if n>=2:
			pic("gauge%d" % (n/2),64+8*k,10,DOWN)

func score_word():
	if g.lang!="en":
		g.draw_rect(Rect2(56,326,68,26),Color.BLACK)
		word("Score",Rect2(28,162,34,15),24,Color.WHITE,1,0,"c",WINE)

func mark_row():
	score_word()
	for i in marks.size():
		pic("good" if marks[i] else "bad",64+16*i,160)

func draw_question():
	var number = g.lang in ["ja","zh","zh-TW"]
	back("quiz_ask" if number else "quiz_page")
	back("quiz_low",DOWN)
	mark_row() if mode!="finish" else draw_nine()
	time_bar(LIMIT-t if mode=="ask" else LIMIT if mode in ["start","finish"] else LIMIT-clock)
	if mode=="start":
		board("go","start_word")
		return
	var i = mini(marks.size(),9)
	var q = round_[i]
	if not number:
		text("Q",19,57,12,WINE,0,"c",true)
	pic("q%d" % (i+1),25,48)
	draw_text(q,int(maxf(0,t-5)/LETTER) if mode=="ask" else 9999)
	if q[1]>=0 and mode!="finish":
		photo(q[1],t if mode=="ask" else 99.0)
	if mode=="finish":
		board("finish","stop_word")
		return
	for k in 3:
		var right = k==q[3]
		if mode=="blink" and right and fmod(t,BLINK)>=8:
			continue
		var pink = mode=="blink" and right or mode=="sign" and k==picked or mode=="ask" and hand==str(k)
		pic("bar_on" if pink else "bar",32 if pink else 34,BARS[k]-(15 if pink else 13),DOWN)
		text(q[2][k],128,BARS[k],186,Color("101010"),DOWN,"c",true)
	if mode=="sign":
		g.draw_rect(Rect2(0,384,512,384),SHADE)
		pic("yes" if picked==q[3] else "no",128,104,DOWN)

func draw_nine():
	# The last mark only shows on the result, as in the original.
	score_word()
	for i in 9:
		pic("good" if marks[i] else "bad",64+16*i,160)

func board(name,key):
	if g.lang=="en":
		pic(name,128,96,DOWN)
	else:
		g.paint(key,Vector2(106,504))

func draw_text(q,count):
	# Typed letter by letter. Languages whose letters join up get whole words.
	var wide = q[1]<0
	var f = g.pixel
	for c in q[0]:
		if c!="\n" and not f.has_char(c.unicode_at(0)):
			f = g.DOT
	var found = g.fit(q[0],(184 if wide else 78)*2,8,30,24,11,f)
	var shown = []
	for line in found.lines:
		if count<line.length() and g.scripts.has(g.lang):
			shown.append(line.left(maxi(0,line.rfind(" ",count))))
		else:
			shown.append(line.left(count))
		count = maxi(0,count-line.length())
	g.write({"lines":shown,"size":found.size,"gap":found.gap},104,52+found.size*0.36,(184 if wide else 78)*2,"l",f,Color("101010"))

func photo(n,age):
	# Coarse squares that get finer.
	var from = Vector2(n%4*112,n/4*128)
	var size = int(24-age*4/3.0)
	if size<2:
		g.draw_texture_rect_region(g.picture("quiz_pics"),Rect2(266,28,224,256),Rect2(from,Vector2(112,128)))
		return
	if pixels==null:
		pixels = g.picture("quiz_pics").get_image()
		if pixels.is_compressed():
			pixels.decompress()
	for y in range(0,128,size):
		for x in range(0,112,size):
			g.draw_rect(Rect2(266+x*2,28+y*2,mini(size,112-x)*2,mini(size,128-y)*2),pixels.get_pixel(int(from.x)+x,int(from.y)+y))

func draw_result():
	back("quiz_end")
	back("quiz_foot",DOWN)
	mark_row()
	star(25,20,0)
	var s = score()
	if t>=80:
		lines(COMMENTS[course][0 if s<=40 else 1 if s<80 else 2 if s<100 else 3],130,37,250,Color.WHITE,0,15,Color.BLACK)
	if t>=30:
		var unit = g.lang in ["ja","zh","zh-TW"]
		var d = str(s)
		var x = 128-16*(d.length()-1) if unit else 118-8*(d.length()-1)
		for c in d:
			pic("d"+c,x,80)
			x += 16
		if unit:
			pic("points",x,92)
	button("retry","Retry",80,48,Rect2(92,74,70,32),40)
	arrow(3,156,hand=="back")
