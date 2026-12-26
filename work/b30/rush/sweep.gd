extends SceneTree
# Plays Drive-Thru Rush with many shuffles and expects 100 points each time. Arguments after --: first seed, number of seeds,
# and to see the balance: seconds between two actions; then it prints points and times instead.
func _initialize():
	var a = OS.get_cmdline_user_args()
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.testing = true
	g.set_process(false)
	g.records = ConfigFile.new()
	g.crew.ensure()
	g.activity = "rush"
	if a.size()>2:
		for s in range(int(a[0]),int(a[0])+int(a[1])):
			var r = g.kitchens.rush
			r.begin_test(s)
			r.play(Callable(),float(a[2]))
			print("PACE ",a[2]," s: ",g.final_score()," points, ",r.result(),", shift left ",int(r.left))
		quit()
		return
	var bad = 0
	for s in range(int(a[0]),int(a[0])+int(a[1])): bad += int(not g.kitchens.rush.perfect(s))
	print("SWEEP from ",a[0],": ",a[1]," shifts, ",bad," not perfect")
	quit(bad)
