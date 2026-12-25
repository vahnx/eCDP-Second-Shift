extends SceneTree
# Draws every screen in every language, saves work/b16/shots/<language>_<nn>_<name>.png and lists text problems.
# Run: godot --path outputs/source --script <full path>/work/b16/shots.gd -- <full path>/work/b16/shots [language] [menus]
var g
var out
var n = 0
var checked = 0
func _initialize():
	out = OS.get_cmdline_user_args()[0]
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.testing = true
	g.set_process(false)
	g.records = ConfigFile.new()
	g.records.set_value("fries","runs",12)
	g.records.set_value("fries","best",100)
	var only = OS.get_cmdline_user_args()[1] if OS.get_cmdline_user_args().size()>1 and OS.get_cmdline_user_args()[1]!="menus" else ""
	for code in g.languages:
		if only!="" and code!=only: continue
		g.set_language(code)
		n = 0
		await tour()
	for p in g.problems: print("PROBLEM ",p)
	print("DONE ",checked," screens, ",g.problems.size()," problems")
	quit()
func snap(title,age=0.5):
	g.age = age
	g.quiet = age
	g.queue_redraw()
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png("%s/%s_%02d_%s.png" % [out,g.lang,n,title])
	n += 1
	checked += 1
func tour():
	for s in ["home","langs","main","exercise","study"]:
		g.go(s)
		g.selected = false
		await snap(s)
		if s!="home":
			g.selected = true
			await snap(s+"_sel")
	if OS.get_cmdline_user_args().has("menus"): return # just the menus
	g.activity = "hash"
	await snap("study_hash")
	g.activity = "lot"
	await snap("study_lot")
	g.activity = "sau"
	await snap("study_sau")
	for k in ["ten","four","teri","bacon","fish","cheese","big","mcteri","filet","qp","dq","emc","counter","drive"]:
		g.activity = k
		await snap("study_"+k)
	g.activity = "muf"
	for i in 17:
		g.study_top = i
		await snap("study_top%02d" % i)
	g.study_top = 0
	g.selected = false
	for a in ["fries","hash","lot","egg","muf","sau","ten","four","teri","bacon","fish","cheese","big","mcteri","filet","qp","dq","emc","counter","drive"]:
		g.activity = a
		g.go("review")
		for i in g.reviews[a].size():
			g.page = i
			await snap("card_%s%d" % [a,i])
	g.page = 0
	g.activity = "fries"
	for s in ["freezer","fill","rack","slide","vat","lower","fast","clock","shake","lift","resume","finish_clock","alarm","drain","transfer","tray","tip","dump","returning","hang","right","salt","mix","bag","filled"]:
		g.go(s)
		await snap(s)
		if g.hints.has(s): await snap(s+"_hint",5.5)
	for s in [["lift",5],["drain",5],["salt",6],["mix",7],["bag",8]]:
		g.go(s[0])
		g.grab = s[1]
		g.held = true
		g.pos = Vector2(200,560)
		g.origin = Vector2(200,640)
		await snap(s[0]+"_held")
	g.go("tray")
	await snap("slide_transition",0.1)
	g.go("finish")
	await snap("finish",1.0)
	for score in [100,60]:
		g.points = score
		g.faults = 0
		g.state = "done"
		await snap("score%d" % score,1.0)
	g.activity = "hash"
	g.go("hash")
	for i in g.browns.steps.size():
		g.browns.step = i
		g.browns.begin()
		g.browns.time = 5.5
		g.browns.quiet = 5.5
		await snap("hash%02d" % i)
	g.browns.step = 8
	g.browns.begin()
	g.browns.held = true
	g.browns.origin = Vector2(400,640)
	g.browns.pos = Vector2(400,550)
	await snap("hash_drain")
	g.go("finish")
	await snap("finish_hash",1.0)
	g.activity = "egg"
	g.go("egg")
	for i in g.eggs.steps.size():
		g.eggs.step = i
		g.eggs.rest = null
		g.eggs.begin()
		g.eggs.time = 5.5
		g.eggs.quiet = 5.5
		await snap("egg%02d" % i)
		var s = g.eggs.now()
		if s.kind!="tap":
			g.eggs.quiet = 0
			g.eggs.held = true
			g.eggs.pos = Vector2(400,560)
			g.eggs.swept = 40 if s.kind=="turn" else 0
			await snap("egg%02d_held" % i)
			g.eggs.held = false
		if s.has("play"):
			for f in [0.1,0.5,0.8]:
				g.eggs.playing = f*s.play
				await snap("egg%02d_play%d" % [i,f*10])
			g.eggs.playing = -1.0
	g.go("finish")
	await snap("finish_egg",1.0)
	g.activity = "muf"
	g.go("muf")
	for i in g.muffins.steps.size():
		var m = g.muffins
		m.step = i
		m.rest = null
		m.held = false
		m.begin()
		m.time = 5.5
		m.quiet = 5.5
		await snap("muf%02d" % i)
		var s = m.now()
		if s.kind!="tap":
			m.quiet = 0
			m.held = true
			m.pos = Vector2(320,560)
			m.travel = s.get("dist",0)*0.6
			await snap("muf%02d_held" % i)
			m.held = false
			m.travel = 0.0
		if s.has("play"):
			for f in [0.1,0.4,0.6,0.8]:
				m.playing = f*s.play
				await snap("muf%02d_play%d" % [i,f*10])
			m.playing = -1.0
	g.go("finish")
	await snap("finish_muf",1.0)
	for kind in ["sau","ten","four","teri"]:
		g.activity = kind
		g.go(kind)
		for i in g.kitchens[kind].steps.size():
			var m = g.kitchens[kind]
			m.step = i
			m.held = false
			m.pos = Vector2.ZERO
			m.begin()
			if m.now().has("slide"):
				m.time = 0.1
				await snap(kind+("%02d_slide" % i))
			m.time = 5.5
			await snap(kind+("%02d_plain" % i))
			m.quiet = 5.5
			await snap(kind+("%02d" % i))
			var s = m.now()
			m.quiet = 0
			if s.has("from") and s.kind!="take":
				m.held = true
				m.start_pos = s.from
				for f in ([0.25,0.5,0.8] if s.has("tray") else [0.5]):
					m.pos = s.from.lerp(s.area.get_center() if s.has("area") else s.from-Vector2(0,50),f)
					await snap(kind+("%02d_held%d" % [i,f*10]))
				m.held = false
			if s.has("play"):
				for f in [0.1,0.5,0.9]:
					m.playing = f*s.play
					await snap(kind+("%02d_play%d" % [i,f*10]))
				m.playing = -1.0
		g.go("finish")
		await snap("finish_"+kind,1.0)
	for kind in ["bacon","fish","cheese","big","mcteri","filet","qp","dq","emc"]:
		await table(kind)
	for kind in ["counter","drive"]:
		await service(kind)
	g.activity = "lot"
	g.go("lot")
	await snap("lot_first")
	for a in g.lots.areas:
		g.lots.area = a
		g.lots.fresh = false
		g.lots.done = {"lobby":[],"wc":[],"out":[]}
		g.lots.hinted = true
		await snap("lot_"+a)
		g.lots.hinted = false
		for i in 6:
			g.lots.spot = i
			g.lots.clock = 0.3
			if i==0: await snap("lot_%s_ring" % a)
			g.lots.clock = 2.0
			await snap("lot_%s%d" % [a,i])
		g.lots.spot = -1
		g.lots.done[a] = [0,1,2,3,4,5]
		await snap("lot_%s_done" % a)
	g.lots.leaving = 1.0
	await snap("lot_leaving")
	g.lots.leaving = -1.0
	g.lots.done = {"lobby":[0,1,2,3,4,5],"wc":[0,1,2,3,4,5],"out":[0,1,2,3,4,5]}
	g.go("finish")
	await snap("finish_lot",1.0)
	g.go("guide")
	for i in g.lots.book.size():
		g.lots.leaf = i
		g.lots.tip = -1
		await snap("guide%d" % i)
		for j in g.lots.book[i][2].size():
			g.lots.tip = j
			await snap("guide%d_%d" % [i,j])
	for m in [["main","Choose eCDP Exercise"],["exercise","Choose Self Study or Self Check"],["study","Choose a training area"],["study","Could not save practice history"]]:
		g.go(m[0])
		g.message(m[1])
		await snap("message")
	g.ttl = 0
	for i in 10:
		g.question = i
		g.order = [1,2,3,4]
		g.go("quiz")
		g.picked = 1
		await snap("quiz%d" % i)
	g.go("result")
	await snap("result")
	for i in 3:
		g.ticket = [i%3,i,4+i%2]
		g.packed = [i,3,4+i%2]
		g.go("modern")
		await snap("modern%d" % i)
	g.go("packed")
	await snap("packed")
	g.go("sound")
	for i in 2:
		g.bank = i
		g.kind = i
		g.loop = i==1
		g.playing = i==1
		await snap("sound%d" % i)
	g.playing = false
	g.go("history")
	await snap("history")

