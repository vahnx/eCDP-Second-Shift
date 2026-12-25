extends "res://ui.gd"
# What moves: the opening (two logos and a film), the 24 films of the SOC Guide, and the figures and stars of the menus.
# Order, times and places are from ecdp-rust (boot.rs, movie.rs, menu.rs). The films were converted to Ogg Theora, see HANDOFF.md.
const LOGO = 0x44 # frames each logo stays
const FADE = 8
const PAUSE = 43 # white frames between the second logo and the film, and
const RISE = 16 # frames the film takes to come out of the white, both seen on the supplied game
const RATE = 24.0 # pictures a second of every film
const WAIT = 0x1e # frames the title stays before a film starts
const FIRST = Vector2(70,82)
const PLAY = Vector2(192,82)
const SELECT = 2
const BACK = 3
const FANFARE = 0x7a

var player = VideoStreamPlayer.new()
var added = false
var mode = "" # logo1, logo2, attract, soc
var frame_no = 0.0 # since this part began
var leaving = -1.0 # frames of the fade out, or -1
var cues = 0
var skipping = false # ended by the player, not by itself
var seen = false # the opening comes once each time the program is started
# The player of the SOC Guide
var title = ""
var phase = "" # wait, play, pause, stop
var left = 0.0
var hand = ""
var lit = 0.0 # frames a tapped button stays pink
var tapped = ""

func _init(game):
	super(game,"film_sheet",preload("res://film_art.gd"))

func words():
	return ["Play","Pause","Back to Top"]

func ready_player():
	# Never shown itself: draw() shows its picture on the upper screen.
	if not added:
		added = true
		player.modulate.a = 0
		player.size = Vector2(2,2)
		player.expand = true
		player.mouse_filter = Control.MOUSE_FILTER_IGNORE
		g.add_child(player)

func load_film(name):
	ready_player()
	player.paused = false
	player.stream = load("res://films/"+name+".ogv")

func begin(part):
	mode = part
	frame_no = 0.0
	leaving = -1.0
	cues = 0

func opening():
	seen = true
	begin("logo1")
	load_film("adv")

func open(id,words_of):
	begin("soc")
	title = words_of
	load_film("soc"+id)
	hand = ""
	tapped = ""
	rewind()

func rewind():
	player.stop()
	player.paused = false
	phase = "wait"
	left = WAIT

func leave():
	if leaving<0:
		leaving = 0.0

func close():
	if added:
		player.stop()
		player.stream = null
	leaving = -1.0
	mode = ""

func back_key():
	if mode=="soc":
		g.sound.play(0,1,BACK)
	leave()

func process(dt):
	var frames = dt*60
	frame_no += frames
	if leaving>=0:
		leaving += frames
		if leaving>=FADE:
			var to = "guide" if mode=="soc" else "main"
			if mode.begins_with("logo") and not skipping:
				if mode=="logo1":
					begin("logo2")
				else:
					begin("attract")
				return
			skipping = false
			close()
			g.go(to)
		return
	match mode:
		"logo1","logo2":
			if frame_no>=LOGO:
				leave()
		"attract":
			attract()
		"soc":
			lit = maxf(0,lit-frames)
			if phase=="wait":
				left -= frames
				if left<=0:
					phase = "play"
					player.play()
			elif phase=="play" and not player.is_playing():
				phase = "stop"

func shot():
	# Number of the film picture on the screen.
	return player.stream_position*RATE if player.is_playing() else 720.0 if cues>0 else 0.0

func attract():
	if cues==0 and frame_no>=PAUSE and not player.is_playing():
		player.play()
	if cues==0 and frame_no>=PAUSE+RISE:
		cues = 1
		g.tunes.music(4)
	if cues==1 and shot()>=0x268:
		cues = 2
		g.tunes.fade(0x2e/60.0)
	if cues==2 and shot()>=0x2a8:
		cues = 3
		g.sound.play(0,1,FANFARE)
	if cues>0 and not player.is_playing():
		leave()

func at(p):
	if near(p,16,169,40,40):
		return "back"
	if near(p,FIRST.x,FIRST.y,96,88):
		return "first"
	if near(p,PLAY.x,PLAY.y,96,88):
		return "play"
	return ""

func press(p):
	if mode=="soc":
		hand = at(ds(p)) if leaving<0 else ""
		return
	# A tap anywhere ends the opening.
	if leaving<0 or not skipping:
		if mode=="attract":
			g.tunes.music(-1)
		skipping = true
		leave()

