# One time change for Build 10: letting go costs points like in RUST-REFERENCE.md. Already applied.
def ed(p,*rs):
 s=open(p,encoding='utf8',newline='').read();crlf='\r\n' in s;s=s.replace('\r\n','\n')
 for a,b in rs:assert s.count(a)==1,(p,s.count(a),a);s=s.replace(a,b)
 open(p,'w',encoding='utf8',newline='').write(s.replace('\n','\r\n') if crlf else s)
ed('outputs/source/main.gd',
('var carton_cost = {} #','''var begun = false # the basket, shaker or scoop of this step was picked up, so its first hint is settled
var slips = {} # what letting go halfway costs, each charged once when the step is finished
var carton_cost = {} #'''),
('''	state = next
	if next in ["packed"''','''	begun = false
	slips.clear()
	state = next
	if next in ["packed"'''),
('''	if hinted:
		fault(hint_cost.get(state,0))
	hinted = false
	points += n
''','''	if hinted:
		if not begun:
			fault(hint_cost.get(state,0))
		elif state=="mix":
			slips["work"] = 5
	hinted = false
	for cost in slips.values():
		fault(cost)
	slips.clear()
	points += n
'''),
('''	queue_redraw()

func move_pointer(p):''','''	if state in ["drain","salt","mix"] and grab>=5 and not begun:
		if hinted:
			slips["first"] = hint_cost[state]
		hinted = false
		quiet = 0.0
		begun = true
	queue_redraw()

func move_pointer(p):'''),
('''		"drain":
			drain_time = 0
''','''		"drain":
			if drag==5:
				slips["work"] = 4
			drain_time = 0
'''),
('''			if next!="":
				earn({"tray"''','''			if next=="":
				if state=="salt" and drag==6 and not (p.x<248 and p.y>558):
					slips["work"] = 6 # let go on the way to the fries
				if state=="mix" and drag==7 and p.x<220 and p.y>545:
					slips["work"] = 5
				if state=="bag" and drag==8 and last_x!=0:
					carton_cost["slow"] = 5 # a half filled carton costs the same as a slow one
			if next!="":
				earn({"tray"'''),
('''	assert(state=="transfer" and faults==2)
	go("salt")
	drag_test(Vector2(415,725),Vector2(120,560))
	assert(state=="salt" and faults==2)
''','''	assert(state=="transfer" and faults==2)
	# Letting go while draining costs 4 once, on top of a hint before the basket was lifted.
	for early in 2:
		go("drain")
		faults = 0
		if early:
			_process(5.1)
		for i in 2:
			press(Vector2(405,640))
			move_pointer(Vector2(404,546))
			_process(1.0)
			release(Vector2(404,546))
		_process(6.0)
		press(Vector2(405,640))
		move_pointer(Vector2(404,546))
		_process(5.1)
		assert(state=="transfer" and faults==4+early)
	# The shaker: 6 when dropped on the way, free over the fries.
	for drop in [Vector2(300,640),Vector2(120,640)]:
		go("salt")
		faults = 0
		drag_test(Vector2(415,725),drop)
		assert(state=="salt" and faults==0)
		press(Vector2(415,728))
		for i in 3:
			move_pointer(Vector2(84+i*52,618))
			move_pointer(Vector2(106+i*52,673))
		release(Vector2(219,676))
		assert(state=="mix" and faults==(6 if drop.x==300 else 0))
	# The scoop: 5 when let go in the fries, free before them.
	for drop in [Vector2(150,640),Vector2(260,700)]:
		go("mix")
		faults = 0
		drag_test(Vector2(227,722),drop)
		assert(state=="mix")
		press(Vector2(227,722))
		for i in 4:
			move_pointer(Vector2(150,606))
			move_pointer(Vector2(150,680))
		release(Vector2(150,610))
		assert(state=="bag" and faults==(5 if drop.x==150 else 0))
	# A half filled carton costs 5 once, however often it is let go.
	go("freezer")
	go("bag")
	for i in 3:
		for n in 2:
			shake_carton(4)
			release(Vector2(160,630))
		shake_carton(10)
		release(Vector2(388,632))
	assert(state=="finish" and faults==5)
'''))
ed('outputs/source/hash.gd',
('var hinted = false\n','var hinted = false\nvar begun = false # the basket was lifted to drain, so its first hint is settled\nvar slip = 0 # letting go while draining costs 4 once\n'),
('	drained = 0.0\n	gripped = false\n\n','	drained = 0.0\n	gripped = false\n	begun = false\n	slip = 0\n\n'),
('''		if hinted:
			g.fault(s.get("cost",0))
		hinted = false
''','''		if hinted:
			g.fault(s.get("cost",0))
		hinted = false
	g.fault(slip)
'''),
('''	held = now().has("hit") and now().hit.has_point(p)
''','''	held = now().has("hit") and now().hit.has_point(p)
	if held and now().kind=="drain":
		begun = true
'''),
('''		if quiet>g.HINT_AFTER:
			hinted = true
	var s''','''		if quiet>g.HINT_AFTER and not begun:
			hinted = true
	var s'''),
('''		"drain":
			drained = 0.0
''','''		"drain":
			if had:
				slip = 4
			drained = 0.0
'''))
ed('outputs/source/main.gd',
('''	assert(points==25 and browns.now().kind=="drain")
''','''	assert(points==25 and faults==0 and browns.now().kind=="drain")
'''),
('''	assert(points==35 and browns.now().kind=="slide")
''','''	assert(points==35 and faults==4 and browns.now().kind=="slide")
	faults = 0 # the rest of this run is played without mistakes
'''))
