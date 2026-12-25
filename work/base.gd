extends Node2D

const hooks = [Vector2(418,498),Vector2(418,416),Vector2(322,498),Vector2(322,416)]
const reviews = ["fries","p1","p2","p3","p4","p5"]
const targets = {"slide":Vector2(488,496),"vat":Vector2(402,644),"lower":Vector2(438,730),"fast":Vector2(470,426),"shake":Vector2(402,554),"lift":Vector2(401,625)}
const hints = {
 "freezer":"Drag the bag up to the baskets",
 "fill":"Pour twice into each basket",
 "rack":"Drag a handle to the pink hook",
 "slide":"Slide the basket to the right",
 "vat":"Lower into the right side of the vat",
 "lower":"Tap the far right timer",
 "fast":"Tap Fast Forward",
 "shake":"Lift the basket out of the oil",
 "lift":"Shake left and right, then lower"
}
const ink = Color("152743")
const pink = Color("e81b76")
const gold = Color("ffcb48")
var state = "home"
var selected = false
var page = 0
var tex = {}
var lang = "en"
var strings = {}
var sound = preload("res://audio.gd").new()
var bank = 0
var kind = 0
var track = 0
var loop = false
var playing = false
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
var sway = 0.0
var questions
var question = 0
var order = []
var picked = -1
var score = 0
var ticket = []
var packed = []
var round_no = 0
var items = ["Double Stack","Spicy Wrap","Veggie Melt","Curly Fries","Lemon Soda","Berry Shake"]
var font = ThemeDB.fallback_font

func _ready():
	add_child(sound)
	set_language(TranslationServer.get_locale().split("_")[0])
	if "--test" in OS.get_cmdline_user_args():
		run_tests()

func set_language(code):
	lang = code if code in ["fr","ja"] else "en"
	tex.clear()
	var path = "res://"+lang+"/strings.dat"
	strings = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else {}
	path = "res://"+lang+"/quiz.dat"
	questions = JSON.parse_string(FileAccess.get_file_as_string(path if FileAccess.file_exists(path) else "res://en/quiz.dat"))
	if ResourceLoader.exists("res://"+lang+"/font.ttf"):
		font = load("res://"+lang+"/font.ttf")
	else:
		font = ThemeDB.fallback_font
	queue_redraw()

func picture(key):
	if not tex.has(key):
		var f = "res://"+lang+"/"+key+".png"
		tex[key] = load(f if ResourceLoader.exists(f) else "res://en/"+key+".png")
	return tex[key]

func go(next):
	state = next
	selected = false
	age = 0
	ttl = 0
	grab = -1
	held = false
	if next == "freezer":
		fills.fill(0)
		hung.clear()
		sway = 0
		bag = Vector2(275,480)
	queue_redraw()

func message(s):
	note = s
	ttl = 1.8
	queue_redraw()

func back():
	sound.halt()
	playing = false
	if state == "home":
		get_tree().quit()
	elif state == "review" and page > 0:
		page -= 1
		queue_redraw()
	else:
		go({"exercise":"main","study":"exercise","review":"study","quiz":"exercise","result":"exercise","main":"home","sound":"home","modern":"home","packed":"home"}.get(state,"study"))

func _notification(what):
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		back()

func _input(e):
	if e.is_action_pressed("ui_cancel"):
		back()
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			press(e.position)
		elif held:
			release(e.position)
	elif e is InputEventMouseMotion and held:
		move_pointer(e.position)

func _process(dt):
	age += dt
	if pour_time>0:
		pour_time -= dt
	if ttl > 0:
		ttl -= dt
		queue_redraw()
	if held:
		hold += dt
		queue_redraw()
	if state == "clock":
		if age >= 3:
			go("shake")
		queue_redraw()
	if state == "sound" and playing:
		if sound.elapsed > sound.duration+0.1:
			if loop:
				sound.play(bank,kind,track)
			else:
				playing = false
		queue_redraw()
	if state in hints or state == "review":
		queue_redraw()

func press(p):
	origin = p
	pos = p
	hold = 0
	held = true
	grab = -1
	if state == "rack":
		for i in 4:
			if not hung.has(i) and absf(p.x-146-i*78)<39 and p.y>504 and p.y<625:
				grab = i
	elif state == "freezer" and p.y>620 and absf(p.x-316)<85:
		grab = 4
	elif state == "fill" and p.distance_to(bag)<115:
		grab = 4
	elif state == "vat" and p.x<130 and p.y>440 and p.y<595:
		grab = 5
	elif state in ["shake","lift"] and p.x>325 and p.y>509 and p.y<681:
		grab = 5
	queue_redraw()

