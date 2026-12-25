extends RefCounted
# Crew members with their progress, My History (the graph and the crew list) and the Recognition Chart.
# Rules and positions: ecdp-rust (history.rs, chart.rs, crewlist.rs, save.rs). Pictures: work/b17/assets.py.
# Places are DS pixels, 256 x 192 for each screen; DOWN moves them to the lower one.
const ART = preload("res://crew_art.gd").SHEET
const MAX = 10
const DOWN = 192
# The twelve areas: name, SOC Guide chapter, Self Study items, Self Check quizzes.
const AREAS = [
	["French Fries",0,[0,1],[0,1]],["Lot & Lobby",1,[2],[2]],["Take-Off",-1,[],[]],["Food Safety",2,[],[3]],
	["Breakfast Stock",3,[3,4],[4]],["Breakfast Meat",4,[5,6],[5]],["Grilled Food",5,[7,8,9],[6]],["Assembly (BF)",6,[10],[7]],
	["Assembly (Day)",7,[11,12,13,14,15,16],[8]],["Fried Food",8,[17],[9]],["Front Counter",9,[18],[10]],["Drive-Thru",10,[19],[11]]]
const CHECKS = ["French Fries","Hashbrowns","Lot & Lobby","Food Safety","Breakfast Stock","Breakfast Meat","Grilled Food","Assembly (BF)","Assembly (Day)","Fried Food","Front Counter","Drive-Thru"]
const TAKE_OFF = 2
const SENT = 0x11 # the manager's Take-Off message is waiting, or was read
const READ = 0x12
const LEVELS = [[4,400],[6,800],[8,1400],[10,2200],[12,3200]] # most areas and points on the graph
const CARDS = [69,101,133]
const WHEEL = [Vector2(42,21),Vector2(72,21),Vector2(124,21),Vector2(176,21),Vector2(205,21)]
const WELCOME = "Orientation complete, congrats!\nWelcome to the McDonald's team!"
const TOGETHER = "Let's do our best together!"
const ORIENTATION = "After the in-store orientation,\nwelcome them to the crew team.\nYou can send the take-off message\nto start tracking their progress."
const WAS_SENT = "Current Status: Message Sent"
const CAN_SEND = "Current Status: Ready to Send"
const GET_READY = "Get Ready?\nAre you ready?"
const BLACK = Color.BLACK
const DONE = Color("bd2073")
const GREY = Color("5b5b5b")
const PALE = Color("cdcdcd")
const AXIS = Color("9cc6ff")
var g
var top = 0 # first crew member in the list
var area = 0
var first = 0 # first row of the area's list
var typed = -1.0 # seconds since the Take-Off message began to appear
var manager = false # the chart is the manager's Verification
var viewed = 0 # whose chart the manager looks at
var asking = false # "Execute Take-Off?" is open
var hand = "" # button of Verification held down
var fresh = {} # sign-offs seen for the first time

func _init(game):
	g = game

# --- saved progress ------------------------------------------------------------------------------------------

func section(i):
	return "crew%d" % i

func used(i):
	return g.records.has_section(section(i))

func everyone():
	return range(MAX).filter(used)

func now():
	return g.records.get_value("crew","now",0)

func add(name,avatar):
	# Takes the first free place, or -1 when all ten are taken.
	for i in MAX:
		if not used(i):
			g.records.set_value(section(i),"name",name)
			g.records.set_value(section(i),"avatar",avatar)
			return i
	return -1

func ensure():
	# Until crew members can be registered in MGR Mode there is one, who takes over the scores of earlier builds.
	if everyone().is_empty() and not g.records.get_value("crew","started",false):
		add("",0)
		for n in g.study_list.size():
			put(0,"ses",n,g.records.get_value(g.study_list[n][0],"best",0))
		put(0,"sec",0,10*g.records.get_value("quiz","best",0))
	g.records.set_value("crew","started",true) # from here on, nobody is a possible number of crew members
	if not used(now()) and not everyone().is_empty():
		g.records.set_value("crew","now",everyone()[0])

func value(i,kind,n):
	return g.records.get_value(section(i),"%s%d" % [kind,n],0)

