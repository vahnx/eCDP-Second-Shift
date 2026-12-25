# One time change that joined mgr.gd to Build 20. Already applied.
import sys;sys.path[:0]=['work/b20']
from patch import edit
edit('main.gd',[
 ('var soc = preload("res://soc.gd").new(self)\n','var soc = preload("res://soc.gd").new(self)\nvar mgr = preload("res://mgr.gd").new(self)\n'),
 ('"review":9,"guide":9,','"review":9,"guide":9,"mgr":9,'),
 ('	if next=="history" and state!="chart":\n','	if next=="history":\n		crew.manager = false\n	if next=="mgr":\n		mgr.enter()\n	if next=="history" and state!="chart":\n'),
 ('	elif state == "guide":\n		soc.back_key()\n','	elif state == "guide":\n		soc.back_key()\n	elif state == "mgr":\n		mgr.back_key()\n	elif state == "chart" and crew.manager:\n		crew.leave_manager()\n'),
 ('	if state=="guide":\n		soc.process(dt)\n		queue_redraw()\n','	if state=="guide":\n		soc.process(dt)\n		queue_redraw()\n	if state=="mgr":\n		mgr.process(dt)\n		queue_redraw()\n'),
 ('	elif state=="guide":\n		soc.press(p)\n','	elif state=="guide":\n		soc.press(p)\n	elif state=="mgr":\n		mgr.press(p)\n'),
 ('	elif state=="guide":\n		soc.move(p)\n','	elif state=="guide":\n		soc.move(p)\n	elif state=="mgr":\n		mgr.move(p)\n'),
 ('		"guide":\n			soc.release(p)\n','		"guide":\n			soc.release(p)\n		"mgr":\n			mgr.release(p,drag==9)\n'),
 ('		"guide":\n			soc.draw()\n','		"guide":\n			soc.draw()\n		"mgr":\n			mgr.draw()\n'),
 ('				sound.play(0,1,1 if again and tile=="history" else 0)\n				if again and tile=="history":\n					go("history")\n','				sound.play(0,1,1 if again and tile!="challenge" else 0)\n				if again and tile!="challenge":\n					go(tile)\n'),
 ('+check.words()+soc.words())','+check.words()+soc.words()+mgr.words())'),
])
edit('crew.gd',[
 ('var typed = -1.0 # seconds since the Take-Off message began to appear\n','var typed = -1.0 # seconds since the Take-Off message began to appear\nvar manager = false # the chart is the manager\'s Verification\nvar viewed = 0 # whose chart the manager looks at\nvar asking = false # "Execute Take-Off?" is open\nvar hand = "" # button of Verification held down\nvar fresh = {} # sign-offs seen for the first time\n'),
 ('	if everyone().is_empty():\n		add("",0)\n','	if everyone().is_empty() and not g.records.get_value("crew","started",false):\n		add("",0)\n'),
 ('	if not used(now()):\n		g.records.set_value("crew","now",everyone()[0])\n','	g.records.set_value("crew","started",true) # from here on, nobody is a possible number of crew members\n	if not used(now()) and not everyone().is_empty():\n		g.records.set_value("crew","now",everyone()[0])\n'),
 ('	# A result of the current crew member. Only a better one is kept.\n','	# A result of the current crew member. Only a better one is kept.\n	if not used(now()):\n		return\n'),
 ('''	for a in 12: # a new sign-off sparkles until it has been seen
		if value(now(),"status",a)==0 and ready(now(),a):
			put(now(),"status",a,1)
	if value(now(),"status",TAKE_OFF)==SENT:
''','''	asking = false
	fresh = {}
	for a in 12: # a new sign-off sparkles until it has been seen
		if value(who(),"status",a)==0 and ready(who(),a):
			put(who(),"status",a,1)
		elif value(who(),"status",a)==2:
			fresh[a] = true
			if not manager:
				put(who(),"status",a,3)
	if not manager and value(now(),"status",TAKE_OFF)==SENT:
'''),
 ('''	# 0 nothing, 1 signed off
	var s = value(now(),"status",a)
	return 1 if s==READ or s in [2,3] else 0
''','''	# 0 nothing, 1 signed off, 2 waiting for the manager's sign-off (which only the manager sees)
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
'''),
 ('	if g.state=="history" and near(p,240,knob(),24,22):\n		g.grab = 9\n','	if g.state in ["history","mgr"] and near(p,240,knob(),24,22):\n		g.grab = 9\n	hand = "sign" if g.state=="chart" and near(p,148,175,176,32) else ""\n'),
 ('	if g.state=="history" and g.grab==9:\n','	if g.state in ["history","mgr"] and g.grab==9:\n'),
 ('	p = ds(p)\n	if near(p,18,174,42,42):\n','	p = ds(p)\n	hand = ""\n	if near(p,18,174,42,42):\n'),
 ('''func history_tap(p):
	if near(p,240,18,26,26) or near(p,240,158,26,26):
		var to = clampi(top+(-1 if p.y<90 else 1),0,MAX-3)
		if to!=top:
			top = to
			g.sound.play(0,1,0)
		return
''','''func scroll_tap(p):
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
'''),
 ('func chart_tap(p):\n','''func chart_tap(p):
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
'''),
 ('		g.message("This training is not ready yet")\n	elif absf(p.x-240)<12:\n','''		if not manager:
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
'''),
 ('	var n = row[1]\n	if kind=="ses":\n','	var n = row[1]\n	if manager: # what the manager opens here counts for this crew member\n		g.records.set_value("crew","now",who())\n	if kind=="ses":\n'),
 ('	var found = g.fit(value,w*2,1,size,size,11,g.pixel)\n','''	var f = g.pixel
	if live: # names may hold letters that this language's lettering lacks
		for c in value:
			if not f.has_char(c.unicode_at(0)):
				f = g.DOT
	var found = g.fit(value,w*2,1,size,size,11,f)
'''),
 ('w*2,align,g.pixel,color)\n\nfunc note','w*2,align,f,color)\n\nfunc note'),
 ('''	title("MY HISTORY",func(): pic("e_history",256,192))
	g.draw_texture(g.picture("w_low"),Vector2(0,384))
	for r in 3:
		draw_member(top+r,60*r)
''','''	title("MY HISTORY",func(): pic("e_history",256,192))
	g.draw_texture(g.picture("w_low"),Vector2(0,384))
	draw_list(now())
	back_button("back")

func draw_list(marked):
	for r in 3:
		draw_member(top+r,60*r,marked)
'''),
 ('	pic("knob_on" if g.grab==9 else "knob",240,knob(),DOWN)\n	back_button("back")\n','	pic("knob_on" if g.grab==9 else "knob",240,knob(),DOWN)\n'),
 ('func draw_member(i,y):\n	var chosen = used(i) and i==now()\n','func draw_member(i,y,marked):\n	var chosen = used(i) and i==marked\n'),
 ('func draw_chart():\n	var i = now()\n','func draw_chart():\n	var i = who()\n'),
 ('	text("SOC Passed",18,3,110,"l",Color.WHITE)\n','''	text("SOC Passed",18,3,110,"l",Color.WHITE)
	if manager:
		pic("b_k_wait",128,9)
		text("SOC Pending",138,3,112,"l",Color.WHITE)
		if other(1)>=0:
			pic("b_prev",26,86)
			pic("b_next",88,86)
'''),
 ('			pic("b_new" if value(i,"status",a)==2 else "b_passed",111+34*(a%4),52+36*(a/4))\n	title("Recognition Chart",func(): g.draw_texture(g.picture("w_chart_en"),Vector2(0,318)))\n','''			pic("b_new" if fresh.has(a) or value(i,"status",a)==SENT else "b_passed",111+34*(a%4),52+36*(a/4))
		elif shown(a)==2:
			pic("b_waiting",116+34*(a%4),59+36*(a/4))
	if manager:
		title("Verification",func(): g.mgr.pic("t_verify",258,191))
	else:
		title("Recognition Chart",func(): g.draw_texture(g.picture("w_chart_en"),Vector2(0,318)))
'''),
 ('			pic("i_new" if value(i,"status",a)==2 else "i_passed",WHEEL[k].x-4,WHEEL[k].y-10,DOWN)\n','			pic("i_new" if fresh.has(a) or value(i,"status",a)==SENT else "i_passed",WHEEL[k].x-4,WHEEL[k].y-10,DOWN)\n		elif shown(a)==2:\n			pic("ring",WHEEL[k].x,WHEEL[k].y,DOWN)\n'),
 ('''	pic("rank",148,175,DOWN)
	text("eCDP Ranking",150,169,150,"c",GREY,DOWN)
''','''	if manager:
		pic("stamp_off" if not can_sign() else "stamp_on" if hand=="sign" else "stamp",148,175,DOWN)
		text("Take-Off Message" if area==TAKE_OFF else "SOC Passed",126,168,104,"c",GREY,DOWN)
	else:
		pic("rank_on" if hand=="sign" else "rank",148,175,DOWN)
		text("eCDP Ranking",150,169,150,"c",GREY,DOWN)
'''),
 ('func draw_take_off(status):\n','''func draw_manager(status):
	if asking:
		text("Execute Take-Off?",128,83,200,"c",BLACK,DOWN)
		for e in [["Yes",99],["No",155]]:
			pic("yes",e[1],138,DOWN)
			text(e[0],e[1]-1,130,44,"c",BLACK,DOWN)
		return
	var s = g.translated(ORIENTATION)
	var x = 210 if g.rtl() else 44
	if g.lang=="en":
		var all = s.split("\\n")
		for k in all.size():
			text(all[k],x,54+13*k-6,190,"l",BLACK,DOWN,24,true)
	else:
		g.crew_known(ORIENTATION)
		var found = g.fit(s.replace("\\n","" if g.lang in ["ja","zh","zh-TW"] else " "),380,4,26,24,11,g.pixel)
		g.write(found,64 if g.rtl() else 88,(54+3+DOWN)*2+8,360 if g.rtl() else 380,"r" if g.rtl() else "l",g.pixel,BLACK)
	text(CAN_SEND if status==0 else WAS_SENT,x,54+13*5-6,190,"r" if g.rtl() else "l",BLACK,DOWN)

func draw_take_off(status):
	if manager:
		draw_manager(status)
		return
'''),
 ('const GET_READY = ','const ORIENTATION = "After the in-store orientation,\\nwelcome them to the crew team.\\nYou can send the take-off message\\nto start tracking their progress."\nconst WAS_SENT = "Current Status: Message Sent"\nconst CAN_SEND = "Current Status: Ready to Send"\nconst GET_READY = '),
 ('GET_READY,"This training is not ready yet"]','GET_READY,"This training is not ready yet",ORIENTATION,WAS_SENT,CAN_SEND,"SOC Pending","Verification","Take-Off Message","Execute Take-Off?","Yes","No"]'),
])