func move_pointer(p):
	if state == "lift" and grab == 5:
		sway += absf(p.x-pos.x)
	pos = p
	queue_redraw()

func release(p):
	move_pointer(p)
	held = false
	var drag = grab
	grab = -1
	queue_redraw()
	if state in ["exercise","study","review"] and p.x<76 and p.y>687:
		back()
		return
	if state in hints and p.y<90 and p.x<85:
		back()
		return
	if state in ["quiz","sound","modern","packed","result","done"] and p.y>690 and p.x<156:
		back()
		return
	match state:
		"home":
			if p.y>409 and p.y<491:
				go("main")
			elif p.y>501 and p.y<583:
				score = 0
				round_no = 0
				new_ticket()
			elif p.y>593 and p.y<675:
				go("sound")
			elif p.y>690:
				set_language(["en","fr","ja"][(["en","fr","ja"].find(lang)+1)%3])
		"main","exercise","study":
			if state=="main" and p.y<100 and p.x<90:
				go("home")
				return
			var hit = {"main":Rect2(258,393,242,172),"exercise":Rect2(265,425,217,178),"study":Rect2(78,415,380,80)}[state]
			if hit.has_point(p):
				sound.play(0,1,0 if not selected else 1)
				if selected:
					page = 0
					go({"main":"exercise","exercise":"study","study":"review"}[state])
				else:
					selected = true
			elif state=="exercise" and Rect2(138,610,221,144).has_point(p):
				score = 0
				question = 0
				new_question()
			else:
				selected = false
				message({"main":"Choose eCDP Exercise","exercise":"Choose Self Study or Self Check","study":"Choose French Fries"}[state])
		"review":
			if page<5 and Rect2(380,618,84,86).has_point(p):
				page += 1
				sound.play(0,1,0)
			elif page==5 and Rect2(112,483,290,100).has_point(p):
				go("freezer")
		"freezer":
			if drag==4 and p.y<615:
				go("fill")
			else:
				message(hints[state])
		"fill":
			var i = roundi((p.x-146)/78.0)
			if drag==4 and i>=0 and i<4 and p.y>503 and p.y<640 and fills[i]<2:
				fills[i] += 1
				poured = i
				pour_time = 0.42
				bag = Vector2(minf(427,238+i*78),470)
				if fills.min()==2:
					go("rack")
			else:
				message(hints[state])
		"rack":
			if drag>=0 and p.distance_to(hooks[hung.size()])<56:
				hung.append(drag)
				if hung.size()==4:
					go("slide")
			else:
				message(hints[state])
		"slide","vat","lower","fast","shake","lift":
			var ok = false
			match state:
				"slide": ok = origin.y>384 and origin.x>265 and p.x-origin.x>64
				"vat": ok = drag==5 and p.distance_to(targets.vat)<72
				"lower","fast": ok = p.distance_to(targets[state])<56
				"shake": ok = drag==5 and origin.y-p.y>48
				"lift": ok = drag==5 and sway>130 and p.y>592
			if ok:
				go({"slide":"vat","vat":"lower","lower":"fast","fast":"clock","shake":"lift","lift":"done"}[state])
			else:
				message(hints[state])
		"sound": deck_input(p)
		"quiz":
			if picked>=0 and p.y>690 and p.x>260:
				question += 1
				if question==questions.size():
					go("result")
				else:
					new_question()
			elif picked<0 and p.y>=390 and p.y<678:
				picked = order[int((p.y-390)/72)]
				if picked==1:
					score += 1
		"modern":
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
		"done","result","packed":
			if p.y>690 and p.x>225:
				go("home")

func new_question():
	order = [1,2,3,4]
	order.shuffle()
	picked = -1
	go("quiz")

func new_ticket():
	ticket = [randi_range(0,2),randi_range(0,3),randi_range(4,5)]
	packed = []
	go("modern")

func entries():
	return sound.banks[bank].groups[kind]

func deck_input(p):
	if p.y>690:
		loop = not loop
	elif p.y>588:
		sound.gain = clampf((p.x-50)/412,0,1)
	elif p.y>490:
		if p.x<155 or p.x>357:
			track = posmod(track+(-1 if p.x<155 else 1),entries().size())
			playing = true
		else:
			playing = not playing
		if playing:
			sound.play(bank,kind,track)
		else:
			sound.halt()
	elif p.y>380:
		if p.x<256:
			bank = 1-bank
		else:
			kind = 1-kind
		sound.halt()
		playing = false
		track = 0