func release(p):
	var was = hand
	hand = ""
	if mode!="soc" or was=="" or at(ds(p))!=was or leaving>=0:
		return
	if was=="back":
		back_key()
		return
	g.sound.play(0,1,SELECT)
	tapped = was
	lit = 8
	if was=="first":
		rewind()
	elif phase=="play":
		phase = "pause"
		player.paused = true
	elif phase=="pause":
		phase = "play"
		player.paused = false
	elif phase=="stop":
		rewind()

# --- drawing -------------------------------------------------------------------------------------------------

func screen():
	var t = player.get_video_texture()
	if t:
		g.draw_texture_rect(t,Rect2(0,0,512,384),false)

func draw():
	if mode=="soc":
		draw_player()
	else:
		g.draw_rect(Rect2(0,0,512,768),Color.WHITE)
		if mode=="attract":
			g.draw_rect(Rect2(0,0,512,384),Color.BLACK)
			screen()
			# The M below fades in at the start and out again at the end.
			var n = shot()
			var white = clampf((n-0x2a8)/2 if n>0x2a8 else 0x1f-(n-1)/2,0,16)/16
			back("logo3",DOWN)
			g.draw_rect(Rect2(0,384,512,384),Color(1,1,1,white))
		else:
			back(mode)
	# Every change of scene goes through white.
	var white = leaving/FADE if leaving>=0 else 1-(frame_no-PAUSE)/RISE if mode=="attract" else 1-frame_no/FADE
	if white>0:
		g.draw_rect(Rect2(0,0,512,768),Color(1,1,1,clampf(white,0,1)))

func draw_player():
	g.draw_rect(Rect2(0,0,512,384),Color.BLACK)
	if phase in ["play","pause"]:
		screen()
	else:
		lines(title,128,96,240,Color.WHITE,0,15,null,true)
	back("w_low",DOWN)
	knob("first",FIRST,"first","Back to Top")
	knob("play",PLAY,"pause" if phase=="play" else "play","Pause" if phase=="play" else "Play")
	g.soc.home("back_on" if hand=="back" else "back")

func knob(name,where,look,label):
	var on = hand==name or tapped==name and lit>0
	pic(("" if g.lang=="en" else "b_")+look+("_on" if on else ""),where.x,where.y,DOWN)
	if g.lang!="en":
		word(label,Rect2(where.x-46,where.y-50,92,34),30,PINK,2,DOWN,"c")

# --- the menus -------------------------------------------------------------------------------------------------

const GLINTS = [[98,28],[200,133],[244,51],[11,49],[144,128],[186,17]] # stars around the title
const WOMAN = [[0,240],[2,180],[0,400],[2,180],[0,500],[2,180]] # [movement, frames]
const MAN = [[1,150],[3,96],[1,20],[4,160],[1,500],[3,96],[1,200],[4,160],[1,180],[3,96]]
const STARS = [[192,14],[131,46],[16,34],[14,167],[205,139]] # eCDP Exercise
var idle = 0.0

func figure(moves):
	var length = 0
	for m in moves:
		length += m[1]
	var t = fmod(idle,length)
	for m in moves:
		if t<m[1]:
			pic("m%d" % m[0],128,96,0,t)
			return
		t -= m[1]

func menu_top():
	# Main menu and the start screen.
	pic("sky_main",0,0)
	pic("sky0",0,0)
	figure(MAN)
	figure(WOMAN)
	for i in GLINTS.size():
		pic("m%d" % [6,7,8,5,6,7][i],GLINTS[i][0],GLINTS[i][1],0,idle)

func exercise_top():
	pic("sky1",0,0)
	pic("sky2",0,0)
	for i in STARS.size():
		pic("star%d" % i,STARS[i][0],STARS[i][1],0,idle)

func tile(key,area,face,frame_at,pen_at):
	# The chosen tile: its picture tinted, with the moving frame and pen. The still ones of the picture are covered first.
	for tint in [Color.WHITE,Color("eec6de")]:
		var box = area if tint==Color.WHITE else face
		g.draw_texture_rect_region(g.picture(key),box,box,tint)
		g.words_on(key,box.position,box)
	if key=="main":
		g.crew.pic("t_exercise",frame_at.x,frame_at.y,DOWN)
	else:
		pic("t_self",frame_at.x,frame_at.y,DOWN,g.age*60)
	pic("t_pen",pen_at.x,pen_at.y,DOWN,g.age*60)
