extends "res://ui.gd"
# The SOC Guide: list of eleven chapters, their items, and every page with its picture, Advice notes and film.
# Rules: ecdp-rust (soc.rs) and the supplied game, which puts the prompts and page numbers its own way.
# The English text is en/soc.dat. Another language's soc.dat maps an English text to its own; English fills the gaps.
const ROWS = [38,80,122,164]
const CHOOSE = "Please choose a training area"
const REVIEW = "Choose a training chapter\nto review"
const ABOUT = "Read about the basics\nof McDonald's operations."
const STARS = [[194,37],[59,21],[26,89],[106,166],[241,133]]
const TILE = Rect2(38,456,212,138)
const PREV = Vector2(70,62)
const NEXT = Vector2(192,62)
const FILM = Vector2(135,148)
const ADVICE = Vector2(235,176)
const OK = 1
const SELECT = 2
const BACK = 3
const SCROLL = 5
var book = JSON.parse_string(FileAccess.get_file_as_string("res://en/soc.dat"))
var other = {} # English text: this language's
var spoken = "" # the language other belongs to
var mode = "cats" # cats, items, pages
var top = 0
var chosen = -1
var cat = 0
var item = 0
var page = 0
var tip = -1 # Advice page, or -1
var hand = "" # what the pen holds: knob, up, down, back, or a button
var from = "" # state that opened the guide by itself, to return there

func _init(game):
	super(game,"soc_sheet",preload("res://soc_art.gd"))

func words():
	return [CHOOSE,REVIEW,ABOUT,"%d pages total","Prev Page","Next Page","Movie","Advice","Back","- END -","page.%02d/%02d","SOC Guide"]

func titles():
	var out = []
	for c in book:
		out.append(c.name)
		for i in c.items:
			out.append(i.title)
	return out

func told(s):
	if spoken!=g.lang:
		spoken = g.lang
		var path = "res://"+g.lang+"/soc.dat"
		other = JSON.parse_string(FileAccess.get_file_as_string(path)) if g.lang!="en" and FileAccess.file_exists(path) else {}
	return other.get(s,s)

# --- opening and leaving -------------------------------------------------------------------------------------

func open(c=-1,i=-1,back_to=""):
	# The chapters, one chapter's items, or an item's pages.
	from = back_to
	hand = ""
	tip = -1
	page = 0
	clock = 0.0
	mode = "cats"
	top = 0
	chosen = -1
	if c>=0:
		cat = c
		show_items(i)
	if i>=0:
		read(i)

func show_items(at=-1):
	mode = "items"
	chosen = at
	top = clampi(at-3,0,limit())
	g.tunes.music(9)

func read(i):
	item = i
	page = 0
	tip = -1
	mode = "pages"
	g.tunes.music(2)

func entries():
	return book.map(func(c): return c.name) if mode=="cats" else book[cat].items.map(func(i): return i.title)

func limit():
	return maxi(0,(book.size() if mode=="cats" else book[cat].items.size())-4)

func now():
	return book[cat].items[item].pages[page]

func leave_items():
	# Leaving a chapter's items marks it as read.
	g.crew.best("soc",cat,1)
	g.save_records()
	if from!="":
		g.go(from)
	elif g.from_chart:
		g.go("chart")
	else:
		mode = "cats"
		chosen = cat
		top = clampi(cat-3,0,limit())

func back_key():
	# One step back.
	hand = ""
	if tip>=0:
		tip = -1
	elif mode=="pages" and from!="":
		leave_items() # opened by a book in an activity, so there is no list behind it
	elif mode=="pages":
		show_items(item)
	elif mode=="items":
		leave_items()
	else:
		g.go("exercise")
	g.queue_redraw()

func turn(by):
	var size = now().a.size() if tip>=0 else book[cat].items[item].pages.size()
	var to = clampi((tip if tip>=0 else page)+by,0,size-1)
	if to!=(tip if tip>=0 else page):
		if tip>=0:
			tip = to
		else:
			page = to
		g.sound.play(0,1,SCROLL)

