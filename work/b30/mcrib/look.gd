extends SceneTree
# Plays the McRib, takes a picture of every step and lists text problems. Started by look.sh, in two halves: a (the first order), b (the rest).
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
	g.activity = "mcrib"
	if part=="a": await first()
	else: await rest()
	for p in g.problems: print("PROBLEM ",p)
	print("DONE")
	quit()
func snap(title):
	g.queue_redraw()
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png("%s/%s_%02d_%s.png" % [out,part,n,title]); n += 1
func up(p): g.release(p.px(p.pos))
func first():
	var p = g.kitchens.mcrib
	g.go("modern"); g.modern.sheet = 0; await snap("menu")
	g.go("mcrib"); p.wait(0.4)
	for i in 2: await snap("card"); p.wait(0.4); g.tap(423,667)
	p.wait(0.5); await snap("ask"); g.tap(256,600); p.wait(0.4); await snap("lay")
	p.way_([p.DRAWER,p.MARKS[0],p.MARKS[1],p.MARKS[2]],false); await snap("laying"); up(p); p.make("key"); await snap("key")
	p.make("fast"); await snap("fast"); p.make("clock"); p.wait(1.2); await snap("clock"); p.make("alarm"); await snap("alarm"); p.make("lift"); await snap("lift")
	p.way_([p.TURNER,p.MARKS[3],p.MARKS[4]],false); await snap("lifting"); up(p); p.make("tray"); await snap("tray")
	p.way_([Vector2(80,166),Vector2(245,166)]); p.wait(0.12); await snap("slide"); p.wait(0.4); await snap("tip")
	p.way_([p.DRY+Vector2(49,60),p.DRY+Vector2(90,50)],false); await snap("tipping"); up(p); p.make("soak"); await snap("soak")
	p.way_(p.rub().slice(0,8),false); await snap("soaking"); up(p); p.make("in"); await snap("in")
	p.way_([p.PAN+Vector2(49,90),p.PAN+Vector2(49,45)],false); await snap("pushing"); g.move_pointer(p.px(p.PAN+Vector2(49,5))); up(p); p.wait(0.2); await snap("pushed"); p.wait(0.2)
	p.wait(0.4); await snap("toast"); p.way_([p.BUNS[0],p.SLOT]); await snap("toast2"); p.way_([p.BUNS[1],Vector2(110,60)],false); await snap("toast_held"); g.move_pointer(p.px(p.SLOT)); up(p); p.wait(0.9); await snap("toasting"); p.wait(1.2); await snap("out")
	p.make("buns"); await snap("buns"); p.make("onions"); await snap("onions"); p.way_([p.tub(0),p.BOX+p.CROWN+Vector2(-20,-4),p.BOX+p.CROWN+Vector2(6,0)],false); await snap("sprinkling"); up(p); await snap("few"); p.make("pickles"); await snap("pickles")
	p.way_([p.tub(1),p.BOX+p.CROWN+p.free_spot()]); p.way_([p.tub(1),p.BOX+p.CROWN+Vector2(40,14)],false); await snap("pickle_held"); g.move_pointer(p.px(p.BOX+p.CROWN+p.free_spot())); up(p); await snap("go")
	p.make("patty"); await snap("patty"); p.way_([p.PAN+Vector2(49,50),p.PAN+Vector2(49,24)],false); p.wait(0.4); await snap("dripping"); p.wait(0.8); await snap("dripped")
	g.move_pointer(p.px(p.NEAR+p.HEEL)); up(p); await snap("shut"); p.make("carry"); await snap("carry"); p.make("serve"); await snap("counter"); p.make(); p.wait(1.6); await snap("thanks")
func rest():
	var p = g.kitchens.mcrib
	g.go("modern"); g.modern.sheet = 0; await snap("menu")
	for k in ["no_onion","no_pickle","more_onion","more_pickle"]:
		p.start_at(k,"toast"); await snap(k+"_start"); p.make("shut"); await snap(k)
	p.start_at("plain","lay",2); await snap("third"); p.wait(5.2); await snap("help")
	p.start_at("plain","key",2); p.push_button(0); await snap("wrong_key")
	p.start_at("plain","patty"); p.way_([p.PAN+Vector2(49,50),p.NEAR+p.HEEL]); await snap("no_drip")
	for o in p.ORDERS_.values(): # every remark, only measured
		g.message(o[1]); g.queue_redraw(); await process_frame
	for t in p.TELL.values()+p.OOPS+p.TALK:
		g.message(t); g.queue_redraw(); await process_frame
	g.ttl = 0
	g.go("finish"); g.go("done"); p.wait(0.8); await snap("done")
