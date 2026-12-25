extends SceneTree
func _initialize():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_language("fr")
	var seen = []
	for w in g.mgr.words()+g.crew.words():
		if not g.strings.has(w) and not w in seen:
			seen.append(w)
			print("W ",seen.size()," ",JSON.stringify(w))
	quit()