func process(dt):
	clock += dt*60

# --- touch ---------------------------------------------------------------------------------------------------

func knob():
	return 45+top*107.0/maxi(1,limit())

func scroll(to):
	to = clampi(to,0,limit())
	if to!=top:
		top = to
		g.sound.play(0,1,SCROLL)

func under(p):
	if near(p,18,174,42,42):
		return "back"
	if mode!="pages":
		if near(p,242,knob(),24,16):
			return "knob"
		if p.x>=232 and p.y>=0:
			return "up" if p.y<96 and top>0 else "down" if p.y>=96 and top<limit() else "end"
		return ""
	if near(p,PREV.x,PREV.y-6,104,104):
		return "prev"
	if near(p,NEXT.x,NEXT.y-6,104,104):
		return "next"
	if tip<0 and near(p,FILM.x-6,FILM.y-4,116,56) and now().has("f"):
		return "movie"
	if tip<0 and near(p,ADVICE.x,ADVICE.y-6,44,52) and now().has("a"):
		return "advice"
	return ""

func press(p):
	hand = under(ds(p))

func move(p):
	if hand=="knob" and mode!="pages":
		scroll(roundi((ds(p).y-45)*limit()/107.0))

func release(p):
	p = ds(p)
	var held = hand
	hand = ""
	if p.y<0:
		return
	if held!="" and held!="knob" and under(p)!=held:
		return
	match held:
		"back":
			g.sound.play(0,1,BACK)
			back_key()
		"up":
			scroll(top-1)
		"down":
			scroll(top+1)
		"prev":
			turn(-1)
		"next":
			turn(1)
		"advice":
			tip = 0
			g.sound.play(0,1,OK)
		"movie":
			play_film()
		"":
			if mode!="pages":
				for r in 4:
					if near(p,130,ROWS[r],180,38) and top+r<entries().size():
						pick(top+r)

func pick(i):
	if chosen!=i:
		chosen = i
		g.sound.play(0,1,SELECT)
		return
	g.sound.play(0,1,OK)
	if mode=="cats":
		cat = i
		show_items()
	else:
		read(i)

func play_film():
	g.sound.play(0,1,OK)
	g.go("film")
	g.film.open(now().id,told(now().f))

# --- drawing -------------------------------------------------------------------------------------------------

func draw():
	if mode=="pages":
		draw_page()
		return
	back("w_top")
	for i in STARS.size():
		pic("star%d" % i,STARS[i][0],STARS[i][1])
	if mode=="cats":
		if chosen<0:
			lines(CHOOSE,128,96,240,Color.WHITE)
		else:
			pic("icon%d" % chosen,128,96)
			text(told(entries()[chosen]),128,120,240,Color.WHITE,0,"c",true)
	else:
		text(told(book[cat].name),128,80,240,Color.WHITE,0,"c",true)
		if chosen<0:
			lines(REVIEW,128,111,240,Color.WHITE)
		else:
			var i = book[cat].items[chosen]
			text(told(i.title),128,110,240,Color.WHITE,0,"c",true)
			text(i.sub if g.lang=="en" else g.filled("%d pages total",i.pages.size()),128,128,240,Color.WHITE,0,"c",true)
	g.crew.title("SOC Guide",func(): pic("title",256,192))
	back("w_low",DOWN)
	var list = entries()
	for r in mini(4,list.size()):
		var on = chosen==top+r
		pic("row_on" if on else "row",130,ROWS[r],DOWN)
		text(told(list[top+r]),130,ROWS[r],134 if on else 168,GREY,DOWN,"c",true)
		if on:
			pic("frame",131,ROWS[r]-1,DOWN)
			pic("pen",211,ROWS[r],DOWN)
	if limit()>0:
		pic("up_on" if hand=="up" else "down_on" if hand=="down" else "bar_top" if top==0 else "bar_end" if top==limit() else "bar",242,102,DOWN)
		pic("knob_on" if hand=="knob" else "knob",242,knob(),DOWN)
	home("back_on" if hand=="back" else "back")

