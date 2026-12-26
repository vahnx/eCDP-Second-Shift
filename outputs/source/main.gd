extends Node2D

var launcher = preload("res://launcher.gd").new(self)

const hooks = [Vector2(418,498),Vector2(418,416),Vector2(322,498),Vector2(322,416)]
const reviews = {"fries":["fries","p1","p2","p3","p4","p5"],"hash":["hc0","hc1","hc2","hc3","hc4"],"egg":["ec0","ec1","ec2","ec3","ec4"],"lot":["lc0","lc1","lc2"],"muf":["mc0","mc1","mc2","mc3","mc4"],"sau":["sc0","sc1","sc2","sc3","sc4","sc5"],"ten":["t_card0","t_card1","t_card2","t_card3","t_card4","t_card5"],"four":["f_card0","f_card1","f_card2","f_card3","f_card4","f_card5"],"teri":["k_card0","k_card1","k_card2","k_card3","k_card4","k_card5"],"bacon":["b_card0","b_card1","b_card2","b_card3"],"fish":["p_card0","p_card1","p_card2","p_card3","p_card4"],"cheese":["c_card0","c_card1","c_card2","c_card3","c_card4"],"big":["g_card0","g_card1","g_card2","g_card3","g_card4"],"mcteri":["y_card0","y_card1","y_card2","y_card3","y_card4"],"filet":["o_card0","o_card1","o_card2","o_card3","o_card4"],"qp":["q_card0","q_card1","q_card2","q_card3","q_card4"],"dq":["d_card0","d_card1","d_card2","d_card3","d_card4"],"emc":["z_card0","z_card1","z_card2","z_card3","z_card4"],"counter":["v_fc_card0","v_fc_card1","v_fc_card2","v_fc_card3","v_fc_card4"],"drive":["v_dt_card0","v_dt_card1","v_dt_card2","v_dt_card3","v_dt_card4"]}
# The Self Study list, in the order of the supplied game. Entries without a key are not playable yet.
const study_list = [["fries","French Fries"],["hash","Hashbrowns"],["lot","Lot & Lobby"],["egg","Eggs"],["muf","English Muffins"],["sau","Sausage Patty"],["bacon","Canadian Bacon"],["ten","10:1 Patty"],["four","4:1 Patty"],["teri","Teriyaki Patty"],["emc","Egg McMuffin"],["cheese","Cheeseburger"],["big","Big Mac"],["qp","Quarter Pounder"],["dq","Double Quarter Pounder"],["mcteri","Teriyaki McBurger"],["filet","Filet-O-Fish"],["fish","Fish Portions"],["counter","Front Counter"],["drive","Drive-Thru"]]
const choices = {"fries":"choice","hash":"choice_hash","egg":"choice_egg","lot":"choice_lot","muf":"choice_muf","sau":"choice_sau","ten":"t_choice","four":"f_choice","teri":"k_choice","bacon":"b_choice","fish":"p_choice","cheese":"c_choice","big":"g_choice","mcteri":"y_choice","filet":"o_choice","qp":"q_choice","dq":"d_choice","emc":"z_choice","counter":"v_fc_choice","drive":"v_dt_choice"}
const ends = {"fries":"fries_end","hash":"h_end","egg":"e_end","muf":"m_end","sau":"s_end","ten":"t_end","four":"f_end","teri":"k_end","bacon":"b_end","fish":"p_end","cheese":"c_end","big":"g_end","mcteri":"y_end","filet":"o_end","qp":"q_end","dq":"d_end","emc":"z_end"}
const KNOB = 13.25 # the scroll knob moves this far for one row
const PASS = 90 # 89 shows Try Again, 90 shows GoodJob in the supplied game
const targets = {"slide":Vector2(488,496),"vat":Vector2(402,644),"lower":Vector2(438,730),"fast":Vector2(470,426),"shake":Vector2(402,554),"lift":Vector2(401,625),"resume":Vector2(470,426),
 "alarm":Vector2(424,720),"drain":Vector2(404,638),"transfer":Vector2(492,516),
 "tray":Vector2(254,415),"tip":Vector2(133,644),"returning":Vector2(30,530),
 "hang":Vector2(402,490),"right":Vector2(470,570),"salt":Vector2(416,725),
 "mix":Vector2(230,720),"filled":Vector2(388,625)}
const hints = {
 "freezer":"Drag the bag up to the baskets",
 "fill":"Pour twice into each basket",
 "rack":"Drag a handle to the pink hook",
 "slide":"Slide the basket to the right",
 "vat":"Lower into the right side of the vat",
 "lower":"Tap the far right timer",
 "fast":"Tap Fast Forward",
 "shake":"Lift the basket out of the oil",
 "lift":"Shake up and down, then lower",
 "resume":"Fast-forward to the alarm",
 "alarm":"Tap the flashing timer",
 "drain":"Lift and hold above the oil for 5 seconds",
 "transfer":"Slide the basket right",
 "tray":"Start the holding timer",
 "tip":"Tip the basket into the left tray",
 "returning":"Slide the empty basket left",
 "hang":"Hang the basket on the bar",
 "right":"Tap the right edge or press Right",
 "salt":"Drag the shaker over the fries",
 "mix":"Move the scoop up and down in the fries",
 "bag":"Drag a carton to the fries and shake sideways",
 "filled":"Place the full carton in the rack"
}
# Station pictures carry no words. scene() writes these on top through strings.dat.
const stations = {
 "Potato Freezer":"freezer three four full rack slide h_bag h_freezer",
 "Frier-1\n(Potatoes)":"vat dip lower fast clock shake lift resume alarm drain transfer hang right h_vat h_oil h_timer h_ff h_alarm h_hung",
 "Bagging Table":"tray tip dump returning arches salt scoop mix loaded fries_end h_table0 h_table h_pile h_s1 h_s2 h_s3 h_end",
 "Egg Cooker\n(Egg Table)":"e_closed e_open e_1 e_2 e_3 e_4 e_5 e_6 e_shut e_timer e_tray e_stop e_cooked e_rings e_p1 e_p2 e_p3 e_p4 e_p5 e_p6 b_0 b_1 b_2 b_3 b_4 b_5 b_6 b_7 b_8 b_9 b_10 b_11 b_12 b_13",
 "HLZ":"b_uhc b_uhc2 b_end o_5 o_6 o_6o o_7o o_8 o_8o o_9 c_hlz g_hlz y_hlz o_hlz c_end g_end y_end o_end q_hlz d_hlz q_end d_end z_10 z_10o z_11 z_11o z_14 z_14o z_15 z_hlz z_end",
 "Bread Cart":"u_rack",
 "Rapid Toaster\n(Rapid Steamer)":"u_toast u_go1 c_out g_out y_out o_out o_open o_in o_lit o_go1",
 "Prep Table":"u_prep c_prep g_prep y_prep o_prep c_go2 g_go2 y_go2 o_go2 c_1 c_1o c_2 c_2o c_4 c_4o c_5 c_6 g_1 g_1o g_2 g_2o g_3 g_3o g_4o g_6 g_7 g_8 y_1 y_1o y_2 o_1 o_1o o_2 q_prep q_lay q_go2 q_1 q_1o q_2 q_2o q_3 q_3o q_4o q_5 q_6 d_lay d_go2 d_1 d_1o d_2 d_2o d_3 d_3o d_4o d_5 d_6",
 "Reach-In Freezer":"p_1 p_2 p_3 p_4 p_5 p_10 p_11 p_12 p_13 p_14 p_15 p_16",
 "Frier-2\n(McNuggets)":"p_6 p_7 p_8 p_9 p_back p_ff p_clock",
 "UHC (UHC Table)":"e_cab e_end m_uhc m_uhc2 m_end s_uhc s_uhc2 s_end t_uhc t_uhc2 t_end f_uhc f_uhc2 f_end k_uhc k_uhc2 k_end p_uhc p_uhc2 p_end c_7 c_8 c_8o c_9o c_11 c_11o c_12 c_uhc2 g_9 g_10 g_10o g_11o g_12o g_13 g_13o g_14 g_14o g_15 g_uhc2 y_5 y_6 y_6o y_7o y_8 y_8o y_9o y_10 y_10o y_11 y_uhc2 o_uhc q_7 q_8 q_8o q_9o q_10 q_10o q_12 q_12o q_13 q_uhc2 d_7 d_8 d_8o d_9o d_10 d_10o d_12 d_12o d_13 d_uhc2 d_11 d_11o z_1 z_2 z_3 z_4 z_5 z_6 z_7 z_7o z_9o",
 "Clamshell Grill":"s_shut s_open s_grill s_raw s_shut2 s_c0 s_c1 s_c2 s_c3 s_c4 s_d0 s_d1 s_d2 s_d3 s_d4 s_e0 t_raw t_e0 t_c0 t_c1 t_c2 t_c3 t_c4 t_d0 t_d1 t_d2 t_d3 t_d4 t_n0 f_raw f_e0 f_c0 f_c1 f_c2 f_c3 f_d0 f_d1 f_d2 f_d3 f_n0 k_raw k_e0 k_c0 k_c1 k_c2 k_c3 k_c4 k_d0 k_d1 k_d2 k_d3 k_d4",
 "Grillside Freezer":"s_frz",
 "Muffin Toaster":"m_0 m_1 m_2 m_3 m_shut m_knob m_low m_tray m_tray2 m_mid m_toast m_oiled m_crown m_heel m_in m_in2 m_a0 m_a1 m_a2 m_a3 m_a4 m_a5 m_a6 m_b1 m_b2 m_b3 m_b4 m_b5 m_b6 m_c1 m_c2 m_c3 m_c4 m_c5 m_c6 m_d0 m_d1 m_d2 m_d3 m_d4 m_d5 m_d6 m_d7 m_f1 m_f2 m_f3 m_f4 m_f5 m_f6 m_f7"
}
const bars = {"slide":"Please slide basket to right.","fast":"Press Fast Forward.","resume":"Press Fast Forward.","right":"Press right on the D-pad.","s_open":"Press right on the D-pad.","p_4":"Please slide basket to left.","p_5":"Please slide basket to left.","p_14":"Please slide basket to left.","p_15":"Please slide basket to left.","p_back":"Please slide basket to right.","p_ff":"Press Fast Forward.","u_go1":"Press right on the D-pad.","o_go1":"Press right on the D-pad.","c_go2":"Press left on the D-pad.","g_go2":"Press left on the D-pad.","y_go2":"Press left on the D-pad.","o_go2":"Press left on the D-pad.","q_go2":"Press left on the D-pad.","d_go2":"Press left on the D-pad."}
const skips = {"fast":Color("717171"),"resume":Color("717171"),"h_timer":Color("717171"),"clock":Color("ba1869"),"h_ff":Color("ba1869"),"p_ff":Color("717171"),"p_clock":Color("ba1869")}
const languages = {"en":"English","zh":"简体中文","zh-TW":"繁體中文","hi":"हिन्दी","es":"Español","ar":"العربية","fr":"Français","bn":"বাংলা","pt":"Português","ru":"Русский","ur":"اردو","id":"Indonesia","de":"Deutsch","ja":"日本語","ko":"한국어","it":"Italiano","tr":"Türkçe","pl":"Polski"}
# These have their own pictures and line breaks. The others share the wordless pictures in blank, and their words
# are written on top and wrapped by the game (words_on and fit).
const drawn = ["en","fr","ja"]
const scripts = {"zh":"cjk","zh-TW":"cjk","ko":"cjk","hi":"devanagari","bn":"bengali","ar":"arabic","ur":"arabic"}
const ink = Color("152743")
const pink = Color("e81b76")
const gold = Color("ffcb48")
var state = "home"
var activity = "fries"
var points = 0
var faults = 0
# The original never charges for a misplaced item. It charges when it has to show a hint, after
# five idle seconds, and takes the points when that step is finished.
const HINT_AFTER = 5.0
const hint_cost = {"fill":1,"rack":1,"slide":1,"vat":1,"lower":1,"alarm":1,"drain":1,"tray":2,"tip":2,"hang":2,"salt":3,"mix":5}
var quiet = 0.0
var hinted = false
var begun = false # the basket, shaker or scoop of this step was picked up, so its first hint is settled
var slips = {} # what letting go halfway costs, each charged once when the step is finished
var carton_cost = {} # each charged once, when the third carton is racked
var arriving = false # a prop of French Fries reached its goal during this touch
var fries3 = preload("res://fries3d.gd").new(self)
var browns = preload("res://hash.gd").new(self)
var hash3 = preload("res://hash3d.gd").new(self)
var eggs = preload("res://egg.gd").new(self)
var lots = preload("res://lot.gd").new(self)
var muffins = preload("res://muf.gd").new(self)
var sausages = preload("res://sau.gd").new(self)
var tens = preload("res://sau.gd").new(self,"ten")
var fours = preload("res://sau.gd").new(self,"four")
var teriyakis = preload("res://sau.gd").new(self,"teri")
var bacons = preload("res://act.gd").new(self,preload("res://bacon.gd").table())
var fishes = preload("res://act.gd").new(self,preload("res://fish.gd").table())
var cheeseburgers = preload("res://act.gd").new(self,preload("res://burger.gd").table("c"))
var bigs = preload("res://act.gd").new(self,preload("res://burger.gd").table("g"))
var mcteris = preload("res://act.gd").new(self,preload("res://burger.gd").table("y"))
var filets = preload("res://act.gd").new(self,preload("res://burger.gd").table("o"))
var quarters = preload("res://act.gd").new(self,preload("res://qp.gd").table("q"))
var doubles = preload("res://act.gd").new(self,preload("res://qp.gd").table("d"))
var mcmuffins = preload("res://act.gd").new(self,preload("res://emc.gd").table())
var counters = preload("res://service.gd").new(self,"counter")
var drives = preload("res://service.gd").new(self,"drive")
# Modern, the remake: its own menu and activities, never reached from Original (see shift.gd)
var modern = preload("res://modern.gd").new(self)
const remakes = ["flurry","shaker","pizza","mcrib","hotcakes","happy","rush","nuggets","drinks","donuts","wraps","pies"] # in the order of LIST in modern.gd
const drafts = ["mcrib","hotcakes","happy","rush","nuggets","drinks","donuts","wraps","pies"] # Modern activities still being tweaked, in English only: their missing translations are listed, not failed on.
# Empty this for a finished build, or test with --final, and missing text fails again.
var untranslated = {} # what was listed
var kitchens = {"flurry":preload("res://flurry.gd").new(self),"shaker":preload("res://shaker.gd").new(self),"pizza":preload("res://pizza.gd").new(self),"mcrib":preload("res://mcrib.gd").new(self),"hotcakes":preload("res://hotcakes.gd").new(self),"happy":preload("res://happy.gd").new(self),"rush":preload("res://rush.gd").new(self),"nuggets":preload("res://nuggets.gd").new(self),"drinks":preload("res://drinks.gd").new(self),"donuts":preload("res://donuts.gd").new(self),"wraps":preload("res://wraps.gd").new(self),"pies":preload("res://pies.gd").new(self),"hash":browns,"egg":eggs,"lot":lots,"muf":muffins,"sau":sausages,"ten":tens,"four":fours,"teri":teriyakis,"bacon":bacons,"fish":fishes,"cheese":cheeseburgers,"big":bigs,"mcteri":mcteris,"filet":filets,"qp":quarters,"dq":doubles,"emc":mcmuffins,"counter":counters,"drive":drives} # activities that run from their own step table
var selected = false
var tile = "exercise" # the highlighted tile of the main menu
var crew = preload("res://crew.gd").new(self)
var check = preload("res://check.gd").new(self)
var soc = preload("res://soc.gd").new(self)
var mgr = preload("res://mgr.gd").new(self)
var quiz = preload("res://quiz.gd").new(self)
var deck = preload("res://deck.gd").new(self)
var noises = preload("res://noises.gd")
const fries_steps = ["freezer","fill","rack","slide","vat","lower","fast","clock","shake","lift","resume","finish_clock","alarm","drain","transfer","tray","tip","dump","returning","hang","right","salt","mix","bag","filled"]
var bells = [] # players for sound effects, so that one does not cut off another
var due = [] # [seconds left, sound] of effects still to come
var rung = [] # what was played, for run_tests
var film = preload("res://film.gd").new(self)
var quizzes = [] # the questions of the Challenge
var from_chart = false # opened from the Recognition Chart, so leaving goes back there
var study_top = 0 # first visible row of the Self Study list
var page = 0
var tex = {}
var lang = "en"
var strings = {}
var sound = preload("res://audio.gd").new()
var tunes = preload("res://audio.gd").new() # the music, so that effects do not cut it off
# Song for each screen, from the original (ecdp-rust Docs, "Sound"). -1 is silence. A screen that is
# not listed keeps what is playing: French Fries keeps the Self Study song, as in the original.
const songs = {"home":4,"main":4,"exercise":4,"check":9,"history":9,"chart":9,"study":9,"review":9,"guide":9,"mgr":9,"challenge":5,"opening":-1,"film":3,
	"egg":3,"muf":3,"lot":3,"counter":3,"drive":3,
	"cheese":10,"big":10,"mcteri":10,"filet":10,"qp":10,"dq":10,"emc":10,
	"hash":-1,"sau":-1,"ten":-1,"four":-1,"teri":-1,"bacon":-1,"fish":-1,
	"sound":-1,"modern":9,"flurry":3,"shaker":10,"pizza":10,"mcrib":10,"hotcakes":3,"happy":3,"rush":10,"nuggets":10,"drinks":3,"donuts":3,"wraps":10,"pies":3,"pickup":-1,"packed":-1}
var pos = Vector2.ZERO
var origin = Vector2.ZERO
var held = false
var hold = 0.0
var age = 0.0
var note = ""
var ttl = 0.0
var fills = [0,0,0,0]
var hung = []
var bag = Vector2(275,480)
var grab = -1
var poured = -1
var pour_time = 0.0
var carton = 1
var last_x = 0.0
var crossed = 0
var last_y = 0.0
var strokes = 0
var drain_time = 0.0
var records = ConfigFile.new()
var testing = false
const STATS = "user://practice.cfg"
var questions
var score = 0
var ticket = []
var packed = []
var round_no = 0
var items = ["Double Stack","Spicy Wrap","Veggie Melt","Curly Fries","Lemon Soda","Berry Shake"]
var font = ThemeDB.fallback_font
const DOT = preload("res://pixel.ttf") # original style lettering, also covers Japanese
var pixel = DOT # lettering of the original screens in this language
var rounded = DOT # headings on the pictures
var art = {} # picture: the words on it, for the languages without pictures of their own
var fits = {}
var led = preload("res://led.gd").new()
var labels = {}
var filled_in = {} # text built from a translated pattern, only kept while testing
var problems = {} # missing or overflowing text found while testing

