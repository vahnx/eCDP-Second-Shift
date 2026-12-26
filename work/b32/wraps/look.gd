extends SceneTree
# Plays the Snack Wraps, takes a picture of every step and lists text problems. Started by look.sh, in two halves: a (the first order), b (the rest).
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
	g.activity = "wraps"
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
func half(p,step,a,b,seconds=0.0): # before, while and just after a gesture
	p.make(step); await snap(step)
	p.way_([a,b],false,seconds); await snap(step+"_half"); up(p)
func first():
	var p = g.kitchens.wraps
	g.go("modern"); g.modern.sheet = 2; await snap("menu")
	g.go("wraps"); p.wait(0.4)
	for i in 2: await snap("card"); p.wait(0.4); g.tap(423,667)
	p.wait(0.5); await snap("ask"); g.tap(256,600); p.wait(0.4)
	await half(p,"load",p.PILE,Vector2(110,130)); p.make("lid"); await snap("lid"); p.make("open"); p.wait(1); await snap("cold"); p.wait(3); await snap("green")
	p.make("go"); await snap("go"); p.way_([p.PLATE,Vector2(215,118)],false); await snap("going"); up(p)
	p.make("sauce"); await snap("sauce"); p.way_([p.STANDS[0]-Vector2(0,24),Vector2(128,80),Vector2(128,112)],false); await snap("line"); up(p)
	p.make("lettuce"); await snap("lettuce"); p.way_([p.bin(0),p.C],false); p.wait(1.3); await snap("pouring"); up(p); p.make("cheese"); p.way_([p.bin(1),p.C],false); p.wait(1); await snap("cheese"); up(p)
	p.make("chicken"); await snap("chicken"); p.way_([p.bin(2),Vector2(150,90)],false); await snap("chicken_held"); up(p)
	p.make("fold"); p.way_([Vector2(128,160),Vector2(128,146)],false); await snap("fold_start"); up(p); await half(p,"fold",Vector2(128,160),Vector2(128,132))
	p.make("side"); p.way_([Vector2(90,118),Vector2(102,118)],false); await snap("side_start"); up(p); await half(p,"side",Vector2(90,118),Vector2(120,118)); await half(p,"tuck",Vector2(140,118),Vector2(120,118))
	p.make("roll"); await snap("roll"); p.way_([Vector2(118,118),Vector2(165,118)],false,0.5); await snap("rolling"); g.move_pointer(p.px(Vector2(204,118))); p.wait(0.2); g.release(p.px(Vector2(204,118))); p.wait(0.15); await snap("rolled")
	p.make("paper"); p.way_([Vector2(84,118),Vector2(98,118)],false); await snap("paper_start"); up(p); await half(p,"paper",Vector2(84,118),Vector2(118,118)); p.way_([Vector2(84,118),Vector2(140,118)]); p.wait(0.15); await snap("paper_under")
	p.make("sticker"); await snap("sticker"); p.tap_(p.STAMPS.crispy); p.wait(0.15); await snap("sticking"); p.make("carry"); await snap("carry"); p.way_([p.C,Vector2(170,118)],false); await snap("carrying"); up(p)
	p.make("serve"); await snap("counter"); p.make(); p.wait(1.6); await snap("thanks")
func rest():
	var p = g.kitchens.wraps
	var two = [p.piece("chipotle","grilled"),p.piece("honey","crispy")]
	g.go("wraps"); g.age = 1; p.n = 2; p.orders[2] = two; p.phase = "ask"; p.time = 1; await snap("ask2")
	p.start_at(two,"lid",2); await snap("lid2"); p.make("open"); p.wait(5.6); await snap("late"); p.make("go"); await snap("go2")
	p.start_at(two,"cheese",2); await snap("cheese2"); p.pour("cheese",10); await snap("chicken2"); p.make("side"); await snap("side2"); p.make("carry"); await snap("carry2"); p.way_([p.C,Vector2(248,118)]); p.wait(0.4); await snap("next")
	p.make("roll"); await snap("roll2"); p.make("serve"); await snap("serve2"); p.make(); p.wait(1.8); await snap("thanks2")
	p.start_at([p.piece("pepper","grilled")],"open"); p.tap_(p.PLATE); await snap("too_cold"); p.wait(6.2); await snap("dried"); p.make("sauce"); p.tap_(p.STANDS[0]-Vector2(0,20)); await snap("wrong_sauce"); p.tap_(p.bin(3)); await snap("wrong_turn")
	p.make("lettuce"); p.pour("lettuce",27); p.pour("cheese",19); await snap("heaped"); p.make("fold"); p.way_([Vector2(128,160),Vector2(128,110)]); await snap("too_full"); p.tap_(p.C); p.wait(6); await snap("less"); p.make("fold")
	for i in 6:
		if p.over()!="": p.tap_(p.C)
	await snap("fits"); p.make("roll"); p.way_([Vector2(118,118),Vector2(204,118)]); await snap("too_fast"); p.make("sticker"); p.tap_(p.STAMPS.crispy); await snap("wrong_sticker"); p.make(); p.wait(0.3); await snap("meh")
	for s in [["ranch","sauce"],["pepper","chicken"],["honey","chicken"]]: p.start_at([p.piece(s[0],"grilled")],s[1]); await snap(s[0])
	for t in p.TELL.values()+p.OOPS+[p.TALK]+p.ASKS: # every remark, only measured
		g.message(t); g.queue_redraw(); await process_frame
	g.ttl = 0
	g.go("finish"); g.go("done"); p.wait(0.8); await snap("done")
