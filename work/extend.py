from pathlib import Path
p=Path("outputs/source/main.gd")
s=Path("work/base.gd").read_text()
def rep(a,b):
 global s
 assert a in s,a
 s=s.replace(a,b)
rep('var sway = 0.0','''var last_y = 0.0
var strokes = 0
var drain_time = 0.0
var records = ConfigFile.new()
var testing = false
const STATS = "user://practice.cfg"''')
rep('if "--test" in OS.get_cmdline_user_args():','''testing = "--test" in OS.get_cmdline_user_args()
	if not testing and FileAccess.file_exists(STATS):
		records.load(STATS)
	if testing:''')
rep('sway = 0','strokes = 0')
rep('state = next','''state = next
	if next in ["packed","result","done"]:
		var key = {"packed":"pickup","result":"quiz","done":"fries"}[next]
		records.set_value(key,"runs",records.get_value(key,"runs",0)+1)
		if next!="done":
			records.set_value(key,"best",maxi(score,records.get_value(key,"best",0)))
		if not testing:
			records.save(STATS)
	if next=="lift":
		strokes = 0
	if next=="drain":
		drain_time = 0.0''')
rep('if state=="main" and p.y<100','''if state=="main" and Rect2(14,396,228,151).has_point(p):
				go("history")
				return
			if state=="main" and p.y<100''')
rep('"exercise":"main","study"', '"history":"main","exercise":"main","study"')
rep('["quiz","sound","modern","packed","result","done"]','["history","quiz","sound","modern","packed","result","done"]')
rep('["sound","quiz","result","modern","packed","done"]','["history","sound","quiz","result","modern","packed","done"]')
rep('		"result","packed","done":\n			part', '''		"history":
			text_line("MY HISTORY",92,31,gold)
			text_line("Local practice",145,23)
			for i in 3:
				var k = ["fries","quiz","pickup"][i]
				var y = 215+145*i
				box(28,y,456,118,Color("273f60"))
				text_line(["French Fries","Self Check","Modern pickup"][i],y+40,25,gold)
				var detail = str(records.get_value(k,"runs",0))+" completed"
				if i>0:
					detail += "    ·    Best "+str(records.get_value(k,"best",0))+("/10" if i==1 else "/5")
				text_line(detail,y+85,22)
		"result","packed","done":
			part''')

rep('if state == "clock":\n		if age >= 3:', '''if state == "finish_clock":
		if age >= 5.8:
			go("alarm")
		queue_redraw()
	if state == "drain" and held and grab==5 and pos.y<594:
		drain_time += dt
		if drain_time>=5:
			go("transfer")
	if state == "clock":
		if age >= 3:''')
rep('elif state in ["shake","lift"]', 'elif state in ["shake","lift","drain","transfer"]')
rep('origin = p','origin = p\n	last_y = p.y')
rep('if state == "lift" and grab == 5:\n		sway += absf(p.x-pos.x)', '''if state in ["shake","lift"] and grab == 5:
		if strokes%2==0 and p.y<=last_y-36 or strokes%2==1 and p.y>=last_y+36:
			strokes += 1
			last_y = p.y
		elif strokes%2==0:
			last_y = maxf(p.y,last_y)
		else:
			last_y = minf(p.y,last_y)''')
rep('"lift": ok = drag==5 and sway>130 and p.y>592','''"lift": ok = drag==5 and strokes>=4 and p.y>592''')
rep('"lift":"done"','"lift":"resume"')
rep('var ok = false','''if state=="shake" and drag==5 and strokes>=6 and p.y>592:
				go("resume")
				return
			var ok = false''')
rep('if next=="lift":','if next in ["lift","shake"]:')
rep('		"sound": deck_input(p)','''		"resume":
			if p.distance_to(Vector2(466,426))<58:
				go("finish_clock")
		"alarm":
			if p.distance_to(Vector2(438,731))<55:
				go("drain")
		"drain":
			drain_time = 0
			message(hints[state])
		"transfer":
			if drag==5 and p.x>469:
				go("tray")
			else:
				message(hints[state])
		"sound": deck_input(p)''')

rep('"lift":"Shake left and right, then lower"', '''"lift":"Shake up and down, then lower",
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
 "filled":"Place the full carton in the rack"''')
rep('"lift":Vector2(401,625)', '''"lift":Vector2(401,625),"resume":Vector2(470,426),
 "alarm":Vector2(424,720),"drain":Vector2(404,638),"transfer":Vector2(492,516),
 "tray":Vector2(254,415),"tip":Vector2(133,644),"returning":Vector2(30,530),
 "hang":Vector2(402,490),"right":Vector2(470,570),"salt":Vector2(416,725),
 "mix":Vector2(230,720),"filled":Vector2(388,625)''')
rep('var last_y', '''var carton = 1
var last_x = 0.0
var crossed = 0
var last_y''')
rep('if next=="drain":','''if next=="tray":
		carton = 1
	if next in ["bag","mix"]:
		strokes = 0
		crossed = 0
	if next=="drain":''')
rep('if e.is_action_pressed("ui_cancel"):', '''if state=="right" and e.is_action_pressed("ui_right"):
		go("salt")
	elif e.is_action_pressed("ui_cancel"):''')
rep('if state == "finish_clock":','''if state=="dump" and age>0.7:
		go("returning")
	if state=="finish_clock":''')
rep('if state == "rack":','''if state=="salt" and p.distance_to(Vector2(415,725))<60:
		grab = 6
		crossed = 0
	elif state=="mix" and p.distance_to(Vector2(215,715))<70:
		grab = 7
	elif state=="bag" and p.distance_to(Vector2(251+carton*34,730))<48:
		grab = 8
		last_x = 0
	elif state == "rack":''')
