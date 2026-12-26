extends SceneTree
# Plays Personal Pizza, takes a picture of every step and lists text problems.
# godot --path outputs/source --script <full path>/look.gd -- <output folder> [language]
var g; var out; var n = 0; var code = "en"
func _initialize():
	var args = OS.get_cmdline_user_args()
	out = args[0]
	if args.size()>1: code = args[1]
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
func tour():
	var p = g.kitchens.pizza
	g.go("modern"); await snap("menu")
	g.press(Vector2(256,p.g.modern.row(2).get_center().y)); await snap("menu_on"); g.release(Vector2(0,0))
	g.activity = "pizza"
	g.go("pizza"); p.wait(0.4)
	for i in 2: await snap("card"); p.wait(0.4); g.tap(423,667)
	p.wait(0.5); await snap("ask"); g.tap(256,600); p.wait(0.4); await snap("crust")
	p.way_([p.STACK,Vector2(95,120)],false); await snap("crust_held"); g.release(p.px(Vector2(95,120))); p.make("sauce")
	await snap("sauce"); p.way_(p.spiral(p.POT).slice(0,42),false); await snap("saucing")
	for q in p.spiral(p.POT).slice(42):
		if p.step=="sauce": g.move_pointer(p.px(q))
	g.release(p.px(p.PAN)); await snap("sauced")
	p.way_(p.rows(p.tub(0)).slice(0,6),false); await snap("cheesing"); g.release(p.px(p.PAN)); await snap("cover_all"); p.make("tops"); await snap("tops")
	var w = p.waiting()
	p.way_([p.tub(1),p.PAN+w[0][1],p.PAN+w[1][1],p.PAN+w[2][1]+Vector2(12,0)],false); await snap("topping"); g.release(p.px(p.PAN))
	p.make("in"); await snap("in"); p.way_([p.PAN,Vector2(245,114)]); p.wait(0.12); await snap("slide"); p.wait(0.4); await snap("load")
	p.way_([p.place,Vector2(90,p.BELT)]); p.wait(0.4); await snap("entering"); p.wait(0.8); await snap("timer")
	p.make("fast"); await snap("fast"); p.make("clock"); p.wait(3); await snap("clock"); p.make("alarm"); await snap("alarm")
	g.tap(326,434); p.wait(0.5); await snap("leaving"); p.wait(0.7); await snap("out")
	p.make("cut"); await snap("cut"); p.way_([p.end(-1),p.BOARD],false); await snap("cutting"); g.move_pointer(p.px(p.end(1))); g.release(p.px(p.end(1))); await snap("cut2")
	p.make("box"); await snap("box"); p.way_([p.BOARD,Vector2(130,120)],false); await snap("box_held"); g.move_pointer(p.px(p.BOX)); g.release(p.px(p.BOX)); await snap("shut")
	p.make("go"); await snap("go"); p.make("serve"); await snap("counter"); p.make(); p.wait(1.4); await snap("thanks")
	for k in ["deluxe","canada","sausage","cheese"]:
		p.start_at(k,"tops" if k!="cheese" else "in"); await snap(k)
		if k=="deluxe": p.wait(5.2); await snap("help")
		p.make("box"); await snap(k+"_done")
	for t in p.TELL.values()+p.OOPS: # every remark, only measured
		g.message(t); g.queue_redraw(); await process_frame
	g.ttl = 0
	g.go("finish"); g.go("done"); p.wait(0.8); await snap("done")
