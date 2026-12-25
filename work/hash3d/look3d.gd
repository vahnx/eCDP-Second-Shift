extends Node
# The filmed pen movements of the original, played in ours frame for frame. Test only. -- films a b c | fit
const FILMS = {"box":0,"slide":2,"vat":3,"drain":8,"transfer":9,"tip":11,"back":13,"hang":14,"sleeve1":16,"tongs1":17,"grip1":18,"full1":19,"sleeve2":20,"tongs2":21,"full2":23,"sleeve3":24,"tongs3":25,"full3":27,"end":27}
var g
var root = ProjectSettings.globalize_path("res://").path_join("../../cap/")
func set_up(n):
	g.activity = "hash"; g.state = "hash"; g.points = 0; g.faults = 0; g.age = 5
	var b = g.browns
	b.step = n; b.begin(); b.time = 5.0 if b.now().kind!="wait" else 0.0
	b.previous = "" if n==0 else b.steps[n-1].img
	g.held = false; g.grab = -1
	g.hash3.step = -5
	g.hash3.process(0.0)
	if n==11: g.hash3.kit.advance(99)
func shot():
	g.queue_redraw()
	for i in 2: await RenderingServer.frame_post_draw
	var a = get_window().get_texture().get_image(); a.convert(Image.FORMAT_RGB8)
	return a
func film(n):
	var rows = JSON.parse_string(FileAccess.get_file_as_string(root+n+".json"))
	set_up(FILMS[n])
	var was = 0; var down = false; var sum = 0.0; var most = [0,""]
	for r in rows:
		var p = Vector2(r[2],r[3])
		if r[4]==1 and not down: g.press(p); down = true
		elif r[4]==0 and down: g.release(p); down = false
		elif down: g.move_pointer(p)
		for i in int(r[1])-was: g._process(1/60.0)
		was = int(r[1])
		var a = await shot()
		a.save_png("user://look/%s.png" % r[0])
		var b = Image.load_from_file(root+r[0]+".png"); b.convert(Image.FORMAT_RGB8)
		var box = Rect2i(0,470,512,298)
		var e = a.get_region(box).compute_image_metrics(b.get_region(box),false).mean
		sum += e
		if e>most[0]: most = [e,r[0]]
	print("FILM %-9s average %.2f  most %.2f %s  step %d" % [n,sum/rows.size(),most[0],most[1],g.browns.step])
func still(n):
	var b = Image.load_from_file(root+n+".png"); b.convert(Image.FORMAT_RGB8)
	b = b.get_region(Rect2i(0,384,512,384)); b.resize(256,192,Image.INTERPOLATE_NEAREST)
	return b
func fit(n,film_,row,props,box):
	# The place and turn at which these props equal one picture of the original best.
	var rows = JSON.parse_string(FileAccess.get_file_as_string(root+film_+".json"))
	set_up(FILMS[film_])
	var was = 0; var down = false
	for r in rows.slice(0,row+1):
		var p = Vector2(r[2],r[3])
		if r[4]==1 and not down: g.press(p); down = true
		elif r[4]==0 and down: g.release(p); down = false
		elif down: g.move_pointer(p)
		for i in int(r[1])-was: g._process(1/60.0)
		was = int(r[1])
	if n=="rack 3": g.state = "finish"; g.hash3.process(0.0)
	var want = still("%s_%03d" % [film_,row])
	var bg = load("res://blank/%s.png" % g.hash3.station(g.hash3.now())).get_image(); bg.convert(Image.FORMAT_RGBA8)
	props = props.call()
	var at = []; for q in props: at.append([q.at,q.turn])
	var use = func(v):
		for i in props.size():
			props[i].place(at[i][0].x+v[0],at[i][0].y+v[1]); props[i].rotate(at[i][1].x+v[2],at[i][1].y+v[3],at[i][1].z)
		g.hash3.kit.update(); RenderingServer.force_draw(false)
		var im = g.hash3.kit.get_texture().get_image(); im.convert(Image.FORMAT_RGBA8)
		var c = bg.duplicate(); c.blend_rect(im,Rect2i(0,0,256,192),Vector2i.ZERO); c.convert(Image.FORMAT_RGB8)
		return want.get_region(box).compute_image_metrics(c.get_region(box),false).mean
	var v = [0,0,0,0]; var best = use.call(v); var first = best
	if n.right(2) in [" 0"," 1"] and not fine:
		for x in range(-4,5): for y in range(-16,17):
			var e = use.call([x,y,0,0])
			if e<best-0.001: best = e; v = [x,y,0,0]
		var c = v
		for a in range(-6,7,2): for d in range(-6,7,2):
			var e = use.call([c[0],c[1],a,d])
			if e<best-0.001: best = e; v = [c[0],c[1],a,d]
		print("FIT %-14s at %s turn %s  best off by x %d y %d, turn %d %d   %.2f -> %.2f" % [n,at[0][0],at[0][1],v[0],v[1],v[2],v[3],first,best])
		return
	if fine:
		for x in range(-1,2): for y in range(-1,2): for a in range(-6,15): for c in range(-7,8):
			var e = use.call([x,y,a,c])
			if e<best-0.001: best = e; v = [x,y,a,c]
		use.call(v); var pic = bg.duplicate(); var im = g.hash3.kit.get_texture().get_image(); im.convert(Image.FORMAT_RGBA8); pic.blend_rect(im,Rect2i(0,0,256,192),Vector2i.ZERO); pic = pic.get_region(box); pic.save_png("user://look/fit_%s.png" % n)
		print("FIT %-10s at %s turn %s  best off by x %d y %d, turn %d %d   %.2f -> %.2f" % [n,at[0][0],at[0][1],v[0],v[1],v[2],v[3],first,best])
		return
	for step in [2,1,1]:
		for a in [[0,1],[2,3],[1,2],[0,3]]:
			var c = v.duplicate()
			for x in range(-2,3): for y in range(-2,3):
				var t = c.duplicate(); t[a[0]] += x*step; t[a[1]] += y*step
				var e = use.call(t)
				if e<best-0.001: best = e; v = t
	print("FIT %-10s at %s turn %s  best off by x %d y %d, turn %d %d   %.2f -> %.2f" % [n,at[0][0],at[0][1],v[0],v[1],v[2],v[3],first,best])
