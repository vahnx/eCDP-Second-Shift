# One time change to main.gd for Build 08: scrolling Self Study list and English Muffins. Already applied.
p='outputs/source/main.gd';s=open(p,encoding='utf8',newline='').read();assert 'muffins' not in s;crlf='\r\n' in s;s=s.replace('\r\n','\n')
def r(a,b,n=1):
 global s;assert s.count(a)==n,(s.count(a),a);s=s.replace(a,b)
r('"lot":["lc0","lc1","lc2"]}','"lot":["lc0","lc1","lc2"],"muf":["mc0","mc1","mc2","mc3","mc4"]}\n# The Self Study list, in the order of the supplied game. Entries without a key are not playable yet.\nconst study_list = [["fries","French Fries"],["hash","Hashbrowns"],["lot","Lot & Lobby"],["egg","Eggs"],["muf","English Muffins"],["","Sausage Patty"],["","Canadian Bacon"],["","10:1 Patty"],["","4:1 Patty"],["","Teriyaki Patty"],["","Egg McMuffin"],["","Cheeseburger"],["","Big Mac"],["","Quarter Pounder"],["","Double Quarter Pounder"],["","Teriyaki McBurger"],["","Filet-O-Fish"],["","Fish Portions"],["","Front Counter"],["","Drive-Thru"]]\nconst choices = {"fries":"choice","hash":"choice_hash","egg":"choice_egg","lot":"choice_lot","muf":"choice_muf"}\nconst KNOB = 13.25 # the scroll knob moves this far for one row')
r('"UHC (UHC Table)":"e_cab e_end"','"UHC (UHC Table)":"e_cab e_end m_uhc m_uhc2 m_end",\n "Muffin Toaster":"m_0 m_1 m_2 m_3 m_shut m_knob m_low m_tray m_tray2 m_mid m_toast m_oiled m_crown m_heel m_in m_in2 m_a0 m_a1 m_a2 m_a3 m_a4 m_a5 m_a6 m_b1 m_b2 m_b3 m_b4 m_b5 m_b6 m_c1 m_c2 m_c3 m_c4 m_c5 m_c6 m_d0 m_d1 m_d2 m_d3 m_d4 m_d5 m_d6 m_d7 m_f1 m_f2 m_f3 m_f4 m_f5 m_f6 m_f7"')
r('var kitchens = {"hash":browns,"egg":eggs,"lot":lots}','var muffins = preload("res://muf.gd").new(self)\nvar kitchens = {"hash":browns,"egg":eggs,"lot":lots,"muf":muffins}')
r('var selected = false\n','var selected = false\nvar study_top = 0 # first visible row of the Self Study list\n')
r('func go(next):\n','func go(next):\n\tif next=="study" and state=="exercise":\n\t\tstudy_top = 0\n')
r('\tif kitchens.has(state):\n\t\tkitchens[state].press(p)\n','\tif kitchens.has(state):\n\t\tkitchens[state].press(p)\n\telif state=="study" and p.x>452 and absf(p.y-474-study_top*KNOB)<30:\n\t\tgrab = 9\n')
r('\tif kitchens.has(state):\n\t\tkitchens[state].move(p)\n','\tif kitchens.has(state):\n\t\tkitchens[state].move(p)\n\tif grab==9:\n\t\tstudy_top = clampi(roundi((p.y-474)/KNOB),0,study_list.size()-4)\n')
r('"hash","egg","lot":\n\t\t\tkitchens[state].release(p)','"hash","egg","lot","muf":\n\t\t\tkitchens[state].release(p)')
r('"hash","egg","lot":\n\t\t\tkitchens[state].draw()','"hash","egg","lot","muf":\n\t\t\tkitchens[state].draw()')
r('''			if state=="study":
				var other = ["fries","hash","lot","egg"][clampi(int((p.y-415)/84),0,3)]
				hit = Rect2(78,415,380,336)
				if other!=activity:
					selected = false
					if hit.has_point(p):
						activity = other
''','''			if state=="study":
				if drag==9:
					return
				if p.x>=458 and p.y>415:
					study_scroll(-1 if p.y<472 else 1 if p.y>696 else 0)
					return
				hit = Rect2(78,415,380,336)
				var other = study_list[study_top+clampi(int((p.y-415)/84),0,3)][0]
				if hit.has_point(p) and other=="":
					selected = false
					message("This training is not ready yet")
					return
				if other!=activity:
					selected = false
					if hit.has_point(p):
						activity = other
''')
r('func on_rack(p):','''func study_scroll(rows):
	var to = clampi(study_top+rows,0,study_list.size()-4)
	if to!=study_top:
		study_top = to
		sound.play(0,1,0)

func draw_study():
	# The pictures hold the upper screen and the Back button. The list below is drawn row by row.
	draw_texture(picture(choices[activity] if selected else "study"),Vector2.ZERO)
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

func on_rack(p):''')
r('''		"main","exercise","study":
			var key = {"main":"pink","exercise":"self","study":{"fries":"choice","hash":"choice_hash","egg":"choice_egg","lot":"choice_lot"}[activity]}[state] if selected else state''','''		"study":
			draw_study()
		"main","exercise":
			var key = {"main":"pink","exercise":"self"}[state] if selected else state''')
r('"egg":"e_end"}[activity]','"egg":"e_end","muf":"m_end"}[activity]')
r('''			for i in 6:
				var k = ["fries","hash","lot","egg","quiz","pickup"][i]
				var y = 164+87*i
				box(28,y,456,78,Color("273f60"))
				text_line(["French Fries","Hashbrowns","Lot & Lobby","Eggs","Self Check","Modern pickup"][i],y+31,25,gold)''','''			for i in 7:
				var k = ["fries","hash","lot","egg","muf","quiz","pickup"][i]
				var y = 160+75*i
				box(28,y,456,68,Color("273f60"))
				text_line(["French Fries","Hashbrowns","Lot & Lobby","Eggs","English Muffins","Self Check","Modern pickup"][i],y+28,24,gold)''')
r('[100,100,100,100,10,5][i]','[100,100,100,100,100,10,5][i]')
r('text_line(detail,y+62,21)','text_line(detail,y+56,20)')
r('for s in browns.steps+eggs.steps:','for entry in study_list:\n\t\twords.append(entry[1])\n\twords.append("This training is not ready yet")\n\tfor s in browns.steps+eggs.steps+muffins.steps:')
r('"choice_lot","lc0"','"choice_lot","choice_muf","mc0","mc1","mc2","mc3","mc4","lc0"')
r('func run_tests():','''func test_list():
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
	assert(not selected and state=="study" and note=="This training is not ready yet")
	tap(260,710)
	assert(state=="study")
	tap(482,444)
	assert(study_top==15)
	back()
	go("study")
	assert(study_top==0)
	for i in study_list.size():
		if study_list[i][0]!="":
			assert(reviews.has(study_list[i][0]) and choices.has(study_list[i][0]))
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

func run_tests():''')
r('\tassert(test_lot())\n','\tassert(test_lot())\n\tassert(test_list())\n\tassert(test_muf())\n')
r('PASS fries, hashbrowns, lot & lobby and eggs to 100, SOC guide,','PASS fries, hashbrowns, lot & lobby, eggs and muffins to 100, scrolling list, SOC guide,')
open(p,'w',encoding='utf8',newline='').write(s.replace('\n','\r\n') if crlf else s)
