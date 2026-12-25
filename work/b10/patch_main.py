# One time change for Build 10: 10:1, 4:1 and Teriyaki Patty in main.gd and words.py. Already applied.
import re
def load(p):
 s=open(p,encoding='utf8',newline='').read();return s.replace('\r\n','\n'),'\r\n' in s
def store(p,s,crlf):open(p,'w',encoding='utf8',newline='').write(s.replace('\n','\r\n') if crlf else s)
p='outputs/source/main.gd';s,crlf=load(p);assert '"teri"' not in s
def r(a,b,n=1):
 global s;assert s.count(a)==n,(s.count(a),a);s=s.replace(a,b)
K=(('ten','t'),('four','f'),('teri','k'))
r('"sc4","sc5"]}','"sc4","sc5"]'+''.join(',"%s":[%s]'%(n,','.join('"%s_card%d"'%(k,i) for i in range(6))) for n,k in K)+'}')
for n,t in(('ten','10:1 Patty'),('four','4:1 Patty'),('teri','Teriyaki Patty')):r('["","%s"]'%t,'["%s","%s"]'%(n,t))
r('"sau":"choice_sau"}','"sau":"choice_sau","ten":"t_choice","four":"f_choice","teri":"k_choice"}')
g=[];
for n,k in K:
 R=3 if k=='f' else 4;g+=[k+'_raw',k+'_e0']+['%s_%s%d'%(k,h,i) for h in 'cd' for i in range(R+1)]+([k+'_n0'] if k!='k' else [])
r('s_d3 s_d4 s_e0"','s_d3 s_d4 s_e0 '+' '.join(g)+'"')
r('s_uhc s_uhc2 s_end"','s_uhc s_uhc2 s_end '+' '.join('%s_%s'%(k,x) for _,k in K for x in('uhc','uhc2','end'))+'"')
r('var kitchens = {"hash":browns,"egg":eggs,"lot":lots,"muf":muffins,"sau":sausages}','var tens = preload("res://sau.gd").new(self,"ten")\nvar fours = preload("res://sau.gd").new(self,"four")\nvar teriyakis = preload("res://sau.gd").new(self,"teri")\nvar kitchens = {"hash":browns,"egg":eggs,"lot":lots,"muf":muffins,"sau":sausages,"ten":tens,"four":fours,"teri":teriyakis}')
r('"hash","egg","lot","muf","sau":','"hash","egg","lot","muf","sau","ten","four","teri":',2)
r('"sau":"s_end"}','"sau":"s_end","ten":"t_end","four":"f_end","teri":"k_end"}')
r('for i in 8:\n\t\t\t\tvar k = ["fries","hash","lot","egg","muf","sau","quiz","pickup"][i]\n\t\t\t\tvar y = 158+66*i\n\t\t\t\tbox(28,y,456,60','for i in 11:\n\t\t\t\tvar k = ["fries","hash","lot","egg","muf","sau","ten","four","teri","quiz","pickup"][i]\n\t\t\t\tvar y = 154+48*i\n\t\t\t\tbox(28,y,456,44')
r('"Sausage Patty","Self Check","Modern pickup"][i],y+26,23,gold)','"Sausage Patty","10:1 Patty","4:1 Patty","Teriyaki Patty","Self Check","Modern pickup"][i],y+20,19,gold)')
r('[100,100,100,100,100,100,10,5][i]','[100,100,100,100,100,100,100,100,100,10,5][i]')
r('text_line(detail,y+50,19)','text_line(detail,y+38,15)')
r('muffins.steps+sausages.steps:','muffins.steps+sausages.steps+tens.steps+fours.steps+teriyakis.steps:')
r('"choice_sau","sc0"',''.join('"%s_choice",'%k+''.join('"%s_card%d",'%(k,i) for i in range(6)) for _,k in K)+'"choice_sau","sc0"')
r('func run_tests():','''func trace(points_ds):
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

func run_tests():''')
r('\tassert(test_sau())\n','\tassert(test_sau())\n\tassert(test_patties())\n')
r('muffins and sausage patties to 100','muffins and all four grill patties to 100')
store(p,s,crlf)
p='work/b4/words.py';s,crlf=load(p);assert "'ten_card'" not in s
parts=s.split('\n}\n');assert len(parts)==3
s=parts[0]+'''
 'ten_card':(None,'Galette 10:1','10:1パティ'),
 'four_card':(None,'Galette 4:1','4:1パティ'),
 'teri_card':(None,'Galette\\nteriyaki','テリヤキ\\nパティ'),
 'led_ten':(None,'REG/MAC','REG/MAC'),
 'led_four':(None,'Galette 4:1','4:1パティ'),
 'led_teri':(None,'Teriyaki','テリヤキ'),
 '38':('38 s','38 s','38秒'),
 '80':('80 s','80 s','80秒'),
 'ask':(None,'Demandez à votre\\nresponsable','マネージャーに\\n確認しましょう'),
}
'''+parts[1]+'''
 'Pick up the seasoning shaker':('Prenez la salière d’assaisonnement','シーズニングのシェーカーを持とう'),
 'Shake once over each patty, along the arrow':('Secouez sur chaque galette, en suivant la flèche','矢印の順に、パティに1回ずつふりかけよう'),
'''+''.join(''' 'Slide the tray into the empty %s shelf':('Glissez le plateau à la place %s vide','空いている%sの棚にトレーを入れよう'),
 'Tap the %s timer':('Touchez la minuterie %s','%sのタイマーをタッチ'),
'''%((n,)*6) for n in('10:1','4:1','TERI'))+'}\n'
store(p,s,crlf)