func _ready():
	for title in stations:
		for key in stations[title].split(" "):
			labels[key] = title
	add_child(sound)
	add_child(tunes)
	add_child(led)
	art = JSON.parse_string(FileAccess.get_file_as_string("res://blank/art.dat"))
	testing = "--test" in OS.get_cmdline_user_args()
	if not testing and FileAccess.file_exists(STATS):
		records.load(STATS)
	crew.ensure()
	set_language(records.get_value("settings","language",match_locale(OS.get_locale())))
	get_window().size_changed.connect(_resize_launcher)
	_resize_launcher()
	if testing:
		run_tests()
	else:
		tunes.music(songs.home)

func match_locale(locale):
	# "pt_BR", "zh_TW_#Hant" or "in_ID" to one of our languages.
	locale = locale.replace("-","_")
	var code = locale.get_slice("_",0).to_lower()
	if code=="zh" and not locale.contains("Hans"):
		for place in ["Hant","_TW","_HK","_MO"]:
			if locale.contains(place):
				return "zh-TW"
	if code=="in":
		code = "id" # Android's old name for Indonesian
	return code if languages.has(code) else "en"

var loaded_fonts = {} # kept, because a font let go before the frame is shown draws solid blocks

func script_font(code):
	# The font for running text, able to write the whole language.
	if scripts.has(code):
		var file = scripts[code]
		if not loaded_fonts.has(file):
			loaded_fonts[file] = load("res://fonts/"+file+".woff2")
			loaded_fonts[file].fallbacks = [load("res://fonts/noto.woff2"),DOT]
		return loaded_fonts[file]
	return DOT if code=="ja" else ThemeDB.fallback_font

func set_language(code):
	lang = code if languages.has(code) else "en"
	tex.clear()
	fits.clear()
	var path = "res://"+lang+"/strings.dat"
	strings = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else {}
	path = "res://"+lang+"/check.dat"
	questions = JSON.parse_string(FileAccess.get_file_as_string(path if FileAccess.file_exists(path) else "res://en/check.dat"))
	path = "res://"+lang+"/quiz.dat"
	quizzes = JSON.parse_string(FileAccess.get_file_as_string(path if FileAccess.file_exists(path) else "res://en/quiz.dat"))
	font = script_font(lang)
	pixel = DOT
	rounded = DOT
	if scripts.has(lang):
		pixel = font
		rounded = font
	elif not lang in drawn:
		rounded = load("res://fonts/round.ttf")
		if lang in ["pl","tr","ru"]:
			pixel = load("res://fonts/noto.woff2") # the dot lettering lacks some of their letters
			pixel.fallbacks = [DOT]
	if ResourceLoader.exists("res://"+lang+"/font.ttf"):
		font = load("res://"+lang+"/font.ttf")
	queue_redraw()

func choose_language(code):
	set_language(code)
	records.set_value("settings","language",lang)
	if not testing:
		records.save(STATS)

func picture(key):
	if not tex.has(key):
		var f = "res://"+lang+"/"+key+".png"
		if not ResourceLoader.exists(f):
			f = "res://"+("en" if lang in drawn or not art.has(key) else "blank")+"/"+key+".png"
		tex[key] = load(f)
	return tex[key]

# --- words of the languages without pictures of their own ----------------------------------------------------

func rtl():
	return lang in ["ar","ur"]

func pieces(line):
	# Where a line may break: after a space, and in Chinese and Japanese between characters but not before closing marks.
	if not lang in ["zh","zh-TW","ja"]:
		return Array(line.split(" ",false)).map(func(w): return w+" ")
	var out = []
	for i in line.length():
		var c = line[i]
		var before = line[i-1] if i>0 else ""
		var joined = c.unicode_at(0)<0x2e80 and before!="" and before.unicode_at(0)<0x2e80 and before!=" "
		if i>0 and (joined or c in "，。！？：；、）」》”…～ ■]ーっゃゅょッャュョ・" or before in "（「《“■["):
			out[-1] += c
		else:
			out.append(c)
	return out

func wrapped(s,w,size,f):
	# The lines of a text at this size, or nothing if a single word is too wide.
	var out = []
	for line in s.split("\n"):
		if width(line,size,f)<=w:
			out.append(line)
			continue
		var now = ""
		for piece in pieces(line):
			if width(piece.strip_edges(),size,f)>w:
				return []
			if now!="" and width((now+piece).strip_edges(),size,f)>w:
				out.append(now.strip_edges())
				now = ""
			now += piece
		out.append(now.strip_edges())
	return out

func width(line,size,f):
	return f.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x

func fit(s,w,rows,gap,size,least,f):
	# Largest size at which a text fits rows lines of the given pitch: its lines, that size and its own pitch.
	# Smaller letters may stand closer, so more lines fit.
	var id = [s,w,rows,gap,size,f]
	if not fits.has(id):
		var tight = 1.45 if scripts.has(lang) else 1.25
		var found = {}
		for n in range(size,7,-1):
			var lines = wrapped(s,w,n,f)
			if lines.size()>0 and (lines.size()<=rows or lines.size()*n*tight<=rows*gap):
				found = {"lines":lines,"size":n,"gap":minf(gap,rows*gap/float(lines.size()))}
				break
		if testing and (found.is_empty() or found.size<least):
			problems[lang+" does not fit: "+s] = true
		fits[id] = found if not found.is_empty() else {"lines":[s],"size":8,"gap":gap}
	return fits[id]

func write(found,x,y,w,align,f,color,edge=null,outline=0):
	# Lines from fit(). Right-to-left text keeps its block at the left but lines up at its right side.
	var widest = 0.0
	for line in found.lines:
		widest = maxf(widest,width(line,found.size,f))
	for i in found.lines.size():
		var spare = width(found.lines[i],found.size,f)
		var left = x
		if align=="c":
			left = x+(w-spare)/2
		elif align=="r":
			left = x+w-spare
		elif rtl():
			left = x+widest-spare
		var at = Vector2(left,y+i*found.gap)
		if outline>0:
			draw_string_outline(f,at,found.lines[i],HORIZONTAL_ALIGNMENT_LEFT,-1,found.size,outline,edge)
		draw_string(f,at,found.lines[i],HORIZONTAL_ALIGNMENT_LEFT,-1,found.size,color)

func words_on(key,at=Vector2.ZERO,region=Rect2(0,0,512,768),tint=Color.WHITE,stretch=1.0):
	if lang in drawn or not art.has(key):
		return
	for e in art[key]:
		var b = Rect2(e.box[0],e.box[1],e.box[2]-e.box[0],e.box[3]-e.box[1])
		if not region.encloses(b):
			continue
		var s = translated("@"+e.word)
		if testing and s=="@"+e.word:
			problems[lang+" missing: "+s] = true
		var f = rounded if e.font=="round" else pixel
		var pitch = e.size*(1.4 if scripts.has(lang) else e.gap)
		var rows = maxi(1,int((b.size.y+e.size*0.3)/pitch))
		if e.has("title") or e.has("led"):
			rows = 1
		var found = fit(s,b.size.x,rows,maxf(pitch,b.size.y/rows) if rows==1 else pitch,int(e.size),mini(int(e.least),10),f)
		if e.word=="study":
			# The tile name on one line, when that comes out larger.
			var one = fit(translated("@t_study"),b.size.x,1,b.size.y,int(e.size),0,f)
			if one.size>found.size:
				found = one
		var n = found.lines.size()
		var y = b.position.y+b.size.y/2-(n-1)*found.gap/2+found.size*0.36
		if e.valign=="t":
			y = b.position.y+found.size*(1.05 if scripts.has(lang) else 0.88)
		elif e.valign=="b":
			y = b.end.y-found.size*0.2
		var place = at-region.position if region.position!=Vector2.ZERO else at
		var left = place.x+b.position.x
		if e.has("led"):
			write({"lines":found.lines,"size":found.size,"gap":found.gap},left,place.y+y,b.size.x,"c",f,Color(e.edge),Color(e.edge),18)
			led.show_words(found.lines[0],Vector2(left+(b.size.x-width(found.lines[0],found.size,f))/2,place.y+y),f,found.size,Color(e.fill),Vector2(130,574) if key=="finish_word" and at==Vector2.ZERO else Vector2.ZERO,stretch)
		else:
			write(found,left,place.y+y,b.size.x,e.align,f,Color(e.fill)*tint,Color(e.edge)*tint,int(e.stroke*2))

func paint(key,at=Vector2.ZERO,tint=Color.WHITE):
	# A picture that may have words of its own.
	draw_texture(picture(key),at,tint)
	words_on(key,at,Rect2(0,0,512,768),tint)

func save_records():
	if not testing and records.save(STATS)!=OK:
		message("Could not save practice history")

func go(next):
	if next in ["home","main","exercise","history","chart"]:
		from_chart = false
	if next=="history":
		crew.manager = false
	if next=="mgr":
		mgr.enter()
	if next=="challenge":
		quiz.enter()
	if next=="sound":
		deck.open()
	elif state=="sound":
		deck.adapt(true)
	if next=="opening":
		film.opening()
	if next=="history" and state!="chart":
		crew.open_history()
	if next=="chart" and state!="history":
		crew.open_chart(false)
	if next=="study" and state=="exercise":
		study_top = 0
	if next=="check":
		check.open()
	if next=="done" and activity=="counter":
		tunes.music(-1) # Front Counter ends in silence
	tunes.music(songs.get(next,tunes.song))
	quiet = 0.0
	# A hint shown before the first pour, or before sliding the empty basket back, still counts.
	if not (state=="freezer" and next=="fill" or state=="returning" and next=="hang"):
		hinted = false
	begun = false
	slips.clear()
	if next=="finish":
		bell(noises.FINISH)
	elif next!="done" and not next in fries_steps and not kitchens.has(next):
		hush()
	elif noises.FRIES.has(next):
		bell(noises.FRIES[next])
	state = next
	if state == "home":
		launcher.adapt()
	elif get_window().content_scale_aspect == Window.CONTENT_SCALE_ASPECT_EXPAND:
		get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
		if state != "sound":
			get_window().content_scale_size = launcher.PORTRAIT
	if next in ["packed","done"]:
		var key = {"packed":"pickup","done":activity}[next]
		records.set_value(key,"runs",records.get_value(key,"runs",0)+1)
		records.set_value(key,"best",maxi(final_score() if next=="done" else score,records.get_value(key,"best",0)))
		if next=="done" and not activity in remakes:
			crew.best("ses",study_list.find(study_list.filter(func(e): return e[0]==activity)[0]),final_score())
		save_records()
	if next in ["lift","shake"]:
		strokes = 0
	if next=="tray":
		carton = 1
	if next in ["bag","mix"]:
		strokes = 0
		crossed = 0
	if next=="drain":
		drain_time = 0.0
	selected = false
	age = 0
	ttl = 0
	grab = -1
	held = false
	if next=="freezer" or kitchens.has(next):
		points = 0
		faults = 0
		carton_cost.clear()
	if kitchens.has(next):
		kitchens[next].start()
	if next == "freezer":
		fills.fill(0)
		hung.clear()
		strokes = 0
		bag = Vector2(275,480)
	queue_redraw()

# --- sound effects of the activities --------------------------------------------------------------------------

func bell(n,frames=0):
	if frames>0:
		due.append([frames/60.0,n])
		return
	rung.append(n)
	var free = null
	for b in bells:
		if b.voices.is_empty() and b.index>=b.queue.size():
			free = b
	if free==null:
		if bells.size()<8:
			free = preload("res://audio.gd").new()
			add_child(free)
			bells.append(free)
		else:
			free = bells.pop_front()
			bells.append(free)
	free.gain = sound.gain
	free.play(0,1,n)

func noise(s,begin=false):
	# What a step of an activity sounds like. Everything that earns points also gets the OK sound, as in the original.
	if not begin and s.get("pts",0)>0:
		bell(noises.OK)
	for e in noises.at(noises.BEGIN if begin else noises.DONE,state,s):
		bell(e[1],e[0])

func hush():
	due.clear()
	for b in bells:
		b.halt()

func earn(n):
	if n>0 and state in fries_steps:
		bell(noises.OK)
	if hinted:
		if not begun:
			fault(hint_cost.get(state,0))
		elif state=="mix":
			slips["work"] = 5
	hinted = false
	for cost in slips.values():
		fault(cost)
	slips.clear()
	points += n

func fault(n):
	faults += n

func final_score():
	return clampi(points-faults,40,100)

func message(s):
	note = s
	ttl = 1.8
	queue_redraw()

func back():
	sound.halt()
	deck.playing = false
	if state == "home":
		get_tree().quit()
	elif state == "check":
		if check.back():
			go("chart" if from_chart else "exercise")
	elif state == "guide":
		soc.back_key()
	elif state == "mgr":
		mgr.back_key()
	elif state == "challenge":
		quiz.back_key()
	elif state in ["opening","film"]:
		film.skipping = state=="opening"
		film.back_key()
	elif state == "chart" and crew.manager:
		crew.leave_manager()
	elif state == "review" and page > 0:
		page -= 1
		sound.play(0,1,3)
		queue_redraw()
	else:
		var to = {"chart":"history","history":"main","exercise":"main","study":"exercise","review":"study","main":"home","sound":"home","modern":"home","pickup":"modern","packed":"modern","flurry":"modern","shaker":"modern","pizza":"modern","mcrib":"modern","hotcakes":"modern","happy":"modern","rush":"modern","nuggets":"modern","drinks":"modern","donuts":"modern","wraps":"modern","pies":"modern","langs":"home","done":"modern" if activity in remakes else "exercise"}.get(state,"study")
		sound.play(0,1,3)
		go("chart" if from_chart and to in ["study","exercise"] else to)

func _notification(what):
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		back()

func _resize_launcher():
	if state == "home":
		launcher.adapt()

func _input(e):
	if state=="right" and e.is_action_pressed("ui_right"):
		go("salt")
	elif kitchens.has(state) and e.is_action_pressed("ui_right"):
		kitchens[state].right_key()
	elif kitchens.has(state) and e.is_action_pressed("ui_left") and kitchens[state].has_method("left_key"):
		kitchens[state].left_key()
	elif e.is_action_pressed("ui_cancel"):
		back()
	elif state=="home" and launcher.key(e):
		return
	elif state=="sound" and deck.key(e):
		return
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			press(e.position)
		elif held:
			release(e.position)
	elif e is InputEventMouseMotion and held:
		move_pointer(e.position)

func _process(dt):
	if state in ["history","chart"] or state=="main" and selected:
		crew.process(dt)
		queue_redraw()
	if state=="check":
		check.process(dt)
		queue_redraw()
	if state=="guide":
		soc.process(dt)
		queue_redraw()
	if state=="mgr":
		mgr.process(dt)
		queue_redraw()
	if state=="challenge":
		quiz.process(dt)
		queue_redraw()
	if state in ["opening","film"]:
		film.process(dt)
		queue_redraw()
	if state in ["main","exercise"]:
		film.idle += dt*60
		queue_redraw()
	if not (state=="drain" and held and grab==5 and pos.y<594):
		quiet += dt
		if quiet>HINT_AFTER:
			hinted = true
	for i in range(due.size()-1,-1,-1):
		due[i][0] -= dt
		if due[i][0]<=0:
			bell(due.pop_at(i)[1])
	age += dt
	if pour_time>0:
		pour_time -= dt
	if ttl > 0:
		ttl -= dt
		queue_redraw()
	if held:
		hold += dt
		queue_redraw()
	if kitchens.has(state):
		kitchens[state].process(dt)
		queue_redraw()
	if state=="finish":
		if age>=3:
			go("done")
		queue_redraw()
	if state=="done" and age<1:
		queue_redraw()
	if state=="dump" and age>44/60.0: # as long as the original tips the basket
		go("returning")
	if state=="finish_clock":
		if age >= 145/60.0+0.25:
			go("alarm")
		queue_redraw()
	if state == "drain" and held and grab==5 and pos.y<594:
		if drain_time==0:
			bell(noises.DRIP)
		drain_time += dt
		if drain_time>=5:
			earn(8)
			go("transfer")
	if state == "clock":
		if age >= 0.75:
			earn(3)
			go("shake")
		queue_redraw()
	if state == "sound":
		deck.process(dt)
		queue_redraw()
	if state in hints or state == "review":
		queue_redraw()
	fries3.process(dt)
	hash3.process(dt)
	if state=="dump":
		queue_redraw()

func press(p):
	arriving = false
	origin = p
	last_y = p.y
	pos = p
	hold = 0
	held = true
	grab = -1
	if state=="home":
		launcher.keyboard_focus = -1
		launcher.pressed_tile = launcher.tile_at(p)
		queue_redraw()
	elif state in ["history","chart"]:
		crew.press(p)
	elif state=="check":
		check.press(p)
	elif state=="guide":
		soc.press(p)
	elif state=="mgr":
		mgr.press(p)
	elif state=="challenge":
		quiz.press(p)
	elif state=="sound":
		deck.press(p)
	elif state=="modern":
		modern.press(p)
	elif state in ["opening","film"]:
		film.press(p)
	elif kitchens.has(state):
		kitchens[state].press(p)
	elif state=="study" and p.x>452 and absf(p.y-474-study_top*KNOB)<30:
		grab = 9
	elif state=="salt" and p.distance_to(Vector2(415,725))<60:
		grab = 6
		crossed = 0
	elif state=="mix" and p.distance_to(Vector2(215,715))<70:
		grab = 7
	elif state=="bag" and p.distance_to(Vector2(251+carton*34,730))<48:
		grab = 8
		if strokes==0:
			if hinted:
				carton_cost["idle"] = 10
			hinted = false
			quiet = 0.0
		last_x = 0
	elif state == "rack":
		for i in 4:
			if not hung.has(i) and absf(p.x-146-i*78)<39 and p.y>504 and p.y<625:
				grab = i
	elif state == "freezer" and p.y>620 and absf(p.x-316)<85:
		grab = 4
	elif state == "fill" and p.distance_to(bag)<115:
		grab = 4
	elif state == "vat" and p.x<130 and p.y>440 and p.y<595:
		grab = 5
	elif state in ["shake","lift","drain","transfer"] and p.x>325 and p.y>509 and p.y<681:
		grab = 5
	if state in ["drain","salt","mix"] and grab>=5 and not begun:
		if hinted:
			slips["first"] = hint_cost[state]
		hinted = false
		quiet = 0.0
		begun = true
	queue_redraw()