var fine = false
func fines():
	var h = g.hash3
	fine = true
	fit("box","box",0,func(): return [h.box],Rect2i(145,115,75,77))
	fit("sleeve0","tip",32,func(): return [h.sleeves[0]],Rect2i(122,163,20,28))
	fit("beside","sleeve1",12,func(): return [h.sleeves[0]],Rect2i(34,124,26,32))
	fit("full","full1",0,func(): return [h.sleeves[0]],Rect2i(34,116,26,40))
	fit("rack 1","sleeve2",0,func(): return [h.sleeves[0]],Rect2i(196,105,32,40))
func fit2(n,film_,row,props,box):
	# Each prop by itself, only its place, over a wide area; twice, as they cover each other.
	fine = false
	for i in 2:
		for q in props: fit(n+" "+str(props.find(q)),film_,row,func(): return [q],box)
func fits():
	var h = g.hash3
	fit("open","box",0,func(): return [h.basket],Rect2i(60,60,75,90))
	fit("box","box",0,func(): return [h.box],Rect2i(145,115,75,77))
	fit("closed","box",56,func(): return [h.basket,h.raw],Rect2i(50,60,70,90))
	fit("slide","slide",8,func(): return [h.basket,h.raw],Rect2i(140,60,75,95))
	fit("vat","vat",8,func(): return [h.basket,h.raw],Rect2i(60,60,75,85))
	fit("drain","drain",20,func(): return [h.basket,h.cooked],Rect2i(160,60,75,90))
	fit("drained","drain",60,func(): return [h.basket,h.cooked],Rect2i(160,60,75,90))
	fit("table","transfer",18,func(): return [h.basket,h.cooked],Rect2i(4,40,60,90))
	fit("hung","hang",14,func(): return [h.basket],Rect2i(160,40,75,95))
	fit("tipping","tip",10,func(): return [h.basket,h.cooked],Rect2i(20,60,100,100))
	fit("closed 2","tip",32,func(): return [h.basket,h.cooked],Rect2i(20,60,100,100))
	for i in 3: fit("sleeve%d"%i,"tip",32,func(): return [h.sleeves[i]],Rect2i(120+12*i,160,40,32))
	fit("pile","sleeve1",0,func(): return [h.cooked],Rect2i(30,110,90,70))
	fit("tongs","sleeve1",0,func(): return [h.tongs],Rect2i(92,160,28,32))
	fit("beside","sleeve1",12,func(): return [h.sleeves[0]],Rect2i(30,120,40,40))
	fit("held","tongs1",6,func(): return [h.tongs,h.bite],Rect2i(50,110,60,60))
	fit("pile 1","full1",8,func(): return [h.cooked],Rect2i(30,110,90,70))
	fit("rack 1","sleeve2",0,func(): return [h.sleeves[0]],Rect2i(190,100,45,55))
	fit("rack 2","sleeve3",0,func(): return [h.sleeves[1]],Rect2i(190,90,45,65))
	fit("pile 2","sleeve3",0,func(): return [h.cooked],Rect2i(30,110,90,70))
	fit("pile 3","tongs3",13,func(): return [h.cooked],Rect2i(65,110,60,70))
	fit("rack 3","end",6,func(): return [h.sleeves[2]],Rect2i(155,90,40,65))
func _ready():
	g = load("res://main.tscn").instantiate()
	g.testing = true
	add_child(g)
	g.set_process(false)
	await get_tree().process_frame
	set_up(0)
	for i in 3: await get_tree().process_frame
	DirAccess.make_dir_recursive_absolute("user://look")
	var want = Array(OS.get_cmdline_user_args())
	if "fine" in want:
		fines(); get_tree().quit(); return
	if "fit" in want:
		fits(); get_tree().quit(); return
	for n in FILMS:
		if (want.is_empty() or n in want) and FileAccess.file_exists(root+n+".json"): await film(n)
	get_tree().quit()
