extends SceneTree
# Plays the Apple Pies, takes a picture of every step and lists text problems. Started by look.sh in parts:
# a (the baked pie), b (the fried pie), c (the lunch shift), t (no pictures: how long the tests take).
var g; var out; var n = 0; var part = "a"
func _initialize():
	var args = OS.get_cmdline_user_args()
	out = args[0]
	part = args[1]
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.testing = true
	g.set_process(false)
	g.records = ConfigFile.new()
	g.crew.ensure()
	g.set_language("en")
	g.activity = "pies"
	seed(5)
	var p = g.kitchens.pies
	if part=="a": await baked(p)
	elif part=="b": await fried(p)
	elif part=="c": await shift(p)
	else:
		var from = Time.get_ticks_msec()
		print("RESULT DONE ",p.test())
		print("DONE tests of pies: %.1f s" % ((Time.get_ticks_msec()-from)/1000.0))
	for q in g.problems: print("PROBLEM ",q)
	print("DONE")
	quit()
func snap(title):
	g.queue_redraw()
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png("%s/%s_%02d_%s.png" % [out,part,n,title]); n += 1
func up(p): g.release(p.px(p.pos))
func baked(p):
	g.go("modern"); g.modern.sheet = 2; await snap("menu")
	g.go("pies"); p.wait(0.4)
	for i in 3: await snap("card"); p.wait(0.4); g.tap(423,667)
	p.wait(0.5); await snap("ask"); g.tap(256,600); p.wait(0.4); await snap("lay")
	p.way_([p.CRATE,Vector2(140,80)],false); await snap("laying"); up(p)
	p.way_([p.CRATE,p.SHEET+p.corner(0)]); await snap("gap")
	p.make("go"); await snap("go"); p.make("in"); await snap("in"); p.way_([p.START-Vector2(0,14),Vector2(132,140)],false); await snap("pushing"); up(p)
	p.make("key"); await snap("key"); p.make("fast"); await snap("fast"); p.make("clock"); p.wait(1.6); await snap("clock"); p.make("alarm"); await snap("alarm"); p.make("out"); await snap("out")
	p.way_([p.INSIDE-Vector2(0,14),Vector2(200,140)],false); await snap("pulling"); up(p); p.make("fold"); await snap("fold"); p.tap_(p.cart(0)); p.tap_(p.cart(1)); await snap("folding"); p.make("cool"); await snap("cool")
	p.make("box"); await snap("box"); p.way_([p.WIRE+p.corner(0),Vector2(150,70)],false); await snap("boxing"); up(p); p.wait(0.12); await snap("hop"); p.make("stamp"); await snap("stamp"); p.tap_(p.label(0)); await snap("wrong_time"); p.tap_(p.label(1)); p.wait(0.3); await snap("stamped")
	p.make("away"); await snap("away"); p.make("stock"); await snap("stock"); p.way_([p.NEWS,Vector2(160,130)],false); await snap("stocking"); up(p); p.make("old"); await snap("old"); p.way_([p.shelf(0),Vector2(40,120)],false); await snap("binning"); up(p)
	p.make("take"); await snap("take"); p.tap_(p.shelf(3)); await snap("take_wrong"); p.tap_(p.shelf(1)); p.wait(0.4); await snap("taken"); p.make("serve"); await snap("serve"); p.make(); p.wait(1.6); await snap("thanks")
func fried(p):
	var high = Vector2(0,40)
	g.go("pies"); g.age = 1; p.n = 1; p.orders[1].many = 3; p.phase = "ask"; p.time = 1; await snap("ask"); p.advance(); p.wait(0.5); await snap("fill"); p.wait(5.2); await snap("fill_help")
	p.way_([p.BOX,Vector2(110,90)],false); await snap("filling"); up(p); p.way_([p.BOX,p.BASKET-high]); p.way_([p.BASKET-high,Vector2(12,80)]); await snap("too_few")
	while p.full<3: p.way_([p.BOX,p.BASKET-high])
	await snap("full"); p.make("lower"); await snap("lower"); p.way_([p.COMING-high,Vector2(180,78)],false); await snap("lowering"); up(p); p.make("switch"); await snap("switch"); p.tap_(p.SWITCH[0]); await snap("wrong_vat")
	p.make("fast"); await snap("fast"); p.make("clock"); p.wait(1); await snap("clock"); p.make("ring"); await snap("ring"); p.make("lift"); await snap("lift"); p.way_([p.VAT-Vector2(0,6),p.VAT-Vector2(0,24)],false); p.wait(1.4); await snap("draining"); p.wait(3.8); up(p); await snap("back")
	p.make("fold"); await snap("sleeves"); p.make("box"); await snap("box"); p.make("away"); await snap("away"); p.make("serve"); await snap("serve"); p.make(); p.wait(1.8); await snap("thanks")
	p.start_at(1,"serve",2); await snap("serve_two")
	for t in p.TELL.values()+p.BRIEF+p.DUTY.values()+p.OOPS+p.TALK+p.ASKS.values(): # every remark, only measured
		g.message(t); g.queue_redraw(); await process_frame
func shift(p):
	g.go("pies"); g.age = 1; p.n = 2; p.phase = "ask"; p.time = 1; await snap("ask"); p.advance(); p.wait(0.3)
	for i in 4: await snap("brief"); p.tap_(Vector2(120,100)); p.wait(0.1)
	await snap("open"); p.tap_(Vector2(30,20)); p.wait(1); await snap("baking"); p.wait(3.2); await snap("ringing"); p.tap_(Vector2(107,48)); p.tap_(Vector2(30,58)); p.wait(1.2); await snap("cooling")
	p.wait(2.4); await snap("cooled"); p.tap_(p.spot(0)); p.wait(0.12); await snap("cartons"); p.wait(0.5); await snap("past_time"); p.tap_(p.slot(0)); p.wait(0.2); await snap("refused"); p.way_([p.slot(0),Vector2(205,105)],false); await snap("to_bin"); g.move_pointer(p.px(p.TRASH)); up(p)
	p.wait(1.8); p.act("give"); p.wait(0.12); await snap("served"); p.work_shift(750); await snap("noon"); p.tap_(Vector2(30,20)); p.wait(9); await snap("smoke"); p.wait(3); await snap("burnt"); p.work_shift(868); await snap("before_team"); p.work_shift(871); p.wait(0.8); await snap("team")
	p.make("serve"); await snap("serve"); p.make(); p.wait(1.8); await snap("thanks")
	p.start_at(2,"shift"); p.wait(27); await snap("idle"); p.wait(4); await snap("lost"); p.wait(49); await snap("late")
	g.go("finish"); g.go("done"); p.wait(0.8); await snap("done")