func move_pointer(p):
	var before = strokes
	if kitchens.has(state):
		kitchens[state].move(p)
	if state=="check":
		check.move(p)
	elif state=="guide":
		soc.move(p)
	elif state=="mgr":
		mgr.move(p)
	elif state=="sound":
		deck.move(p)
	elif state=="modern":
		modern.move(p)
	elif state=="history":
		crew.move(p)
	elif grab==9:
		study_top = clampi(roundi((p.y-474)/KNOB),0,study_list.size()-4)
	if grab==6 and p.x<248 and p.y>558:
		# Track alternating crests and troughs in either direction.
		if crossed%2==0 and p.y<644 or crossed%2==1 and p.y>656:
			crossed += 1
			if crossed%2==0:
				bell(0x1f)
	if grab==8 and p.x<234 and p.y>560:
		if last_x==0:
			last_x = p.x
		elif strokes%2==0 and p.x<last_x-24 or strokes%2==1 and p.x>last_x+24:
			strokes += 1
			last_x = p.x
		elif strokes%2==0:
			last_x = maxf(last_x,p.x)
		else:
			last_x = minf(last_x,p.x)
	if state in ["freezer","fill"] and grab in [4,10]:
		# As in the original the bag pours as soon as it is over the next basket, and then goes on with the pen.
		var i = fries3.over_basket(p)
		if i>=0 and i==fills.find(fills.min()) and fills[i]<2 and (grab==4 or i!=poured and fries3.pour_left<=0):
			if state=="freezer":
				go("fill")
				held = true
			grab = 10
			pour(p)
	if (state in ["shake","lift"] and grab==5) or (grab==7 and p.x<220 and p.y>545):
		if strokes%2==0 and p.y<=last_y-36 or strokes%2==1 and p.y>=last_y+36:
			strokes += 1
			last_y = p.y
		elif strokes%2==0:
			last_y = maxf(p.y,last_y)
		else:
			last_y = minf(p.y,last_y)
	if strokes>before:
		if state=="lift" and strokes%2==0:
			bell(0x1a)
		elif state=="mix" and strokes%2==1:
			bell(0x1d)
		elif state=="bag" and strokes%4==1:
			bell(0x1e if strokes==1 else 0x20)
	if grab==8 and before<20 and strokes>=20:
		if hinted:
			carton_cost["slow"] = 5
		hinted = false
		quiet = 0.0
	pos = p
	queue_redraw()
	if held and not arriving and fries3.active() and fries3.arrived(p):
		arriving = true
		release(p)

func back_top():
	# Below the balloon where people talk, so that it does not cover their words.
	return 164 if state in ["counter","drive"]+remakes else 8

func on_back(y):
	return y>back_top()-24 and y<back_top()+82

func release(p):
	if not arriving:
		move_pointer(p)
		if arriving: # that was the last bit of the way, and it is dealt with
			arriving = false
			return
	elif not held:
		return
	held = false
	var drag = grab
	grab = -1
	queue_redraw()
	if state in ["exercise","study","review"] and p.x<76 and p.y>687:
		back()
		return
	if (state in hints or kitchens.has(state)) and p.x<85 and on_back(p.y) and on_back(origin.y):
		back()
		return
	if state in ["history","chart"]:
		crew.release(p,drag==9)
		return
	if state=="check":
		check.release(p)
		return
	if state in ["pickup","packed"] and p.y>690 and p.x<156:
		back()
		return
	if kitchens.has(state):
		kitchens[state].release(p)
		return
	match state:
		"guide":
			soc.release(p)
		"mgr":
			mgr.release(p,drag==9)
		"challenge":
			quiz.release(p)
		"opening","film":
			film.release(p)
		"done":
			if age>0.5 and Rect2(80,514,376,68).has_point(p):
				sound.play(0,1,1)
				page = 0
				go(activity if activity in remakes else "review")
			elif age>0.5 and Rect2(80,594,376,68).has_point(p):
				sound.play(0,1,1)
				go("modern" if activity in remakes else "chart" if from_chart else "exercise")
		"home":
			var tile_index = launcher.tile_at(p)
			if tile_index >= 0 and tile_index == launcher.pressed_tile:
				launcher.activate(tile_index)
			launcher.pressed_tile = -1
		"langs":
			if p.y>690:
				if p.x<170:
					go("home")
			else:
				for i in languages.size():
					if language_box(i).has_point(p):
						sound.play(0,1,1)
						choose_language(languages.keys()[i])
						go("home")
		"main","exercise","study":
			if state=="main" and p.y<100 and p.x<90:
				go("home")
				return
			if state=="main" and crew.tile_at(p)!="":
				var again = selected and tile==crew.tile_at(p)
				tile = crew.tile_at(p)
				selected = true
				sound.play(0,1,1 if again else 2)
				if again:
					go(tile)
				return
			if state=="main" and tile!="exercise":
				tile = "exercise"
				selected = false
			var hit = {"main":Rect2(258,393,242,172),"exercise":Rect2(265,425,217,178),"study":Rect2(78,415,380,80)}[state]
			if state=="study":
				if drag==9:
					return
				if p.x>=458 and p.y>415:
					study_scroll(-1 if p.y<472 else 1 if p.y>696 else 0)
					return
				hit = Rect2(78,415,380,336)
				var other = study_list[study_top+clampi(int((p.y-415)/84),0,3)][0]
				if other!=activity:
					selected = false
					if hit.has_point(p):
						activity = other
			if state=="exercise" and (check.TILE.has_point(p) or soc.TILE.has_point(p)):
				# one tap highlights the tile, the next opens the list
				var which = "check" if check.TILE.has_point(p) else "soc"
				if selected and tile==which:
					sound.play(0,1,check.OK)
					go("check" if which=="check" else "guide")
					if which=="soc":
						soc.open()
				else:
					sound.play(0,1,check.SELECT)
					selected = true
					tile = which
				return
			if state=="exercise" and tile!="exercise":
				tile = "exercise"
				selected = false
			if hit.has_point(p):
				sound.play(0,1,1 if selected else 5 if state=="study" else 2)
				if selected:
					page = 0
					go({"main":"exercise","exercise":"study","study":"review"}[state])
				else:
					selected = true
			else:
				selected = false
				message({"main":"Choose eCDP Exercise","exercise":"Choose Self Study or Self Check","study":"Choose a training area"}[state])
		"review":
			var last = reviews[activity].size()-1
			if page<last and Rect2(380,618,84,86).has_point(p):
				page += 1
				sound.play(0,1,2)
			elif page==last and Rect2(112,483,290,150).has_point(p):
				sound.play(0,1,1)
				go("freezer" if activity=="fries" else activity)
		"freezer":
			if drag==10:
				pass
			elif drag==4 and p.y<615:
				go("fill")
				pour(p)
			else:
				message(hints[state])
		"fill":
			if drag==10:
				pass # poured on the way
			elif drag==4:
				pour(p)
			else:
				message(hints[state])
		"rack":
			if drag>=0 and p.distance_to(hooks[hung.size()])<56:
				hung.append(drag)
				bell(0x12)
				quiet = 0.0
				if hung.size()==4:
					earn(6)
					go("slide")
			else:
				message(hints[state])
		"slide","vat","lower","fast","shake","lift":
			if state=="shake" and drag==5 and strokes>=6 and p.y>592:
				earn(9)
				go("resume")
				return
			var ok = false
			match state:
				"slide": ok = origin.y>384 and origin.x>265 and p.x-origin.x>64
				"vat": ok = drag==5 and p.distance_to(targets.vat)<72
				"lower","fast": ok = p.distance_to(targets[state])<56
				"shake": ok = drag==5 and origin.y-p.y>48
				"lift": ok = drag==5 and strokes>=4 and p.y>592
			if ok:
				earn({"slide":3,"vat":3,"lower":3,"shake":3,"lift":6}.get(state,0))
				go({"slide":"vat","vat":"lower","lower":"fast","fast":"clock","shake":"lift","lift":"resume"}[state])
			else:
				message(hints[state])
		"resume":
			if p.distance_to(Vector2(466,426))<58:
				go("finish_clock")
		"alarm":
			if p.distance_to(Vector2(438,731))<55:
				earn(3)
				go("drain")
		"drain":
			if drag==5:
				slips["work"] = 4
			drain_time = 0
			message(hints[state])
		"transfer":
			if drag==5 and p.x>469:
				go("tray")
			else:
				message(hints[state])
		"tray","tip","returning","hang","right","salt","mix","bag","filled":
			var next = ""
			match state:
				"tray":
					if p.distance_to(targets.tray)<62: next="tip"
				"tip":
					if origin.distance_to(Vector2(75,531))<78 and p.x<250 and p.y>570: next="dump"
				"returning":
					if origin.distance_to(Vector2(128,607))<78 and p.x<60: next="hang"
				"hang":
					if origin.distance_to(Vector2(440,547))<79 and p.distance_to(targets.hang)<66: next="right"
				"right":
					if p.x>400 and p.y>384: next="salt"
				"salt":
					if drag==6 and crossed>=5:
						next="mix"
				"mix":
					if drag==7 and strokes>=7 and p.y<656: next="bag"
				"bag":
					if drag==8 and strokes>=20:
						if on_rack(p):
							next = rack_carton()
						else:
							carton_cost["let go"] = 2
							next = "filled"
				"filled":
					if origin.distance_to(Vector2(143,629))<94 and on_rack(p):
						next = rack_carton()
			if next=="":
				if state=="salt" and drag==6 and not (p.x<248 and p.y>558):
					slips["work"] = 6 # let go on the way to the fries
				if state=="mix" and drag==7 and p.x<220 and p.y>545:
					slips["work"] = 5
				if state=="bag" and drag==8 and last_x!=0:
					carton_cost["slow"] = 5 # a half filled carton costs the same as a slow one
			if next!="":
				earn({"tray":3,"tip":3,"hang":4,"salt":13,"mix":12}.get(state,0))
				if next=="finish":
					earn(21)
					for cost in carton_cost.values():
						fault(cost)
				go(next)
			else:
				message(hints[state])
		"sound": deck.release(p)
		"modern":
			modern.release(p)
		"pickup":
			if p.y>=390 and p.y<660 and packed.size()<3:
				packed.append(int((p.y-390)/90)*2+int(p.x>=256))
			elif p.y>685 and p.x>340 and packed.size()==3:
				packed.sort()
				ticket.sort()
				if packed==ticket:
					score += 1
				round_no += 1
				if round_no==5:
					go("packed")
				else:
					new_ticket()
			elif p.y>685 and p.x>=156:
				packed.clear()
		"packed":
			if p.y>690 and p.x>225:
				go("home")

func study_scroll(rows):
	var to = clampi(study_top+rows,0,study_list.size()-4)
	if to!=study_top:
		study_top = to
		sound.play(0,1,2)

func draw_study():
	# The pictures hold the upper screen and the Back button. The list below is drawn row by row.
	paint(choices[activity] if selected else "study")
	draw_texture(picture("list"),Vector2(0,384))
	part("study",0,692,80,76,Vector2(0,692))
	for i in 4:
		if selected and study_list[study_top+i][0]==activity:
			part("list_sel",0,128*i,392,128,Vector2(76,384+84*i))
	for i in 4:
		var entry = study_list[study_top+i]
		var chosen = selected and entry[0]==activity
		text_line(entry[1],467+84*i,24,Color("595959") if entry[0]!="" else Color("a6a6a6"),138 if chosen else 98,260 if chosen else 340,pixel)
	if study_top==0:
		draw_texture(picture("list_top"),Vector2(462,424))
	if study_top==study_list.size()-4:
		draw_texture(picture("list_end"),Vector2(462,704))
	draw_texture(picture("list_knob"),Vector2(465,458+study_top*KNOB))

func on_rack(p):
	return p.x>=272 and p.y>=562 and p.y<710

func rack_carton():
	bell(0x21)
	bell(noises.OK)
	if carton==3:
		return "finish"
	carton += 1
	return "bag"

func pour(p):
	var i = roundi((p.x-146)/78.0)
	if i>=0 and i<4 and p.y>503 and p.y<640 and fills[i]<2:
		var before = fills.min()
		fills[i] += 1
		quiet = 0.0
		poured = i
		pour_time = 0.42
		bag = Vector2(minf(427,238+i*78),470)
		bell(0x16)
		if fills.min()>before:
			earn(3)
		if fills.min()==2:
			go("rack")
	else:
		bag = Vector2(clampf(p.x,90,427),clampf(p.y,470,540))
		message(hints["fill"])

func new_ticket():
	ticket = [randi_range(0,2),randi_range(0,3),randi_range(4,5)]
	packed = []
	go("pickup")

func translated(s):
	return strings.get(s,s)

func clock(seconds):
	part("clock",98,276,316,104,Vector2(98,276))
	draw_rect(Rect2(190,285,210,78),Color.BLACK)
	text_line("%02d : %02d" % [seconds/60,seconds%60],344,46,Color("ff69af"),190,210)

func draw_score(n=final_score(),good=final_score()>=PASS,lines=[],time=age,wait=0.4):
	# Your Score, for Self Study and Self Check.
	paint("result")
	draw_texture(picture("x_floor"),Vector2(0,384))
	if time<wait and state=="check":
		return
	for i in 2:
		check.pic("row",132,78+40*i,192,0)
		check.text(["Try Again","Finish"][i],132,78+40*i,168,Color("626262"),192)
	if time<wait:
		return
	if lines.is_empty():
		lines = ["Here we go!","Let's challenge the next stage!"] if good else ["Hmmm, sorry...","Review the eCDP and try again!"]
	for i in 2:
		check.text(lines[i],124,42.5+i*13,240,Color.BLACK)
		check.text(lines[i],123,41.5+i*13,240,Color.WHITE)
	var digits = str(n)
	for i in digits.length():
		part("digits",36*int(digits[i]),0 if good else 72,36,72,Vector2(276-36*(digits.length()-i),172))
	paint("pass" if good else "fail",Vector2(170,172))

func draft(s):
	# True for text of an activity that is not translated yet, which is allowed until the build is finished.
	if "--final" in OS.get_cmdline_user_args():
		return false
	for k in drafts:
		if s in kitchens[k].words():
			untranslated[s] = true
			return true
	return false

func filled(pattern,values):
	# Translate the pattern first, then put the numbers in.
	var value = translated(pattern)%values
	if testing:
		filled_in[value] = true
		if lang!="en" and not strings.has(pattern) and not draft(pattern):
			problems[lang+" missing: "+pattern] = true
	return value

func text_line(s,y,size=24,c=Color.WHITE,x=0,w=512,f=font):
	var value = translated(s)
	while size>12 and f.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>w-10:
		size -= 1
	if testing:
		check_text(s,value,size,w,f)
	draw_string(f,Vector2(x,y),value,HORIZONTAL_ALIGNMENT_CENTER,w,size,c)

func check_text(s,value,size,w,f):
	if f.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>w-4:
		problems[lang+" too wide: "+value] = true
	if lang!="en" and not strings.has(s) and not filled_in.has(s) and RegEx.create_from_string("[A-Za-z]{2}").search(s):
		problems[lang+" missing: "+s] = true

func scene(key,at=Vector2.ZERO):
	draw_texture(picture(key),at)
	if labels.has(key):
		if testing and lang!="en" and not strings.has(labels[key]):
			problems[lang+" missing: "+labels[key]] = true
		if not lang in drawn:
			var found = fit(translated(labels[key]),234,2,25,22,13,pixel)
			write(found,at.x+132,at.y+(55 if found.lines.size()==1 else 42),244,"c",pixel,Color.BLACK)
		var lines = [] if not lang in drawn else translated(labels[key]).split("\n")
		for i in lines.size():
			if testing:
				filled_in[lines[i]] = true
			text_line(lines[i],at.y+(55 if lines.size()==1 else 42+i*25),22,Color.BLACK,at.x+132,244,pixel)
	if bars.has(key):
		text_line(bars[key],at.y+350,22,Color("fba2cb"),at.x,512,pixel)
	if skips.has(key):
		text_line("Fast Fwd",at.y+447,16,skips[key],at.x+437,68,pixel)
	if key in ["shake","lift"]:
		text_line("min",at.y+334,20,Color.WHITE,at.x+253,46,pixel)
		text_line("sec",at.y+334,20,Color.WHITE,at.x+358,52,pixel)

func block(s,x,y,size,w,gap,rows=6):
	# Several lines from the left, all at one size, in the pixel lettering of the original.
	if not lang in drawn:
		if testing and not strings.has(s):
			problems[lang+" missing: "+s] = true
		var found = fit(translated(s),w,rows,gap,size,13,pixel)
		write(found,x+(w-widest_of(found) if rtl() else 0.0),y,w,"l",pixel,Color.BLACK)
		return
	var lines = translated(s).split("\n")
	for line in lines:
		while size>13 and pixel.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>w:
			size -= 1
	for i in lines.size():
		if testing:
			filled_in[lines[i]] = strings.has(s)
			check_text(s,lines[i],size,w+4,pixel)
		draw_string(pixel,Vector2(x,y+i*gap),lines[i],HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color.BLACK)

func widest_of(found):
	var most = 0.0
	for line in found.lines:
		most = maxf(most,width(line,found.size,pixel))
	return most

func finish_word(time):
	var word = Vector2(300,80)*Vector2(1,smoothstep(0.0,0.35,time))
	if not lang in drawn:
		var tall = maxf(0.01,word.y/80)
		draw_set_transform(Vector2(130,574-word.y/2),0,Vector2(1,tall))
		words_on("finish_word",Vector2.ZERO,Rect2(0,0,512,768),Color.WHITE,tall)
		draw_set_transform(Vector2.ZERO)
		return
	draw_texture_rect(picture("finish_word"),Rect2(Vector2(130,574)-Vector2(0,word.y/2),word),false)

func box(x,y,w,h,color):
	var style = StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(14)
	draw_style_box(style,Rect2(x,y,w,h))

func button(s,x,y,w,h,accent=false):
	box(x,y+4,w,h,Color("0b182b"))
	box(x,y,w,h,gold if accent else Color("f3f7ff"))
	text_line(s,y+h/2+8,23,ink,x,w)

func part(key,x,y,w,h,at):
	draw_texture_rect_region(picture(key),Rect2(at,Vector2(w,h)),Rect2(x,y,w,h))
	words_on(key,at,Rect2(x,y,w,h))

func pulse(p):
	var r = 25+5*sin(age*6)
	draw_arc(p,r,0,TAU,40,pink,4)
	for i in 8:
		var d = Vector2.RIGHT.rotated(i*PI/4)
		draw_line(p+d*(r+5),p+d*(r+13),pink,4)

func banner(s):
	draw_rect(Rect2(0,313,512,59),Color("10121b"))
	text_line(s,351,22,Color("ff9dca"))

