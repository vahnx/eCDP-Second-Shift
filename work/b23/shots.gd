extends SceneTree
# Draws the moving menus, the opening and the film player in one language: ... --script work/b23/shots.gd -- <folder> <language>
var g
var out
var code
func _initialize():
	var a = OS.get_cmdline_user_args()
	out = a[0]
	code = a[1]
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	run()
func snap(name):
	g.queue_redraw()
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png("%s/%s_%s.png" % [out,code,name])
func frames(n):
	for i in n:
		await process_frame
func run():
	await process_frame
	g.testing = true
	g.set_language(code)
	var f = g.film
	for n in 3:
		f.idle = [260,470,1300][n]
		g.selected = n==1
		g.tile = "exercise"
		g.go("main")
		g.selected = n==1
		g.film.idle = [260,470,1300][n]
		await snap("menu%d" % n)
	g.go("exercise")
	g.selected = true
	f.idle = 43
	await snap("exercise")
	g.go("home")
	await snap("home")
	if code=="en":
		g.go("opening")
		await frames(30)
		await snap("logo1")
		while f.mode!="logo2" or f.frame_no<20: await process_frame
		await snap("logo2")
		while f.mode!="attract" or not f.player.is_playing(): await process_frame
		for n in 3:
			while f.player.is_playing() and f.player.stream_position<[2.6,12.0,29.2][n]: await process_frame
			print("at ",f.player.stream_position," cues ",f.cues," song ",g.tunes.song)
			await snap("film%d" % n)
		while g.state=="opening": await process_frame
		print("then ",g.state," song ",g.tunes.song)
	g.go("guide")
	g.soc.open()
	for c in g.soc.book.size():
		for i in g.soc.book[c].items.size():
			for p in g.soc.book[c].items[i].pages.size():
				var e = g.soc.book[c].items[i].pages[p]
				if e.has("f") and not ResourceLoader.exists("res://films/soc"+e.id+".ogv"):
					print("PROBLEM no film ",e.id)
	g.soc.cat = 0; g.soc.read(3); g.soc.page = 4
	g.soc.play_film()
	await frames(12)
	await snap("title")
	while f.phase!="play": await process_frame
	while f.player.stream_position<4: await process_frame
	await snap("play")
	f.press(Vector2(384,548)); f.release(Vector2(384,548))
	await snap("pause")
	print(f.phase," ",f.player.stream_position)
	f.back_key()
	while g.state=="film": await process_frame
	await snap("page")
	for k in g.problems: print("PROBLEM ",k)
	print("DONE")
	quit()
