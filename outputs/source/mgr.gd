extends "res://ui.gd"
# MGR Mode: its menu, registering and deleting crew members, the store layout and the Wi-Fi screens.
# Verification is the manager's side of the Recognition Chart, in crew.gd.
# Rules: ecdp-rust (crewentry.rs, keyboard.rs, layout.rs, wifi.rs); places and wording: the supplied game.
# Nothing here uses the network: every connection ends as the original's does since its service was closed.
const STARS = [[194,37],[59,21],[26,89],[106,166],[241,133]]
const OK = 1
const SELECT = 2
const BACK = 3
const FAIL = 4
const KEY = 5
const NO = 7
const FAINT = Color("bdbdbd")
# Menu tiles: place, size, line above when chosen, English words, their box for the other languages.
const TILES = {
	"verify":[96,49,96,80,"Check crew progress and verify them.","Verification",Rect2(53,13,84,22),1],
	"wifi":[192,49,92,80,"Connect to the Wi-Fi network.","Wi-Fi\nNetwork",Rect2(157,37,78,48),2],
	"entry":[97,143,96,80,"Register/unregister crew members.","Crew Entry",Rect2(52,150,90,30),2],
	"layout":[192,144,92,80,"Change the store's equipment setup.","Store\nLayout",Rect2(157,132,62,44),2]}
const FORM = ["id","name","face","age","store"]
const ASK = {"id":"Registering new crew member\nPlease enter Crew ID","name":"Please enter the name\nof the crew (6 letters max)",
	"age":"Please enter the crew member's age","store":"Please enter the Store ID No.","entry":"Register a new crew member\nor delete an existing one",
	"twice":"Incorrect or duplicate input.\nPlease enter it correctly","pick":"Please select crew to erase","erased":"Selected crew member erased",
	"confirm":"Check registration details","ask":"Want to register?","saved":"New crew was registered","delete":"Data deletion is permanent.\nDo you want to continue?"}
const FACE = "Please choose\nyour avatar"
const UPPER = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"
# The kana board by rows of ten, and what each letter turns into with the marks and small keys ("_": nothing).
const HIRA = "あかさたなはまやらわいきしちにひみゆりをうくすつぬふむよるんえけせてねへめーれ？おこそとのほも_ろ！"
const KATA = "アカサタナハマヤラワイキシチニヒミユリヲウクスツヌフムヨルンエケセテネヘメーレ？オコソトノホモ_ロ！"
const VOICED = {"か":"が","き":"ぎ","く":"ぐ","け":"げ","こ":"ご","さ":"ざ","し":"じ","す":"ず","せ":"ぜ","そ":"ぞ","た":"だ","ち":"ぢ","つ":"づ","て":"で","と":"ど","は":"ば","ひ":"び","ふ":"ぶ","へ":"べ","ほ":"ぼ",
	"カ":"ガ","キ":"ギ","ク":"グ","ケ":"ゲ","コ":"ゴ","サ":"ザ","シ":"ジ","ス":"ズ","セ":"ゼ","ソ":"ゾ","タ":"ダ","チ":"ヂ","ツ":"ヅ","テ":"デ","ト":"ド","ハ":"バ","ヒ":"ビ","フ":"ブ","ヘ":"ベ","ホ":"ボ","ウ":"ヴ"}
