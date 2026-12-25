# hint_patch.py <source dir>: replaces guessed miss penalties with the measured hint penalties. All or nothing.
import sys,re
D=sys.argv[1]+'/';src={n:open(D+n,encoding='utf8').read() for n in('main.gd','hash.gd')};cur='main.gd'
def r(a,b,n=1):
 c=src[cur].count(a)
 if c!=n:sys.exit(f'{cur}: expected {n}, found {c}: {a[:90]!r}')
 src[cur]=src[cur].replace(a,b)
r('var faults = 0\n','''var faults = 0
# The original never charges for a misplaced item. It charges when it has to show a hint, after
# five idle seconds, and takes the points when that step is finished.
const HINT_AFTER = 5.0
const hint_cost = {"fill":1,"rack":1,"slide":1,"vat":1,"lower":1,"alarm":1,"drain":1,"tray":2,"tip":2,"hang":2,"salt":3,"mix":5}
var quiet = 0.0
var hinted = false
var carton_cost = {} # each charged once, when the third carton is racked
''')
r('func go(next):\n','''func go(next):
	quiet = 0.0
	# A hint shown before the first pour, or before sliding the empty basket back, still counts.
	if not (state=="freezer" and next=="fill" or state=="returning" and next=="hang"):
		hinted = false
''')
r('		faults = 0\n','		faults = 0\n		carton_cost.clear()\n')
r('func earn(n):\n','''func earn(n):
	if hinted:
		fault(hint_cost.get(state,0))
	hinted = false
''')
r('func _process(dt):\n','''func _process(dt):
	if not (state=="drain" and held and grab==5 and pos.y<594):
		quiet += dt
		if quiet>HINT_AFTER:
			hinted = true
''')
r('		grab = 8\n','''		grab = 8
		if strokes==0:
			if hinted:
				carton_cost["idle"] = 10
			hinted = false
			quiet = 0.0
''')
r('func move_pointer(p):\n','func move_pointer(p):\n	var before = strokes\n')
i=src[cur].index('func move_pointer(p):');j=src[cur].index('	pos = p\n	queue_redraw()\n',i)
src[cur]=src[cur][:j]+'''	if grab==8 and before<20 and strokes>=20:
		if hinted:
			carton_cost["slow"] = 5
		hinted = false
		quiet = 0.0
'''+src[cur][j:]
r('''				if drag>=0 and p.distance_to(origin)>24:
					fault(1)
''','')
r('''				if state=="vat" and drag==5 and p.distance_to(origin)>24:
					fault(1)
''','')
r('''				if age>5:
					fault(1)
''','')
r('''					elif drag==6 and p.distance_to(origin)>24:
						fault(3)
''','')
r('''		# Setting the bag down away from a basket costs a point in the original.
		if p.distance_to(origin)>24:
			fault(1)
''','')
r('				hung.append(drag)\n','				hung.append(drag)\n				quiet = 0.0\n')
r('		poured = i\n		pour_time','		quiet = 0.0\n		poured = i\n		pour_time')
r('					if drag==8 and strokes>=20: next="filled"\n','''					if drag==8 and strokes>=20:
						if on_rack(p):
							next = rack_carton()
						else:
							carton_cost["let go"] = 2
							next = "filled"
''')
r('''<94 and p.x>=272 and p.y>=562 and p.y<710:
						if carton==3:
							next="finish"
						else:
							carton += 1
							next="bag"
''','''<94 and on_rack(p):
						next = rack_carton()
''')
r('					earn(21)\n','''					earn(21)
					for cost in carton_cost.values():
						fault(cost)
''')
r('func pour(p):\n','''func on_rack(p):
	return p.x>=272 and p.y>=562 and p.y<710

func rack_carton():
	if carton==3:
		return "finish"
	carton += 1
	return "bag"

func pour(p):
''')
r('		if (age>3 or hold>0.55','		if (quiet>HINT_AFTER or hold>0.55')
m=re.findall(r'\t+banner\([^\n]*"Fill  %d / 10"[^\n]*\n',src[cur]);assert len(m)==1,m
t=m[0][:len(m[0])-len(m[0].lstrip('\t'))]
src[cur]=src[cur].replace(m[0],t+'if strokes<20:\n\t'+m[0]+t+'else:\n'+t+'\tbanner(hints["filled"])\n')
i=src[cur].index('func test_faults():');j=src[cur].index('	for pair in [[100,17,83]',i)
src[cur]=src[cur][:i]+'''func shake_carton(n):
	press(Vector2(251+carton*34,727))
	move_pointer(Vector2(160,630))
	for j in n:
		move_pointer(Vector2(110,630))
		move_pointer(Vector2(160,630))

func test_faults():
	# Dropping things in the wrong place is free. Waiting for a hint is not.
	go("freezer")
	drag_test(Vector2(316,691),Vector2(275,470))
	assert(state=="fill" and faults==0 and points==0)
	_process(5.1)
	for n in 4:
		drag_test(bag,Vector2(145+n*78,560))
	assert(points==3 and faults==1)
	go("alarm")
	_process(4.5)
	tap(438,733)
	assert(state=="drain" and faults==1)
	go("alarm")
	_process(5.2)
	tap(438,733)
	assert(faults==2)
	press(Vector2(405,640))
	move_pointer(Vector2(404,546))
	_process(5.1)
	release(Vector2(404,546))
	assert(state=="transfer" and faults==2)
	go("salt")
	drag_test(Vector2(415,725),Vector2(120,560))
	assert(state=="salt" and faults==2)
	# The reference run predicted at 19: fast cartons 0, idle 10, slow filling 5, letting go 2.
	for want in [0,10,5,2,17]:
		go("freezer")
		go("tray")
		go("bag")
		for i in 3:
			if want in [10,17] and i==1:
				_process(5.2)
			shake_carton(9)
			if want in [5,17]:
				_process(5.2)
			move_pointer(Vector2(110,630))
			move_pointer(Vector2(160,630))
			if want in [2,17]:
				release(Vector2(158,630))
				assert(state=="filled")
				drag_test(Vector2(155,635),Vector2(388,632))
			else:
				release(Vector2(388,632))
		assert(state=="finish" and faults==want)
'''+src[cur][j:]
r('''		release(Vector2(158,630))
		assert(state=="filled")
		drag_test(Vector2(155,635),Vector2(388,632))
	assert(state=="finish" and points''','''		release(Vector2(388,632)) # one stroke: letting go first costs 2
	assert(state=="finish" and points''')
