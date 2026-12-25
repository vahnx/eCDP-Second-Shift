extends Node
# Each step beside the filmed still: average difference of the lower screen, and pictures. Test only.
var g
func set_up(s):
	g.activity = "fries"
	g.fills = [2,2,2,2] if s!="freezer" else [0,0,0,0]
	g.hung = [] if s in ["freezer","fill","rack"] else [3,2,1,0]
	g.carton = 1; g.strokes = 0; g.last_x = 0
	if s.begins_with("bag") or s.begins_with("filled"):
		g.carton = int(s.right(1)); s = s.left(-1)
	if s=="fries_end": s = "finish"; g.carton = 3
	if s=="arches": s = "salt"
	if s=="transfer": g.fries3.last = Vector2(196,87)
	g.fries3.kit.advance(0)
	g.state = s
	g.age = 5; g.held = false; g.grab = -1
	g.fries3.state = "?"
	if s in ["mix","bag","filled","finish","salt","returning"]:
		for c in range(1,g.carton+1):
			if s in ["bag","filled","finish"]:
				var keep = g.carton; g.carton = c; g.state = "bag"; g.fries3.enter(); g.carton = keep
		g.state = s
	g.fries3.pour_left = 0
	g.fries3.filled = g.fills.duplicate()
	g.fries3.process(0.0)
	if s in ["transfer","tray","tip","hang","right","dump","returning","lift"]: g.fries3.kit.advance(99); g.fries3.process(0.0)
func shot(bg):
	g.fries3.kit.update()
	RenderingServer.force_draw(false)
	var v = g.fries3.kit.get_texture().get_image(); v.convert(Image.FORMAT_RGBA8)
	var c = bg.duplicate(); c.blend_rect(v,Rect2i(0,0,256,192),Vector2i.ZERO); c.convert(Image.FORMAT_RGB8)
	return c
func fit(s,name,props,box):
	# The whole-number place at which this prop equals the still best.
	set_up(s)
	if s not in ["freezer","rack"]: g.fries3.hung = [3,2,1,0]; g.fries3.process(0.0)
	var im = load("res://en/%s.png" % ("full" if s=="rack" else s)).get_image(); im = im.get_region(Rect2i(0,384,512,384)); im.resize(256,192,Image.INTERPOLATE_NEAREST); im.convert(Image.FORMAT_RGB8)
	var bg = load("res://blank/%s.png" % g.fries3.ground(g.state)).get_image(); bg.convert(Image.FORMAT_RGBA8)
	var from = []; for p in props: from.append(p.at)
	var at = Vector2.ZERO; var best = [999,at]
	for step in [[6,4],[4,1],[1,1]]:
		at = best[1]; best = [999,at]
		for x in range(-step[0],step[0]+1): for y in range(-step[0],step[0]+1):
			var d = at+Vector2(x,y)*step[1]
			for i in props.size(): props[i].place(from[i].x+d.x,from[i].y+d.y)
			var e = im.get_region(box).compute_image_metrics(shot(bg).get_region(box),false).mean
			if e<best[0]-0.0001: best = [e,d]
	for i in props.size(): props[i].place(from[i].x,from[i].y)
	var now = im.get_region(box).compute_image_metrics(shot(bg).get_region(box),false).mean
	print("FIT %-8s %-14s best %s off by %s  now %.2f -> %.2f" % [s,name,Vector2(from[0].x,from[0].y)+best[1],best[1],now,best[0]])