func language_box(i):
	return Rect2(24+236*(i%2),96+65*(i/2),228,57)

func globe(at,r,c):
	draw_arc(at,r,0,TAU,40,c,2,true)
	draw_line(at-Vector2(r,0),at+Vector2(r,0),c,2)
	draw_line(at-Vector2(0,r),at+Vector2(0,r),c,2)
	for side in [-1,1]:
		var curve = PackedVector2Array()
		for i in 21:
			var a = PI*i/20-PI/2
			curve.append(at+Vector2(cos(a)*r*0.5*side,sin(a)*r))
		draw_polyline(curve,c,2,true)

func _draw():
	led.clear()
	draw_rect(Rect2(0,0,512,768),ink)
	if kitchens.has(state):
		kitchens[state].draw()
	match state:
		"home":
			launcher.draw()
		"langs":
			globe(Vector2(256,48),26,gold)
			for i in languages.size():
				var code = languages.keys()[i]
				var b = language_box(i)
				box(b.position.x,b.position.y+4,b.size.x,b.size.y,Color("0b182b"))
				box(b.position.x,b.position.y,b.size.x,b.size.y,gold if code==lang else Color("f3f7ff"))
				draw_string(script_font(code),b.position+Vector2(0,37),languages[code],HORIZONTAL_ALIGNMENT_CENTER,b.size.x,23,ink)
		"study":
			draw_study()
		"main","exercise":
			var other = selected and tile!="exercise"
			paint({"main":"pink","exercise":"self"}[state] if selected and not other else state)
			if state=="main":
				film.menu_top()
			else:
				film.exercise_top()
			if selected and not other:
				if state=="main":
					film.tile("main",Rect2(256,392,248,176),Rect2(264,402,226,154),Vector2(190,49),Vector2(229,70))
				else:
					film.tile("exercise",Rect2(260,426,230,176),Rect2(270,432,206,160),Vector2(185,65),Vector2(224,74))
			if other:
				if tile=="check":
					check.draw_tile()
				elif tile=="soc":
					soc.draw_tile()
				else:
					crew.draw_tile(tile)
			if state=="main":
				box(8,8,66,42,ink)
				text_line("‹",42,34,Color.WHITE,8,66)
		"review":
			paint(reviews[activity][page])
			if page<reviews[activity].size()-1 and age>3:
				pulse(Vector2(422,667))
		"guide":
			soc.draw()
		"mgr":
			mgr.draw()
		"challenge":
			quiz.draw()
		"opening","film":
			film.draw()
		"finish":
			if activity in ["lot","counter","drive"]+remakes:
				kitchens[activity].draw()
			elif activity=="fries":
				fries3.draw()
			elif activity=="hash":
				hash3.draw()
			else:
				scene(ends[activity])
			finish_word(age)
		"done":
			draw_score()
		"freezer","fill","rack":
			draw_station()
		"resume","alarm","drain","transfer","tray","tip","dump","returning","hang","right","salt","mix","bag","filled":
			draw_finish()
		"slide","vat","lower","fast","shake","lift","clock","finish_clock":
			fries3.draw()
			if state in ["clock","finish_clock"]:
				var t = maxi(0,145-int(age*60)) if state=="finish_clock" else maxi(145,175-int(age*60))
				draw_rect(Rect2(190,285,210,78),Color.BLACK)
				text_line("%02d : %02d" % [t/60,t%60],344,46,Color("ff69af"),190,210)
			elif grab==5:
				if state in ["lift","shake"]:
					banner(filled("Shake  %d / 3",mini(3,strokes/2)))
		"check":
			check.draw()
		"sound":
			deck.draw()
		"modern":
			modern.draw()
		"pickup":
			text_line("MODERN   /   PICKUP",52,24,gold)
			text_line(filled("Order %d   /   5",round_no+1),100,21)
			for i in 3:
				text_line(items[ticket[i]],154+i*43,28)
			text_line("In the bag",303,19,gold)
			var names = PackedStringArray()
			for id in packed:
				names.append(strings.get(items[id],items[id]))
			var packed_names = "  ·  ".join(names) if names.size() else "—"
			filled_in[packed_names] = testing
			text_line(packed_names,350,22)
			for i in 6:
				button(items[i],16+244*(i%2),390+90*(i/2),236,78)
			button("Clear",166,695,162,56)
			button("Serve",342,695,150,56,packed.size()==3)
		"history":
			crew.draw_history()
		"chart":
			crew.draw_chart()
		"packed":
			part("fries",351,136,90,90,Vector2(211,124))
			text_line("Pickup complete",312,32,gold)
			text_line("%d / 5" % score,417,54)
			button("Home",235,695,253,56,true)
	if state in ["pickup","packed","langs"]:
		button("Back",18,695,136,56)
	if state in hints or kitchens.has(state):
		box(8,back_top(),62,42,ink)
		text_line("‹",back_top()+33,32,Color.WHITE,8,62)
	if state in hints:
		if (quiet>HINT_AFTER or held and hold>0.55 or ttl>0) and not (held and state in ["lift","shake","drain","salt","bag","mix"]):
			banner(hints[state])
			if state in targets:
				pulse(targets[state])
	if ttl>0 and not state in remakes: # there the trainer says it
		banner(note)

func draw_finish():
	fries3.draw()
	if state in ["bag","filled"]:
		if state=="bag":
			if grab!=8:
				pulse(Vector2(251+carton*34,729))
			elif strokes<20:
				banner(filled("Fill  %d / 10",mini(10,strokes/2)))
			else:
				banner(hints["filled"])
		box(168,16,176,47,ink)
		text_line(filled("Carton %d / 3",carton),48,22,gold,168,176)
	if state=="drain" and grab==5:
		banner(filled("Drain   %.1f / 5 s",drain_time))
		draw_rect(Rect2(0,365,512*drain_time/5,6),gold)
	elif grab==6:
		banner(filled("Salt   %d / 3",mini(3,(crossed+1)/2)))
	elif grab==7:
		banner(filled("Stir   %d / 4",mini(4,(strokes+1)/2)))
	elif state=="right":
		button("›",433,535,65,67,true)

func draw_station():
	fries3.draw()
	if state=="freezer":
		if grab<0 and age>2:
			pulse(Vector2(317,700))
	elif state=="rack":
		pulse(hooks[hung.size()])
	elif grab<0 and pour_time<=0:
		pulse(bag)

func tap(x,y):
	press(Vector2(x,y))
	release(Vector2(x,y))

func tap_launcher(index):
	var point = launcher.button_rect(index).get_center()
	tap(point.x,point.y)

func drag_test(a,b):
	press(a)
	move_pointer(b)
	release(b)

func test_languages():
	# Every live word exists in every language and fits; every translated picture matches the English size.
	var words = stations.keys()+bars.values()+hints.values()+items
	for entry in study_list:
		words.append(entry[1])
	for s in browns.steps+eggs.steps+muffins.steps+sausages.steps+tens.steps+fours.steps+teriyakis.steps+bacons.steps+fishes.steps+cheeseburgers.steps+bigs.steps+mcteris.steps+filets.steps+quarters.steps+doubles.steps+mcmuffins.steps:
		if s.has("hint"):
			words.append(s.hint)
	var blocks = [lots.FIRST,lots.ANOTHER,lots.AREA_DONE,lots.ALL_DONE,lots.READ,"SOC Guide"]
	for a in lots.areas.values():
		for s in a:
			blocks.append(s.text)
	for v in counters.visits.values():
		for scene_steps in v.scenes:
			for c in scene_steps:
				if c is Array:
					blocks.append(c[1])
	blocks.append_array([counters.STEP,counters.READY,counters.PANEL,counters.MOTTO,counters.TIME,counters.EXACT,"You","Customer"])
	for m in [modern]+remakes.map(func(k): return kitchens[k]):
		words.append_array(m.words().filter(func(s): return strings.has(s) or not draft(s)))
	blocks.append_array(crew.words()+check.words()+soc.words()+mgr.words()+quiz.words()+film.words())
	for code in languages:
		if not code in drawn:
			shared_language(code,words,blocks)
	for code in drawn:
		set_language(code)
		assert(lang==code and check_questions())
		for word in words:
			assert(code=="en" or strings.has(word),word)
			for line in translated(word).split("\n"):
				assert(font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x<=502,line)
				for i in line.length():
					assert(font.has_char(line.unicode_at(i)) or code!="ja",line)
		for s in blocks:
			assert(code=="en" or strings.has(s),s)
			assert(translated(s).split("\n").size()<=6,s)
		for title in stations:
			for line in translated(title).split("\n"):
				assert(pixel.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x<=234,line)
		for key in reviews["bacon"]+reviews["fish"]+reviews["cheese"]+reviews["big"]+reviews["mcteri"]+reviews["filet"]+reviews["qp"]+reviews["dq"]+reviews["emc"]+reviews["counter"]+reviews["drive"]+["v_fc_choice","v_dt_choice","v_card0","v_card1","v_card2","v_card3","v_card4","v_card5","v_card6","v_card7","v_card8","v_card9","v_card10","q_choice","d_choice","z_choice","c_choice","g_choice","y_choice","o_choice","b_choice","p_choice","main","pink","exercise","self","study","choice","choice_hash","choice_egg","choice_lot","choice_muf","t_choice","t_card0","t_card1","t_card2","t_card3","t_card4","t_card5","f_choice","f_card0","f_card1","f_card2","f_card3","f_card4","f_card5","k_choice","k_card0","k_card1","k_card2","k_card3","k_card4","k_card5","choice_sau","sc0","sc1","sc2","sc3","sc4","sc5","mc0","mc1","mc2","mc3","mc4","lc0","lc1","lc2","fries","p1","p2","p3","p4","p5","hc0","hc1","hc2","hc3","hc4","ec0","ec1","ec2","ec3","ec4","finish_word","result","pass","fail"]:
			assert(ResourceLoader.exists("res://"+code+"/"+key+".png"),key)
			assert(picture(key).get_size()==load("res://en/"+key+".png").get_size(),key)
		# Pictures without words are shared, so they come from the English folder.
		assert(picture("vat")==load("res://en/vat.png"))
	set_language("xx")
	assert(lang=="en")
	for a in [["pt_BR","pt"],["zh_CN","zh"],["zh_TW_#Hant","zh-TW"],["zh_Hans_HK","zh"],["zh-HK","zh-TW"],["in_ID","id"],["fr_CA","fr"],["nl_NL","en"],["en_US","en"]]:
		assert(match_locale(a[0])==a[1],a[0])
	# The language list: every box picks its language, and the choice is kept.
	for i in languages.size():
		go("home")
		tap_launcher(3)
		assert(state=="langs")
		var c = language_box(i).get_center()
		tap(c.x,c.y)
		assert(state=="home" and lang==languages.keys()[i] and records.get_value("settings","language")==lang)
	go("langs")
	tap(80,720)
	assert(state=="home")
	records.erase_section("settings")
	set_language("en")
	return true

func check_questions():
	# Twelve categories of ten questions, each with four different answers.
	assert(questions.size()==12)
	for c in questions:
		assert(c.size()==10)
		for q in c:
			assert(q.size()==5 and not "" in q,str(q))
			for i in range(1,5):
				assert(q.count(q[i])==1,str(q))
	return true

func shared_language(code,words,blocks):
	# A language without pictures of its own: no phrase missing, every letter in its font, and every text on a picture fits.
	set_language(code)
	assert(lang==code and check_questions())
	for s in words+blocks:
		assert(strings.has(s),code+" "+s)
	var letters = {}
	for s in strings.values()+questions.reduce(func(a,b): return a+b,[]).reduce(func(a,b): return a+b,[]):
		for c in s:
			letters[c] = true
	for c in letters:
		for f in ([pixel] if c in "①■" else [font,pixel,rounded]): # headings and menus never use those two
			assert(c in "\n\u2066\u2069" or f.has_char(c.unicode_at(0)),code+" cannot write "+c)
	for word in words:
		if not stations.has(word):
			assert(width(translated(word).replace("\n"," "),12,font)<=502,word)
	for key in art:
		assert(load("res://blank/"+key+".png").get_size()==load("res://en/"+key+".png").get_size(),key)
		assert(picture(key)==load("res://blank/"+key+".png"),key)
		for e in art[key]:
			assert(strings.has("@"+e.word),code+" "+e.word)
	assert(picture("vat")==load("res://en/vat.png"))

func shake_carton(n):
	press(Vector2(251+carton*34,727))
	move_pointer(Vector2(160,630))
	for j in n:
		move_pointer(Vector2(110,630))
		move_pointer(Vector2(160,630))

func test_faults():
	# Dropping things in the wrong place is free. Waiting for a hint is not.
	go("freezer")
	drag_test(Vector2(316,691),Vector2(275,470))
	assert(state=="fill" and faults==0 and points==0)
	_process(5.1)
	for n in 4:
		drag_test(bag,Vector2(145+n*78,560))
	assert(points==3 and faults==1)
	go("alarm")
	_process(4.5)
	tap(438,733)
	assert(state=="drain" and faults==1)
	go("alarm")
	_process(5.2)
	tap(438,733)
	assert(faults==2)
	press(Vector2(405,640))
	move_pointer(Vector2(404,546))
	_process(5.1)
	release(Vector2(404,546))
	assert(state=="transfer" and faults==2)
	# Letting go while draining costs 4 once, on top of a hint before the basket was lifted.
	for early in 2:
		go("drain")
		faults = 0
		if early:
			_process(5.1)
		for i in 2:
			press(Vector2(405,640))
			move_pointer(Vector2(404,546))
			_process(1.0)
			release(Vector2(404,546))
		_process(6.0)
		press(Vector2(405,640))
		move_pointer(Vector2(404,546))
		_process(5.1)
		assert(state=="transfer" and faults==4+early)
	# The shaker: 6 when dropped on the way, free over the fries.
	for drop in [Vector2(300,640),Vector2(120,640)]:
		go("salt")
		faults = 0
		drag_test(Vector2(415,725),drop)
		assert(state=="salt" and faults==0)
		press(Vector2(415,728))
		for i in 3:
			move_pointer(Vector2(84+i*52,618))
			move_pointer(Vector2(106+i*52,673))
		release(Vector2(219,676))
		assert(state=="mix" and faults==(6 if drop.x==300 else 0))
	# The scoop: 5 when let go in the fries, free before them.
	for drop in [Vector2(150,640),Vector2(260,700)]:
		go("mix")
		faults = 0
		drag_test(Vector2(227,722),drop)
		assert(state=="mix")
		press(Vector2(227,722))
		for i in 4:
			move_pointer(Vector2(150,606))
			move_pointer(Vector2(150,680))
		release(Vector2(150,610))
		assert(state=="bag" and faults==(5 if drop.x==150 else 0))
	# A half filled carton costs 5 once, however often it is let go.
	go("freezer")
	go("bag")
	for i in 3:
		for n in 2:
			shake_carton(4)
			release(Vector2(160,630))
		shake_carton(10)
		release(Vector2(388,632))
	assert(state=="finish" and faults==5)
	# The reference run predicted at 19: fast cartons 0, idle 10, slow filling 5, letting go 2.
	for want in [0,10,5,2,17]:
		go("freezer")
		go("tray")
		go("bag")
		for i in 3:
			if want in [10,17] and i==1:
				_process(5.2)
			shake_carton(9)
			if want in [5,17]:
				_process(5.2)
			move_pointer(Vector2(110,630))
			move_pointer(Vector2(160,630))
			if want in [2,17]:
				release(Vector2(158,630))
				assert(state=="filled")
				drag_test(Vector2(155,635),Vector2(388,632))
			else:
				release(Vector2(388,632))
		assert(state=="finish" and faults==want)
	for pair in [[100,17,83],[100,10,90],[47,17,40],[117,17,100]]:
		points = pair[0]
		faults = pair[1]
		assert(final_score()==pair[2])
	return true

func sleeve_test(n):
	drag_test(Vector2(286+n*30,726),Vector2(92,650))
	press(Vector2(208,736))
	move_pointer(Vector2(170,650))
	release(Vector2(112,640))
	drag_test(Vector2(112,650),Vector2(84,720))

func test_hash():
	go("study")
	selected = false
	tap(260,540)
	assert(selected and activity=="hash")
	tap(260,455)
	assert(selected and activity=="fries" and state=="study")
	tap(260,540)
	tap(260,540)
	assert(state=="review" and activity=="hash")
	for i in 4:
		tap(420,666)
	tap(256,575)
	assert(state=="hash" and points==0)
	drag_test(Vector2(368,632),Vector2(160,588))
	_process(2.6)
	assert(points==10)
	drag_test(Vector2(170,540),Vector2(505,560))
	drag_test(Vector2(82,585),Vector2(400,620))
	tap(438,730)
	assert(points==20)
	tap(468,421)
	_process(1.0)
	assert(browns.now().kind=="clock")
	_process(2.1)
	tap(438,730)
	assert(points==25)
	press(Vector2(405,642))
	move_pointer(Vector2(403,545))
	_process(4.9)
	release(Vector2(403,545))
	assert(points==25 and faults==0 and browns.now().kind=="drain")
	press(Vector2(405,642))
	move_pointer(Vector2(403,545))
	_process(5.1)
	release(Vector2(403,545))
	assert(points==35 and faults==4 and browns.now().kind=="slide")
	faults = 0 # the rest of this run is played without mistakes
	drag_test(Vector2(403,542),Vector2(507,505))
	tap(256,416)
	drag_test(Vector2(84,500),Vector2(182,621))
	_process(2.1)
	assert(points==45)
	drag_test(Vector2(180,590),Vector2(6,540))
	drag_test(Vector2(420,570),Vector2(403,497))
	tap(499,573)
	assert(points==49 and faults==0)
	for i in 3:
		sleeve_test(i)
		drag_test(Vector2(92,680),Vector2(412,632))
	assert(state=="finish" and points==100 and faults==0)
	_process(3.1)
	assert(state=="done" and records.get_value("hash","best")==100)
	_process(0.6)
	tap(256,630)
	assert(state=="exercise")
	# Misses are free here too. Each hint has its own price.
	go("hash")
	browns.step = 16
	browns.begin()
	sleeve_test(0)
	drag_test(Vector2(92,680),Vector2(356,632))
	assert(faults==0 and state=="hash")
	browns.process(5.1)
	drag_test(Vector2(92,680),Vector2(412,632))
	assert(faults==3 and browns.step==20)
	browns.step = 13
	browns.begin()
	browns.process(5.1)
	drag_test(Vector2(180,590),Vector2(6,540))
	drag_test(Vector2(420,570),Vector2(403,497))
	assert(faults==4 and browns.step==15)
	back()
	assert(state=="study")
	activity = "fries"
	return true