const HALF = {"は":"ぱ","ひ":"ぴ","ふ":"ぷ","へ":"ぺ","ほ":"ぽ","ハ":"パ","ヒ":"ピ","フ":"プ","ヘ":"ペ","ホ":"ポ"}
const SMALL = {"あ":"ぁ","い":"ぃ","う":"ぅ","え":"ぇ","お":"ぉ","や":"ゃ","ゆ":"ゅ","よ":"ょ","つ":"っ","ア":"ァ","イ":"ィ","ウ":"ゥ","エ":"ェ","オ":"ォ","ヤ":"ャ","ユ":"ュ","ヨ":"ョ","ツ":"ッ","カ":"ヵ"}
const SIZES = {"key1":Vector2(20,24),"key2":Vector2(38,22),"key3":Vector2(40,22),"key4":Vector2(40,22),"key5":Vector2(74,22)}
# The three pairs of the store layout: setting, line, height, and the two buttons.
const PAIRS = [["prep","Prep Direction",44,"left","right"],["bagging","Bagging Station Direction",86,"left","right"],["arch","Arch Fry Dispenser",128,"on","off"]]
const CARD = "Wi-Fi connection treats card\nand the DS as a set.\nWant to save the Wi-Fi user\ninformation of the DS to card\nand connect?"
const SEND = "This will send progress data of the crews.\nConnect to the Wi-Fi network?"
const CLOSED = "The Wi-Fi connection\nservice for this\nsoftware has ended.\nThank you for using it."
var mode = "menu"
var chosen = ""
var hand = ""
var form = {}
var typed = ""
var last = "" # the kana typed just before, for its marks
var kana = false
var hira = true
var upper = true
var doomed = -1 # crew member chosen for deletion
var wait = 0.0 # frames until the screen goes on by itself
var said = 0.0 # frames that "Settings saved." still shows
var picks = [1,1,1]
var zone = 0

func _init(game):
	super(game,"mgr_sheet",preload("res://mgr_art.gd"))

func words():
	var out = [FACE,CARD,SEND,CLOSED,"Back","MGR Mode","Crew Entry","Store Layout","Wi-Fi Network","Crew not registered","Register New Member","Delete Crew Member","%d/10 crews",
		"Registration","Crew ID","Name","Age","Shop No.","Confirm","OK","No","Yes","Space","Delete","Done","lower","UPPER","M","F","Complete","Save","Settings saved.",
		"Set Prep Direction\nBagging Station Direction\n& Fry Dispenser Settings","Send Progress Data","Connection Settings","Send the crew progress data.","Change the Wi-Fi connection options.",
		"Connection Limit","Wi-Fi Setup","The game will only connect\nin a Nintendo zone.","The game will connect in\nany access points.","Connected to Wi-Fi.\nPlease wait...","Disconnected from Wi-Fi.",
		"Top 10 Crews\n& Your Ranking","No ranking data received.","Receive Ranking"]
	for t in TILES.values():
		out.append_array([t[4],t[5]])
	for p in PAIRS:
		out.append(p[1])
	return out+ASK.values()

# --- moving between the screens --------------------------------------------------------------------------------

func open(to="menu"):
	show(to)
	chosen = ""

func show(to):
	mode = to
	hand = ""
	wait = {"saved":60.0,"erased":120.0,"link":150.0}.get(to,0.0)
	said = 0.0
	clock = 0.0
	last = ""
	if to in FORM:
		typed = form.get(to,"") if to!="face" else ""
		kana = to=="name"
		hira = true
		upper = true
	if to=="pick":
		g.crew.top = 0
	if to=="layout":
		for i in 3:
			picks[i] = g.records.get_value("shop",PAIRS[i][0],1)
	if to=="settings":
		zone = g.records.get_value("shop","any",0)

func back_key():
	# One step back.
	match mode:
		"menu":
			g.go("main")
		"entry","layout","wifi":
			chosen = mode
			show("menu")
		"id":
			show("entry")
		"twice":
			show("id")
		"name","age","store":
			form[mode] = typed
			show({"name":"id","age":"face","store":"age"}[mode])
		"face":
			show("name")
		"confirm":
			show("store")
		"ask":
			show("confirm")
		"pick":
			show("entry")
		"delete":
			show("pick")
		"settings","card","send":
			chosen = "set" if mode=="settings" else "send"
			show("wifi")
		"closed":
			show("ranking" if from_rank else "wifi")
		"ranking":
			g.go("chart")
	g.queue_redraw()

var from_rank = false

func ranking():
	# Opened by eCDP Ranking on a crew member's chart.
	from_rank = true
	g.go("mgr")
	from_rank = true
	show("ranking")

func enter():
	from_rank = false
	open()

func process(dt):
	clock += dt*60
	said = maxf(0,said-dt*60)
	if wait>0:
		wait -= dt*60
		if wait<=0:
			if mode=="link":
				g.sound.play(0,1,FAIL)
				show("closed")
			else:
				show("entry")

func taken(id):
	return g.crew.everyone().any(func(i): return g.records.get_value(g.crew.section(i),"id","")==id)

