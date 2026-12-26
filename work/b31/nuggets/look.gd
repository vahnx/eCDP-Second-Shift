extends SceneTree
# Plays the McNuggets, takes a picture of every step and lists text problems. Started by look.sh, in two halves: a (the first order), b (the rest).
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
	g.activity = "nuggets"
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
	var p = g.kitchens.nuggets
	var high = Vector2(0,40)
	g.go("modern"); g.modern.sheet = 1; await snap("menu")
	g.go("nuggets"); p.wait(0.4)
	for i in 2: await snap("card"); p.wait(0.4); g.tap(423,667)
	p.wait(0.5); await snap("ask"); g.tap(256,600); p.wait(0.4); await snap("knock")
	p.tap_(p.BAG); p.wait(0.1); await snap("knocking"); p.make("pour"); await snap("pour")
	p.way_([p.BAG,Vector2(120,90)],false); await snap("pour_held"); g.move_pointer(p.px(p.MOUTH+Vector2(12,-6))); p.wait(0.7); await snap("pouring"); p.wait(0.9); up(p); await snap("shake")
	p.way_(p.wag().slice(0,4),false); await snap("shaking"); up(p); p.make("go"); await snap("go"); p.way_([p.BASKET-high,Vector2(30,80)],false); await snap("going"); up(p)
	p.make("lower"); await snap("lower"); p.way_([p.COMING-high,Vector2(180,78)],false); await snap("lowering"); up(p); p.make("switch"); await snap("switch")
	p.make("fast"); await snap("fast"); p.make("clock"); p.wait(1.2); await snap("clock"); p.make("alarm"); await snap("alarm"); p.make("lift"); await snap("lift")
	p.way_([p.VAT-Vector2(0,6),p.VAT-Vector2(0,24)],false); p.wait(1.4); await snap("draining"); p.wait(3.8); await snap("drained"); up(p); await snap("back")
	p.make("tip"); await snap("tip"); p.way_([p.BASKET-high,p.BENCH-high],false); p.wait(0.3); await snap("tipping"); up(p); p.wait(0.6); await snap("next"); p.make("shelf"); await snap("shelf")
	p.way_([p.DESK-Vector2(0,20),Vector2(118,108)],false); await snap("pushing"); up(p); p.make("timer"); await snap("timer"); p.tap_(p.TIMERS[1]); p.wait(0.2); await snap("timer_on"); p.make("box"); await snap("box")
	p.make("count"); await snap("count"); p.grab(3); await snap("counting"); p.wait(0.4); await snap("three"); p.grab(4); p.wait(0.4); await snap("too_many"); p.tap_(p.base().get_center()); await snap("right")
	p.shut_it(); await snap("sauce"); p.way_([p.tub(0),Vector2(100,70)],false); await snap("sauce_held"); up(p); await snap("carry"); p.way_([Vector2(194,130),Vector2(214,130)],false); await snap("carrying"); up(p)
	p.make("serve"); await snap("counter"); p.make(); p.wait(1.6); await snap("thanks")
func rest():
	var p = g.kitchens.nuggets
	for k in [[4,["honey"]],[10,["bbq","sour"]],[20,["bbq","mustard","sour"]],[20,["honey","honey","sour"]]]:
		g.go("nuggets"); g.age = 1; p.n = 2; p.orders[2] = {"size":k[0],"sauces":k[1]}; p.phase = "ask"; p.time = 1; await snap("ask%d" % k[0])
		p.start_at(k[0],k[1],"box",2); p.make("count"); p.grab(k[0]); p.wait(0.4); await snap("full%d" % k[0]); p.make("carry"); await snap("carry%d" % k[0]); p.make("serve"); await snap("serve%d" % k[0]); p.make(); p.wait(1.8); await snap("thanks%d" % k[0])
	p.start_at(10,["bbq","honey"],"box"); await snap("second"); p.tap_(p.PILES[4]); await snap("wrong_box"); p.make("count"); p.grab(4); p.shut_it(); p.wait(0.4); await snap("too_few"); p.grab(8); p.shut_it(); p.wait(0.4); await snap("over")
	p.start_at(10,["bbq","honey"],"knock",2); await snap("third"); p.wait(5.2); await snap("help")
	p.make("switch"); p.tap_(p.SWITCH[0]); await snap("wrong_vat")
	for t in p.TELL.values()+p.OOPS+p.TALK+p.ASKS.values(): # every remark, only measured
		g.message(t); g.queue_redraw(); await process_frame
	g.ttl = 0
	g.go("finish"); g.go("done"); p.wait(0.8); await snap("done")