func egg_run(clean):
	# One full run. clean=false lets go of the turner after every egg.
	go("egg")
	tap(340,545)
	drag_test(Vector2(453,560),Vector2(250,500))
	assert(points==4 and eggs.playing>=0)
	tap(340,545) # nothing reacts while the oil is spraying
	_process(3.7)
	assert(points==7)
	for i in 3:
		drag_test(Vector2(320+i*38,742),Vector2(250,500))
		_process(1.0)
	tap(457,652)
	_process(1.3)
	assert(points==20 and faults==0)
	for i in 3:
		var x = 312-64*i
		press(Vector2(112,630) if i==0 else Vector2(x+64,430))
		move_pointer(Vector2(x,400))
		move_pointer(Vector2(x,446))
		release(Vector2(x,446))
		assert(eggs.now().kind=="turn")
		drag_test(Vector2(x+44,400),Vector2(x+20,404))
		assert(eggs.now().kind=="turn") # not far enough
		drag_test(Vector2(x+44,400),Vector2(x-44,400))
		_process(0.5)
	assert(points==36 and faults==0)
	tap(340,398)
	drag_test(Vector2(492,490),Vector2(250,490))
	_process(1.2)
	assert(points==44)
	tap(282,602)
	tap(96,742)
	assert(points==56)
	tap(282,602)
	tap(340,545)
	tap(366,514)
	assert(points==68 and faults==0)
	press(Vector2(115,568))
	for i in 3:
		var x = 312-64*i
		move_pointer(Vector2(x,620))
		move_pointer(Vector2(x,545))
		move_pointer(Vector2(x,680))
		if not clean:
			release(Vector2(x,680))
			if i<2:
				press(Vector2(x,684))
	if clean:
		release(Vector2(184,680))
	_process(0.7)
	assert(points==92)
	drag_test(Vector2(254,670),Vector2(262,540))
	_process(0.4)
	tap(282,496)
	assert(state=="finish" and points==100)

func test_egg():
	go("study")
	selected = false
	tap(260,710)
	assert(selected and activity=="egg")
	tap(260,710)
	assert(state=="review")
	for i in 4:
		tap(420,666)
	tap(256,575)
	assert(state=="egg")
	egg_run(true)
	assert(faults==0)
	_process(3.1)
	assert(state=="done" and records.get_value("egg","best")==100)
	# Letting go of the turner between eggs was 6 points in the reference.
	egg_run(false)
	assert(faults==6)
	# Every step charges its own hint once.
	var costs = [1,2,2,2,2,4,3,3,0,3,0,3,2,2,2,1,0,2,2,3,3,3,3,3,3,2,2]
	assert(costs.size()==eggs.steps.size())
	for i in costs.size():
		assert(eggs.steps[i].get("cost",0)==costs[i])
	go("egg")
	eggs.process(5.1)
	tap(340,545)
	assert(faults==1)
	drag_test(Vector2(453,560),Vector2(430,700)) # dropped on the way: the hint appears at once
	drag_test(Vector2(430,700),Vector2(250,500))
	_process(3.7)
	assert(faults==3 and points==7)
	eggs.step = 8
	eggs.begin()
	eggs.process(5.1)
	drag_test(Vector2(312,430),Vector2(248,446))
	assert(faults==3)
	drag_test(Vector2(292,400),Vector2(200,400))
	_process(0.5)
	assert(faults==6)
	back()
	assert(state=="study")
	activity = "fries"
	return true

func clean_area(skip=[]):
	for i in lots.areas[lots.area].size():
		if not skip.has(i):
			var p = lots.center(i)
			assert(lots.find(p)==i)
			tap(p.x,p.y)
			assert(lots.spot==i)
			tap(p.x,p.y) # reading cannot be skipped
			_process(8.0)

func test_lot():
	go("study")
	selected = false
	tap(260,626)
	assert(selected and activity=="lot")
	tap(260,626)
	assert(state=="review")
	for i in 2:
		tap(420,666)
	tap(256,575)
	assert(state=="lot" and points==100 and lots.area=="lobby")
	# These spots answered, or did not, in the supplied game.
	for t in [["lobby",[277,491,0],[357,537,1],[129,483,2],[160,561,3],[207,611,4],[424,611,4],[143,711,5],[233,490,-1],[443,526,-1],[86,526,-1],[36,576,-1],[71,669,-1],[271,420,-1]],
	 ["wc",[63,583,0],[113,457,1],[141,526,1],[331,607,2],[189,683,3],[374,640,4],[274,526,5],[24,469,-1],[32,533,-1],[89,726,-1],[346,411,-1]],
	 ["out",[321,627,0],[401,597,1],[177,603,2],[70,469,3],[234,683,4],[220,726,5],[234,511,-1],[356,440,-1],[163,554,-1],[149,619,-1],[34,697,-1]]]:
		lots.area = t[0]
		for p in t.slice(1):
			assert(lots.find(Vector2(p[0],p[1]))==p[2],str(p))
	lots.area = "lobby"
	clean_area()
	assert(lots.complete("lobby") and lots.bubble()==lots.AREA_DONE)
	_process(6.0) # waiting in a clean area is free
	tap(207,611)
	tap(53,441)
	assert(lots.area=="wc")
	clean_area()
	tap(461,441)
	assert(lots.area=="lobby")
	tap(461,441)
	assert(lots.area=="out")
	clean_area()
	assert(state=="finish" and final_score()==100 and lots.bubble()==lots.ALL_DONE)
	_process(3.1)
	assert(state=="done" and records.get_value("lot","best")==100)
	# Reference: three waits gave 91, one stray tap costs 3, five more cost nothing extra.
	go("lot")
	for i in 3:
		_process(5.2)
		var p = lots.center(i)
		tap(p.x,p.y)
		_process(8.0)
	assert(final_score()==91)
	for i in 6:
		tap(36,576)
	assert(final_score()==91)
	tap(277,491) # already clean: charged, and the hint is gone
	assert(final_score()==88 and lots.spot<0)
	tap(277,491)
	assert(final_score()==88)
	tap(36,576)
	tap(53,441)
	tap(63,583)
	assert(lots.spot==0 and final_score()==85)
	# The SOC Guide ends the run without a score.
	var runs = records.get_value("lot","runs")
	_process(8.0)
	tap(450,710)
	tap(189,683)
	assert(lots.spot<0)
	_process(3.1)
	assert(state=="guide" and records.get_value("lot","runs")==runs)
	assert(soc.mode=="pages" and soc.cat==1 and soc.item==2) # the chapter about the room
	tap(384,500)
	assert(soc.page==1)
	back()
	assert(state=="review" and page==2)
	tap(256,575)
	assert(state=="lot" and points==100 and lots.done.wc.is_empty())
	back()
	assert(state=="study")
	activity = "fries"
	return true

func test_list():
	# The list scrolls one row at a time like the supplied game and stops at both ends.
	assert(study_list.size()==20)
	go("exercise")
	go("study")
	selected = false
	tap(482,444)
	assert(study_top==0)
	tap(260,710)
	assert(selected and activity=="egg")
	for i in 3:
		tap(482,722)
	assert(study_top==3 and selected and activity=="egg") # the choice scrolls along
	tap(260,458)
	assert(state=="review" and activity=="egg")
	back()
	assert(state=="study" and study_top==3)
	tap(482,600)
	assert(study_top==3) # the bar itself does nothing
	drag_test(Vector2(482,474+3*KNOB),Vector2(482,560))
	assert(study_top==6 and state=="study")
	drag_test(Vector2(482,474+6*KNOB),Vector2(482,760))
	assert(study_top==16)
	tap(482,722)
	assert(study_top==16)
	tap(260,710)
	assert(selected and state=="study" and activity=="drive")
	tap(482,444)
	assert(study_top==15)
	back()
	go("study")
	assert(study_top==0)
	for entry in study_list:
		assert(reviews.has(entry[0]) and choices.has(entry[0]) and (entry[0]=="fries" or kitchens.has(entry[0])))
	activity = "fries"
	return true

func muffin_run(clean):
	# One full run. clean=false lets go of the plate between its moves and drops every muffin on the counter.
	go("muf")
	for i in 3:
		press(Vector2(410,510))
		move_pointer(Vector2(390,512))
		assert(muffins.now().kind=="take")
		move_pointer(Vector2(320,470))
		assert(muffins.now().kind=="carry")
		if not clean:
			release(Vector2(320,470))
			press(Vector2(322,474))
		move_pointer(Vector2(236-56*i,516))
		release(Vector2(236-56*i,516))
		tap(410,510) # nothing reacts while the muffin is opened
		_process(1.0)
	assert(points==29 and faults==(0 if clean else 9))
	faults = 0
	drag_test(Vector2(184,588),Vector2(184,648)) # not far enough, and free
	assert(points==29 and faults==0 and muffins.now().kind=="pull")
	press(Vector2(184,588))
	move_pointer(Vector2(184,684))
	assert(points==33)
	if not clean:
		release(Vector2(184,684))
		press(Vector2(184,684))
	move_pointer(Vector2(184,656))
	release(Vector2(184,656))
	_process(0.2)
	assert(points==37 and faults==(0 if clean else 2))
	faults = 0
	tap(68,600)
	press(Vector2(178,634))
	move_pointer(Vector2(178,674))
	release(Vector2(178,674)) # letting go here is free
	drag_test(Vector2(184,680),Vector2(184,640))
	assert(points==45 and faults==0)
	tap(102,748)
	tap(68,620)
	assert(points==60 and faults==0)
	press(Vector2(178,674))
	move_pointer(Vector2(178,714))
	if not clean:
		release(Vector2(178,714))
		press(Vector2(184,720))
	move_pointer(Vector2(184,664))
	_process(0.2)
	assert(points==65 and faults==(0 if clean else 3))
	if not clean:
		release(Vector2(184,664))
		press(Vector2(178,658))
	move_pointer(Vector2(178,718))
	assert(points==70 and faults==(0 if clean else 6))
	if not clean:
		release(Vector2(178,718))
		press(Vector2(184,716))
	move_pointer(Vector2(184,604))
	release(Vector2(184,604))
	assert(points==75 and faults==(0 if clean else 10))
	faults = 0
	press(Vector2(56,448))
	move_pointer(Vector2(184,562)) # the original wants the right muffin first
	assert(muffins.playing<0)
	move_pointer(Vector2(236,540))
	release(Vector2(236,540))
	_process(3.3)
	assert(points==80)
	drag_test(Vector2(184,512),Vector2(180,480))
	assert(points==85)
	drag_test(Vector2(184,536),Vector2(184,520))
	assert(points==85)
	drag_test(Vector2(184,536),Vector2(180,480))
	_process(1.4)
	assert(points==90 and muffins.now().img=="m_uhc")
	press(Vector2(256,664))
	move_pointer(Vector2(160,524))
	assert(muffins.playing<0)
	release(Vector2(72,540))
	_process(0.3)
	tap(56,508)
	assert(state=="finish" and points==100 and faults==0)
	return true

func test_muf():
	go("exercise")
	go("study")
	selected = false
	tap(482,722)
	tap(260,710)
	assert(selected and activity=="muf")
	tap(260,710)
	assert(state=="review")
	for i in 4:
		tap(420,666)
	tap(256,575)
	assert(state=="muf")
	assert(muffin_run(true))
	_process(3.1)
	assert(state=="done" and final_score()==100 and records.get_value("muf","best")==100)
	assert(muffin_run(false))
	# Every step charges its own hint once, as measured.
	var costs = [1,3,1,3,1,3,2,2,1,0,2,1,2,0,3,3,4,4,3,3,2,2]
	var total = 0
	assert(costs.size()==muffins.steps.size())
	for i in costs.size():
		assert(muffins.steps[i].get("cost",0)==costs[i])
		total += muffins.steps[i].pts
	assert(total==100)
	go("muf")
	_process(5.1)
	press(Vector2(410,510))
	move_pointer(Vector2(320,470))
	assert(points==5 and faults==1)
	move_pointer(Vector2(236,516))
	release(Vector2(236,516))
	_process(1.0)
	assert(points==9 and faults==1)
	muffins.step = 13 # a hint before the pull is charged once the plate is back in
	muffins.begin()
	_process(5.1)
	press(Vector2(178,674))
	move_pointer(Vector2(178,714))
	assert(faults==1)
	move_pointer(Vector2(184,664))
	_process(0.2)
	assert(faults==4)
	back()
	assert(state=="study")
	activity = "fries"
	return true

func sausage_run(clean):
	# One full run. clean=false lets go of every item once on the way.
	go("sau")
	var m = sausages
	tap(222,748)
	assert(points==0) # the plate is still rising
	_process(2.0)
	assert(points==3)
	tap(260,600) # only the right edge leads to the freezer
	assert(m.now().kind=="side" and faults==0)
	tap(484,576)
	tap(256,624)
	assert(points==7 and faults==0)
	press(Vector2(256,624))
	if not clean:
		release(Vector2(200,624))
		press(Vector2(200,624))
	move_pointer(Vector2(16,624))
	release(Vector2(16,624))
	assert(m.now().img=="s_grill" and points==7 and faults==0)
	press(Vector2(430,624))
	if not clean:
		release(Vector2(380,640))
		press(Vector2(380,640))
	move_pointer(Vector2(204,544))
	release(Vector2(204,544))
	_process(1.8)
	assert(points==11 and faults==(0 if clean else 3))
	tap(222,748)
	_process(2.0)
	tap(464,544)
	_process(2.1)
	assert(points==18)
	press(Vector2(368,416))
	assert(points==22)
	if not clean:
		release(Vector2(300,500))
		press(Vector2(300,500))
	move_pointer(Vector2(200,544))
	move_pointer(Vector2(40,688))
	release(Vector2(40,688))
	_process(3.1)
	assert(points==26 and faults==(0 if clean else 4))
	for c in 2:
		var x = 74*(1-c)
		press([Vector2(320,604),Vector2(44,730)][c])
		move_pointer(Vector2(188+x,684))
		if not clean:
			release(Vector2(188+x,684))
			press(Vector2(188+x,684))
		move_pointer(Vector2(188+x,640))
		assert(m.playing>=0)
		var through = clean and c==0 # the whole column in one stroke
		if not through:
			release(Vector2(188+x,640)) # free while the turner still moves
		_process(1.0)
		assert(points==34+32*c)
		if through:
			move_pointer(Vector2(256,604))
			_process(1.0)
			move_pointer(Vector2(250,560))
			_process(1.0)
			assert(points==50)
			move_pointer(Vector2(244,512))
		else:
			for y in [662,624]:
				press(Vector2(182+x,y))
				if not clean:
					release(Vector2(182+x,y-14))
					press(Vector2(182+x,y-14))
				move_pointer(Vector2(182+x,y-74))
				release(Vector2(182+x,y-74))
				_process(1.0)
			assert(points==50+32*c)
			press(Vector2(174+x,586))
			move_pointer(Vector2(174+x,540))
		assert(points==54+32*c)
		if not clean:
			release(Vector2(174+x,520))
			press(Vector2(174+x,520))
		move_pointer(Vector2(120,610))
		assert(m.now().spr=="s_load")
		move_pointer(Vector2(80,678))
		release(Vector2(80,678))
		assert(points==58+32*c)
	assert(points==90 and faults==(0 if clean else 36))
	press(Vector2(110,730))
	if not clean:
		release(Vector2(260,700))
		press(Vector2(260,700))
	for y in [648,624,664]:
		move_pointer(Vector2(396,y))
	assert(m.playing<0) # two rubs are not enough
	move_pointer(Vector2(396,628))
	release(Vector2(396,628))
	_process(0.5)
	assert(points==94 and faults==(0 if clean else 38))
	press(Vector2(128,640))
	move_pointer(Vector2(300,560))
	assert(points==94)
	if not clean:
		release(Vector2(300,560))
		press(Vector2(300,560))
	move_pointer(Vector2(176,540))
	release(Vector2(176,540))
	assert(points==97)
	tap(300,458)
	assert(state=="sau")
	tap(138,458)
	assert(state=="finish" and points==100 and faults==(0 if clean else 39))
	return true

func test_sau():
	go("exercise")
	go("study")
	selected = false
	tap(482,722)
	tap(482,722)
	tap(260,710)
	assert(selected and activity=="sau")
	tap(260,710)
	assert(state=="review")
	for i in 5:
		tap(420,666)
	tap(256,575)
	assert(state=="sau")
	assert(sausage_run(true))
	_process(3.1)
	assert(state=="done" and final_score()==100 and records.get_value("sau","best")==100)
	assert(sausage_run(false))
	# Every step charges its own hint once, as measured.
	var costs = [1,0,1,0,3,1,4,1,1,4,4,4,4,4,4,4,4,4,4,2,1,1]
	var total = 0
	assert(costs.size()==sausages.steps.size())
	for i in costs.size():
		assert(sausages.steps[i].get("cost",0)==costs[i])
		total += sausages.steps[i].pts
	assert(total==100)
	go("sau")
	sausages.step = 1 # a hint before pressing Right is charged at the freezer
	sausages.begin()
	_process(5.1)
	sausages.right_key()
	assert(sausages.now().img=="s_frz" and faults==0)
	tap(256,624)
	assert(points==4 and faults==1)
	# Touching next to the turner between two pushes shows the hint. Before the first push it does not.
	for i in [9,10,12,13]:
		go("sau")
		sausages.step = i
		sausages.begin()
		tap(480,500)
		assert(sausages.hinted==(i>9))
	# On the towel a hint costs 5 while rubbing, and 2 before that or after letting go.
	for i in 3:
		go("sau")
		sausages.step = 19
		sausages.begin()
		press(Vector2(110,730))
		if i==0:
			_process(5.1)
		move_pointer(Vector2(396,648))
		if i>0:
			_process(5.1)
		if i==2:
			release(Vector2(396,648))
			press(Vector2(396,648))
		for y in [648,624,664,628]:
			move_pointer(Vector2(396,y))
		_process(0.5)
		assert(points==4 and faults==[2,5,2][i])
	back()
	assert(state=="study")
	activity = "fries"
	return true

func trace(points_ds):
	# A stroke in the pixels of the original lower screen, as in the sample gestures of ecdp-rust.
	var at = []
	for i in range(0,points_ds.size(),2):
		at.append(Vector2(points_ds[i]*2,points_ds[i+1]*2+384))
	press(at[0])
	for i in range(1,at.size()):
		for j in range(1,5):
			move_pointer(at[i-1].lerp(at[i],j/4.0))
		_process(0.05)
	release(at[-1])