func put(i,kind,n,v):
	if v!=value(i,kind,n):
		g.records.set_value(section(i),"%s%d" % [kind,n],v)

func best(kind,n,score):
	# A result of the current crew member. Only a better one is kept.
	if not used(now()):
		return
	put(now(),kind,n,maxi(score,value(now(),kind,n)))

func total(i):
	var sum = 0
	for n in 20:
		sum += value(i,"ses",n)
	for n in 12:
		sum += value(i,"sec",n)
	return sum

func passed(i):
	return range(12).filter(func(a): return value(i,"passed",a)==1).size()

func ready(i,a):
	# An area can be signed off with 90 in all its Self Study items and 100 in its Self Check. Hashbrowns do not count.
	if value(i,"passed",a)==1:
		return true
	return a!=TAKE_OFF and AREAS[a][2].all(func(n): return n==1 or value(i,"ses",n)>=90) and AREAS[a][3].all(func(n): return n==1 or value(i,"sec",n)>=100)

func called(i):
	var name = g.records.get_value(section(i),"name","")
	return g.translated("Crew") if name=="" else name

func face(i):
	return g.records.get_value(section(i),"avatar",0)

func words():
	# Everything written here, for the language checks.
	var out = ["Passed SOCs","Score","Not registered","Crew","SOC Passed","MY HISTORY","Recognition Chart","eCDP Ranking","GoodJob!","SOC Guide","Self Study","Self Check",WELCOME,TOGETHER,GET_READY,"This training is not ready yet",ORIENTATION,WAS_SENT,CAN_SEND,"SOC Pending","Verification","Take-Off Message","Execute Take-Off?","Yes","No"]
	for a in AREAS:
		out.append(a[0])
	for t in TILES.values():
		out.append(t[4])
	return out

# --- opening and leaving -------------------------------------------------------------------------------------

func open_history():
	top = clampi(now()-1,0,MAX-3)

func open_chart(from_list):
	first = 0
	typed = -1.0
	if from_list:
		area = 0
	asking = false
	fresh = {}
	for a in 12: # a new sign-off sparkles until it has been seen
		if value(who(),"status",a)==0 and ready(who(),a):
			put(who(),"status",a,1)
		elif value(who(),"status",a)==2:
			fresh[a] = true
			if not manager:
				put(who(),"status",a,3)
	if not manager and value(now(),"status",TAKE_OFF)==SENT:
		put(now(),"status",TAKE_OFF,READ)
		area = TAKE_OFF
		typed = 0.0
	g.save_records()

func shown(a):
	# 0 nothing, 1 signed off, 2 waiting for the manager's sign-off (which only the manager sees)
	var s = value(who(),"status",a)
	return 1 if s in [READ,SENT,2,3] else 2 if manager and s==1 else 0

func who():
	return viewed if manager and used(viewed) else now()

func verify():
	manager = true
	viewed = now()
	area = 0
	g.go("chart")

func leave_manager():
	if asking:
		asking = false
		return
	manager = false
	g.go("mgr")
	g.mgr.chosen = "verify"

func other(by):
	# The next crew member that way, or -1.
	for k in range(1,MAX):
		var i = posmod(who()+by*k,MAX)
		if used(i):
			return i
	return -1

func can_sign():
	return value(who(),"status",TAKE_OFF)==0 if area==TAKE_OFF else shown(area)==2

func sign_off():
	# The manager's sign-off counts at once; the crew member sees it sparkle the next time.
	put(who(),"status",area,SENT if area==TAKE_OFF else 2)
	put(who(),"passed",area,1)
	fresh[area] = true
	asking = false
	g.save_records()

func rows():
	var out = []
	if AREAS[area][1]>=0:
		out.append(["soc",AREAS[area][1]])
	for n in AREAS[area][2]:
		out.append(["ses",n])
	for n in AREAS[area][3]:
		out.append(["sec",n])
	return out

func turn(by):
	area = posmod(area+by,12)
	first = 0

func scroll(by):
	first = clampi(first+by,0,maxi(0,rows().size()-3))

# --- touch ---------------------------------------------------------------------------------------------------

