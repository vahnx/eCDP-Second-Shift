extends SceneTree
# Plays Li'L Donuts, takes a picture of every step and lists text problems. Started by look.sh in two halves: a (the first order), b (the rest).
var g; var out; var n = 0; var part = "a"
func _initialize():
	out = OS.get_cmdline_user_args()[0]
	part = OS.get_cmdline_user_args()[1]
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.testing = true
	g.set_process(false)
	g.records = ConfigFile.new()
	g.crew.ensure()
	g.set_language("en")
	await tour()
	for p in g.problems: print("PROBLEM ",p)
	print("DONE")
	quit()
func snap(title):
	g.queue_redraw()
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png("%s/%s_%02d_%s.png" % [out,part,n,title]); n += 1
func tour():
	var p = g.kitchens.donuts
	g.go("modern"); g.modern.sheet = 2; await snap("menu")
	g.activity = "donuts"; g.go("donuts"); p.wait(0.4)
	p.orders = [p.orders[0],{"made":["maple","sprinkle","boston"],"packs":[["boston","maple","sprinkle","glazed","glazed","fritter"]],"ask":1},{"made":["jelly","maple","sprinkle"],"packs":[["jelly","fritter"],["maple"]],"ask":2}]
	if part=="b": await rest(p); return
	for i in 2: await snap("card"); p.wait(0.4); g.tap(423,667)
	p.wait(0.5); await snap("ask"); g.tap(256,600); p.wait(0.4); await snap("base")
	p.way_([Vector2(66,54),Vector2(90,110)],false); await snap("base_held"); p.up(); p.make("fill"); await snap("fill")
	for s in [0.3,0.6,0.8]:
		p.way_([p.SPOTS[0],p.tank(0)],false); p.wait(s); await snap("filling")
		if s<0.8: p.up()
	p.up(); p.wait(0.3); await snap("filled_one"); p.make("ice"); await snap("ice")
	p.way_([p.SPOTS[0],p.bowl(0)],false); p.wait(0.2); await snap("dip"); p.up(); p.do(0); p.wait(0.3)
	p.way_([p.SPOTS[1]]+p.rub_().slice(0,3),false); await snap("sugar"); p.up(); p.wait(0.3); await snap("half_sugar"); p.do(1); p.wait(0.3)
	p.way_([p.SPOTS[2],p.bowl(2)],false); p.wait(0.2); await snap("dip_pink"); p.up(); p.make("top"); await snap("top")
	p.way_([p.BOTTLES.choc-Vector2(0,24)]+p.zigzag(0).slice(0,4),false); await snap("drizzle"); p.up(); p.do(0); p.wait(0.3)
	p.way_([p.SPOTS[2],p.DISH],false); p.wait(0.1); await snap("sprinkles"); p.wait(0.4); p.up()
	p.wait(0.6); await snap("case"); p.way_([p.SPOTS[0],Vector2(90,90)],false); await snap("case_held"); p.up(); p.make("bag"); await snap("bag")
	p.way_([p.PILES[1]-Vector2(0,22),Vector2(200,150)],false); await snap("bag_held"); p.up(); p.make("pack"); await snap("pack")
	p.way_([p.section("boston"),Vector2(80,95)],false); await snap("tongs"); p.up(); p.put("boston"); p.wait(0.2); await snap("hop"); p.make("close"); await snap("close"); p.make("out"); await snap("out")
	p.make("serve"); await snap("serve"); p.make(); p.wait(0.3); await snap("here"); p.wait(1.5); await snap("thanks")
func rest(p):
	p.n = 1; p.phase = "ask"; p.time = 0; p.wait(0.5); await snap("ask2"); g.tap(256,600); p.wait(0.4); await snap("base2"); p.make("top"); await snap("top2"); p.make("case"); await snap("case2")
	p.make("pack"); await snap("pack2"); for k in ["boston","maple","glazed","sprinkle"]: p.put(k); p.wait(0.5)
	await snap("four"); p.make("close"); await snap("six"); p.make(); p.wait(2); g.tap(256,600)
	p.wait(0.5); await snap("ask3"); g.tap(256,600); p.wait(0.4); p.make("fill"); p.wait(6); await snap("help"); p.make("bag"); await snap("bag3"); p.make("close"); p.act_(); p.wait(0.6); await snap("second"); p.make("pack"); await snap("pack3")
	p.act_(); p.wait(0.2); await snap("single"); p.wait(0.5); await snap("single_in"); p.make("out"); await snap("out3"); p.make("serve"); await snap("serve3"); p.make(); p.wait(2); await snap("thanks3"); g.tap(256,600); p.wait(1); await snap("finish")
	for t in p.FILLING.values()+p.ICING.values()+p.TOPPING.values()+p.TELL.values()+p.OOPS+p.ASKS: # every remark, only measured
		p.start_at(p.orders[1],"base"); g.message(t); g.queue_redraw(); await process_frame