func fits():
	var f = g.fries3
	fit("freezer","bag",[f.bag],Rect2i(110,100,110,92))
	for i in 4: fit("freezer","basket%d"%i,[f.baskets[i]],Rect2i(50+40*i,50,46,84))
	fit("slide","hook0",[f.baskets[3],f.raw[3][0],f.raw[3][1]],Rect2i(185,60,50,52))
	fit("lift","over",[f.baskets[0],f.pile],Rect2i(160,60,80,95))
	fit("transfer","transfer",[f.baskets[0],f.pile],Rect2i(160,60,80,95))
	fit("right","bar",[f.baskets[0]],Rect2i(160,20,80,95))
	fit("tip","salt",[f.salt],Rect2i(192,140,34,50))
	fit("tip","scoop",[f.scoop],Rect2i(66,130,60,62))
	fit("tip","tip basket",[f.baskets[0],f.pile],Rect2i(4,40,60,80))
	for i in 3: fit("tip","carton%d"%i,[f.cartons[i]],Rect2i(128+14*i,140,38,52))
	fit("dump","dump",[f.baskets[0],f.pile],Rect2i(4,60,78,110))
	fit("mix","heap",[f.pile],Rect2i(4,90,78,80))
	fit("bag1","fill scoop",[f.scoop,f.load_],Rect2i(30,90,90,40))
	fit("bag1","heap 1",[f.pile],Rect2i(20,130,90,40))
	fit("bag2","rack 1",[f.cartons[0]],Rect2i(184,90,50,60))
	fit("bag3","rack 2",[f.cartons[1]],Rect2i(184,80,50,60))
	fit("filled1","carton+scoop",[f.cartons[0]],Rect2i(30,90,90,60))
	fit("fries_end","rack 3",[f.cartons[2]],Rect2i(154,90,50,60))
func _ready():
	g = load("res://main.tscn").instantiate()
	g.testing = true
	add_child(g)
	g.set_process(false)
	await get_tree().process_frame
	g.activity = "fries"; g.state = "freezer"; g.fries3.process(0.0); g.fries3.hung = [3,2,1,0]
	await get_tree().process_frame
	await get_tree().process_frame
	DirAccess.make_dir_recursive_absolute("user://look")
	if "films" in OS.get_cmdline_user_args():
		await films()
		get_tree().quit()
		return
	fits()
	for s in ["freezer","rack","slide","vat","lower","fast","resume","lift","drain","transfer","tray","tip","dump","returning","hang","right","arches","mix","bag1","filled1","bag2","filled2","bag3","filled3","fries_end"]:
		set_up(s)
		if s!="freezer" and s!="rack": g.fries3.hung = [3,2,1,0]; g.fries3.process(0.0)
		g.queue_redraw()
		for i in 2: await RenderingServer.frame_post_draw
		var a = get_window().get_texture().get_image(); a.convert(Image.FORMAT_RGB8)
		a.save_png("user://look/%s.png" % s)
		var b = load("res://en/%s.png" % ("full" if s=="rack" else s)).get_image(); b.convert(Image.FORMAT_RGB8)
		var r = Rect2i(0,470,512,298)
		print(s," ",snappedf(a.get_region(r).compute_image_metrics(b.get_region(r),false).mean,0.01))
	get_tree().quit()

func films():
	# The pen movements of the filmed original, played in ours frame for frame.
	for f in [["salt","arches"],["stir","mix"],["carton","bag1"],["fillbag","freezer"],["lift","drain"],["tip","tip"]]:
		set_up(f[1]); g.hold = 0; g.origin = Vector2.ZERO; g.fries3.up = false
		if f[0] in ["lift","tip"]: g.fries3.play(0)
		g.age = 5; g.crossed = 0; g.quiet = 0; g.points = 0; g.faults = 0
		if f[0]!="fillbag": g.fries3.hung = [3,2,1,0]
		var rows = JSON.parse_string(FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../../cap/%s.json" % f[0])))
		var was = 0; var down = false; var sum = 0.0
		for r in rows:
			var p = Vector2(r[2],r[3])
			if r[4]==1 and not down: g.press(p); down = true
			elif r[4]==0 and down: g.release(p); down = false
			elif down: g.move_pointer(p)
			for i in int(r[1])-was: g._process(1/60.0)
			was = int(r[1])
			g.queue_redraw()
			for i in 2: await RenderingServer.frame_post_draw
			var a = get_window().get_texture().get_image(); a.convert(Image.FORMAT_RGB8)
			a.save_png("user://look/%s.png" % r[0])
			var b = Image.load_from_file(ProjectSettings.globalize_path("res://").path_join("../../cap/%s.png" % r[0])); b.convert(Image.FORMAT_RGB8)
			var box = Rect2i(0,470,512,298)
			sum += a.get_region(box).compute_image_metrics(b.get_region(box),false).mean
		print("FILM ",f[0]," average difference ",snappedf(sum/rows.size(),0.01)," state ",g.state," strokes ",g.strokes)
