# One time change, already applied: main.gd for Build 12.
import re
p='outputs/source/main.gd';s=open(p,encoding='utf8').read();assert 'burger.gd' not in s
def r(a,b):
 global s
 assert s.count(a)==1,(s.count(a),a);s=s.replace(a,b)
Q=(('cheese','c','Cheeseburger','cheeseburgers'),('big','g','Big Mac','bigs'),('mcteri','y','Teriyaki McBurger','mcteris'),('filet','o','Filet-O-Fish','filets'))
r('"p_card3","p_card4"]}','"p_card3","p_card4"]'+''.join(',"%s":[%s]'%(k,','.join('"%s_card%d"'%(q,i) for i in range(5))) for k,q,_,_ in Q)+'}')
for k,q,n,v in Q:r('["","%s"]'%n,'["%s","%s"]'%(k,n))
r('"fish":"p_choice"}','"fish":"p_choice"'+''.join(',"%s":"%s_choice"'%(k,q) for k,q,_,_ in Q)+'}')
r('"fish":"p_end"}','"fish":"p_end"'+''.join(',"%s":"%s_end"'%(k,q) for k,q,_,_ in Q)+'}')
r(' "HLZ":"b_uhc b_uhc2 b_end",',''' "HLZ":"b_uhc b_uhc2 b_end o_5 o_6 o_6o o_7o o_8 o_8o o_9 c_hlz g_hlz y_hlz o_hlz c_end g_end y_end o_end",
 "Bread Cart":"u_rack",
 "Rapid Toaster\\n(Rapid Steamer)":"u_toast u_go1 c_out g_out y_out o_out o_open o_in o_lit o_go1",
 "Prep Table":"u_prep c_prep g_prep y_prep o_prep c_go2 g_go2 y_go2 o_go2 c_1 c_1o c_2 c_2o c_4 c_4o c_5 c_6 g_1 g_1o g_2 g_2o g_3 g_3o g_4o g_6 g_7 g_8 y_1 y_1o y_2 o_1 o_1o o_2",''')
r('p_uhc p_uhc2 p_end"','p_uhc p_uhc2 p_end c_7 c_8 c_8o c_9o c_11 c_11o c_12 c_uhc2 g_9 g_10 g_10o g_11o g_12o g_13 g_13o g_14 g_14o g_15 g_uhc2 y_5 y_6 y_6o y_7o y_8 y_8o y_9o y_10 y_10o y_11 y_uhc2 o_uhc"')
r('"p_ff":"Press Fast Forward."}','"p_ff":"Press Fast Forward.","u_go1":"Press right on the D-pad.","o_go1":"Press right on the D-pad."'+''.join(',"%s_go2":"Press left on the D-pad."'%q for q in 'cgyo')+'}')
r('var kitchens = {',''.join('var %s = preload("res://act.gd").new(self,preload("res://burger.gd").table("%s"))\n'%(v,q) for _,q,_,v in Q)+'var kitchens = {')
r('"fish":fishes}','"fish":fishes'+''.join(',"%s":%s'%(k,v) for k,_,_,v in Q)+'}')
r('		kitchens[state].right_key()\n','		kitchens[state].right_key()\n	elif kitchens.has(state) and e.is_action_pressed("ui_left") and kitchens[state].has_method("left_key"):\n		kitchens[state].left_key()\n')
r('bacons.steps+fishes.steps:','bacons.steps+fishes.steps'+''.join('+%s.steps'%v for *_,v in Q)+':')
r('for key in reviews["bacon"]+reviews["fish"]+["b_choice",','for key in reviews["bacon"]+reviews["fish"]'+''.join('+reviews["%s"]'%k for k,*_ in Q)+['+["%s","b_choice",'%'","'.join(q+'_choice' for _,q,_,_ in Q)][0])
# tests
r("		tap(500,760)\n		assert(m.hinted and m.step==i)","		tap(250 if s.has(\"side\") else 500,760)\n		assert(m.hinted and m.step==i,\"%s %d\" % [kind,i])")
r('kitchens[kind].now().kind in ["count","clock"] else 0.0)','kitchens[kind].now().kind in ["count","clock","wait"] else 0.0)')
r('	var runs = {\n		"bacon"','''	var way = burger_strokes()
	for kind in way:
		var a = way[kind]
		assert(table_steps(kind,a[0],a[2],a[3],[]))
	var runs = {
		"bacon"''')