i=src[cur].index('	# Observed: sleeve short of its slot');j=src[cur].index('	back()\n',i)
src[cur]=src[cur][:i]+'''	# Misses are free here too. Each hint has its own price.
	go("hash")
	browns.step = 16
	browns.begin()
	sleeve_test(0)
	drag_test(Vector2(92,680),Vector2(356,632))
	assert(faults==0 and state=="hash")
	browns.process(5.1)
	drag_test(Vector2(92,680),Vector2(412,632))
	assert(faults==3 and browns.step==20)
	browns.step = 13
	browns.begin()
	browns.process(5.1)
	drag_test(Vector2(180,590),Vector2(6,540))
	drag_test(Vector2(420,570),Vector2(403,497))
	assert(faults==4 and browns.step==15)
'''+src[cur][j:]
cur='hash.gd'
r(' and the penalties marked "seen" were',' and the cost of each hint were')
s=src[cur]
def cost(anchor,n,count=1):
 r(anchor,anchor.replace('"hint":','"cost":%d,"hint":'%n),count)
for a,n in(('"pts":5,"hint":"Drag the hashbrowns into the basket"',1),('"pts":5,"hint":"Lower into the right side of the vat"',3),('"pts":5,"hint":"Tap the far right timer"',2),
 ('"pts":10,"hint":"Touch and hold basket for 5-10s."',3),('"pts":5,"hint":"Start the holding timer"',2),('"pts":5,"hint":"Tip the basket into the left tray"',2),('"pts":4,"hint":"Hang the basket on the bar"',1),
 ('"pts":2,"hint":"Move a sleeve beside the hashbrowns"',1),('"pts":5,"hint":"Pull the tongs down"',3)):cost(a,n)
r('"late":5.0,"hint"','"cost":1,"hint"');r('"miss":4,"hint"','"cost":4,"hint"');r('"miss":3,"hint"','"cost":3,"hint"')
r('"goal":grip_goal,"r":44','"goal":grip_goal,"r":56')
r('"dir":-1,"hint":"Slide the empty basket left"','"dir":-1,"carry":true,"hint":"Slide the empty basket left"')
r('var time = 0.0\n','var time = 0.0\nvar quiet = 0.0\nvar hinted = false\n')
r('	previous = ""\n	begin()\n','	previous = ""\n	hinted = false\n	begin()\n')
r('func begin():\n	time = 0.0\n','func begin():\n	time = 0.0\n	quiet = 0.0\n')
r('''	if s.kind=="tap" and time>s.get("late",INF):
		g.fault(1) # seen
''','''	if not s.has("carry"):
		if hinted:
			g.fault(s.get("cost",0))
		hinted = false
''')
r('	time += dt\n','''	time += dt
	if not (now().kind=="drain" and lifted()):
		quiet += dt
		if quiet>g.HINT_AFTER:
			hinted = true
''')
r('''				if p.distance_to(origin)>24:
					g.fault(s.get("miss",1))
''','')
r('(time>3 or g.ttl>0)','(quiet>g.HINT_AFTER or g.ttl>0)')
for n in src:open(D+n,'w',encoding='utf8',newline='\n').write(src[n])
print('patched',D)