func near(p,x,y,w,h):
	return absf(p.x-x)<w/2.0 and absf(p.y-y)<h/2.0

func knob():
	return 41+top*124/(MAX-3)

func ds(p):
	return p/2-Vector2(0,DOWN)

func press(p):
	p = ds(p)
	if g.state in ["history","mgr"] and near(p,240,knob(),24,22):
		g.grab = 9
	hand = "sign" if g.state=="chart" and near(p,148,175,176,32) else ""

func move(p):
	if g.state in ["history","mgr"] and g.grab==9:
		var to = clampi(roundi((ds(p).y-41)*(MAX-3)/124.0),0,MAX-3)
		if to!=top:
			top = to
			g.sound.play(0,1,0)

func release(p,dragged):
	p = ds(p)
	hand = ""
	if near(p,18,174,42,42):
		g.sound.play(0,1,0)
		g.back()
	elif g.state=="history":
		if not dragged:
			history_tap(p)
	elif typed>=0:
		typed = -1.0
	else:
		chart_tap(p)

func scroll_tap(p):
	if near(p,240,18,26,26) or near(p,240,158,26,26):
		var to = clampi(top+(-1 if p.y<90 else 1),0,MAX-3)
		if to!=top:
			top = to
			g.sound.play(0,1,0)
		return true
	return false

func history_tap(p):
	if scroll_tap(p):
		return
	for r in 3:
		if near(p,128,38+60*r,180,56) and used(top+r):
			g.sound.play(0,1,1 if now()==top+r else 0)
			if now()==top+r:
				open_chart(true)
				g.go("chart")
			else:
				g.records.set_value("crew","now",top+r)
				g.save_records()

func chart_tap(p):
	if asking:
		if near(p,99,138,52,26):
			g.sound.play(0,1,1)
			sign_off()
		elif near(p,155,138,52,26):
			g.sound.play(0,1,3)
			asking = false
		return
	if manager and p.y<0 and (near(p,26,86-DOWN,34,34) or near(p,88,86-DOWN,34,34)):
		var to = other(-1 if p.x<57 else 1)
		if to>=0:
			viewed = to
			g.sound.play(0,1,5)
			open_chart(false)
		return
	if near(p,101,25,24,24) or near(p,153,24,24,24):
		g.sound.play(0,1,0)
		turn(-1 if p.x<128 else 1)
		return
	for k in 5:
		if near(p,WHEEL[k].x,WHEEL[k].y,26,26):
			turn(k-2)
			return
	if near(p,148,175,176,32):
		if not manager:
			g.sound.play(0,1,1)
			g.mgr.ranking()
		elif not can_sign():
			g.sound.play(0,1,4)
		else:
			g.sound.play(0,1,1)
			if area==TAKE_OFF:
				asking = true
			else:
				sign_off()
	elif area==TAKE_OFF:
		pass
	elif absf(p.x-240)<12:
		scroll(-1 if p.y<96 else 1)
	elif p.x>=16 and p.x<232:
		for r in 3:
			if absf(p.y-CARDS[r]-4)<16 and first+r<rows().size():
				open_row(rows()[first+r])
				return

func open_row(row):
	# Leaving what a row opened leads back to the chart.
	var kind = row[0]
	var n = row[1]
	if manager: # what the manager opens here counts for this crew member
		g.records.set_value("crew","now",who())
	if kind=="ses":
		g.activity = g.study_list[n][0]
		g.page = 0
		g.go("review")
	elif kind=="soc":
		g.go("guide")
		g.soc.open(n)
	elif kind=="sec":
		g.go("check")
		g.from_chart = true
		g.sound.play(0,1,1)
		g.check.open_test(n)
		return
	else:
		g.message("This training is not ready yet")
		return
	g.sound.play(0,1,1)
	g.from_chart = true

# --- drawing -------------------------------------------------------------------------------------------------

func pic(name,x,y,lower=0,tint=Color.WHITE):
	var frames = ART[name]
	var f = frames[0]
	if frames.size()>1:
		var length = 0
		for e in frames:
			length += e[2]
		var t = fmod(g.age*60,length)
		for e in frames:
			f = e
			t -= e[2]
			if t<0:
				break
	if f[0].size.x>0:
		g.draw_texture_rect_region(g.picture("w_sheet"),Rect2(Vector2(x,y+lower)*2+f[1],f[0].size),f[0],tint)