func table(kind):
	# Any activity that runs from act.gd: every step at rest, with its hint, in the hand and during its animation.
	g.activity = kind
	g.go(kind)
	var m = g.kitchens[kind]
	for i in m.steps.size():
		m.step = i
		m.held = false
		m.pos = Vector2.ZERO
		m.begin()
		var s = m.now()
		var name = kind+("%02d" % i)
		if s.has("enter"):
			m.time = 0.1
			await snap(name+"_enter")
		m.time = 5.5 if s.kind!="count" else 1.5
		if s.kind=="clock": m.time = 1.0
		await snap(name+"_plain")
		m.quiet = 5.5
		await snap(name)
		if s.has("from") and s.has("area"):
			m.quiet = 0
			m.held = true
			m.kept = 2.0
			for f in [0.3,0.8]:
				m.shift = Vector2.ZERO
				m.grip(m.item.lerp(s.area.get_center().clamp(Vector2(10,400),Vector2(500,750)),f) if s.kind!="hold" else s.area.get_center())
				await snap(name+"_held%d" % [f*10])
			m.quiet = 5.5
			m.held = false
			await snap(name+"_dropped")
		if s.has("play"):
			m.moved = true
			for f in [0.1,0.5,0.9]:
				m.playing = f*s.play
				await snap(name+"_play%d" % [f*10])
			m.playing = -1.0
	g.go("finish")
	await snap("finish_"+kind,1.0)