func text_line(s,y,size=24,c=Color.WHITE,x=0,w=512):
	var value = strings.get(s,s)
	while size>12 and font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>w-10:
		size -= 1
	draw_string(font,Vector2(x,y),value,HORIZONTAL_ALIGNMENT_CENTER,w,size,c)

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

func pulse(p):
	var r = 25+5*sin(age*6)
	draw_arc(p,r,0,TAU,40,pink,4)
	for i in 8:
		var d = Vector2.RIGHT.rotated(i*PI/4)
		draw_line(p+d*(r+5),p+d*(r+13),pink,4)

func banner(s):
	draw_rect(Rect2(0,313,512,59),Color("10121b"))
	text_line(s,351,22,Color("ff9dca"))

func _draw():
	draw_rect(Rect2(0,0,512,768),ink)
	match state:
		"home":
			part("main",0,0,512,384,Vector2.ZERO)
			box(104,320,304,52,ink)
			text_line("STACK SHIFT",356,29,gold)
			button("Original",43,410,426,76,true)
			button("Modern",43,502,426,76)
			button("Sound Test",43,594,426,76)
			text_line({"en":"English","fr":"FR   /   English fallback","ja":"JA   /   English fallback"}[lang],733,21)
		"main","exercise","study":
			var key = {"main":"pink","exercise":"self","study":"choice"}[state] if selected else state
			draw_texture(picture(key),Vector2.ZERO)
			if state=="main":
				box(8,8,66,42,ink)
				text_line("‹",42,34,Color.WHITE,8,66)
		"review":
			draw_texture(picture(reviews[page]),Vector2.ZERO)
			if page<5 and age>3:
				pulse(Vector2(422,667))
		"freezer","fill","rack":
			draw_station()
		"slide","vat","lower","fast","shake","lift","clock":
			draw_texture(picture(state),Vector2.ZERO)
			if state=="clock":
				var t = 175-int(age*10)
				draw_rect(Rect2(190,285,210,78),Color.BLACK)
				text_line("%02d : %02d" % [t/60,t%60],344,46,Color("ff69af"),190,210)
			elif grab==5:
				draw_arc(pos,28,0,TAU,32,gold,6)
				draw_line(origin,pos,gold,3)
		"quiz":
			text_line("SELF CHECK   /   FRENCH FRIES",74,22,gold)
			text_line("%02d   /   10" % (question+1),130,27)
			draw_multiline_string(font,Vector2(32,210),questions[question][0],HORIZONTAL_ALIGNMENT_CENTER,448,25)
			for i in 4:
				var id = order[i]
				button(questions[question][id],24,390+i*72,464,61,picked>=0 and id==1)
				if id==picked and picked!=1:
					draw_circle(Vector2(44,421+i*72),9,pink)
			if picked>=0:
				button("Next",265,695,223,56,true)
		"sound":
			text_line("SOUND TEST",92,27,gold)
			text_line(entries()[track][0],205,48)
			text_line("%03d   /   %03d" % [track+1,entries().size()],264,22)
			draw_rect(Rect2(50,330,412,6),Color("405672"))
			if playing:
				draw_rect(Rect2(50,330,412*minf(1,sound.elapsed/maxf(0.1,sound.duration)),6),gold)
			button(["Main","Mini"][bank],24,394,222,67)
			button(["Music","Effects"][kind],266,394,222,67)
			button("‹",24,502,116,66)
			button("Stop" if playing else "Play",155,502,202,66,true)
			button("›",372,502,116,66)
			text_line("Volume",618,18)
			draw_line(Vector2(50,645),Vector2(462,645),Color.WHITE,4)
			draw_circle(Vector2(50+412*sound.gain,645),14,gold)
			button("Loop on" if loop else "Loop off",266,695,222,56,loop)
		"modern":
			text_line("MODERN   /   PICKUP",52,24,gold)
			text_line("Order %d   /   5" % (round_no+1),100,21)
			for i in 3:
				text_line(items[ticket[i]],154+i*43,28)
			text_line("In the bag",303,19,gold)
			var names = PackedStringArray()
			for id in packed:
				names.append(strings.get(items[id],items[id]))
			text_line("  ·  ".join(names) if names.size() else "—",350,22)
			for i in 6:
				button(items[i],16+244*(i%2),390+90*(i/2),236,78)
			button("Clear",166,695,162,56)
			button("Serve",342,695,150,56,packed.size()==3)
		"result","packed","done":
			part("fries",351,136,90,90,Vector2(211,124))
			text_line({"done":"Basket shake complete","packed":"Pickup complete","result":"French Fries"}[state],312,32,gold)
			if state=="done":
				text_line("End of this practice build",398,23)
			else:
				text_line("%d / %d" % [score,5 if state=="packed" else 10],417,54)
			button("Home",235,695,253,56,true)
	if state in ["sound","quiz","result","modern","packed","done"]:
		button("Back",18,695,136,56)
	if state=="vat" and age<0.27:
		var offset = int(512*smoothstep(0.0,0.27,age))
		draw_texture(picture("slide"),Vector2(-offset,0))
		draw_texture(picture("vat"),Vector2(512-offset,0))
	if state in hints:
		box(8,8,62,42,ink)
		text_line("‹",41,32,Color.WHITE,8,62)
		if age>3 or hold>0.55 or ttl>0:
			banner(hints[state])
			if state in targets:
				pulse(targets[state])
	if ttl>0:
		banner(note)