func text(s,x,y,w,align,color,lower=0,size=24,live=false):
	# One line in the lettering of the original, smaller where a language needs it. y is the top of the letters' row.
	var value = s if live else g.translated(s)
	var f = g.pixel
	if live: # names may hold letters that this language's lettering lacks
		for c in value:
			if not f.has_char(c.unicode_at(0)):
				f = g.DOT
	var found = g.fit(value,w*2,1,size,size,11,f)
	if g.testing and not live:
		if g.lang!="en" and not g.strings.has(s):
			g.problems[g.lang+" missing: "+s] = true
	var left = x*2-(w if align=="c" else 2*w if align=="r" else 0)
	g.write(found,left,(y+10+lower)*2-(size-found.size)/3.0,w*2,align,f,color)

func note(s,y,color):
	# Centred lines on the page of an area.
	var lines = g.translated(s).split("\n")
	for i in lines.size():
		text(lines[i],128,y+16*i,220,"c",color,DOWN,24,true)
	if g.testing and g.lang!="en" and not g.strings.has(s):
		g.problems[g.lang+" missing: "+s] = true

func title(s,english):
	# The large heading at the bottom right of the upper screen.
	if g.lang=="en":
		english.call()
		return
	if not g.loaded_fonts.has("round"):
		g.loaded_fonts["round"] = load("res://fonts/round.ttf")
	var f = g.loaded_fonts["round"] if g.lang in g.drawn else g.rounded
	for c in g.translated(s):
		if not f.has_char(c.unicode_at(0)):
			f = g.rounded
	var found = g.fit(g.translated(s),332,1,44,44,18,f)
	g.write(found,168,366-found.size*0.2,332,"r",f,Color("fbfbfb"),Color("aa2882"),4)

func back_button(name):
	pic(name,16,169 if name=="back" else 178,DOWN)
	if g.lang!="en":
		g.draw_rect(Rect2(9,738,58,18),Color.WHITE)
		text("Back",19.5,176,27,"c",GREY,DOWN,20)

func draw_history():
	g.draw_texture(g.picture("w_top"),Vector2.ZERO)
	var level = 0
	for i in everyone():
		while level<4 and (total(i)>LEVELS[level][1] or passed(i)>LEVELS[level][0]):
			level += 1
	var most = LEVELS[level]
	pic("axis0" if level==3 else "axis1",135,96)
	text("Passed SOCs",42,21,140,"l",AXIS)
	text("Score",224,114,44,"r",AXIS)
	text(str(most[0]),28,22,24,"r",PALE,0,24,true)
	for i in 3:
		text(str(most[1]*i/2),42+92*i,138,50,"c",PALE,0,24,true)
	var crew = everyone()
	crew.reverse()
	for i in crew+[now()]:
		var at = place(i,most)
		pic("dot%d" % face(i),at.x,at.y)
	var at = place(now(),most)
	pic("bubble",at.x,at.y-23)
	text(called(now()),at.x+1,at.y-35,70,"c",BLACK,0,24,true)
	title("MY HISTORY",func(): pic("e_history",256,192))
	g.draw_texture(g.picture("w_low"),Vector2(0,384))
	draw_list(now())
	back_button("back")

func draw_list(marked):
	for r in 3:
		draw_member(top+r,60*r,marked)
	pic("bar_top" if top==0 else "bar_end" if top==MAX-3 else "bar",240,96,DOWN)
	pic("knob_on" if g.grab==9 else "knob",240,knob(),DOWN)

func place(i,most):
	return Vector2(36+mini(total(i),most[1])*188/most[1],132-mini(passed(i),most[0])*94/most[0])

