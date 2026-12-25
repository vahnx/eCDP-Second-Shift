# One time change to main.gd and lot.gd for crew.gd. Already applied; kept as a record.
p='outputs/source/main.gd';s=open(p,encoding='utf8',newline='').read();crlf='\r\n' in s;s=s.replace('\r\n','\n')
def r(a,b,n=1):
 global s
 assert s.count(a)==n,(s.count(a),a);s=s.replace(a,b)
r('var selected = false\n','var selected = false\nvar tile = "exercise" # the highlighted tile of the main menu\nvar crew = preload("res://crew.gd").new(self)\nvar from_chart = false # opened from the Recognition Chart, so leaving goes back there\n')
r('"history":9,"study":9,"review":9,"guide":2,','"history":9,"chart":9,"study":9,"review":9,"guide":2,')
r('		records.load(STATS)\n','		records.load(STATS)\n	crew.ensure()\n')
r('func go(next):\n','''func save_records():
	if not testing and records.save(STATS)!=OK:
		message("Could not save practice history")

func go(next):
	if next in ["home","main","exercise","history","chart"]:
		from_chart = false
	if next=="history" and state!="chart":
		crew.open_history()
	if next=="chart" and state!="history":
		crew.open_chart(false)
''')
r('''		if not testing and records.save(STATS)!=OK:
			message("Could not save practice history")
	if next in ["lift"''','''		if next=="done":
			crew.best("ses",study_list.find(study_list.filter(func(e): return e[0]==activity)[0]),final_score())
		elif next=="result":
			crew.best("sec",0,score*10)
		save_records()
	if next in ["lift"''')
r('''	else:
		go({"history":"main",''','''	else:
		var to = {"chart":"history","history":"main",''')
r('"done":"exercise"}.get(state,"study"))','"done":"exercise"}.get(state,"study")\n		go("chart" if from_chart and to in ["study","exercise"] else to)')
r('func _process(dt):\n','func _process(dt):\n	if state in ["history","chart"] or state=="main" and selected:\n		crew.process(dt)\n		queue_redraw()\n')
r('''	if kitchens.has(state):
		kitchens[state].press(p)
''','''	if state in ["history","chart"]:
		crew.press(p)
	elif kitchens.has(state):
		kitchens[state].press(p)
''')
r('	if grab==9:\n		study_top','	if state=="history":\n		crew.move(p)\n	elif grab==9:\n		study_top')
r('	if state in ["history","quiz","sound","modern","packed","result"] and p.y>690','	if state in ["history","chart"]:\n		crew.release(p,drag==9)\n		return\n	if state in ["quiz","sound","modern","packed","result"] and p.y>690')
r('''				sound.play(0,1,0)
				go("exercise")
''','''				sound.play(0,1,0)
				go("chart" if from_chart else "exercise")
''')
r('''			if state=="main" and Rect2(14,396,228,151).has_point(p):
				go("history")
				return
''','')
r('''			var hit = {"main":''','''			if state=="main" and crew.tile_at(p)!="":
				var again = selected and tile==crew.tile_at(p)
				tile = crew.tile_at(p)
				selected = true
				sound.play(0,1,1 if again and tile=="history" else 0)
				if again and tile=="history":
					go("history")
				elif again:
					message("This training is not ready yet")
				return
			if state=="main" and tile!="exercise":
				tile = "exercise"
				selected = false
			var hit = {"main":''')
r('''			var key = {"main":"pink","exercise":"self"}[state] if selected else state
			paint(key)
''','''			var other = state=="main" and selected and tile!="exercise"
			paint({"main":"pink","exercise":"self"}[state] if selected and not other else state)
			if other:
				crew.draw_tile(tile)
''')
a=s.index('		"history":\n			text_line("MY HISTORY"');b=s.index('		"result","packed":\n			part(')
s=s[:a]+'		"history":\n			crew.draw_history()\n		"chart":\n			crew.draw_chart()\n'+s[b:]
r('	if state in ["history","sound","quiz","result","modern","packed","langs"]:\n		button("Back"','	if state in ["sound","quiz","result","modern","packed","langs"]:\n		button("Back"')
r('["modern",-1],["history",9]','["modern",-1],["history",9],["chart",9]')
r('counters.EXACT,"You","Customer"])\n','counters.EXACT,"You","Customer"])\n	blocks.append_array(crew.words())\n')
r('	assert(test_music())\n','	assert(test_music())\n	assert(test_crew())\n')
r('func run_tests():\n','''func test_crew():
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
	tap(130,640)
	assert(state=="main" and tile=="mgr")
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
	assert(state=="guide")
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
	assert(state=="quiz")
	for i in 10:
		tap(260,420+72*order.find(1))
		tap(370,720)
	assert(state=="result" and crew.value(1,"sec",0)==100 and crew.ready(1,0) and not crew.ready(1,1))
	back()
	assert(state=="chart" and crew.value(1,"status",0)==1)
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

func run_tests():
''')
open(p,'w',encoding='utf8',newline='').write(s.replace('\n','\r\n') if crlf else s)
p='outputs/source/lot.gd';s=open(p,encoding='utf8',newline='').read()
nl='\r\n' if '\r\n' in s else '\n';s=s.replace('\r\n','\n')
r('''	else:
		g.page = g.reviews.lot.size()-1
		g.go("review")
''','''	else:
		g.crew.best("soc",1,1)
		g.save_records()
		if g.from_chart:
			g.go("chart")
			return
		g.page = g.reviews.lot.size()-1
		g.go("review")
''')
open(p,'w',encoding='utf8',newline='').write(s.replace('\n',nl))
p='outputs/source/crew.gd';s=open(p,encoding='utf8').read()
r('const ROWS = [28,88,148]\n','')
r('near(p,128,ROWS[r]+28-10,180,56)','near(p,128,38+60*r,180,56)')
r('	g.part("main",0,384,512,384,Vector2(0,384))\n','')
r('"ses":"@study"','"ses":"Self Study"')
r('''	var f = load("res://fonts/round.ttf")
	for c in g.translated(s):
		if not f.has_char(c.unicode_at(0)):
			f = g.rounded
''','''	if not g.loaded_fonts.has("round"):
		g.loaded_fonts["round"] = load("res://fonts/round.ttf")
	var f = g.loaded_fonts["round"] if g.lang in g.drawn else g.rounded
	for c in g.translated(s):
		if not f.has_char(c.unicode_at(0)):
			f = g.rounded
''')
r('# --- opening and leaving','''func words():
	# Everything written here, for the language checks.
	var out = ["Passed SOCs","Score","Not registered","Crew","SOC Passed","MY HISTORY","Recognition Chart","eCDP Ranking","GoodJob!","SOC Guide","Self Study","Self Check",WELCOME,TOGETHER,GET_READY,"This training is not ready yet"]
	for a in AREAS:
		out.append(a[0])
	for t in TILES.values():
		out.append(t[4])
	return out

# --- opening and leaving''')
open(p,'w',encoding='utf8',newline='\n').write(s)
