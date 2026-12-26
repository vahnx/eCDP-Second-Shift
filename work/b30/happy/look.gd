extends SceneTree
# Plays Happy Meal, takes a picture of every step and lists text problems.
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
	g.set_language(code)
	await tour()
	for p in g.problems: print("PROBLEM ",p)
	print("DONE")
	quit()
func snap(title):
	g.queue_redraw()
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png("%s/%s_%02d_%s.png" % [out,code,n,title]); n += 1
func up(): g.release(g.kitchens.happy.pos*2+Vector2(0,384))
func tour():
	var p = g.kitchens.happy
	g.go("modern"); g.modern.sheet = 1; await snap("menu")
	g.activity = "happy"
	g.go("happy"); p.wait(0.4)
	p.orders = [{"main":"burger","side":"apple","drink":"milk","toy":1,"ask":0},{"main":"nuggets","side":"yogurt","drink":"juice","toy":3,"ask":1},{"main":"cheese","side":"apple","drink":"water","toy":0,"ask":2}]
	for i in 2: await snap("card"); p.wait(0.4); g.tap(423,667)
	p.wait(0.5); await snap("ask"); g.tap(256,600); p.wait(0.4); await snap("flat")
	p.way_([p.STACK,Vector2(90,130)],false); await snap("flat_held"); up(); p.make("open"); await snap("open")
	for x in [120,108,95]: p.way_([p.FOLD+Vector2(130,90),p.FOLD+Vector2(x,90)],false); await snap("opening"); up()
	p.make("bottom"); await snap("bottom")
	p.way_([p.MAT,p.MAT],false); p.wait(0.4); await snap("pressing"); p.wait(0.5); await snap("flat_bottom"); up(); p.wait(1)
	await snap("pack")
	for k in p.needs():
		p.way_([p.HOME[k],Vector2(128,90)],false) if k!="burger" else p.way_([p.HOME[k],Vector2(90,50)],false)
		await snap("carry_"+k); up()
		if not k in p.inside: p.put(k)
		await snap("in_"+k)
	await snap("handles"); p.make("sides"); await snap("sides")
	p.way_([p.PACK+Vector2(0,48),p.PACK+Vector2(20,54)]); await snap("one_side"); p.make("go"); await snap("shut")
	p.way_([p.PACK+Vector2(46,56),p.PACK+Vector2(90,56)],false); await snap("go_held"); up(); p.make("drink"); await snap("drink")
	p.way_([p.drink_at("milk"),Vector2(100,120)],false); await snap("drink_held"); up(); p.make("out"); await snap("out")
	p.make("serve"); await snap("serve"); p.make(); p.wait(0.3); await snap("here"); p.wait(1.5); await snap("thanks")
	p.wait(0.5); g.tap(256,600); p.wait(0.5); await snap("ask2"); g.tap(256,600); p.wait(0.4); p.make("pack"); await snap("pack2")
	p.put("fries"); await snap("fries_first")
	for k in p.needs().slice(0,4): p.put(k)
	await snap("four"); p.put("toy3"); await snap("five"); p.make(); p.wait(2); g.tap(256,600)
	p.wait(0.5); await snap("ask3"); g.tap(256,600); p.wait(0.4); p.make("pack"); p.put("toy1"); await snap("slip_toy"); g.ttl = 0; p.wait(6); await snap("help")
	p.make("serve"); await snap("serve3"); p.make(); p.wait(2); await snap("thanks3"); g.tap(256,600); p.wait(1); await snap("finish")