func draw_member(i,y,marked):
	var chosen = used(i) and i==marked
	pic("row_on" if chosen else "row",128,y+38,DOWN)
	if not used(i):
		text("Not registered",128,y+31,160,"c",BLACK,DOWN)
		return
	pic("face%d" % face(i),80,y+43,DOWN)
	if chosen:
		pic("row_frame",129,y+34,DOWN)
	text(called(i),102,y+14,82,"l",BLACK,DOWN,24,true)
	text("No.%02d" % (i+1),218,y+14,34,"r",BLACK,DOWN,24,true)
	text("Passed SOCs",102,y+28,96,"l",BLACK,DOWN)
	text(str(passed(i)),218,y+28,18,"r",BLACK,DOWN,24,true)
	text("Score",102,y+42,84,"l",BLACK,DOWN)
	text(str(total(i)),218,y+42,30,"r",BLACK,DOWN,24,true)
	if chosen:
		pic("row_pen",207,y+49,DOWN)

func draw_chart():
	var i = who()
	g.draw_texture(g.picture("w_grid"),Vector2.ZERO)
	pic("shade%d" % (face(i)/8),25,89)
	pic("body%d" % face(i),61,92)
	pic("b_k_pass",9,9)
	text("SOC Passed",18,3,110,"l",Color.WHITE)
	if manager:
		pic("b_k_wait",128,9)
		text("SOC Pending",138,3,112,"l",Color.WHITE)
		if other(1)>=0:
			pic("b_prev",26,86)
			pic("b_next",88,86)
	text(called(i),63,133,100,"c",Color.WHITE,0,24,true)
	for a in 12:
		if shown(a)==1:
			pic("b_new" if fresh.has(a) or value(i,"status",a)==SENT else "b_passed",111+34*(a%4),52+36*(a/4))
		elif shown(a)==2:
			pic("b_waiting",116+34*(a%4),59+36*(a/4))
	if manager:
		title("Verification",func(): g.mgr.pic("t_verify",258,191))
	else:
		title("Recognition Chart",func(): g.draw_texture(g.picture("w_chart_en"),Vector2(0,318)))
	g.draw_texture(g.picture("w_page2" if area==TAKE_OFF else "w_page"),Vector2(0,384))
	pic("left",99,15,DOWN)
	pic("right",151,14,DOWN)
	for k in 5:
		var a = posmod(area+k-2,12)
		pic("icon%d" % a,WHEEL[k].x,WHEEL[k].y,DOWN)
		if shown(a)==1:
			pic("i_new" if fresh.has(a) or value(i,"status",a)==SENT else "i_passed",WHEEL[k].x-4,WHEEL[k].y-10,DOWN)
		elif shown(a)==2:
			pic("ring",WHEEL[k].x,WHEEL[k].y,DOWN)
	if area==TAKE_OFF:
		text("[%s]" % g.translated(AREAS[area][0]),128,38,200,"c",BLACK,DOWN,24,true)
	else:
		text(AREAS[area][0],128,38,200,"c",BLACK,DOWN)
	if area==TAKE_OFF:
		draw_take_off(value(i,"status",TAKE_OFF))
	else:
		draw_rows(i)
	if manager:
		pic("stamp_off" if not can_sign() else "stamp_on" if hand=="sign" else "stamp",148,175,DOWN)
		text("Take-Off Message" if area==TAKE_OFF else "SOC Passed",126,168,104,"c",GREY,DOWN)
	else:
		pic("rank_on" if hand=="sign" else "rank",148,175,DOWN)
		text("eCDP Ranking",150,169,150,"c",GREY,DOWN)
	back_button("back")

func draw_rows(i):
	var list = rows()
	for r in mini(3,list.size()):
		var kind = list[first+r][0]
		var n = list[first+r][1]
		var y = CARDS[r]
		pic(("e_" if g.lang=="en" else "")+kind+"0",{"soc":39,"ses":29,"sec":33}[kind],y+{"soc":6,"ses":2,"sec":-1}[kind],DOWN)
		if g.lang!="en":
			text({"soc":"SOC Guide","ses":"Self Study","sec":"Self Check"}[kind],80,y-13,54,"c",Color("d6185c"),DOWN,20)
		var points = value(i,kind,n)
		var done = points>=({"soc":1,"ses":90,"sec":100}[kind])
		var c = DONE if done else BLACK
		var name = AREAS[area][0] if kind=="soc" else g.study_list[n][1] if kind=="ses" else CHECKS[n]
		text(name,46,y+2,176 if kind=="soc" else 128,"l",c,DOWN)
		if kind!="soc":
			text("%d/100" % points,223,y+2,44,"r",c,DOWN,24,true)
			if done:
				text("GoodJob!",223,y-11,84,"r",c,DOWN)
	if list.size()>3:
		pic("s_top" if first==0 else "s_end" if first==list.size()-3 else "s_bar",240,99,DOWN)
		pic("s_knob",240,76+first*48/(list.size()-3),DOWN)