func service(kind):
	# Every line, question and moment. Questions show the right card with the next two, so all eleven turn up.
	g.activity = kind
	g.go(kind)
	var m = g.kitchens[kind]
	for i in m.visits[kind].scenes.size():
		m.scene = i
		m.customer = ["a","b"][(i/2)%2] if kind=="counter" else "a"
		m.fade = 0
		m.enter()
		m.left = 90-i*13
		for j in range(1,m.visits[kind].scenes[i].size()):
			m.step = j
			m.begin()
			var name = kind+("%d_%02d" % [i,j])
			if m.now() is int:
				m.cards = [m.now(),(m.now()+3)%11,(m.now()+7)%11]
				m.frame = 40
				await snap(name+"_ask")
				if j==1 or i>0:
					m.ring = 10
					await snap(name+"_right")
					m.ring = -1
			elif m.now() is String:
				for e in m.events[m.now()][1]:
					m.shot = e[1]
					await snap(name+"_%03d" % e[0])
			else:
				await snap(name)
	m.customer = "b"
	m.fade = 28
	await snap(kind+"_fade")
	m.fade = 0
	m.scene = 0 if kind=="counter" else 4
	m.step = 1
	m.shot = ""
	await snap(kind+"_plain")
	g.go("finish")
	await snap("finish_"+kind,1.0)
