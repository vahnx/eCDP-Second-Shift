extends SceneTree
# Only the tests of Drinks & Coffee: a few seconds. The whole project: work/b31/sync.sh drinks test.
func _initialize():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.testing = true
	g.set_process(false)
	g.records = ConfigFile.new()
	g.crew.ensure()
	g.set_language("en")
	print("QUICK ",g.kitchens.drinks.test())
	quit()
