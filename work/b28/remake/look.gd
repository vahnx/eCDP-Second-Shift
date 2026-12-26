extends SceneTree
# Plays the Modern activities, takes pictures of every step and lists text problems.
# godot --path outputs/source --script <full path>/look.gd -- <output folder> [language ...]
var g; var out; var n = 0; var code = "en"
func _initialize():
	var args = OS.get_cmdline_user_args()
	out = args[0]
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.testing = true
	g.set_process(false)
	g.records = ConfigFile.new()
	g.crew.ensure()
	for c in (args.slice(1) if args.size()>1 else ["en"]):
		code = c
		n = 0
		g.set_language(c)
		await tour()
	for p in g.problems: print("PROBLEM ",p)
	print("DONE")
	quit()
func snap(title):
	g.queue_redraw()
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png("%s/%s_%02d_%s.png" % [out,code,n,title]); n += 1
func wait(s):
	for i in ceili(s*60): g._process(1/60.0)
func at(p): return p*2+Vector2(0,384)
func to(p,q,lift=true):
	g.press(at(p))
	for i in 8: g.move_pointer(at(p.lerp(q,(i+1)/8.0)))
	if lift: g.release(at(q))
func tour():
	g.records.set_value("shaker","best",96)
	g.go("modern"); await snap("menu")
	g.press(Vector2(256,430)); await snap("menu_on"); g.release(Vector2(0,0))
	for classic in [true,false]:
		g.activity = "flurry"
		g.records.set_value("settings","classic_spoon",classic)
		var f = g.kitchens.flurry
		g.go("flurry"); wait(0.4)
		for i in 3:
			if classic or i==2: await snap("card%d" % i)
			wait(0.4); g.tap(423,667)
		if not classic: f.n = 1; f.orders[1] = {"kind":"candy","size":0,"broken":0}
		wait(0.5); await snap("ask"); g.tap(256,600); wait(0.4); await snap("cup")
		to(Vector2(26,152),Vector2(70,120),false); await snap("cup_held")
		if not classic: g.move_pointer(at(Vector2(52,94))); await snap("cleaning"); g.release(at(Vector2(52,94))); wait(2); to(Vector2(26,152),Vector2(70,120),false)
		g.move_pointer(at(Vector2(f.HEAD[0 if classic else 1],94))); g.release(at(Vector2(52,94)))
		g.press(at(Vector2(f.HEAD[f.head],50))); wait(1.0); await snap("fill"); wait(1.1); await snap("full"); g.release(at(Vector2(f.HEAD[f.head],50)))
		to(f.cup-Vector2(0,10),Vector2(240,100)); wait(0.12); await snap("slide"); wait(0.3); await snap("tops")
		for i in f.need():
			g.tap(f.WELLS[f.now().kind].x*2,f.WELLS[f.now().kind].y*2+384); wait(0.3); await snap("shot"); wait(0.4)
		var q = f.CONES[f.right_syrup()]; g.tap(q.x*2,q.y*2+384); wait(0.6); await snap("syrup"); wait(0.6); await snap("sauced")
		to(f.cup-Vector2(0,10),Vector2(15,140)); wait(0.4)
		to(f.cup-Vector2(0,10),f.MIXER-Vector2(0,10)); wait(0.1); await snap("spoon")
		to(Vector2(234,80),Vector2(210,80),false); await snap("spoon_held"); g.move_pointer(at(Vector2(182,60))); g.release(at(Vector2(182,60)))
		g.press(Vector2(360,570))
		for i in 60:
			g.move_pointer(Vector2(360,540 if i%2 else 570)); wait(0.15)
			if i in [2,20]: await snap("blend")
			if f.step!="blend": break
		g.release(Vector2(360,570)); await snap("mixed")
		if not classic: to(Vector2(234,80),Vector2(180,90)); await snap("wood")
		to(f.cup-Vector2(0,10),Vector2(240,100)); wait(0.5); await snap("counter")
		to(f.cup-Vector2(0,10),f.TRAY-Vector2(0,10)); wait(0.3); await snap("here"); wait(1.4); await snap("thanks")
	g.activity = "shaker"
	var s = g.kitchens.shaker
	g.go("shaker"); wait(0.4)
	for i in 2: await snap("card"); wait(0.4); g.tap(423,667)
	wait(0.5); await snap("ask"); g.tap(256,600); wait(0.4); await snap("fries")
	to(s.SLOT[0],Vector2(130,100),false); wait(0.05); await snap("fries_held"); g.move_pointer(at(Vector2(74,100)))
	for i in 3: wait(0.35); await snap("tip")
	wait(0.5); g.release(at(Vector2(74,100))); await snap("pack")
	to(s.PACK[s.right_pack()]-Vector2(0,15),Vector2(120,140),false); await snap("pack_held"); g.move_pointer(at(Vector2(74,100))); g.release(at(Vector2(74,100))); wait(0.3); await snap("tear")
	to(Vector2(48,40),Vector2(96,42)); wait(0.7); await snap("season"); wait(0.9); await snap("fold")
	to(Vector2(72,90),Vector2(72,125)); await snap("shake")
	g.press(at(Vector2(72,140)))
	for i in 11: g.move_pointer(at(Vector2(94 if i%2==0 else 54,140))); if i==5: await snap("shaking")
	g.release(at(Vector2(72,140))); await snap("shaken")
	to(Vector2(72,140),Vector2(240,140)); wait(0.4); await snap("counter")
	to(Vector2(196,140),Vector2(74,104)); wait(1.6); await snap("thanks")
	s.n = 2; s.phase = "work"; s.begin(); wait(5.2); await snap("third_help")
	g.go("finish"); wait(0.6); await snap("finish"); g.go("done"); wait(0.8); await snap("done")
	# every other hint and remark, only measured
	for k in [["flurry",f_all()],["shaker",s.TELL.values()+s.OOPS]]:
		var m = g.kitchens[k[0]]
		g.activity = k[0]; g.go(k[0]); m.phase = "ask"; m.advance(); m.slide = 0
		for w in k[1]:
			g.message(w); g.queue_redraw(); await process_frame
		g.ttl = 0
		if k[0]=="flurry":
			for flavour in m.FLAVOURS:
				for size in 2:
					m.orders[0] = {"kind":flavour,"size":size,"broken":-1}; g.queue_redraw(); await process_frame
			m.clean = false; m.phase = "thanks"; m.time = 2; g.queue_redraw(); await process_frame
		else:
			for p in m.PACKS:
				m.orders[0] = {"kind":p}; g.queue_redraw(); await process_frame
func f_all():
	var f = g.kitchens.flurry
	return f.TELL.values()+f.OOPS