func register():
	var i = g.crew.add(form.name,form.face)
	if i<0:
		return
	for k in ["id","age","store"]:
		g.records.set_value(g.crew.section(i),k,form[k])
	if g.crew.everyone().size()==1:
		g.records.set_value("crew","now",i)
	g.save_records()

func erase(i):
	g.records.erase_section(g.crew.section(i))
	var left = g.crew.everyone()
	if g.crew.now()==i and not left.is_empty():
		g.records.set_value("crew","now",left[0])
	g.save_records()

# --- what can be touched on each screen --------------------------------------------------------------------------

func keys():
	# Each key: name, picture, place, how far its label is from the middle, label, usable.
	var out = []
	var full = typed.length()>=length()
	var ready = typed.length()==length() if mode!="name" else typed!=""
	if kana:
		var board = HIRA if hira else KATA
		for i in 50:
			if board[i]!="_":
				out.append([board[i],"key1",56+i%10*20,20+i/10*24,0,board[i],true])
		out.append_array([["voiced","key2",24,20,1,"゛",VOICED.has(last)],["half","key3",23,44,3,"゜",HALF.has(last)],["。","key2",24,68,1,"。",true],["、","key2",24,92,1,"、",true],
			["small","key2",24,116,1,"ぁ",SMALL.has(last)],["turn","key2",24,140,1,"ア" if hira else "あ",true],["abc","key3",64,140,3,"ABC",true],
			["space","key5",123,140,5,"Space",true],["delete","key5",202,140,5,"Delete",true],["done","key5",126,164,5,"Done",ready]])
	else:
		var letters = mode in ["id","name"]
		var name = mode=="name"
		var board = UPPER if upper else UPPER.to_lower()
		for i in 36:
			out.append([board[i],"key1",40+i%10*20,30+i/10*24,0,board[i],i<10 or letters])
		out.append_array([["space","key5",190,102,5,"Space",name],["hira","key3",50,126,3,"あ",name],["kata","key3",90,126,3,"ア",name],["case","key4",130,126,5,"lower" if upper else "UPPER",name],
			["delete","key5",190,126,5,"Delete",true],["done","key5",126,158,5,"Done",ready]])
	return out

func length():
	return 2 if mode=="age" else 6

func bars():
	# White bars: name, height, words, usable.
	match mode:
		"entry":
			var n = g.crew.everyone().size()
			return [["new",52,"Register New Member",n<10],["erase",100,"Delete Crew Member",n>0]]
		"confirm":
			return [["yes",96,"Confirm",true]]
		"ask","delete":
			return [["yes",72,"OK",true],["no",120,"No",true]]
		"wifi":
			return [["send",64,"Send Progress Data",true],["set",104,"Connection Settings",true]]
		"card","send":
			return [["yes",64,"Yes",true],["no",104,"No",true]]
		"ranking":
			return [["rank",144,"Receive Ranking",true]]
	return []

func has_back():
	return not mode in ["ask","delete","card","send","link","saved","erased"]

func under(p):
	if has_back() and near(p,18,174,42,42):
		return "back"
	if mode=="menu":
		for k in TILES:
			if near(p,TILES[k][0],TILES[k][1],TILES[k][2],TILES[k][3]):
				return k
	for b in bars():
		if b[3] and near(p,128,b[1],180,28):
			return b[0]
	if mode in ["id","name","age","store"]:
		for k in keys():
			if k[6] and near(p,k[2],k[3],SIZES[k[1]].x,SIZES[k[1]].y):
				return k[0]
	if mode=="face":
		if near(p,83,165,34,22):
			return "male"
		if near(p,124,165,34,22):
			return "female"
		if near(p,195,165,78,22):
			return "done"
		for i in 8:
			if near(p,44+i%4*56,48+i/4*64,54,62):
				return "face%d" % i
	if mode=="layout":
		for i in 3:
			for k in 2:
				if near(p,108+36*k,PAIRS[i][2]+k,36,26):
					return "pair%d%d" % [i,k]
		if near(p,122,170,46,42):
			return "save"
	if mode=="settings":
		for k in 2:
			if near(p,104+54*k,80,44,30):
				return "zone%d" % k
		if near(p,90,142,84,36):
			return "save"
		if near(p,176,142,64,36):
			return "setup"
	return ""

