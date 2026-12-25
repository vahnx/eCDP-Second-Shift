# One time change to main.gd for Build 09: Sausage Patty. Already applied.
p='outputs/source/main.gd';s=open(p,encoding='utf8',newline='').read();assert 'sausages' not in s;crlf='\r\n' in s;s=s.replace('\r\n','\n')
def r(a,b,n=1):
 global s;assert s.count(a)==n,(s.count(a),a);s=s.replace(a,b)
r('"muf":["mc0","mc1","mc2","mc3","mc4"]}','"muf":["mc0","mc1","mc2","mc3","mc4"],"sau":["sc0","sc1","sc2","sc3","sc4","sc5"]}')
r('["","Sausage Patty"]','["sau","Sausage Patty"]')
r('"muf":"choice_muf"}','"muf":"choice_muf","sau":"choice_sau"}')
r('m_uhc m_uhc2 m_end"','m_uhc m_uhc2 m_end s_uhc s_uhc2 s_end",\n "Clamshell Grill":"s_shut s_open s_grill s_raw s_shut2 s_c0 s_c1 s_c2 s_c3 s_c4 s_d0 s_d1 s_d2 s_d3 s_d4 s_e0",\n "Grillside Freezer":"s_frz"')
r('"right":"Press right on the D-pad."}','"right":"Press right on the D-pad.","s_open":"Press right on the D-pad."}')
r('"muf":muffins}','"muf":muffins,"sau":sausages}')
r('var kitchens =','var sausages = preload("res://sau.gd").new(self)\nvar kitchens =')
r('"hash","egg","lot","muf":\n\t\t\tkitchens[state].release(p)','"hash","egg","lot","muf","sau":\n\t\t\tkitchens[state].release(p)')
r('"hash","egg","lot","muf":\n\t\t\tkitchens[state].draw()','"hash","egg","lot","muf","sau":\n\t\t\tkitchens[state].draw()')
r('"muf":"m_end"}[activity]','"muf":"m_end","sau":"s_end"}[activity]')
r('for i in 7:\n\t\t\t\tvar k = ["fries","hash","lot","egg","muf","quiz","pickup"][i]\n\t\t\t\tvar y = 160+75*i\n\t\t\t\tbox(28,y,456,68','for i in 8:\n\t\t\t\tvar k = ["fries","hash","lot","egg","muf","sau","quiz","pickup"][i]\n\t\t\t\tvar y = 158+66*i\n\t\t\t\tbox(28,y,456,60')
r('"English Muffins","Self Check","Modern pickup"][i],y+28,24,gold)','"English Muffins","Sausage Patty","Self Check","Modern pickup"][i],y+26,23,gold)')
r('[100,100,100,100,100,10,5][i]','[100,100,100,100,100,100,10,5][i]')
r('text_line(detail,y+56,20)','text_line(detail,y+50,19)')
r('eggs.steps+muffins.steps:','eggs.steps+muffins.steps+sausages.steps:')
r('"choice_muf","mc0"','"choice_muf","choice_sau","sc0","sc1","sc2","sc3","sc4","sc5","mc0"')
r('func run_tests():','''func sausage_run(clean):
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
	_process(1.1)
	assert(points==11 and faults==(0 if clean else 3))
	tap(222,748)
	_process(2.0)
	tap(464,544)
	_process(1.3)
	assert(points==18)
	press(Vector2(368,416))
	assert(points==22)
	if not clean:
		release(Vector2(300,500))
		press(Vector2(300,500))
	move_pointer(Vector2(200,544))
	move_pointer(Vector2(40,688))
	release(Vector2(40,688))
	_process(2.6)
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
		_process(0.7)
		assert(points==34+32*c)
		if clean and c==0: # the whole column in one stroke
			move_pointer(Vector2(256,604))
			_process(0.7)
			move_pointer(Vector2(250,560))
			_process(0.7)
			assert(points==50)
			move_pointer(Vector2(244,512))
		else:
			release(Vector2(188+x,640))
			for y in [662,624]:
				press(Vector2(182+x,y))
				if not clean:
					release(Vector2(182+x,y-14))
					press(Vector2(182+x,y-14))
				move_pointer(Vector2(182+x,y-74))
				release(Vector2(182+x,y-74))
				_process(0.7)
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
	back()
	assert(state=="study")
	activity = "fries"
	return true

func run_tests():''')
r('\tassert(test_muf())\n','\tassert(test_muf())\n\tassert(test_sau())\n')
r('PASS fries, hashbrowns, lot & lobby, eggs and muffins to 100','PASS fries, hashbrowns, lot & lobby, eggs, muffins and sausage patties to 100')
open(p,'w',encoding='utf8',newline='').write(s.replace('\n','\r\n') if crlf else s)