func patty_run(kind,clean):
	# clean=false waits for a hint, or lets go, once in every step that can cost points.
	go(kind)
	var m = kitchens[kind]
	var wait = 0.0 if clean else 5.1
	var four = kind=="four"
	var teri = kind=="teri"
	var seen = [] # points after each stage, as read from the supplied game
	_process(wait)
	tap(222,748)
	_process(2.0)
	seen.append(points)
	tap(484,576)
	_process(wait)
	tap(256,624)
	seen.append(points)
	trace([128,120,60,120,8,120])
	_process(wait)
	trace([216,120,160,100,102,80])
	_process(1.8)
	seen.append(points)
	_process(wait)
	tap(222,748)
	_process(2.0)
	seen.append(points)
	if not teri:
		_process(wait)
		tap(464,544)
		_process(2.1)
		seen.append(points)
	_process(wait)
	trace([184,16,150,60])
	assert(m.hinted)
	if clean:
		m.hinted = false
	press(Vector2(300,504))
	move_pointer(Vector2(40,688))
	release(Vector2(40,688))
	_process(3.1)
	seen.append(points)
	if not teri:
		_process(wait)
		assert(m.goal()==Vector2(262,664))
		press(Vector2(262,664))
		assert(points==seen[-1]+(4 if four else 2))
		if not clean:
			release(Vector2(262,640))
			press(Vector2(262,640))
		for at in ([[123,90],[83,90],[81,68],[120,68],[117,46],[79,46]] if four else [[124,96],[86,96],[84,77],[121,77],[118,58],[82,58],[80,39],[115,39]]):
			var p = Vector2(at[0]*2,at[1]*2+384)
			if not clean: # the picked up shaker hangs a little off the finger
				p += Vector2(0,-6)
			var before = m.spot
			move_pointer(p)
			_process(0.1)
			assert(m.spot==before) # arriving is not enough, it has to be shaken
			move_pointer(p+Vector2(0,10))
			_process(0.3)
		release(pos)
		seen.append(points)
	for c in 2:
		_process(wait)
		var strokes_ds = []
		if four:
			strokes_ds = [[[160,110,130,144,130,136,130,122],[127,130,127,93],[124,108,124,71,82,117,40,148]],[[22,173,90,144,90,136,90,122],[88,130,88,93],[86,108,86,71,63,117,40,148]]][c]
		else:
			strokes_ds = [[[160,110,131,150,131,142,131,128],[128,139,128,102],[125,120,125,83],[122,101,122,64,81,113,40,147]],[[22,173,93,150,93,142,93,128],[91,139,91,102],[89,120,89,83],[87,101,87,64,63,113,40,147]]][c]
		for i in strokes_ds.size():
			if i>0:
				_process(wait)
			trace(strokes_ds[i])
			_process(1.0)
		seen.append(points)
	_process(wait)
	trace([55,173,198,132,198,124,198,138,198,124,198,138,198,124])
	_process(0.5)
	seen.append(points)
	assert(m.now().kind=="carry")
	_process(wait)
	var x = {"ten":160,"four":80,"teri":240}[kind]
	press(Vector2(128,640))
	move_pointer(Vector2(420,650))
	move_pointer(Vector2(x,536))
	release(Vector2(x,536))
	seen.append(points)
	_process(wait)
	tap(400,452)
	assert(state==kind) # not the timer
	if clean:
		m.hinted = false
	tap({"ten":138,"four":62,"teri":280}[kind],452)
	assert(state=="finish")
	seen.append(points)
	assert(seen=={"ten":[2,6,8,11,15,23,27,59,91,94,97,100],"four":[4,8,12,16,20,28,36,60,84,88,92,100],"teri":[4,8,12,16,24,56,88,92,96,100]}[kind])
	return faults

func test_patties():
	for kind in ["ten","four","teri"]:
		go("exercise")
		go("study")
		var row = {"ten":7,"four":8,"teri":9}[kind]
		selected = false
		for i in row-3:
			tap(482,722)
		tap(260,710)
		assert(selected and activity==kind)
		tap(260,710)
		assert(state=="review")
		for i in 5:
			tap(420,666)
		tap(256,575)
		assert(state==kind)
		assert(patty_run(kind,true)==0)
		_process(3.1)
		assert(state=="done" and final_score()==100 and records.get_value(kind,"best")==100)
		var total = 0
		for step in kitchens[kind].steps:
			total += step.pts
		assert(total==100)
		# A hint in every step. The lifted stacks were carried straight on, so their 4 is not charged.
		var cost = {"ten":[1,1,1,1,4,1,1,1,1,16,16,1,1,1],"four":[2,1,3,2,4,1,1,2,2,12,12,2,2,6],"teri":[2,1,3,2,1,1,16,16,2,2,2]}[kind]
		assert(patty_run(kind,false)==cost.reduce(func(a,b): return a+b))
	back()
	activity = "fries"
	return true

func table_steps(kind,strokes,pts,cost,slip):
	# One stroke per step (null for the ones that run by themselves). Checks every price, on its own.
	var m = kitchens[kind]
	assert(strokes.size()==m.steps.size())
	for i in m.steps.size():
		var s = m.steps[i]
		assert(s.get("pts",0)==pts[i] and s.get("cost",0)==cost[i],"%s %d" % [kind,i])
		if strokes[i]==null:
			continue
		for wait in [0.0,5.1]:
			go(kind)
			m.step = i
			m.begin()
			_process(wait)
			assert(m.hinted==(wait>0))
			if s.kind=="hold":
				press(Vector2(strokes[i][0]*2,strokes[i][1]*2+384))
				_process(5.1)
			else:
				trace(strokes[i])
			_process(s.get("play",0.0)+0.01)
			assert(state=="finish" or m.step==i+1 or m.steps[i+1].kind=="wait" and m.step==i+2,"%s %d" % [kind,i])
			assert(points==pts[i] and faults==(cost[i] if wait>0 else 0),"%s %d" % [kind,i])
			assert(not s.has("carry_hint") or m.hinted==(wait>0))
		# Pressing next to the goal or the item shows the hint.
		go(kind)
		m.step = i
		m.begin()
		tap(250 if s.has("side") else 500,760)
		assert(m.hinted and m.step==i,"%s %d" % [kind,i])
		if s.has("from"):
			go(kind)
			m.step = i
			m.begin()
			var p = Vector2(strokes[i][0]*2,strokes[i][1]*2+384)
			press(p)
			assert(m.held and m.step==i)
			release(p+Vector2(4,-6))
			assert(m.step==i and m.hinted==(i in slip),"%s %d" % [kind,i])
	return true

func table_run(kind,strokes,late):
	# The whole activity in one go. Returns the points after each stroke.
	go(kind)
	var seen = []
	for a in strokes:
		_process(5.1 if late else 0.0)
		if a.size()==3: # press and keep holding
			press(Vector2(a[0]*2,a[1]*2+384))
			_process(a[2])
			release(pos)
		else:
			trace(a)
		if state!="finish":
			for i in 50: # animations, countdowns and the clock
				_process(0.1 if kitchens[kind].playing>=0 or kitchens[kind].now().kind in ["count","clock","wait"] else 0.0)
		seen.append(points)
	return seen

func burger_strokes():
	# For each burger: a stroke per step, [row, whole run, points after each stroke, costs of a hint everywhere], points, costs.
	# The points after each stroke were read from the supplied game.
	var right = [248,96]
	var left = [8,96]
	var start = [203,43,226,43,248,43]
	var toast = [[40,43,80,25,104,8],right,[67,186],left,null,[107,91,180,91,248,91]]
	var out = {}
	var c = [[23,62,56,80,86,96],[65,62,80,80,86,96],[122,120,180,120,236,120],[154,82,186,100,156,112],[154,43,166,90,180,124],[196,74,186,100,180,126],[232,120,240,120,248,120],
		[83,43],[201,35,136,70,86,93],[83,61],[110,93,90,150,74,189],[124,144,96,138,74,132],[74,132],[74,138,156,138,248,138],[40,138,156,138,246,138]]
	var full = [[203,43],start]+toast+[[40,91,56,110,74,122]]+c
	out.cheese = [full,[11,full.slice(1).filter(func(a): return a!=null),[5,10,10,15,15,20,25,30,35,40,45,50,55,60,65,70,76,82,88,94,100,100],60],
		[5,0,5,0,5,0,0,5,5,5,5,5,5,5,5,5,5,5,6,6,6,6,6,0],[1,0,3,0,3,0,0,3,3,3,3,2,5,3,3,2,3,3,3,5,5,4,3,0]]
	var g = [[146,14,130,40,109,66],[109,66,130,68,157,70],[154,82,100,100,78,112],[78,85,100,100,126,112],[156,132,196,132,236,132],[235,73,216,100,200,134],[154,43,166,90,180,128],[196,74,211,100,222,134],
		[228,132,238,132,248,132],[83,43],[201,35,136,70,86,93],[83,61],[110,93,95,150,89,189],[89,189,66,185,42,182],[46,128,60,128,90,128],[41,134,66,130,86,126],[42,132],[90,133,166,133,248,133],[40,133,156,133,246,133]]
	full = [[203,149],[203,149,226,149,248,149],[40,149,80,80,104,8],right,[93,12],left,null,[107,91,180,91,248,91],[40,91,90,120,128,140]]+g
	out.big = [full,[12,full.slice(1).filter(func(a): return a!=null),[5,10,10,15,15,20,25,25,31,31,37,42,47,52,57,62,67,72,77,77,83,83,89,95,100,100],61],
		[5,0,5,0,5,0,0,5,5,0,6,0,6,5,5,5,5,5,5,5,5,0,6,0,6,6,5,0],[1,0,3,0,3,0,0,3,3,0,5,0,5,2,3,3,3,2,3,3,2,0,5,0,5,5,2,0]]
	var y = [[186,14,200,40,226,74],[235,73,216,100,228,138],[226,128,238,128,248,128],[128,43],[201,35,156,70,131,93],[128,61],[155,93,150,110,192,131],[236,35,216,80,192,127],[192,127,180,127,160,127],
		[173,127,130,160,102,188],[98,126,98,134,98,142],[74,132],[74,138,156,138,248,138],[40,138,156,138,246,138]]
	full = [[203,93],[203,93,226,93,248,93],[40,93,80,50,104,8],right,[194,170],left,null,[107,91,180,91,248,91],[40,91,130,110,232,123]]+y
	out.mcteri = [full,[15,full.slice(1).filter(func(a): return a!=null),[5,10,10,15,15,20,25,30,35,41,47,53,59,65,71,77,83,89,95,100,100],62],
		[5,0,5,0,5,0,0,5,5,5,5,6,6,6,6,6,6,6,6,6,6,5,0],[1,0,3,0,3,0,0,3,3,3,3,3,4,4,3,5,5,5,5,5,2,2,0]]
	var o = [[126,181],[80,179],right,[189,186],left,null,[126,141],[150,144,200,144,248,144],[40,144,110,130,182,122],[224,14,200,40,176,62],[196,74,211,100,226,126],[230,120,240,120,248,120],[122,136,180,136,248,136],
		[128,69],[162,140,140,130,131,119],[128,87],[155,119,110,150,74,180],[124,144,96,138,74,132],[74,132],[74,138,156,138,246,138]]
	full = [[203,43],start,[40,43,100,100,150,120],[150,110,150,144]]+o
	full[12] = [40,91,110,130,182,122] # on its own this step starts at the usual height
	out.filet = [full,[16,[start,[40,43,100,100,150,144]]+o.filter(func(a): return a!=null),[5,15,20,25,25,30,30,36,42,47,52,57,60,63,67,72,77,83,89,95,100],55],
		[5,0,5,5,5,5,0,5,0,0,6,6,5,5,5,3,3,4,5,5,6,6,6,5],[1,0,0,2,3,3,0,3,0,0,5,5,3,3,3,1,1,1,3,2,5,5,4,2]]
	for two in [false,true]:
		var q = [[203,93],[203,93,226,93,248,93],[40,93,80,50,104,8],right,[28 if two else 91,12],left,null,[107,91,180,91,248,91],[40,91,90,120,127,134],[22,62,90,80,122,106],[66,62,90,80,122,106],
			[155,82],[155,82,130,130,108,178],[156,132,196,132,236,132],[196,39,185,90,177,147],[234,41,215,90,200,134],[228,132,238,132,248,132],[36,43],[201,35,120,70,40,93],[37,61],[64,93,50,140,36,176],[86,134,60,134,40,134]]
		if two:
			q.append([14,153,20,165,36,176])
		q += [[84,138,60,136,41,134],[86,136],[40,133,150,133,248,133],[40,133,156,133,246,133]]
		var all = q.slice(1).filter(func(a): return a!=null)
		if two:
			out.dq = [q,[14,all,[5,9,9,13,13,17,21,25,29,33,38,42,46,50,54,58,62,66,71,76,81,86,96,96,100],53],
				[5,0,4,0,4,0,0,4,4,4,4,4,5,4,4,4,4,4,4,4,5,5,5,5,10,0,4],[1,0,2,0,2,0,0,2,2,2,2,1,5,1,2,2,1,2,2,1,4,4,4,4,6,0,1]]
		else:
			out.qp = [q,[13,all,[5,9,9,13,13,17,21,26,31,36,41,46,51,56,61,66,71,76,80,84,88,96,96,100],53],
				[5,0,4,0,4,0,0,4,4,5,5,5,5,5,5,5,5,5,5,5,4,4,4,8,0,4],[1,0,2,0,2,0,0,2,2,3,3,2,5,2,3,3,2,3,2,1,3,3,3,5,0,1]]
	var e = [[64,185],[36,43],[36,50,60,110,74,138],[37,61],[193,8,130,80,74,144],[128,43],[225,45,180,80,130,93],[128,61],[154,93,110,150,74,184],[122,134,180,134,248,134],
		[82,69],[161,140,120,130,84,117],[83,87],[108,117,90,150,74,190],[74,116,74,130,74,142],[74,142],[74,142,156,142,246,142]]
	out.emc = [e,[10,e,[6,12,18,24,30,36,42,48,55,55,62,69,76,82,88,94,100],62],[6,6,6,6,6,6,6,6,7,0,7,7,7,6,6,6,6],[2,4,4,3,4,4,4,3,6,0,5,5,4,5,4,2,3]]
	return out

func test_burgers():
	# What the burgers add to act.gd: both arrow keys, food that waits, letting go, sliding along and flicking.
	go("cheese")
	cheeseburgers.step = 3
	cheeseburgers.begin()
	cheeseburgers.left_key()
	assert(cheeseburgers.step==3)
	cheeseburgers.right_key()
	assert(cheeseburgers.step==4)
	trace([67,186])
	cheeseburgers.right_key()
	assert(cheeseburgers.step==5)
	cheeseburgers.left_key()
	assert(cheeseburgers.step==6)
	cheeseburgers.marked = cheeseburgers.clock
	_process(4.0)
	assert(cheeseburgers.step==6 and not cheeseburgers.hinted)
	tap(214,566)
	assert(cheeseburgers.step==6 and not cheeseburgers.hinted)
	_process(0.2)
	assert(cheeseburgers.step==7)
	# The buns stay at the height where they were let go, and the sheet stays where it was left.
	trace([107,91,150,150,248,150])
	assert(cheeseburgers.step==8 and cheeseburgers.item==Vector2(80,684))
	cheeseburgers.step = 11
	cheeseburgers.begin()
	press(Vector2(244,624))
	move_pointer(Vector2(300,700))
	release(Vector2(300,700))
	assert(cheeseburgers.step==11 and cheeseburgers.item==Vector2(204,624) and not cheeseburgers.hinted)
	press(Vector2(304,624))
	move_pointer(Vector2(20,624))
	assert(cheeseburgers.item.x==136)
	move_pointer(Vector2(480,624))
	assert(cheeseburgers.step==12)
	release(Vector2(480,624))
	# Touching the waiting tongs is free, closing the tray is not asked for again.
	cheeseburgers.step = 18
	cheeseburgers.begin()
	tap(220,570)
	assert(cheeseburgers.step==18 and not cheeseburgers.hinted)
	# A flick sends the sandwich over both tables. A slow stroke, or one to the left, does not.
	cheeseburgers.step = 22
	cheeseburgers.begin()
	press(Vector2(140,660))
	move_pointer(Vector2(200,660))
	_process(0.3)
	release(Vector2(200,660))
	assert(not cheeseburgers.sliding)
	press(Vector2(200,660))
	move_pointer(Vector2(150,660))
	release(Vector2(150,660))
	assert(not cheeseburgers.sliding)
	press(Vector2(150,660))
	move_pointer(Vector2(200,664))
	release(Vector2(200,664))
	assert(cheeseburgers.sliding and cheeseburgers.step==22)
	for i in 80:
		if state=="cheese":
			_process(0.016)
	assert(state=="finish" and not cheeseburgers.hinted)
	# Both squirts of Big Mac sauce can be done without lifting the finger, and one hint covers the two.
	go("big")
	bigs.step = 9
	bigs.begin()
	points = 0
	faults = 0
	bigs.wrong()
	press(Vector2(292,412))
	move_pointer(Vector2(218,516))
	_process(0.41)
	assert(bigs.step==10 and bigs.held and bigs.hinted and faults==0)
	move_pointer(Vector2(314,524))
	_process(0.41)
	release(Vector2(314,524))
	assert(bigs.step==11 and points==6 and faults==5)
	back()
	activity = "fries"
	return true

func serve(kind,wrong=[],wait=0.0):
	# Plays one customer. wrong: questions to miss twice first. wait: idle seconds at the first question.
	go(kind)
	var m = kitchens[kind]
	var asked = []
	var spoken = []
	var time = 0.0
	while state==kind and time<400:
		if m.who>0 and (spoken.is_empty() or spoken[-1]!=m.line):
			spoken.append(m.line)
		if m.asking():
			if asked.is_empty() and wait>0:
				_process(wait)
				time += wait
			var right = m.cards.find(m.now())
			assert(m.cards.size()==3 and right>=0 and m.cards.count(m.now())==1)
			if asked.size() in wrong:
				for i in 2:
					tap(m.SLOTS[(right+1+i)%3],700)
				assert(m.asking() and m.missed)
			tap(40+m.SLOTS[1],500) # beside the cards nothing happens
			assert(m.asking())
			asked.append(m.now())
			tap(m.SLOTS[right],700)
			assert(not m.asking())
			tap(m.SLOTS[(right+1)%3],700)
		_process(0.1)
		time += 0.1
	return [asked,spoken,time]

