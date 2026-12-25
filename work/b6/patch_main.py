# One time change that added Eggs to main.gd (Build 06). All or nothing.
f='outputs/source/main.gd';s=open(f,encoding='utf8').read()
def r(a,b,n=1):
 global s
 assert s.count(a)==n,(s.count(a),a[:80]);s=s.replace(a,b)
r('"hash":["hc0","hc1","hc2","hc3","hc4"]}','"hash":["hc0","hc1","hc2","hc3","hc4"],"egg":["ec0","ec1","ec2","ec3","ec4"]}')
r(' h_s3 h_end"\n}',''' h_s3 h_end",
 "Egg Cooker\\n(Egg Table)":"e_closed e_open e_1 e_2 e_3 e_4 e_5 e_6 e_shut e_timer e_tray e_stop e_cooked e_rings e_p1 e_p2 e_p3 e_p4 e_p5 e_p6",
 "UHC (UHC Table)":"e_cab e_end"
}''')
r('var browns = preload("res://hash.gd").new(self)\n','var browns = preload("res://hash.gd").new(self)\nvar eggs = preload("res://egg.gd").new(self)\nvar kitchens = {"hash":browns,"egg":eggs} # activities that run from their own step table\n')
r('if next in ["freezer","hash"]:','if next=="freezer" or kitchens.has(next):')
r('	if next=="hash":\n		browns.start()\n','	if kitchens.has(next):\n		kitchens[next].start()\n')
r('	elif state=="hash" and e.is_action_pressed("ui_right"):\n		browns.right_key()','	elif kitchens.has(state) and e.is_action_pressed("ui_right"):\n		kitchens[state].right_key()')
r('	if state=="hash":\n		browns.process(dt)','	if kitchens.has(state):\n		kitchens[state].process(dt)')
r('	if state=="hash":\n		browns.press(p)','	if kitchens.has(state):\n		kitchens[state].press(p)')
r('	if state=="hash":\n		browns.move(p)','	if kitchens.has(state):\n		kitchens[state].move(p)')
r('(state in hints or state=="hash")','(state in hints or kitchens.has(state))')
r('		"hash":\n			browns.release(p)','		"hash","egg":\n			kitchens[state].release(p)')
r('				var other = "hash" if p.y>498 else "fries"\n				hit = Rect2(78,415,380,166)\n','''				# Lot & Lobby, the third entry, is not built yet.
				var other = {0:"fries",1:"hash",3:"egg"}.get(int((p.y-415)/84),"")
				hit = Rect2(78,415,380,336) if other!="" else Rect2()
''')
r('"study":"Choose French Fries or Hashbrowns"','"study":"Choose French Fries, Hashbrowns or Eggs"')
r('go("freezer" if activity=="fries" else "hash")','go("freezer" if activity=="fries" else activity)')
r('"study":"choice" if activity=="fries" else "choice_hash"}','"study":{"fries":"choice","hash":"choice_hash","egg":"choice_egg"}[activity]}')
r('		"hash":\n			browns.draw()','		"hash","egg":\n			kitchens[state].draw()')
r('scene("fries_end" if activity=="fries" else "h_end")','scene({"fries":"fries_end","hash":"h_end","egg":"e_end"}[activity])')
r('''			for i in 4:
				var k = ["fries","hash","quiz","pickup"][i]
				var y = 178+124*i
				box(28,y,456,106,Color("273f60"))
				text_line(["French Fries","Hashbrowns","Self Check","Modern pickup"][i],y+38,25,gold)''','''			for i in 5:
				var k = ["fries","hash","egg","quiz","pickup"][i]
				var y = 170+102*i
				box(28,y,456,90,Color("273f60"))
				text_line(["French Fries","Hashbrowns","Eggs","Self Check","Modern pickup"][i],y+34,25,gold)''')
