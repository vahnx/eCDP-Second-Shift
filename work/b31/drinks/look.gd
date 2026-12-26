extends SceneTree
# Plays Drinks & Coffee, takes a picture of every step and lists text problems. Started by look.sh, in two halves: a (the first order), b (the rest).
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
	g.activity = "drinks"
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
	var p = g.kitchens.drinks
	g.go("modern"); g.modern.sheet = 2; await snap("menu")
	g.go("drinks"); p.wait(0.4)
	for i in 3: await snap("card"); p.wait(0.4); g.tap(423,667)
	p.wait(0.5); await snap("ask"); g.tap(256,600); p.wait(0.4); await snap("old")
	p.way_([p.BREWER[0]-Vector2(0,20),Vector2(100,80)],false); await snap("old_held"); g.move_pointer(p.px(Vector2(60,80))); up(p); p.wait(0.3); await snap("sink"); p.wait(0.9); await snap("filter")
	p.way_([p.FILTERS,Vector2(80,110)],false); await snap("filter_held"); g.move_pointer(p.px(p.BASKET)); up(p); await snap("grounds"); p.way_([p.PACKS[0],p.BASKET]); p.wait(0.2); await snap("grounds_in"); p.wait(0.6); await snap("push")
	p.make("key"); await snap("key"); p.one(); p.wait(0.12); await snap("slide"); p.wait(2); await snap("cup")
	p.make("ice"); await snap("ice"); p.way_([p.BIN.get_center(),Vector2(120,60)],false); await snap("scoop"); g.move_pointer(p.px(Vector2(80,66))); p.wait(1); await snap("ice_falls"); p.wait(0.6); up(p); await snap("ice_ok")
	p.make("soda"); await snap("soda"); p.tap_(p.key(0).get_center()); p.wait(1.2); await snap("soda_on"); p.wait(0.85); p.tap_(p.key(0).get_center()); await snap("foam"); p.wait(1.4); await snap("more")
	p.make("lid"); await snap("lid"); p.way_([Vector2(42,28),Vector2(50,80)],false); await snap("lid_held"); g.move_pointer(p.px(p.cup-Vector2(0,39))); up(p); await snap("button"); p.tap_(p.lid_button(0)); p.wait(0.2); await snap("pressed"); p.wait(0.8); await snap("rack")
	p.make("cup",1); await snap("hotcup"); p.make("mix"); await snap("mix"); p.tap_(p.CREAM.get_center()); p.wait(0.2); await snap("cream"); p.wait(0.4); p.one(); p.tap_(p.SUGAR.get_center()); p.wait(0.2); await snap("sugar"); p.wait(0.4)
	p.one(); await snap("across"); p.brewing = 100; p.one(); await snap("wait"); p.make("pour"); await snap("pour"); p.way_([Vector2(p.POTS[0],92),Vector2(180,70)],false); await snap("pot_held"); g.move_pointer(p.px(Vector2(150,70))); p.wait(0.4); await snap("pour1"); g.move_pointer(p.px(Vector2(125,70))); p.wait(0.5); await snap("pour2"); g.move_pointer(p.px(Vector2(145,70)))
	p.until_(func(): return p.d().level>=p.LINE); up(p); await snap("stir"); var c = p.cup-Vector2(0,24); p.way_([p.STICKS,c-Vector2(9,0),c+Vector2(9,0),c-Vector2(9,0),c],false); await snap("stirring"); up(p); p.make("out"); await snap("out")
	p.make("lid"); await snap("hotlid"); p.make("rack"); await snap("rack2"); p.make("straw"); await snap("straw"); p.make("carry"); await snap("carry"); p.make("serve"); await snap("serve"); p.make(); p.wait(1.6); await snap("thanks")
func rest():
	var p = g.kitchens.drinks
	for s in 3: # every drink filled, in each size
		for k in 2:
			var kind = p.KINDS[s*2+k]
			p.start_at(p.order_([p.cold(s,kind,["ice","light","none"][(s+k)%3])]),"soda"); p.make("away"); p.slide = 0; await snap("full_"+kind)
	for k in p.COFFEES:
		p.start_at(p.order_([p.warm([0,2,1,2][p.COFFEES.keys().find(k)],k)]),"out"); await snap(k)
	var three = p.order_([p.cold(2,"fruit","light"),p.warm(0,"black"),p.warm(2,"triple")]); three.ask = "three"
	p.start_at(three); p.wait(0.5); await snap("three"); p.make("mix"); await snap("three_mix"); p.wait(5.2); await snap("three_help")
	p.make("pour"); p.tap_(Vector2(p.POTS[1],92)); await snap("old_pot"); p.make("carry"); await snap("three_carry"); p.make(); p.wait(1.6); await snap("three_thanks")
	var two = p.order_([p.cold(0,"cola","ice"),p.cold(0,"diet","none")]); two.ask = "two"
	p.start_at(two,"cup"); p.make("ice",1); await snap("no_ice"); p.make("soda"); p.tap_(p.key(1).get_center()); p.wait(2.4); await snap("over"); p.make("straw"); await snap("two_straws")
	p.start_at(p.order_([p.cold(0,"cola","ice")],true,[300.0,0.0])); p.wait(0.4); await snap("side_old")
	for t in p.words(): # every remark, only measured
		if t in p.TELL.values()+p.OOPS+p.TALK+[p.LIGHT,p.BARE]:
			g.message(t); g.queue_redraw(); await process_frame
	g.ttl = 0
	g.go("finish"); g.go("done"); p.wait(0.8); await snap("done")
