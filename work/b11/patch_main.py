# One time change, already applied: wires Canadian Bacon and Fish Portions into main.gd.
p='outputs/source/main.gd';s=open(p,encoding='utf8').read()
def r(a,b,n=1):
 global s;assert s.count(a)==n,(s.count(a),a);s=s.replace(a,b)
r('"k_card3","k_card4","k_card5"]}','"k_card3","k_card4","k_card5"],"bacon":["b_card0","b_card1","b_card2","b_card3"],"fish":["p_card0","p_card1","p_card2","p_card3","p_card4"]}')
r('["","Canadian Bacon"]','["bacon","Canadian Bacon"]');r('["","Fish Portions"]','["fish","Fish Portions"]')
r('"teri":"k_choice"}\n','"teri":"k_choice","bacon":"b_choice","fish":"p_choice"}\nconst ends = {"fries":"fries_end","hash":"h_end","egg":"e_end","muf":"m_end","sau":"s_end","ten":"t_end","four":"f_end","teri":"k_end","bacon":"b_end","fish":"p_end"}\n')
r('e_p1 e_p2 e_p3 e_p4 e_p5 e_p6",','e_p1 e_p2 e_p3 e_p4 e_p5 e_p6 b_0 b_1 b_2 b_3 b_4 b_5 b_6 b_7 b_8 b_9 b_10 b_11 b_12 b_13",\n "HLZ":"b_uhc b_uhc2 b_end",\n "Reach-In Freezer":"p_1 p_2 p_3 p_4 p_5 p_10 p_11 p_12 p_13 p_14 p_15 p_16",\n "Frier-2\\n(McNuggets)":"p_6 p_7 p_8 p_9 p_back p_ff p_clock",')
r('k_uhc k_uhc2 k_end"','k_uhc k_uhc2 k_end p_uhc p_uhc2 p_end"')
r('"s_open":"Press right on the D-pad."}','"s_open":"Press right on the D-pad.","p_4":"Please slide basket to left.","p_5":"Please slide basket to left.","p_14":"Please slide basket to left.","p_15":"Please slide basket to left.","p_back":"Please slide basket to right.","p_ff":"Press Fast Forward."}')
r('"h_ff":Color("ba1869")}','"h_ff":Color("ba1869"),"p_ff":Color("717171"),"p_clock":Color("ba1869")}')
r('var kitchens = {','var bacons = preload("res://act.gd").new(self,preload("res://bacon.gd").table())\nvar fishes = preload("res://act.gd").new(self,preload("res://fish.gd").table())\nvar kitchens = {')
r('"four":fours,"teri":teriyakis}','"four":fours,"teri":teriyakis,"bacon":bacons,"fish":fishes}')
r('\tmatch state:\n\t\t"hash","egg","lot","muf","sau","ten","four","teri":\n\t\t\tkitchens[state].release(p)\n','\tif kitchens.has(state):\n\t\tkitchens[state].release(p)\n\t\treturn\n\tmatch state:\n')
r('\t\t"hash","egg","lot","muf","sau","ten","four","teri":\n\t\t\tkitchens[state].draw()\n','')
r('\tdraw_rect(Rect2(0,0,512,768),ink)\n\tmatch state:','\tdraw_rect(Rect2(0,0,512,768),ink)\n\tif kitchens.has(state):\n\t\tkitchens[state].draw()\n\tmatch state:')
a=s.index('scene({"fries":"fries_end"');s=s[:a]+'scene(ends[activity])'+s[s.index('\n',a):]
a=s.index('\t\t\tfor i in 11:\n');b=s.index('\t\t"result","packed":\n',a)
s=s[:a]+'''			# One row per playable activity, in the order of the list. They get lower as more are added.
			var rows = study_list.filter(func(e): return e[0]!="")+[["quiz","Self Check",10],["pickup","Modern pickup",5]]
			var pitch = 528.0/rows.size()
			for i in rows.size():
				var k = rows[i][0]
				var y = 154+pitch*i
				box(28,y,456,pitch-4,Color("273f60"))
				text_line(rows[i][1],y+pitch/2+4,18,gold,36,196)
				var detail = "%d %s" % [records.get_value(k,"runs",0),translated("completed")]
				if records.has_section_key(k,"best"):
					detail += "  ·  %s %d / %d" % [translated("Best"),records.get_value(k,"best",0),rows[i][2] if rows[i].size()>2 else 100]
				if testing:
					filled_in[detail] = true
				text_line(detail,y+pitch/2+4,15,Color.WHITE,232,248)
'''+s[b:]
r('fours.steps+teriyakis.steps:','fours.steps+teriyakis.steps+bacons.steps+fishes.steps:')
r('for key in ["main","pink",','for key in reviews["bacon"]+reviews["fish"]+["b_choice","p_choice","main","pink",')
r('func run_tests():','''func table_steps(kind,strokes,pts,cost,slip):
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
			assert(state=="finish" or m.step==i+1,"%s %d" % [kind,i])
			assert(points==pts[i] and faults==(cost[i] if wait>0 else 0),"%s %d" % [kind,i])
			assert(not s.has("carry_hint") or m.hinted==(wait>0))
		# Pressing next to the goal or the item shows the hint.
		go(kind)
		m.step = i
		m.begin()
		tap(500,760)
		assert(m.hinted and m.step==i)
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
				_process(0.1 if kitchens[kind].playing>=0 or kitchens[kind].now().kind in ["count","clock"] else 0.0)
		seen.append(points)
	return seen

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
	var runs = {
		"bacon":[6,[[48,180,90,160,120,144],[168,120]]+slices+turns+piles+last,[12,18,24,30,42,49,56,69,76,83,83,89,95,100],38],
		"fish":[17,[fill,fill,fill]+vat+[[168,168],[160,134,5.1]]+back_again+grips+hang,[8,16,24,24,30,36,36,42,54,54,58,63,68,73,78,83,88,88,92,96,100],3+5+4+3+5+2+24+2+2+2]
	}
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
		assert(table_run(kind,a[1],false)==a[2])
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

func run_tests():''')
r('\tassert(test_patties())\n\tgo("home")','\tassert(test_patties())\n\tassert(test_tables())\n\tgo("home")')
r('muffins and all four grill patties to 100','muffins, all four grill patties, canadian bacon and fish portions to 100')
open(p,'w',encoding='utf8',newline='').write(s)