r('[100,100,10,5][i]','[100,100,100,10,5][i]');r('text_line(detail,y+80,22)','text_line(detail,y+70,22)')
r('	if state in hints or state=="hash":\n		box(8,8','	if state in hints or kitchens.has(state):\n		box(8,8')
r('	for s in browns.steps:\n','	for s in browns.steps+eggs.steps:\n')
r('"choice_hash","fries"','"choice_hash","choice_egg","fries"');r('"hc4","finish_word"','"hc4","ec0","ec1","ec2","ec3","ec4","finish_word"')
r('func run_tests():\n','''func egg_run(clean):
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
	tap(260,626)
	assert(not selected)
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

func run_tests():
''')
r('	assert(test_hash())\n','	assert(test_hash())\n	assert(test_egg())\n')
r('PASS fries and hashbrowns to 100','PASS fries, hashbrowns and eggs to 100')
open(f,'w',encoding='utf8',newline='\n').write(s)
f='outputs/source/egg.gd';s=open(f).read()
f2='work/b4/words.py';s=open(f2,encoding='utf8').read()
r(" 'points':('pts','pts',None),\n",""" 'points':('pts','pts',None),
 'cooked':(None,'Cuisson correcte','正しい火の通り'),
 'shape':(None,'Gardent leur forme','きれいな形'),
 'moist':(None,'Chauds et moelleux','温かくしっとり'),
 '200':('2 min','2 min','2分'),
 'standard':(None,'Standard','標準'),
 '230':('2 min 30 s','2 min 30 s','2分30秒'),
 'extended':(None,'Prolongé','延長'),
 'room':(None,'Œufs à température\\nambiante ?','卵は室温に\\n戻しましたか？'),
""")
r(" 'Choose French Fries or Hashbrowns':('Choisissez Frites ou Galettes','フライポテトかハッシュポテトを選ぼう'),\n",""" 'Choose French Fries, Hashbrowns or Eggs':('Choisissez Frites, Galettes ou Œufs','ポテト、ハッシュポテト、卵から選ぼう'),
 'Eggs':('Œufs','卵'),
 'Egg Cooker\\n(Egg Table)':('Cuiseur à œufs\\n(table à œufs)','エッグクッカー\\n（エッグ台）'),
 'UHC (UHC Table)':('UHC (table UHC)','UHC（UHC台）'),
 'Tap the knob to open the lid':('Touchez le bouton pour ouvrir le couvercle','つまみをタッチしてふたを開けよう'),
 'Spray oil into the rings':('Vaporisez de l’huile dans les anneaux','リングに油をスプレーしよう'),
 'Crack an egg into a ring':('Cassez un œuf dans un anneau','リングに卵を割り入れよう'),
 'Tap the bottle to clean your hands':('Touchez le flacon pour vous nettoyer les mains','ボトルをタッチして手をきれいにしよう'),
 'Stand the scraper in the ring':('Placez la spatule dans l’anneau','スパチュラをリングに立てよう'),
 'Move the scraper to the next ring':('Passez la spatule à l’anneau suivant','スパチュラを次のリングへ移そう'),
 'Swipe left to turn the scraper':('Glissez à gauche pour tourner la spatule','左へスライドしてスパチュラを回そう'),
 'Tap the knob to close the lid':('Touchez le bouton pour fermer le couvercle','つまみをタッチしてふたを閉めよう'),
 'Pour water into the lid':('Versez de l’eau dans le couvercle','ふたに水を注ごう'),
 'Tap the button to start the timer':('Touchez le bouton pour lancer la minuterie','ボタンをタッチしてタイマーを始めよう'),
 'Take out a tray':('Sortez un plateau','トレーを出そう'),
 'Tap the button to stop the timer':('Touchez le bouton pour arrêter la minuterie','ボタンをタッチしてタイマーを止めよう'),
 'Tap the handle to lift the rings':('Touchez la poignée pour lever les anneaux','取っ手をタッチしてリングを上げよう'),
 'Slide the turner under an egg':('Glissez la pelle sous un œuf','ターナーを卵の下に入れよう'),
 'Put the egg in the tray':('Posez l’œuf dans le plateau','卵をトレーに置こう'),
 'Slide the tray into the cabinet':('Glissez le plateau dans l’armoire','トレーをキャビネットに入れよう'),
 'Tap the EGG timer':('Touchez la minuterie EGG','EGGのタイマーをタッチ'),
""")
open(f2,'w',encoding='utf8',newline='\n').write(s)
