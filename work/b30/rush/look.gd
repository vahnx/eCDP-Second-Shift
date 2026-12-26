extends SceneTree
# Plays Drive-Thru Rush and takes a picture of every step. Arguments after --: output folder, part (a lesson, b rush, c mistakes and texts).
var g; var out; var part; var n = 0; var p
func _initialize():
	var a = OS.get_cmdline_user_args()
	out = a[0]; part = a[1]
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.testing = true
	g.set_process(false)
	g.records = ConfigFile.new()
	g.crew.ensure()
	g.set_language("en")
	p = g.kitchens.rush
	await call(part)
	for x in g.problems: print("PROBLEM ",x)
	print("DONE ",part," ",n)
	quit()
func snap(title):
	g.queue_redraw()
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png("%s/%s_%02d_%s.png" % [out,part,n,title]); n += 1
func follow(until,seen={}):
	# Follows the help and takes a picture whenever something new is asked for.
	for i in 900:
		if p.phase!="work" or until.call(): return
		if p.busy>0 or p.slide>0: p.wait(0.2); continue
		var todo = p.plan()
		if not seen.has(todo.say): seen[todo.say] = true; await snap(todo.do+"_"+p.scene)
		if todo.do in ["slide","cut"]:
			var mid = [todo.at,todo.at.lerp(todo.to,0.6)]
			if not seen.has(todo.say+"2"):
				seen[todo.say+"2"] = true
				g.press(p.px(mid[0])); g.move_pointer(p.px(mid[1])); await snap("half_"+p.scene); g.release(p.px(mid[1])); g.ttl = 0
		p.act()
		if p.busy>0.7 and not seen.has("busy"+p.scene): seen["busy"+p.scene] = true; p.wait(p.busy*0.5); await snap("busy_"+p.scene)
		p.wait(0.6)
func a():
	g.go("modern"); g.modern.sheet = 1; await snap("menu")
	g.activity = "rush"; p.fixed = 1; g.go("rush"); p.wait(0.4)
	for i in 3: await snap("card"); p.wait(0.4); g.tap(423,667)
	p.wait(1.6); await snap("arrive")
	await follow(func(): return p.phase!="work"); await snap("rush")
func b():
	g.activity = "rush"; p.to_rush(1)
	var seen = {}
	for t in p.TELL.values(): seen[t] = true
	for k in 3: await follow(func(): return p.since>12+12*k,seen); await snap("t%d" % int(p.since))
	await follow(func(): return p.cars[4].state=="bay" and p.cars[4].t>2,seen); await snap("parked")
	await follow(func(): return p.oven<=0 and p.baking!="" or p.cars[4].state=="gone",seen); await snap("baked")
	await follow(func(): return p.focus>0 and p.client()!=null and p.missing(p.client()).size()==0 or p.cars[4].state=="gone",seen); await snap("at_bay")
	await follow(func(): return p.cars[6].state=="window" and p.cars[6].t>1.2,seen); await snap("overtaken")
	await follow(func(): return p.phase=="board",seen); await snap("board"); p.wait(1); g.tap(423,667); g.go("done"); p.wait(0.8); await snap("done")
func c():
	g.activity = "rush"; p.to_rush(5)
	for t in [20,46,100,140,240]:
		while p.since<t: g._process(1/30.0)
		await snap("idle%d" % t)
	p.walk("pizza"); p.slide = 0; await snap("oven_empty"); p.walk("shaker"); p.slide = 0; await snap("packets"); p.walk("window"); p.slide = 0
	for t in p.TELL.values()+p.OOPS+[p.CAME,p.PLEASE,p.READY,p.FREE,p.HERE]+p.STATIONS.values().map(func(s): return s[1]): g.message(t); g.queue_redraw(); await process_frame
	g.message(p.PLEASE); await snap("long_text")
	for i in 3000:
		if p.phase=="work": g._process(1/30.0)
	await snap("time_up")