rep('if state in ["shake","lift"] and grab == 5:', '''if grab==6 and p.x<248 and p.y>558:
		# Track alternating crests and troughs in either direction.
		if crossed%2==0 and p.y<644 or crossed%2==1 and p.y>656:
			crossed += 1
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
	if (state in ["shake","lift"] and grab==5) or (grab==7 and p.x<220 and p.y>545):''')
rep('		"sound": deck_input(p)', '''		"tray","tip","returning","hang","right","salt","mix","bag","filled":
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
					if drag==6 and crossed>=5: next="mix"
				"mix":
					if drag==7 and strokes>=5: next="bag"
				"bag":
					if drag==8 and strokes>=6: next="filled"
				"filled":
					if origin.distance_to(Vector2(143,629))<94 and p.x>=272 and p.y>=562 and p.y<710:
						if carton==3:
							next="done"
						else:
							carton += 1
							next="bag"
			if next!="":
				go(next)
			else:
				message(hints[state])
		"sound": deck_input(p)''')

rep('"slide","vat","lower","fast","shake","lift","clock":\n			draw_texture(picture(state),Vector2.ZERO)\n			if state=="clock":\n				var t = 175-int(age*10)', '''"resume","alarm","drain","transfer","tray","tip","dump","returning","hang","right","salt","mix","bag","filled":
			draw_finish()
		"slide","vat","lower","fast","shake","lift","clock","finish_clock":
			draw_texture(picture("clock" if state=="finish_clock" else state),Vector2.ZERO)
			if state in ["clock","finish_clock"]:
				var t = maxi(0,145-int(age*25)) if state=="finish_clock" else 175-int(age*10)''')
rep('elif grab==5:\n				draw_arc', '''elif grab==5:
				if state in ["lift","shake"]:
					part("drain",340,530,110,138,Vector2(340,530))
					part("lift",352,552,76,107,Vector2(352,clampf(pos.y-14,506,555)))
					banner("Shake  %d / 3" % mini(3,strokes/2))
				draw_arc''')
rep('if age>3 or hold>0.55 or ttl>0:', 'if (age>3 or hold>0.55 or ttl>0) and not (held and state in ["lift","shake","drain","salt","bag","mix"]):')
rep('func draw_station():','''func draw_finish():
	var key = state
	if state in ["bag","filled"]:
		key = "bag1" if state=="bag" else "filled1"
	elif state=="salt":
		key = "arches"
	elif state=="drain" and grab==5 and pos.y<594:
		key = "transfer"
	draw_texture(picture(key),Vector2.ZERO)
	if state in ["bag","filled"]:
		if carton>1:
			part("bag2",259,560,211,140,Vector2(259,560))
			part("bag2",256,700,138,68,Vector2(256,700))
		if carton>2:
			part("bag2",382,573,72,86,Vector2(314,573))
			part("salt",259,682,31,86,Vector2(292,682))
		if state=="bag":
			var center = Vector2(251+carton*34,729)
			if grab==8:
				part("filled1",112,579,74,90,pos-Vector2(37,45))
				banner("Fill  %d / 3" % mini(3,strokes/2))
			else:
				pulse(center)
		elif held:
			part("filled1",112,579,74,90,pos-Vector2(37,45))
	if state=="drain" and grab==5:
		banner("Drain   %.1f / 5 s" % drain_time)
		draw_rect(Rect2(0,365,512*drain_time/5,6),gold)
	elif grab==6:
		part("salt",395,697,40,60,pos-Vector2(20,30))
		banner("Salt   %d / 3" % mini(3,(crossed+1)/2))
		for j in 9:
			draw_circle(pos+Vector2(sin(j*2.0)*15,30+fmod(age*110+j*9,40)),2,Color.WHITE)
	elif grab==7:
		part("scoop",103,587,96,67,pos-Vector2(48,30))
		banner("Stir   %d / 3" % mini(3,(strokes+1)/2))
	elif state=="right":
		button("›",433,535,65,67,true)
	elif held and state in ["transfer","tip","returning","hang"]:
		draw_line(origin,pos,gold,4)
		draw_arc(pos,22,0,TAU,36,pink,4)

func draw_station():''')
rep('Basket shake complete','French Fries complete')
rep('End of this practice build','3 cartons on the rack')
rep('	move_pointer(Vector2(296,555))\n	release(Vector2(409,630))\n	assert(state=="done")','''	move_pointer(Vector2(296,555))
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
	assert(state=="drain" and drain_time==0)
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
	for i in 3:
		move_pointer(Vector2(150,606))
		move_pointer(Vector2(150,680))
	release(Vector2(150,688))
	for i in 3:
		assert(state=="bag" and carton==i+1)
		press(Vector2(285+i*34,727))
		move_pointer(Vector2(160,630))
		for j in 3:
			move_pointer(Vector2(110,630))
			move_pointer(Vector2(160,630))
		release(Vector2(158,630))
		assert(state=="filled")
		drag_test(Vector2(155,635),Vector2(388,632))
	assert(state=="done" and records.get_value("fries","runs")==1)''')
rep('print("PASS original, modern, sound, quiz")','''var temp = "user://test-roundtrip.cfg"
	assert(records.save(temp)==OK)
	var check = ConfigFile.new()
	assert(check.load(temp)==OK and check.get_value("quiz","best")==10 and check.get_value("pickup","best")==5)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
	print("PASS original through three cartons, modern, sound, quiz, history round trip")''')
p.write_text(s)