func paragraph(s,row,rows,w,raw):
	# Text on the ruled lines, 20 pixels apart. English keeps the lines of the original, other languages wrap.
	if s=="":
		return
	var found
	if raw:
		found = {"lines":s.split("\n"),"size":24,"gap":40.0}
		if found.lines.size()>rows:
			found.gap = 40.0*rows/found.lines.size()
		for l in found.lines:
			while found.size>13 and g.width(l,found.size,g.pixel)>w*2:
				found.size -= 1
	else:
		found = g.fit(s,w*2,rows,40.0,24,11,g.pixel)
	g.write(found,38+(w*2-g.widest_of(found) if g.rtl() else 0.0),119+40*row,w*2,"l",g.pixel,Color.BLACK)

func draw_page():
	var p = now()
	var count = book[cat].items[item].pages.size()
	back("soc_tip" if tip>=0 else "soc_pagepic" if p.has("p") else "soc_page")
	text(told(book[cat].items[item].title),128,20,192,ROSE,0,"c",true)
	if tip>=0:
		paragraph(told(p.a[tip]),0,6,220,told(p.a[tip])==p.a[tip])
		for i in p.a.size():
			pic("dot_on" if i==tip else "dot",232-10*(p.a.size()-1-i),40)
	else:
		var s = told(p.t)
		var cut = s.find("\n")
		paragraph(s if cut<0 else s.left(cut),0,1,220,s==p.t)
		if cut>=0:
			paragraph(s.substr(cut+1),1,5,122 if p.has("p") else 220,s==p.t)
		if p.has("p"):
			var n = int(p.p)
			g.draw_texture_rect_region(g.picture("soc_pics"),Rect2(290,136,192,192),Rect2(n%13*96,n/13*96,96,96))
		if p.has("a"):
			pic("mark",0,16)
		if page==count-1:
			text("- END -",18,171,70,Color.BLACK,0,"l")
	text(g.filled("page.%02d/%02d",[page+1,count]),238,175,80,WINE,0,"r",true)
	back("w_low",DOWN)
	var at = tip if tip>=0 else page
	var size = p.a.size() if tip>=0 else count
	button("prev",PREV,"Prev Page",at>0,Rect2(17,17,92,26))
	button("next",NEXT,"Next Page",at<size-1,Rect2(141,17,92,26))
	if tip<0:
		if p.has("f"):
			button("movie",FILM,"Movie",true,Rect2(77,126,64,40))
		pic("advice_off" if not p.has("a") else "advice_on" if hand=="advice" else "advice",ADVICE.x,ADVICE.y,DOWN)
		if g.lang!="en" and p.has("a"):
			g.draw_rect(Rect2(422,674,78,19),Color("fbbae3"))
			text("Advice",230.5,149.5,42,Color("cb0061"),DOWN)
	home("back_on" if hand=="back" else "back")

func button(name,at,words_on,alive,box):
	# A grey one is at its end. In English the words are part of the picture.
	var key = name if alive else name+"_off"
	if alive and hand==name:
		key += "_on"
	pic(("" if g.lang=="en" else "b_")+key,at.x,at.y,DOWN)
	if g.lang!="en":
		word(words_on,box,30,PINK if alive else Color("5b5b5b"),1 if name!="movie" else 2,DOWN,"l",Color.TRANSPARENT if not alive else Color.WHITE)

# --- the tile on the eCDP Exercise menu ------------------------------------------------------------------------

func draw_tile():
	g.draw_texture_rect_region(g.picture("exercise"),TILE,TILE,Color("eec6de"))
	g.words_on("exercise",TILE.position,TILE)
	pic("t_frame",69,73,DOWN,g.age*60)
	pic("t_pen",101,82,DOWN,g.age*60)
	lines(ABOUT,128,95,250,Color.WHITE)