func draw_manager(status):
	if asking:
		text("Execute Take-Off?",128,83,200,"c",BLACK,DOWN)
		for e in [["Yes",99],["No",155]]:
			pic("yes",e[1],138,DOWN)
			text(e[0],e[1]-1,130,44,"c",BLACK,DOWN)
		return
	var s = g.translated(ORIENTATION)
	var x = 210 if g.rtl() else 44
	if g.lang=="en":
		var all = s.split("\n")
		for k in all.size():
			text(all[k],x,54+13*k-0.5,190,"l",BLACK,DOWN,24,true)
	else:
		if g.testing and not g.strings.has(ORIENTATION):
			g.problems[g.lang+" missing: "+ORIENTATION] = true
		var found = g.fit(s.replace("\n","" if g.lang in ["ja","zh","zh-TW"] else " "),380,4,26,24,11,g.pixel)
		g.write(found,64 if g.rtl() else 88,(54+3+DOWN)*2+19,360 if g.rtl() else 380,"r" if g.rtl() else "l",g.pixel,BLACK)
	text(CAN_SEND if status==0 else WAS_SENT,x,54+13*5-0.5,190,"r" if g.rtl() else "l",BLACK,DOWN)

func draw_take_off(status):
	if manager:
		draw_manager(status)
		return
	if status!=READ:
		note(GET_READY,78,BLACK)
		return
	# One letter every eight frames the first time.
	var s = g.translated(WELCOME)
	if g.testing and g.lang!="en" and not g.strings.has(WELCOME):
		g.problems[g.lang+" missing: "+WELCOME] = true
	var letters = s.length() if typed<0 else int(typed*7.5)
	var lines = s.split("\n")
	for k in lines.size():
		text(lines[k].left(maxi(0,letters)),46 if not g.rtl() else 210,62+16*k,176 if not g.rtl() else 164,"l" if not g.rtl() else "r",BLACK,DOWN,22,true)
		letters -= lines[k].length()
	if letters>=0:
		text(TOGETHER,210 if g.rtl() else 46,62+16*(lines.size()+1),164 if g.rtl() else 176,"r" if g.rtl() else "l",BLACK,DOWN,22)

func process(dt):
	if typed>=0:
		typed += dt
		if typed*7.5>g.translated(WELCOME).length()+4:
			typed = -1.0

# --- the tiles of the main menu -------------------------------------------------------------------------------

# Each tile: where it reacts, centre of its frame, tip of its pen, its picture on the menu, line at the bottom.
const TILES = {
	"history":[Rect2(14,400,224,160),Vector2(63,48),Vector2(104,63),Rect2(20,404,216,134),"Start the crew training."],
	"mgr":[Rect2(16,560,224,160),Vector2(64,128),Vector2(95,137),Rect2(20,567,218,147),"Mode for managers only."],
	"challenge":[Rect2(254,560,224,160),Vector2(183,128),Vector2(224,151),Rect2(264,583,224,131),"McDonald's quiz challenge."]}

func tile_at(p):
	for name in TILES:
		if TILES[name][0].has_point(p):
			return name
	return ""

func draw_tile(name):
	var t = TILES[name]
	g.draw_texture_rect_region(g.picture("main"),t[3],t[3],Color("eec6de"))
	g.words_on("main",t[3].position,t[3])
	pic("t_"+name,t[1].x,t[1].y,DOWN)
	pic("t_pen",t[2].x,t[2].y,DOWN)
	text(t[4],128.5,175.5,230,"c",Color("8b0841"),DOWN)
	text(t[4],128,175,230,"c",Color.WHITE,DOWN)