func press(p):
	hand = under(ds(p))
	if mode=="pick":
		g.crew.press(p)

func move(p):
	if mode=="pick":
		g.crew.move(p)

func release(p,dragged):
	p = ds(p)
	var held = hand
	hand = ""
	if mode in ["closed","twice"] and held!="back":
		back_key()
		return
	if held!="":
		if under(p)==held:
			act(held)
		return
	if mode=="pick" and not dragged:
		if g.crew.scroll_tap(p):
			return
		for r in 3:
			if near(p,128,38+60*r,180,56) and g.crew.used(g.crew.top+r):
				doomed = g.crew.top+r
				g.sound.play(0,1,SELECT)
				show("delete")
				return

func play(n):
	g.sound.play(0,1,n)

func act(what):
	if what=="back":
		play(BACK)
		back_key()
		return
	match mode:
		"menu":
			if chosen!=what:
				chosen = what
				play(SELECT)
			elif what in ["verify","wifi"] and g.crew.everyone().is_empty():
				chosen = "none"
				play(NO)
			else:
				play(OK)
				if what=="verify":
					g.crew.verify()
				else:
					show(what)
		"entry":
			play(OK)
			if what=="new":
				var one = g.crew.everyone()
				form = {"id":"","name":"","face":8,"age":"","store":g.records.get_value(g.crew.section(one[0]),"store","") if not one.is_empty() else ""}
				show("id")
			else:
				show("pick")
		"id","name","age","store":
			type(what)
		"face":
			if what=="done":
				play(OK)
				show("age")
			else:
				play(KEY)
				form.face = 8 if what=="female" else 0 if what=="male" else form.face/8*8+int(what[4])
		"confirm":
			play(OK)
			show("ask")
		"ask":
			play(OK)
			if what=="yes":
				register()
				show("saved")
			else:
				show("confirm")
		"delete":
			play(OK)
			if what=="yes":
				erase(doomed)
				show("erased")
			else:
				show("pick")
		"layout":
			if what=="save":
				play(OK)
				for i in 3:
					g.records.set_value("shop",PAIRS[i][0],picks[i])
				g.save_records()
				said = 60.0
			else:
				play(SELECT)
				picks[int(what[4])] = int(what[5])
		"wifi":
			if chosen!=what:
				chosen = what
				play(SELECT)
			else:
				play(OK)
				show("card" if what=="send" else "settings")
		"card","send":
			play(OK if what=="yes" else BACK)
			if what=="yes":
				show("send" if mode=="card" else "link")
			else:
				back_key()
		"settings":
			if what.begins_with("zone"):
				play(SELECT)
				zone = int(what[4])
			elif what=="save":
				play(OK)
				g.records.set_value("shop","any",zone)
				g.save_records()
				said = 60.0
			else: # the console's own settings, which are gone with the service
				play(FAIL)
				show("closed")
		"ranking":
			play(OK)
			show("link")

func type(what):
	var before = last
	last = ""
	match what:
		"done":
			play(OK)
			if mode=="id" and taken(typed):
				form.id = ""
				show("twice")
				return
			form[mode] = typed
			show({"id":"name","name":"face","age":"store","store":"confirm"}[mode])
			return
		"delete":
			typed = typed.left(-1) if typed!="" else ""
		"voiced","half","small":
			typed = typed.left(-1)+{"voiced":VOICED,"half":HALF,"small":SMALL}[what][before]
		"turn":
			hira = not hira
		"abc":
			kana = false
		"hira","kata":
			kana = true
			hira = what=="hira"
		"case":
			upper = not upper
		_:
			if typed.length()>=length():
				return
			typed += " " if what=="space" else what
			last = what
	play(KEY)

# --- drawing -------------------------------------------------------------------------------------------------

func hint(s,x,y,w=236,color=Color.WHITE):
	lines(s,x,y,w,color)