func draw_station():
	draw_texture(picture("freezer"),Vector2.ZERO)
	if state=="freezer" and grab<0:
		if age>2:
			pulse(Vector2(317,700))
		return
	# The full rack has a clear counter where the bag was.
	part("full",250,632,134,136,Vector2(250,632))
	for i in 4:
		var x = [111,191,267,337][i]
		var w = [80,76,70,76][i]
		if hung.has(i) or grab==i:
			draw_texture_rect_region(picture("slide"),Rect2(x,514,w,112),Rect2(100,514,8,112))
		elif fills[i]>0:
			part("four" if fills[i]==1 else "full",x,543,w,82,Vector2(x,543))
	if state=="rack":
		for i in hung.size():
			var a = hooks[i]
			var x = 362 if i<2 else 280
			var y = 510 if i%2==0 else 398
			part("slide",x,y,86,82 if i%2==0 else 112,Vector2(x,y))
			if i%2==0:
				part("slide",x+42,480,32,30,Vector2(x+42,480))
		pulse(hooks[hung.size()])
		if grab>=0:
			part("full",191,516,74,110,pos-Vector2(33,14))
	else:
		var center = pos if grab==4 else bag
		if state=="freezer":
			part("freezer",254,638,124,130,center-Vector2(62,65))
		else:
			draw_set_transform(center,-0.25 if grab==4 or pour_time>0 else 0.22)
			draw_texture_rect_region(picture("freezer"),Rect2(-70,-32,140,64),Rect2(260,646,110,110))
			draw_set_transform(Vector2.ZERO)
			if grab<0 and pour_time>0:
				var mouth = center+Vector2(-61,8)
				var dest = Vector2(146+poured*78,587)
				for k in 14:
					var f = fposmod((0.42-pour_time)*3+k*0.071,1.0)
					var point = mouth.lerp(dest, f*f) + Vector2(sin(k*7.0)*12*f,0)
					draw_line(point,point+Vector2(4,11).rotated(k),gold if k%2 else Color("fff29a"),4)
			elif grab<0:
				pulse(center)

func tap(x,y):
	press(Vector2(x,y))
	release(Vector2(x,y))

func drag_test(a,b):
	press(a)
	move_pointer(b)
	release(b)

func run_tests():
	await get_tree().process_frame
	tap(242,450)
	for p in [Vector2(380,460),Vector2(370,490),Vector2(260,462)]:
		tap(p.x,p.y)
		assert(selected)
		tap(p.x,p.y)
	for i in 5:
		tap(420,666)
	tap(256,520)
	assert(state=="freezer")
	drag_test(Vector2(316,691),Vector2(236,555))
	for j in 2:
		for i in 4:
			drag_test(bag,Vector2(145+i*78,560))
	assert(state=="rack")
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
	assert(state=="done")
	tap(340,710)
	tap(230,540)
	for i in 5:
		for id in ticket:
			tap(110+256*(id%2),415+90*(id/2))
		tap(419,720)
	assert(state=="packed" and score==5)
	tap(340,720)
	tap(200,630)
	tap(250,530)
	assert(playing and sound.voices.size()>0)
	tap(50,724)
	go("exercise")
	tap(231,676)
	for i in 10:
		tap(260,420+72*order.find(1))
		tap(370,720)
	assert(state=="result" and score==10)
	for b in 2:
		for k in 2:
			for entry in sound.banks[b].groups[k]:
				for clip in entry[3]:
					assert(sound.banks[b].waves.has(clip[1]))
	await get_tree().create_timer(0.18).timeout
	print("PASS original, modern, sound, quiz")
	get_tree().quit()