r('3+5+4+3+5+2+24+2+2+2]\n	}\n','''3+5+4+3+5+2+24+2+2+2]
	}
	for kind in way:
		runs[kind] = way[kind][1]
''')
r('func test_tables():','''func burger_strokes():
	# For each burger: a stroke per step, [row, whole run, points after each stroke, costs of a hint everywhere], points, costs.
	# The points after each stroke were read from the supplied game.
	var right = [248,96]
	var left = [8,96]
	var start = [203,43,226,43,248,43]
	var toast = [[40,43,80,25,104,8],right,[67,186],left,null,[107,91,180,91,248,91]]
	var out = {}
	var c = [[23,62,56,80,86,96],[65,62,80,80,86,96],[122,120,180,120,236,120],[154,82,186,100,156,112],[154,43,166,90,180,124],[196,74,186,100,180,126],[232,120,240,120,248,120],
		[83,43],[201,35,136,70,86,93],[83,61],[110,93,90,150,74,189],[124,144,96,138,74,132],[74,132],[74,138,156,138,248,138],[40,138,156,138,246,138]]
	var full = [[203,43],start]+toast+[[40,91,56,110,74,122]]+c
	out.cheese = [full,[11,full.slice(1).filter(func(a): return a!=null),[5,10,10,15,15,20,25,30,35,40,45,50,55,60,65,70,76,82,88,94,100,100],60],
		[5,0,5,0,5,0,0,5,5,5,5,5,5,5,5,5,5,5,6,6,6,6,6,0],[1,0,3,0,3,0,0,3,3,3,3,2,5,3,3,2,3,3,3,5,5,4,3,0]]
	var g = [[146,14,130,40,109,66],[109,66,130,68,157,70],[154,82,100,100,78,112],[78,85,100,100,126,112],[156,132,196,132,236,132],[235,73,216,100,200,134],[154,43,166,90,180,128],[196,74,211,100,222,134],
		[228,132,238,132,248,132],[83,43],[201,35,136,70,86,93],[83,61],[110,93,95,150,89,189],[89,189,66,185,42,182],[46,128,60,128,90,128],[41,134,66,130,86,126],[42,132],[90,133,166,133,248,133],[40,133,156,133,246,133]]
	full = [[203,149],[203,149,226,149,248,149],[40,149,80,80,104,8],right,[93,12],left,null,[107,91,180,91,248,91],[40,91,90,120,128,140]]+g
	out.big = [full,[12,full.slice(1).filter(func(a): return a!=null),[5,10,10,15,15,20,25,25,31,31,37,42,47,52,57,62,67,72,77,77,83,83,89,95,100,100],61],
		[5,0,5,0,5,0,0,5,5,0,6,0,6,5,5,5,5,5,5,5,5,0,6,0,6,6,5,0],[1,0,3,0,3,0,0,3,3,0,5,0,5,2,3,3,3,2,3,3,2,0,5,0,5,5,2,0]]
	var y = [[186,14,200,40,226,74],[235,73,216,100,228,138],[226,128,238,128,248,128],[128,43],[201,35,156,70,131,93],[128,61],[155,93,150,110,192,131],[236,35,216,80,192,127],[192,127,180,127,160,127],
		[173,127,130,160,102,188],[98,126,98,134,98,142],[74,132],[74,138,156,138,248,138],[40,138,156,138,246,138]]
	full = [[203,93],[203,93,226,93,248,93],[40,93,80,50,104,8],right,[194,170],left,null,[107,91,180,91,248,91],[40,91,130,110,232,123]]+y
	out.mcteri = [full,[15,full.slice(1).filter(func(a): return a!=null),[5,10,10,15,15,20,25,30,35,41,47,53,59,65,71,77,83,89,95,100,100],62],
		[5,0,5,0,5,0,0,5,5,5,5,6,6,6,6,6,6,6,6,6,6,5,0],[1,0,3,0,3,0,0,3,3,3,3,3,4,4,3,5,5,5,5,5,2,2,0]]
	var o = [[126,181],[80,179],right,[189,186],left,null,[126,141],[150,144,200,144,248,144],[40,144,110,130,182,122],[224,14,200,40,176,62],[196,74,211,100,226,126],[230,120,240,120,248,120],[122,136,180,136,248,136],
		[128,69],[162,140,140,130,131,119],[128,87],[155,119,110,150,74,180],[124,144,96,138,74,132],[74,132],[74,138,156,138,246,138]]
	full = [[203,43],start,[40,43,100,100,150,144],[150,110,150,144]]+o
	out.filet = [full,[16,[start,full[2]]+o.filter(func(a): return a!=null),[5,15,20,25,25,30,30,36,42,47,52,57,60,63,67,72,77,83,89,95,100],55],
		[5,0,5,5,5,5,0,5,0,0,6,6,5,5,5,3,3,4,5,5,6,6,6,5],[1,0,0,2,3,3,0,3,0,0,5,5,3,3,3,1,1,1,3,2,5,5,4,2]]
	return out

func test_burgers():
	# What the burgers add to act.gd: both arrow keys, food that waits, letting go, sliding along and flicking.
	go("cheese")
	cheeseburgers.step = 3
	cheeseburgers.begin()
	cheeseburgers.left_key()
	assert(cheeseburgers.step==3)
	cheeseburgers.right_key()
	assert(cheeseburgers.step==4)
	trace([67,186])
	cheeseburgers.right_key()
	assert(cheeseburgers.step==5)
	cheeseburgers.left_key()
	assert(cheeseburgers.step==6)
	cheeseburgers.marked = cheeseburgers.clock
	_process(4.0)
	assert(cheeseburgers.step==6 and not cheeseburgers.hinted)
	tap(214,566)
	assert(cheeseburgers.step==6 and not cheeseburgers.hinted)
	_process(0.2)
	assert(cheeseburgers.step==7)
	# The buns stay at the height where they were let go, and the sheet stays where it was left.
	trace([107,91,150,150,248,150])
	assert(cheeseburgers.step==8 and cheeseburgers.item==Vector2(80,684))
	cheeseburgers.step = 11
	cheeseburgers.begin()
	press(Vector2(244,624))
	move_pointer(Vector2(300,700))
	release(Vector2(300,700))
	assert(cheeseburgers.step==11 and cheeseburgers.item==Vector2(204,624) and not cheeseburgers.hinted)
	press(Vector2(304,624))
	move_pointer(Vector2(20,624))
	assert(cheeseburgers.item.x==136)
	move_pointer(Vector2(480,624))
	assert(cheeseburgers.step==12)
	release(Vector2(480,624))
	# Touching the waiting tongs is free, closing the tray is not asked for again.
	cheeseburgers.step = 17
	cheeseburgers.begin()
	tap(220,570)
	assert(cheeseburgers.step==17 and not cheeseburgers.hinted)
	# A flick sends the sandwich over both tables. A slow stroke, or one to the left, does not.
	cheeseburgers.step = 22
	cheeseburgers.begin()
	press(Vector2(140,660))
	move_pointer(Vector2(200,660))
	_process(0.3)
	release(Vector2(200,660))
	assert(not cheeseburgers.sliding)
	press(Vector2(200,660))
	move_pointer(Vector2(150,660))
	release(Vector2(150,660))
	assert(not cheeseburgers.sliding)
	press(Vector2(150,660))
	move_pointer(Vector2(200,664))
	release(Vector2(200,664))
	assert(cheeseburgers.sliding and cheeseburgers.step==22)
	for i in 80:
		if state=="cheese":
			_process(0.016)
	assert(state=="finish" and not cheeseburgers.hinted)
	# Both squirts of Big Mac sauce can be done without lifting the finger, and one hint covers the two.
	go("big")
	bigs.step = 9
	bigs.begin()
	points = 0
	faults = 0
	bigs.wrong()
	press(Vector2(292,412))
	move_pointer(Vector2(218,516))
	_process(0.41)
	assert(bigs.step==10 and bigs.held and bigs.hinted and faults==0)
	move_pointer(Vector2(314,524))
	_process(0.41)
	release(Vector2(314,524))
	assert(bigs.step==11 and points==6 and faults==5)
	back()
	activity = "fries"
	return true

func test_tables():''')
m=re.search(r'\n(\t+)assert\(test_tables\(\)\)',s);assert m;s=s[:m.end()]+'\n'+m[1]+'assert(test_burgers())'+s[m.end():]
r('canadian bacon and fish portions to 100','canadian bacon, fish portions and four burgers to 100')
open(p,'w',encoding='utf8',newline='').write(s)
