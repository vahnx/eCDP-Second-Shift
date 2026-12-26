extends SceneTree
# Plays Hotcakes, takes a picture of every step and lists text problems.
# godot --path work/b30/copies/hotcakes --script <full path>/look.gd -- <output folder> <part: mix, grill or table>
var g; var out; var n = 0; var part
func _initialize():
	var args = OS.get_cmdline_user_args()
	out = args[0]; part = args[1]
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.testing = true
	g.set_process(false)
	g.records = ConfigFile.new()
	g.crew.ensure()
	g.set_language("en")
	g.activity = "hotcakes"
	await call(part)
	for p in g.problems: print("PROBLEM ",p)
	print("DONE")
	quit()
func snap(title):
	g.queue_redraw()
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png("%s/%s_%02d_%s.png" % [out,part,n,title]); n += 1
func mix():
	var p = g.kitchens.hotcakes
	g.go("modern"); g.modern.sheet = 1 if g.modern.LIST.find(g.modern.LIST.filter(func(x): return x[0]=="hotcakes")[0])>=4 else 0; await snap("menu")
	g.go("hotcakes"); p.wait(0.4)
	for i in 2: await snap("card"); p.wait(0.4); g.tap(423,667)
	p.wait(0.5); await snap("ask"); g.tap(256,600); p.wait(0.4); await snap("powder")
	p.way_([p.SACK-Vector2(0,20),Vector2(44,60)],false); await snap("sack_held"); g.move_pointer(p.px(p.BOWL)); p.wait(0.5); await snap("powder_falls"); g.release(p.px(p.BOWL)); p.wait(0.7)
	await snap("water"); p.way_([p.JUG-Vector2(0,20)],false); p.wait(1); await snap("tap_runs"); p.wait(1); await snap("water_line"); g.release(p.px(p.JUG)); await snap("add"); p.way_([p.JUG-Vector2(0,20),p.BOWL-Vector2(0,20)]); p.wait(0.6); await snap("adding"); p.wait(0.8)
	await snap("whisk"); var list = [p.WHISK-Vector2(0,20)]
	for i in 12: list.append(p.BOWL+Vector2.from_angle(i*0.6)*28)
	p.way_(list,false); await snap("whisking"); g.release(p.px(list[-1])); await snap("lumps"); p.make("fill"); await snap("fill")
	p.way_([p.BOWL,Vector2(150,116)],false); await snap("fill_held"); g.move_pointer(p.px(Vector2(219,120))); p.wait(0.5); await snap("filling"); g.release(p.px(Vector2(219,120))); p.wait(0.63); await snap("scroll")
	p.wait(0.5); await snap("timer"); p.make("pour"); await snap("pour")
	for t in p.TELL.values()+p.OOPS: # every remark, only measured
		g.message(t); g.queue_redraw(); await process_frame
	g.ttl = 0
	g.go("finish"); g.go("done"); p.wait(0.8); await snap("done")
func grill():
	var p = g.kitchens.hotcakes
	p.start_at("plain","pour"); await snap("order")
	p.way_([p.SHELF-Vector2(0,20),p.cakes[0].at-Vector2(0,20)],false); p.wait(0.4); await snap("pouring"); g.release(p.px(p.cakes[0].at-Vector2(0,20))); await snap("too_small")
	p.pour(); await snap("cook"); p.wait(1.5); await snap("bubbles1"); p.wait(1.2); await snap("bubbles2"); p.wait(1.6); await snap("ready")
	p.way_([p.cakes[0].at+Vector2(0,30),p.cakes[0].at+Vector2(0,2)],false); p.wait(0.12); await snap("turning1"); p.wait(0.25); await snap("turning2"); p.wait(0.2); await snap("turned"); g.release(p.px(p.cakes[0].at))
	p.push(p.cakes[1]); p.push(p.cakes[2]); p.wait(1); await snap("second_side"); p.push(p.cakes[2]); await snap("too_early"); p.wait(3.5); await snap("golden")
	p.push(p.cakes[0]); p.push(p.cakes[1]); await snap("lifted2"); p.push(p.cakes[2]); p.wait(0.3); await snap("go")
	p.start_at("double","pour"); await snap("double"); p.pour(); await snap("six"); p.wait(4); await snap("six_ready"); p.make("go"); await snap("six_stack")
	p.start_at("plain","cook"); p.wait(6); await snap("help_pre"); p.wait(9); await snap("dark"); p.push(p.cakes[1]); p.wait(0.7); await snap("burnt")
func table():
	var p = g.kitchens.hotcakes
	p.start_at("plain","tray"); await snap("tray"); p.way_([p.place,Vector2(44,100)],false); await snap("tray_held"); g.release(p.px(Vector2(44,100))); p.make("shut"); await snap("open3")
	p.way_([Vector2(95,62),Vector2(95,100)]); await snap("shut"); p.way_([Vector2(26,168),Vector2(150,130)],false); await snap("syrup_held"); g.move_pointer(p.px(p.KIT)); g.release(p.px(p.KIT)); await snap("syrup_in")
	p.make("seal"); await snap("seal"); p.way_([Vector2(216,54),Vector2(216,80)]); p.wait(0.4); await snap("sealing"); p.wait(0.5); await snap("sealed"); p.make("serve"); await snap("counter"); p.make(); p.wait(1.6); await snap("thanks")
	p.start_at("sausage","side"); await snap("side"); p.way_([Vector2(33,22),Vector2(70,70)],false); await snap("sausage_held"); g.release(p.px(Vector2(70,70))); g.tap(200,430); await snap("wrong"); p.make("shut"); await snap("sausage_in"); p.make("serve"); await snap("s_counter")
	p.start_at("double","tray"); await snap("d_tray"); p.make("seal"); await snap("d_seal"); p.way_([Vector2(216,54),Vector2(216,80)]); p.wait(0.9); await snap("d_second"); p.make("serve"); await snap("d_counter")
