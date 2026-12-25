extends SceneTree
# Draws the SOC Guide in one language: ... --script work/b20/shots.gd -- <folder> <language> [all]
# Every page is drawn to see that it fits; only some are saved, or all of them with the word all.
var g
var s
var out
var code
func _initialize():
	var a = OS.get_cmdline_user_args()
	out = a[0]
	code = a[1]
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	run(a.has("all"))
func snap(name,save=true):
	g.queue_redraw()
	await process_frame
	if save:
		await process_frame
		root.get_texture().get_image().save_png("%s/%s_%s.png" % [out,code,name])
func run(all):
	await process_frame
	g.testing = true
	g.set_process(false)
	g.tunes.music(-1)
	g.records.clear()
	g.set_language(code)
	s = g.soc
	g.go("exercise")
	g.tile = "soc"
	g.selected = true
	g.age = 0.1
	await snap("tile")
	g.go("guide")
	s.open()
	s.clock = 30
	await snap("cats")
	s.chosen = 0
	await snap("cats_on")
	s.top = 7
	s.chosen = 10
	await snap("cats_end")
	for c in 11:
		s.open(c)
		await snap("items%02d" % c)
		s.chosen = s.limit()
		s.top = s.limit()
		await snap("items%02d_on" % c)
		for i in s.book[c].items.size():
			s.read(i)
			for p in s.book[c].items[i].pages.size():
				s.page = p
				s.tip = -1
				var id = "%02d%02d%02d" % [c,i,p]
				var keep = all or id in ["000000","000001","000304","000316","010100","010107","020202","050006","070203"]
				await snap("p"+id,keep)
				for k in s.now().get("a",[]).size():
					s.tip = k
					await snap("p%s_%d" % [id,k],keep)
	for p in g.problems:
		print("PROBLEM ",p)
	print("DONE ",code)
	quit()
