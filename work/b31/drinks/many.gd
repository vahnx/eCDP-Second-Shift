extends SceneTree
# Plays whole shifts with random orders and wants 100 every time: many.gd -- SEED COUNT
func _initialize():
	var a = OS.get_cmdline_user_args()
	seed(int(a[0]))
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.testing = true
	g.set_process(false)
	g.records = ConfigFile.new()
	g.crew.ensure()
	g.set_language("en")
	g.activity = "drinks"
	var ok = 0
	for i in int(a[1]):
		g.kitchens.drinks.run()
		if g.final_score()==100: ok += 1
	print("SEED ",a[0],": ",ok," of ",a[1]," shifts to 100")
	quit()