func draw():
	back("w_top")
	for i in STARS.size():
		g.soc.pic("star%d" % i,STARS[i][0],STARS[i][1],0,clock)
	var place = {"menu":["MGR Mode","t_mgr"],"layout":["Store Layout","t_layout"],"wifi":["Wi-Fi Network","t_wifi"],"settings":["Wi-Fi Network","t_wifi"],"card":["Wi-Fi Network","t_wifi"],"send":["Wi-Fi Network","t_wifi"],
		"link":["Wi-Fi Network","t_wifi"],"closed":["Wi-Fi Network","t_wifi"],"ranking":["eCDP Ranking","t_rank"]}.get(mode,["Crew Entry","t_entry"])
	g.crew.title(place[0],func(): pic(place[1],256,192))
	back("mgr_kana" if mode=="name" and kana or mode=="face" else "mgr_keys" if mode in ["id","name","age","store"] else "w_low",DOWN)
	match mode:
		"menu":
			draw_menu()
		"entry":
			hint(ASK.entry,128,90)
			var n = g.filled("%d/10 crews",g.crew.everyone().size())
			text(n,129,173,200,DARK,DOWN,"c",true)
			text(n,128,172,200,Color("ff9cce"),DOWN,"c",true)
		"twice":
			hint(ASK.twice,128,90)
		"id","name","age","store":
			hint(ASK[mode],128,90)
			draw_keys()
		"face":
			draw_faces()
		"confirm","ask","saved":
			draw_card(form)
			hint(ASK[mode],170,32,166)
		"delete":
			var s = g.crew.section(doomed)
			draw_card({"id":g.records.get_value(s,"id",""),"name":g.crew.called(doomed),"age":g.records.get_value(s,"age",""),"store":g.records.get_value(s,"store",""),"face":g.crew.face(doomed)})
			hint(ASK.delete,170,23,166)
		"pick","erased":
			hint(ASK[mode],128,90)
			g.crew.draw_list(-1)
		"layout":
			draw_layout()
		_:
			draw_wifi()
	for b in bars():
		var on = hand==b[0] or mode=="wifi" and chosen==b[0]
		pic("bar_off" if not b[3] else "bar_on" if on else "bar",128,b[1],DOWN)
		if b[0]=="send":
			pic("disk",62,b[1],DOWN)
		text(b[2],128,b[1],110 if mode=="wifi" else 160,GREY,DOWN)
		if mode=="wifi" and on and chosen==b[0]:
			pic("frame",128,b[1],DOWN)
			pic("row_pen",198,b[1]+1,DOWN)
	draw_steps()
	if said>0:
		lines("Settings saved.",128,72,236,Color.WHITE,0,13,WINE)
	if has_back():
		home("back_on" if hand=="back" else "back")

func draw_menu():
	if chosen=="none":
		hint("Crew not registered",128,96)
	elif chosen!="":
		hint(TILES[chosen][4],128,96)
	for k in TILES:
		var t = TILES[k]
		var on = chosen==k
		pic(("" if g.lang=="en" else "b_")+k+("_on" if on else ""),t[0],t[1],DOWN)
		if g.lang!="en":
			word(t[5],t[6],30,PINK,t[7],DOWN)
		if on:
			pic("f_"+k,t[0],t[1],DOWN)
			pic("pen",t[0]+t[2]/2-24,t[1]+10,DOWN)

func draw_steps():
	var n = {"id":1,"twice":1,"name":2,"face":3,"age":4,"store":5,"confirm":6,"ask":6}.get(mode,0)
	if n==0:
		return
	pic("steps",0,0)
	for k in range(1,7):
		text(str(k),k*21+1,10,20,Color.WHITE if k==n else Color.BLACK,0,"c",true)
	pic("next",n*21+4,12)

func draw_keys():
	var n = length()
	var x = 80 if n==6 else 120
	for i in n:
		pic("cursor" if i==typed.length() else "slot",x+20*i,120)
		if i<typed.length():
			text(typed[i],x+20*i,120,20,Color.WHITE,0,"c",true)
	for k in keys():
		var on = hand==k[0]
		pic(k[1]+("_on" if on else ""),k[2],k[3],DOWN)
		var c = FAINT if not k[6] else WINE if on or k[0]=="done" else GREY
		text(k[5],k[2]+k[4],k[3],SIZES[k[1]].x-8 if k[1]!="key1" else 18,c,DOWN,"c",k[5].length()==1 or k[5]=="ABC")