func test_service():
	for kind in ["counter","drive"]:
		go("exercise")
		go("study")
		selected = false
		for i in 16:
			tap(482,722)
		var row = 2 if kind=="counter" else 3
		for i in 2:
			tap(260,458+84*row)
		assert(state=="review" and activity==kind)
		for i in 4:
			tap(420,666)
		tap(256,575)
		assert(state==kind and points==100)
		tap(20,20)
		assert(state==kind)
		tap(20,185)
		assert(state=="study")
		var m = kitchens[kind]
		var seen = serve(kind)
		assert(seen[0]==([0,1,2,3,4,5,6,7,0] if kind=="counter" else [0,1,3,4,5,6,2,7,0]),str(seen[0]))
		assert(seen[1].size()==11,str(seen[1]))
		assert(state=="finish" and final_score()==100 and m.left>=18 and m.left<=24,str(m.left))
		_process(3.1)
		assert(state=="done" and records.get_value(kind,"best")==100)
		# Seen on the supplied game: several misses on one question cost 5 together.
		serve(kind,[0])
		assert(final_score()==95)
		serve(kind,[1,4])
		assert(final_score()==90)
		# Out of time: the customer is still served, and 20 points go at the end.
		serve(kind,[0],100.0)
		assert(state=="finish" and m.left==0 and final_score()==75)
		serve(kind,range(9),100.0)
		assert(points-faults==35 and final_score()==40)
		for e in m.events.values():
			for shot in e[1]:
				for c in ["_a","_b"]:
					var key = "v_"+shot[1]
					assert(shot[1]=="" or ResourceLoader.exists("res://en/"+key+".png") or ResourceLoader.exists("res://en/"+key+c+".png"),str(key))
	back()
	activity = "fries"
	return true

func test_tables():
	var slices = [[168,120,180,110,156,84],[168,122,170,112,124,84],[168,124,165,112,92,84]]
	var turns = [[36,99,150,130,254,75],[232,73,226,76],[230,73,215,90,192,73]]
	var piles = [[168,120,210,130,252,68],[230,88,222,68],[215,88,192,68]]
	var last = [[160,68,180,100,196,123],[128,148,100,120,80,101],[69,58]]
	assert(table_steps("bacon",[[48,180],[48,180,90,160,120,144],[168,120]]+slices+[null]+turns+[null]+piles+last,
		[6,6,6,6,6,6,6,7,7,7,6,7,7,0,6,6,5],[1,1,2,3,3,3,0,4,4,4,0,4,4,0,3,2,1],[3,4,5,15]))
	var fill = [184,152,110,110,36,72]
	var vat = [[36,84,60,90,10,84],[216,84,190,80,160,112],[168,168],[234,27]]
	var grips = [[126,128,110,100,90,62],[66,62,120,90,163,104],[139,104,110,80,90,62],[66,62,120,80,164,94],[140,94,110,80,90,62],[66,62,120,80,165,84]]
	var back_again = [[160,96,200,96,246,96],[40,96,60,90,46,62]]
	var hang = [[46,74,60,80,10,84],[216,96,190,85,160,77],[128,128,128,90,128,44],[140,32]]
	assert(table_steps("fish",[[184,152],fill,[184,152],fill,[184,152],fill]+vat+[null,[168,168],[160,134],[160,120]]+back_again+grips+hang,
		[4,4,4,4,4,4,0,6,6,0,0,6,6,6,0,4,5,5,5,5,5,5,0,4,4,4],[1,2,1,2,1,2,0,5,4,0,0,3,5,6,0,2,4,4,4,4,4,4,0,2,2,2],[13,15,24]))
	var way = burger_strokes()
	for kind in way:
		var a = way[kind]
		assert(table_steps(kind,a[0],a[2],a[3],[]))
	var runs = {
		"bacon":[6,[[48,180,90,160,120,144],[168,120]]+slices+turns+piles+last,[12,18,24,30,42,49,56,69,76,83,83,89,95,100],38],
		"fish":[17,[fill,fill,fill]+vat+[[168,168],[160,134,5.1]]+back_again+grips+hang,[8,16,24,24,30,36,36,42,54,54,58,63,68,73,78,83,88,88,92,96,100],3+5+4+3+5+2+24+2+2+2]
	}
	for kind in way:
		runs[kind] = way[kind][1]
	for kind in runs:
		var a = runs[kind]
		go("exercise")
		go("study")
		selected = false
		for i in 20:
			tap(482,440)
		for i in mini(16,a[0]-3):
			tap(482,722)
		var y = 458+84*(a[0]-study_top)
		tap(260,y)
		assert(selected and activity==kind)
		tap(260,y)
		assert(state=="review")
		for i in reviews[kind].size()-1:
			tap(420,666)
		tap(256,575)
		assert(state==kind)
		var seen = table_run(kind,a[1],false)
		assert(seen==a[2],str(seen))
		assert(state=="finish" and faults==0)
		_process(3.1)
		assert(state=="done" and final_score()==100 and records.get_value(kind,"best")==100)
		table_run(kind,a[1],true)
		assert(state=="finish" and points==100 and faults==a[3],"%s %d" % [kind,faults])
	# Letting go of the basket while it drains starts the five seconds again, and is charged once.
	go("fish")
	fishes.step = 13
	fishes.begin()
	for i in 3:
		press(Vector2(320,630))
		_process(3.0)
		assert(fishes.kept>2.9)
		release(Vector2(320,630))
		assert(fishes.kept==0 and fishes.hinted)
	press(Vector2(320,630))
	_process(5.1)
	assert(fishes.step==14 and faults==6)
	# The turner is picked up again by moving onto it, and stays where it was dropped.
	go("bacon")
	bacons.step = 7
	bacons.begin()
	press(Vector2(72,582))
	move_pointer(Vector2(300,640))
	release(Vector2(300,640))
	assert(bacons.item==Vector2(300,640) and not bacons.hinted)
	press(Vector2(20,400))
	move_pointer(Vector2(300,630))
	assert(bacons.held)
	release(Vector2(300,630))
	back()
	activity = "fries"
	return true

func test_music():
	go("home")
	assert(tunes.song==4 and tunes.voices.size()>0)
	tunes._process(5.0)
	var at = tunes.elapsed
	sound.play(0,1,1)
	go("main")
	go("exercise")
	assert(tunes.song==4 and tunes.elapsed==at) # carries on through the menus and under effects
	tunes._process(tunes.span-at+0.1)
	assert(absf(tunes.elapsed-0.1)<0.001 and tunes.index>0) # loops
	go("check")
	assert(tunes.song==9 and tunes.elapsed==0)
	for pair in [["study",9],["review",9],["freezer",9],["fill",9],["study",9],["guide",9],["home",4],["modern",9],["pickup",-1],["history",9],["chart",9],["sound",-1]]:
		go(pair[0])
		assert(tunes.song==pair[1])
	for key in kitchens:
		go("review")
		go(key)
		assert(songs.has(key) and tunes.song==songs[key])
	activity = "counter"
	go("counter")
	go("finish")
	assert(tunes.song==3)
	go("done")
	assert(tunes.song==-1)
	return true

func test_deck():
	assert(state=="sound" and not deck.playing)
	for t in 2:
		for e in deck.lists[t]:
			assert(e is String or sound.banks[e[0]].groups[t].size()>e[1])
	var r = deck.places()
	var k = deck.keys(r.keys).map(func(b): return b.get_center())
	tap(k[2].x,k[2].y)
	assert(deck.playing and deck.heard==[0,1] and sound.voices.size()>0)
	tap(k[3].x,k[3].y)
	assert(deck.heard==[0,2] and deck.playing)
	tap(k[1].x,k[1].y)
	tap(k[1].x,k[1].y) # from the first back to the last, over the headings
	assert(deck.heard==[0,deck.lists[0].size()-1] and deck.top==deck.most())
	tap(k[2].x,k[2].y)
	assert(not deck.playing and sound.voices.is_empty())
	var c = r.list.get_center()
	drag_test(c,c+Vector2(0,120)) # scrolls without choosing
	assert(deck.top==deck.most()-120 and not deck.playing)
	deck.speed = 0.0
	var row = deck.row_at(c)
	tap(c.x,c.y)
	assert(deck.playing and deck.heard==[0,row])
	tap(c.x,c.y)
	assert(not deck.playing)
	tap(k[0].x,k[0].y)
	assert(deck.loop)
	tap(c.x,c.y)
	sound.elapsed = sound.duration+1
	deck.process(0.0)
	assert(deck.playing and sound.elapsed==0)
	tap(k[0].x,k[0].y)
	sound.elapsed = sound.duration+1
	deck.process(0.0)
	assert(not deck.playing)
	tap(r.tabs.end.x-40,r.tabs.get_center().y)
	assert(deck.tab==1 and deck.lists[1].size()==154)
	var v = deck.slider(r.volume)
	var gain = sound.gain
	tap(v.position.x+v.size.x*0.25,v.get_center().y)
	assert(absf(sound.gain-0.25)<0.01 and tunes.gain==sound.gain)
	sound.gain = gain
	tunes.gain = gain
	tap(r.back.get_center().x,r.back.get_center().y)
	assert(state=="home" and not deck.playing)
	return true

func keys_test(s):
	# Types on the board of MGR Mode, by the keys' own places.
	for name in s.split(" "):
		var k = mgr.keys().filter(func(e): return e[0]==name)[0]
		tap(k[2]*2,384+k[3]*2)

func test_mgr():
	records.clear()
	crew.ensure()
	crew.put(0,"ses",0,97)
	go("home")
	go("main")
	tap(130,640)
	tap(130,640)
	assert(state=="mgr" and mgr.mode=="menu" and tunes.song==9)
	# A new crew member. Twenty is too long a name, so only six letters stay.
	tap(194,670)
	assert(mgr.mode=="menu" and mgr.chosen=="entry")
	tap(194,670)
	assert(mgr.mode=="entry")
	tap(256,488)
	keys_test("A B 1 2 C done")
	assert(mgr.mode=="id" and mgr.typed=="AB12C") # six are needed
	keys_test("space hira 3 4 done")
	assert(mgr.mode=="name" and mgr.form.id=="AB12C3" and mgr.kana)
	keys_test("か voiced は half つ small turn カ voiced delete abc case b case A B C D done")
	assert(mgr.mode=="face" and mgr.form.name=="がぱっbAB" and mgr.form.face==8)
	tap(166,714)
	assert(mgr.form.face==0)
	tap(424,600)
	assert(mgr.form.face==7)
	tap(390,714)
	keys_test("A 2 1 done")
	assert(mgr.mode=="store" and mgr.form.age=="21")
	back()
	assert(mgr.mode=="age" and mgr.typed=="21")
	back()
	assert(mgr.mode=="face" and mgr.form.face==7)
	tap(390,714)
	keys_test("done 1 6 0 7 0 0 done")
	assert(mgr.mode=="confirm")
	tap(256,576)
	tap(256,624)
	assert(mgr.mode=="confirm" and crew.everyone()==[0])
	tap(256,576)
	tap(256,528)
	assert(mgr.mode=="saved" and crew.everyone()==[0,1] and crew.called(1)=="がぱっbAB" and crew.face(1)==7 and crew.now()==0)
	_process(1.1)
	assert(mgr.mode=="entry" and crew.value(0,"ses",0)==97)
	# The same ID again is refused.
	tap(256,488)
	assert(mgr.form.store=="")
	keys_test("A B 1 2 C 3 done")
	assert(mgr.mode=="twice")
	tap(256,600)
	assert(mgr.mode=="id" and mgr.typed=="")
	tap(30,730)
	# Deleting asks first, and an empty place cannot be chosen.
	tap(256,584)
	assert(mgr.mode=="pick")
	tap(256,700)
	assert(mgr.mode=="pick")
	tap(256,580)
	assert(mgr.mode=="delete" and mgr.doomed==1)
	tap(256,624)
	assert(mgr.mode=="pick" and crew.used(1))
	tap(30,730)
	tap(30,730)
	assert(mgr.mode=="menu" and mgr.chosen=="entry")
	# Verification: sign-offs, the Take-Off message and the next crew member.
	for n in [0,1]:
		crew.put(1,"ses",n,95)
		crew.put(1,"sec",n,100)
	tap(192,482)
	tap(192,482)
	assert(state=="chart" and crew.manager and crew.who()==0 and crew.shown(0)==0)
	tap(296,734)
	assert(crew.passed(0)==0)
	tap(176,172)
	assert(crew.who()==1 and crew.now()==0 and crew.shown(0)==2 and crew.can_sign())
	tap(296,734)
	assert(crew.passed(1)==1 and crew.value(1,"status",0)==2 and crew.shown(0)==1)
	crew.area = 2
	tap(296,734)
	assert(crew.asking)
	tap(310,660)
	assert(not crew.asking and crew.value(1,"status",2)==0)
	tap(296,734)
	tap(198,660)
	assert(crew.value(1,"status",2)==crew.SENT and crew.passed(1)==2 and not crew.can_sign())
	# What the manager opens counts for that crew member and leads back.
	crew.area = 1
	tap(200,594)
	assert(state=="review" and activity=="lot" and crew.now()==1)
	back()
	assert(state=="chart" and crew.manager and crew.who()==1 and crew.value(1,"status",2)==crew.SENT)
	tap(30,730)
	assert(state=="mgr" and mgr.mode=="menu" and not crew.manager)
	back()
	tap(130,470)
	tap(130,470)
	tap(256,580)
	assert(state=="chart" and crew.area==2 and crew.typed==0 and crew.value(1,"status",2)==crew.READ and crew.fresh.has(0) and crew.value(1,"status",0)==3)
	_process(20.0)
	# eCDP Ranking ends as the original's since the service closed, and leads back to the chart.
	tap(296,734)
	assert(state=="mgr" and mgr.mode=="ranking")
	tap(256,672)
	assert(mgr.mode=="link")
	_process(2.6)
	assert(mgr.mode=="closed")
	tap(256,600)
	assert(mgr.mode=="ranking")
	tap(30,730)
	assert(state=="chart" and not crew.manager)
	go("mgr")
	# Store layout and Wi-Fi settings are kept.
	tap(384,672)
	tap(384,672)
	assert(mgr.mode=="layout" and mgr.picks==[1,1,1])
	tap(216,472)
	tap(216,640)
	tap(244,724)
	assert(records.get_value("shop","prep")==0 and records.get_value("shop","bagging")==1 and records.get_value("shop","arch")==0 and mgr.said>0)
	tap(30,730)
	tap(384,482)
	tap(384,482)
	assert(mgr.mode=="wifi")
	tap(256,592)
	tap(256,592)
	tap(316,544)
	tap(180,668)
	assert(mgr.mode=="settings" and records.get_value("shop","any")==1)
	tap(30,730)
	tap(256,512)
	tap(256,512)
	assert(mgr.mode=="card")
	tap(256,512)
	tap(256,592)
	assert(mgr.mode=="wifi")
	tap(256,512)
	tap(256,512)
	tap(256,512)
	assert(mgr.mode=="link")
	_process(2.6)
	assert(mgr.mode=="closed")
	tap(256,600)
	assert(mgr.mode=="wifi")
	# With nobody left, Verification and Wi-Fi say so, and nobody comes back by itself.
	go("mgr")
	mgr.show("pick")
	for i in [0,1]:
		tap(256,460+120*i)
		tap(256,528)
		assert(mgr.mode=="erased")
		mgr.show("pick")
	assert(crew.everyone().is_empty())
	crew.ensure()
	assert(crew.everyone().is_empty())
	crew.best("ses",0,100)
	assert(crew.everyone().is_empty())
	mgr.open()
	tap(192,482)
	tap(192,482)
	assert(state=="mgr" and mgr.chosen=="none")
	go("history")
	tap(256,460)
	assert(state=="history")
	records.clear()
	crew.ensure()
	go("home")
	return true

func test_quiz():
	for course in 2:
		assert(quizzes[course].size()==50)
		for q in quizzes[course]:
			assert(q.size()==5 and q[2]!=q[3] and q[3]!=q[4] and q[2]!=q[4] and q[1]<11)
	go("main")
	tap(380,650)
	tap(380,650)
	assert(state=="challenge" and tunes.song==5 and quiz.mode=="choose" and quiz.veil>0)
	_process(0.7)
	assert(quiz.veil==0)
	tap(140,560)
	assert(quiz.mode=="dialog" and quiz.course==0)
	tap(368,632)
	assert(quiz.mode=="choose")
	tap(380,560)
	tap(166,632)
	assert(quiz.mode=="dialog" and quiz.course==1)
	_process(0.55)
	assert(quiz.mode=="count" and tunes.song==6 and quiz.round_.size()==10)
	# all right, then one wrong and one too late on the second course played
	for lap in 2:
		_process(0.2)
		assert(quiz.veil==0)
		_process(3.21)
		_process(0.55)
		_process(0.2)
		assert(quiz.mode=="start")
		_process(0.81)
		for i in 10:
			assert(quiz.mode=="ask" and quiz.marks.size()==i)
			var q = quiz.round_[i]
			assert(quizzes[1].any(func(e): return e[0]==q[0] and e[2]==q[2][q[3]]))
			if lap==1 and i==0:
				_process(21.4)
			else:
				tap(256,490+100*((q[3]+(1 if lap==1 and i==1 else 0))%3))
			assert(quiz.mode=="sign")
			_process(0.33)
			assert(quiz.mode=="blink")
			_process(1.01)
		assert(quiz.mode=="finish" and quiz.score()==(100 if lap==0 else 80))
		_process(1.7)
		_process(0.55)
		assert(quiz.mode=="result" and tunes.song==8)
		_process(0.2)
		if lap==0:
			tap(260,580)
			_process(0.55)
			assert(quiz.mode=="count" and quiz.marks.is_empty())
	back()
	_process(0.55)
	assert(quiz.mode=="choose" and tunes.song==5)
	_process(0.2)
	back()
	assert(state=="main")
	go("home")
	return true