func draw_faces():
	pic("body%d" % form.face,72,106)
	known(FACE)
	var all = g.translated(FACE).split("\n")
	for i in all.size():
		text(all[i],250 if g.rtl() else 127,96+13*i,124,Color.WHITE,0,"r" if g.rtl() else "l",true)
	var set = form.face/8*8
	for i in 8:
		var x = 44+i%4*56
		var y = 44+i/4*64
		pic("face_on" if hand=="face%d" % i else "face",x,y,DOWN)
		pic("head%d" % (set+i),x+3,y+12,DOWN)
	for e in [["male","M",83,set==0],["female","F",124,set==8]]:
		pic("key2_on" if hand==e[0] else "key2",e[2],165,DOWN)
		text(e[1],e[2]+1,165,28,FAINT if e[3] else GREY,DOWN)
	pic("key5_on" if hand=="done" else "key5",192,165,DOWN)
	text("Complete",197,165,64,WINE,DOWN)

func draw_card(who):
	pic("body%d" % who.face,56,106)
	pic("panel",170,94)
	text("Registration",170,54.5,130,Color.BLACK)
	var all = [["Crew ID",who.id],["Name",who.name],["Age",who.age],["Shop No.",who.store]]
	for i in 4:
		text(all[i][0],150,79.5+16*i,48,WINE,0,"r")
		text(all[i][1],166,79.5+16*i,76,Color.BLACK,0,"l",true)

func draw_layout():
	hint("Set Prep Direction\nBagging Station Direction\n& Fry Dispenser Settings",128,116)
	pic("l_panel",128,94,DOWN)
	for i in 3:
		text(PAIRS[i][1],128,PAIRS[i][2]-18,140,GREY,DOWN)
		for k in 2:
			pic("l_"+PAIRS[i][3+k]+("_on" if picks[i]==k else ""),108+36*k,PAIRS[i][2]+8+k,DOWN)
	pic("l_save_on" if hand=="save" else "l_save",122,170,DOWN)
	word("Save",Rect2(109,161,28,18),24,GREY,1,DOWN,"c",Color.TRANSPARENT)

func draw_wifi():
	match mode:
		"wifi":
			if chosen!="":
				hint("Send the crew progress data." if chosen=="send" else "Change the Wi-Fi connection options.",128,96)
		"card":
			hint(CARD,128,92)
		"send":
			hint(SEND,128,92)
		"settings":
			if said<=0:
				hint("The game will only connect\nin a Nintendo zone." if zone==0 else "The game will connect in\nany access points.",128,96)
			pic("w_panel",128,66,DOWN)
			text("Connection Limit",128,51.5,130,Color.BLACK,DOWN)
			pic("w_on_on" if zone==0 else "w_on",100,81,DOWN)
			pic("w_off_on" if zone==1 else "w_off",156,81,DOWN)
			pic("w_save_on" if hand=="save" else "w_save",88,143,DOWN)
			text("Save",88,143,64,GREY,DOWN)
			pic("w_set_on" if hand=="setup" else "w_set",177,143,DOWN)
			known("Wi-Fi Setup")
			word("Wi-Fi Setup",Rect2(172,131,32,24),22,GREY,2,DOWN,"c",Color.TRANSPARENT)
		"link","closed":
			pic("ds",42,80,DOWN)
			pic("server",216,80,DOWN)
			if mode=="link":
				pic("wave",128,80,DOWN)
				if not from_rank:
					text("1/3",128,150,60,Color.WHITE,0,"c",true)
				lines("Connected to Wi-Fi.\nPlease wait...",128,158,236,Color.WHITE,DOWN)
			else:
				hint(CLOSED,128,90)
				pic("cross",128,80,DOWN)
				lines("Disconnected from Wi-Fi.",128,158,236,Color.WHITE,DOWN)
			pic("signal",240,16,DOWN)
		"ranking":
			hint("Top 10 Crews\n& Your Ranking",128,96)
			lines("No ranking data received.",128,80,236,Color.WHITE,DOWN)