func test_crew():
	records.clear()
	records.set_value("fries","best",97) # scores of an earlier build go to the first crew member
	records.set_value("quiz","best",7)
	crew.ensure()
	assert(crew.everyone()==[0] and crew.value(0,"ses",0)==97 and crew.value(0,"sec",0)==70 and crew.total(0)==167)
	assert(crew.add("Ann",9)==1 and crew.add("Bo",3)==2)
	go("home")
	go("main")
	tap(130,470) # one tap highlights the tile, the next opens it
	assert(state=="main" and selected and tile=="history")
	tap(130,640)
	assert(state=="main" and tile=="mgr")
	tap(380,640)
	assert(state=="main" and tile=="challenge")
	tap(380,470)
	assert(state=="main" and selected and tile=="exercise")
	tap(130,470)
	tap(130,470)
	assert(state=="history" and crew.top==0)
	tap(256,580)
	assert(state=="history" and crew.now()==1)
	tap(480,702)
	assert(crew.top==1)
	drag_test(Vector2(480,384+2*crew.knob()),Vector2(480,760))
	assert(crew.top==7)
	tap(256,580)
	assert(state=="history" and crew.now()==1) # an empty place
	drag_test(Vector2(480,384+2*crew.knob()),Vector2(480,400))
	assert(crew.top==0)
	tap(256,580)
	assert(state=="chart" and crew.area==0 and crew.rows().size()==5)
	tap(480,700)
	tap(480,700)
	tap(480,700)
	assert(crew.first==2)
	tap(480,430+30)
	assert(crew.first==1)
	tap(306,432)
	assert(crew.area==1 and crew.first==0)
	tap(84,426)
	assert(crew.area==11)
	tap(410,426)
	assert(crew.area==1)
	# A row opens its training, and leaving it leads back to the chart.
	tap(200,594)
	assert(state=="review" and activity=="lot" and from_chart)
	back()
	assert(state=="chart" and crew.area==1)
	tap(200,530)
	assert(state=="guide" and soc.mode=="items" and soc.cat==1)
	back()
	assert(state=="chart" and crew.value(1,"soc",1)==1 and crew.value(0,"soc",1)==0)
	tap(202,432)
	tap(200,594)
	assert(state=="review" and activity=="fries")
	points = 100
	faults = 9
	go("done")
	assert(crew.value(1,"ses",0)==91 and crew.value(0,"ses",0)==97)
	points = 80
	go("done")
	assert(crew.value(1,"ses",0)==91) # the best is kept
	_process(0.6)
	tap(256,628)
	assert(state=="chart")
	crew.first = 2
	tap(200,594)
	assert(state=="check" and check.mode=="start" and check.cat==0 and tunes.song==-1)
	play_check(10)
	assert(check.mode=="result" and crew.value(1,"sec",0)==100 and crew.ready(1,0) and not crew.ready(1,1))
	tap(264,620)
	steps(40)
	assert(state=="chart" and crew.value(1,"status",0)==1)
	# START! leads back to the list, and that to the chart.
	crew.area = 1
	crew.first = 0
	tap(200,658)
	assert(state=="check" and check.cat==2)
	tap(30,730)
	assert(state=="check" and check.mode=="list" and check.chosen==2)
	tap(30,730)
	assert(state=="chart" and crew.area==1)
	# The manager's Take-Off message is written out once.
	assert(not crew.ready(1,2))
	crew.put(1,"status",2,crew.SENT)
	go("chart")
	assert(crew.area==2 and crew.typed==0 and crew.value(1,"status",2)==crew.READ and crew.shown(2)==1)
	_process(20.0)
	assert(crew.typed<0)
	crew.put(1,"passed",0,1)
	assert(crew.passed(1)==1 and crew.place(1,[4,400])==Vector2(36+191*188/400,132-94/4))
	tap(30,730)
	assert(state=="history")
	tap(30,730)
	assert(state=="main")
	for i in 7:
		crew.add("x",0)
	assert(crew.add("full",0)==-1)
	activity = "fries"
	from_chart = false
	records.clear()
	crew.ensure()
	return true

func steps(frames):
	for i in frames:
		_process(1/60.0)

func play_check(good):
	# From START! to Your Score with so many right answers; the next one is wrong and the rest run out of time.
	tap(260,600)
	assert(check.mode=="lead")
	steps(21)
	assert(check.mode=="count" and tunes.song==-1)
	_process(3.0)
	steps(33)
	for i in 10:
		assert(check.mode=="ask" and check.n==i and check.order.size()==4 and tunes.song==4)
		if i<=good:
			var q = questions[check.cat][check.asked[i]]
			var rows = range(4).map(func(r): return check.shown(r))
			assert(not q[0] in rows and q[1] in rows and q[2] in rows and q[3] in rows and q[4] in rows)
			var row = rows.find(q[1] if i<good else q[3])
			tap(264,384+2*check.ANSWERS[row])
			assert(check.mode=="mark" and check.picked==row and check.right==mini(i+1,good))
			tap(264,384+2*check.ANSWERS[check.order.find(0)]) # a second tap changes nothing
			assert(check.right==mini(i+1,good))
		else:
			_process(31.0)
			assert(check.mode=="ask")
			_process(0.3)
			assert(check.mode=="mark" and check.picked==-1)
		_process(3.01)
	assert(check.mode=="finish")
	_process(2.9)
	steps(33)
	assert(check.mode=="result" and check.right==good and tunes.song==-1)
	steps(31)

func test_check():
	records.clear()
	crew.ensure()
	from_chart = false
	go("exercise")
	tap(250,680) # one tap highlights the tile, the next opens the list
	assert(state=="exercise" and selected and tile=="check")
	tap(370,490)
	assert(state=="exercise" and selected and tile=="exercise")
	tap(250,680)
	assert(state=="exercise" and tile=="check")
	tap(250,680)
	assert(state=="check" and check.mode=="list" and check.chosen==-1 and check.top==0 and tunes.song==9)
	# Arrows and knob
	tap(484,740)
	assert(check.top==1)
	tap(484,400)
	tap(484,400)
	assert(check.top==0)
	drag_test(Vector2(484,384+2*check.knob()),Vector2(484,760))
	assert(check.top==8)
	drag_test(Vector2(484,384+2*check.knob()),Vector2(484,390))
	assert(check.top==0)
	# Choosing another one first only moves the highlight; START! has a way back.
	tap(260,460)
	tap(260,544)
	assert(check.mode=="list" and check.chosen==1)
	tap(260,544)
	assert(check.mode=="start" and check.cat==1 and tunes.song==-1)
	tap(30,730)
	assert(check.mode=="list" and check.chosen==1 and tunes.song==9)
	# Every category to 100
	for c in 12:
		check.top = clampi(c-3,0,check.TOP)
		var y = 384+2*check.ROWS[c-check.top]
		check.chosen = -1
		tap(260,y)
		tap(260,y)
		assert(check.mode=="start" and check.cat==c)
		play_check(10)
		assert(crew.value(0,"sec",c)==100)
		var seen = check.asked.duplicate()
		seen.sort()
		assert(seen==range(10))
		tap(264,620)
		steps(40)
		assert(state=="exercise")
		go("check")
	# Wrong answers and no answers; Try Again starts the countdown at once. The best result is kept.
	crew.put(0,"sec",3,0)
	check.open_test(3)
	play_check(6)
	assert(crew.value(0,"sec",3)==60)
	tap(264,540)
	assert(check.mode=="lead" and check.cat==3 and check.right==0)
	check.enter("start")
	play_check(0)
	assert(check.right==0 and crew.value(0,"sec",3)==60)
	# The back key gives up a test, then leaves the list.
	check.open_test(3)
	tap(260,600)
	steps(60)
	back()
	assert(state=="check" and check.mode=="start")
	back()
	back()
	assert(state=="exercise")
	return true

func test_soc():
	records.clear()
	crew.ensure()
	from_chart = false
	go("exercise")
	tap(130,520) # one tap highlights the tile, the next opens the chapters
	assert(state=="exercise" and selected and tile=="soc")
	tap(130,520)
	assert(state=="guide" and soc.mode=="cats" and soc.chosen==-1 and tunes.song==9)
	assert(soc.book.size()==11 and soc.book.reduce(func(n,c): return n+c.items.size(),0)==82)
	drag_test(Vector2(484,384+2*soc.knob()),Vector2(484,760))
	assert(soc.top==7)
	drag_test(Vector2(484,384+2*soc.knob()),Vector2(484,390))
	tap(484,740)
	assert(soc.top==1)
	tap(484,400)
	tap(484,400)
	assert(soc.top==0)
	var pages = 0
	var films = 0
	for c in 11:
		soc.top = clampi(c-3,0,soc.limit())
		soc.chosen = -1
		var y = 384+2*soc.ROWS[c-soc.top]
		tap(260,y)
		assert(soc.mode=="cats" and soc.chosen==c)
		tap(260,y)
		assert(soc.mode=="items" and soc.cat==c and soc.chosen==-1)
		for i in soc.book[c].items.size():
			soc.top = clampi(i-3,0,soc.limit())
			y = 384+2*soc.ROWS[i-soc.top]
			tap(260,y)
			if soc.mode=="items":
				tap(260,y)
			assert(soc.mode=="pages" and soc.item==i and tunes.song==2)
			var last = soc.book[c].items[i].pages.size()-1
			tap(140,500)
			assert(soc.page==0)
			for n in last+1:
				assert(soc.page==n)
				pages += 1
				var p = soc.now()
				tap(470,734)
				assert(soc.tip==(0 if p.has("a") else -1))
				if p.has("a"):
					for k in p.a.size()+1:
						tap(384,500)
					assert(soc.tip==p.a.size()-1 and soc.page==n)
					tap(36,732)
					assert(soc.mode=="pages" and soc.tip==-1)
				films += int(p.has("f"))
				tap(384,500)
			assert(soc.page==last)
			tap(36,732)
			assert(soc.mode=="items" and soc.chosen==i and tunes.song==9)
			soc.chosen = -1
		assert(crew.value(0,"soc",c)==0)
		tap(36,732)
		assert(soc.mode=="cats" and soc.chosen==c and crew.value(0,"soc",c)==1)
	assert(pages==622 and films==24)
	back()
	assert(state=="exercise")
	return true

func test_opening():
	# Both logos and the film the first time, and a tap that ends it.
	tap_launcher(0)
	assert(state=="opening" and film.mode=="logo1")
	for part in ["logo2","attract"]:
		for i in 80:
			film.process(1/60.0)
		assert(state=="opening" and film.mode==part)
	for i in 70:
		film.process(1/60.0)
	assert(film.player.is_playing() and film.player.stream!=null)
	assert(tunes.song==4)
	tap(300,300)
	for i in 10:
		film.process(1/60.0)
	assert(state=="main" and tunes.song==4 and not film.player.is_playing())
	back()
	assert(state=="home")
	tap_launcher(0)
	assert(state=="main")
	return true

func test_films():
	# Every film of the SOC Guide opens from its page, with all four buttons of the player.
	var found = {}
	go("guide")
	soc.open()
	for c in soc.book.size():
		for i in soc.book[c].items.size():
			for n in soc.book[c].items[i].pages.size():
				if not soc.book[c].items[i].pages[n].has("f"):
					continue
				soc.cat = c
				soc.read(i)
				soc.page = n
				soc.play_film()
				assert(state=="film" and film.phase=="wait" and film.player.stream!=null and tunes.song==3)
				found[film.player.stream.file] = true
				for k in 40:
					film.process(1/60.0)
				assert(film.phase=="play" and film.player.is_playing())
				tap(384,548)
				assert(film.phase=="pause" and film.player.paused)
				tap(384,548)
				assert(film.phase=="play" and not film.player.paused)
				tap(140,548)
				assert(film.phase=="wait")
				tap(32,722)
				for k in 10:
					film.process(1/60.0)
				assert(state=="guide" and soc.mode=="pages" and soc.page==n and tunes.song==9)
	assert(found.size()==24)
	go("exercise")
	return true

func test_noises():
	# Every sound in the table belongs to a step, and the activities played so far made theirs.
	var spoken = {}
	for name in kitchens:
		if "steps" in kitchens[name]:
			for s in kitchens[name].steps:
				spoken[s.get("hint","")] = true
				spoken[name+"|"+s.get("hint","")] = true
				spoken[s.get("img","")+"|"+s.get("hint","")] = true
	for table in [noises.DONE,noises.BEGIN]:
		for hint in table:
			if not spoken.has(hint):
				print("no step for the sound of: ",hint)
				return false
	for n in range(0x0f,0x5d)+[8,12,0x6b,0x6c,0x6d]:
		if not n in rung and not n in [0x15,0x2d,0x2e,0x49,0x4a]:
			print("never played: ",n)
	return true

func test_modern():
	# From Home through the menu of Modern into each activity and back, with nothing written into Original's records.
	var before = records.get_section_keys("crew0") if records.has_section("crew0") else []
	for i in remakes.size():
		var row = modern.row(i).get_center()
		go("home")
		tap_launcher(1)
		assert(state=="modern")
		modern.sheet = i/modern.ROWS
		tap(256,row.y)
		assert(state==remakes[i] and activity==state)
		kitchens[state].run()
		go("done")
		assert(records.get_value(activity,"best")==100)
		_process(0.6)
		tap(256,550)
		assert(state==remakes[i])
		go("done")
		_process(0.6)
		tap(256,630)
		assert(state=="modern" and modern.sheet==i/modern.ROWS)
		tap(256,row.y)
		tap(40,185)
		assert(state=="modern")
	assert((records.get_section_keys("crew0") if records.has_section("crew0") else [])==before)
	tap(40,725)
	assert(state=="home")
	tap_launcher(1)
	modern.sheet = 0
	for i in modern.sheets()-1:
		tap(modern.NEXT.get_center().x,modern.NEXT.get_center().y)
		assert(modern.sheet==i+1)
	tap(256,modern.row(remakes.size()).get_center().y)
	assert(state=="pickup" and round_no==0)
	return true

func run_tests():
	await get_tree().process_frame
	assert(test_opening())
	for p in [Vector2(380,460),Vector2(370,490),Vector2(260,462)]:
		tap(p.x,p.y)
		assert(selected)
		tap(p.x,p.y)
	for i in 5:
		tap(420,666)
	tap(256,520)
	assert(state=="freezer")
	# Straight onto the first basket: no penalty.
	drag_test(Vector2(316,691),Vector2(145,560))
	assert(state=="fill" and fills==[1,0,0,0] and faults==0)
	for n in range(1,8):
		drag_test(bag,Vector2(145+(n%4)*78,560))
	assert(state=="rack" and points==6 and faults==0)
	for i in 4:
		drag_test(Vector2(145+i*78,530),hooks[i])
	assert(state=="slide")
	drag_test(Vector2(390,495),Vector2(500,500))
	drag_test(Vector2(80,496),Vector2(400,636))
	tap(440,731)
	tap(466,420)
	assert(state=="clock")
	_process(3.1)
	drag_test(Vector2(404,646),Vector2(403,550))
	press(Vector2(403,555))
	move_pointer(Vector2(296,555))
	release(Vector2(409,630))
	assert(state=="lift")
	press(Vector2(402,563))
	for i in 3:
		move_pointer(Vector2(402,622))
		move_pointer(Vector2(402,550))
	release(Vector2(402,640))
	assert(state=="resume")
	tap(470,420)
	_process(6.0)
	assert(state=="alarm")
	tap(438,733)
	drag_test(Vector2(400,640),Vector2(401,555))
	assert(state=="drain" and drain_time==0 and slips=={"work":4})
	slips.clear() # the rest of this run is played without mistakes
	press(Vector2(405,640))
	move_pointer(Vector2(404,546))
	_process(4.9)
	assert(state=="drain")
	_process(0.2)
	assert(state=="transfer")
	drag_test(Vector2(405,544),Vector2(505,509))
	tap(254,415)
	drag_test(Vector2(84,500),Vector2(151,633))
	_process(0.8)
	drag_test(Vector2(126,579),Vector2(15,501))
	drag_test(Vector2(420,522),Vector2(405,486))
	tap(480,556)
	assert(state=="salt")
	press(Vector2(415,728))
	for i in 3:
		move_pointer(Vector2(84+i*52,618))
		move_pointer(Vector2(106+i*52,673))
	release(Vector2(219,676))
	assert(state=="mix")
	press(Vector2(227,722))
	for i in 4:
		move_pointer(Vector2(150,606))
		move_pointer(Vector2(150,680))
	release(Vector2(150,610))
	for i in 3:
		assert(state=="bag" and carton==i+1)
		press(Vector2(285+i*34,727))
		move_pointer(Vector2(160,630))
		for j in 10:
			move_pointer(Vector2(110,630))
			move_pointer(Vector2(160,630))
		release(Vector2(388,632)) # one stroke: letting go first costs 2
	assert(state=="finish" and points==100 and faults==0)
	_process(3.1)
	assert(state=="done" and final_score()==100)
	assert(records.get_value("fries","runs")==1 and records.get_value("fries","best")==100)
	_process(0.6)
	tap(256,550)
	assert(state=="review" and page==0 and activity=="fries")
	assert(test_faults())
	assert(fries3.test())
	assert(hash3.test())
	assert(test_languages())
	assert(test_hash())
	assert(test_egg())
	assert(test_lot())
	assert(test_list())
	assert(test_muf())
	assert(test_sau())
	assert(test_patties())
	assert(test_tables())
	assert(test_burgers())
	assert(test_service())
	assert(test_music())
	assert(test_crew())
	assert(test_mgr())
	assert(test_noises())
	assert(test_quiz())
	assert(test_films())
	assert(test_soc())
	assert(test_check())
	assert(kitchens.flurry.test())
	assert(kitchens.shaker.test())
	assert(kitchens.pizza.test())
	assert(kitchens.mcrib.test())
	assert(kitchens.hotcakes.test())
	assert(kitchens.happy.test())
	assert(kitchens.rush.test())
	assert(kitchens.nuggets.test())
	assert(kitchens.drinks.test())
	assert(kitchens.donuts.test())
	assert(kitchens.wraps.test())
	assert(kitchens.pies.test())
	assert(test_modern())
	for i in 5:
		for id in ticket:
			tap(110+256*(id%2),415+90*(id/2))
		tap(419,720)
	assert(state=="packed" and score==5)
	tap(340,720)
	tap_launcher(2)
	assert(test_deck())
	go("exercise")
	for b in 2:
		for k in 2:
			for entry in sound.banks[b].groups[k]:
				for clip in entry[3]:
					assert(sound.banks[b].waves.has(clip[1]))
	await get_tree().create_timer(0.7).timeout
	var temp = "user://test-roundtrip-%d.cfg" % Time.get_ticks_usec()
	var saved = records.save(temp)
	assert(saved==OK)
	var kept = ConfigFile.new()
	var loaded = kept.load(temp)
	assert(loaded==OK and kept.get_value("crew0","sec11")==100 and kept.get_value("pickup","best")==5)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
	for problem in problems:
		push_error(problem)
	assert(problems.is_empty())
	if not untranslated.is_empty():
		print("NOT TRANSLATED YET (%d texts of %s): fine for a draft, not for a finished build" % [untranslated.size(),", ".join(drafts)])
	print("PASS fries, hashbrowns, lot & lobby, eggs, muffins, all four grill patties, canadian bacon, fish portions, six burgers, egg mcmuffin, front counter and drive-thru to 100, scrolling list, SOC guide, MGR mode, challenge quiz, opening, 24 films, activity sounds, penalties, score screen, McFlurry, shaker fries and personal pizza in Modern to 100, pickup, sound, self check in 12 categories to 100, languages, history round trip")
	get_tree().quit()



