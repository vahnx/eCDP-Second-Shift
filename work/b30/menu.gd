extends SceneTree
# Pictures of both pages of Modern's menu: godot --path <project> --script <this file> -- <output folder>
func _initialize():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.testing = true
	g.set_process(false)
	g.records = ConfigFile.new()
	g.crew.ensure()
	g.set_language("en")
	g.go("modern")
	for i in 2:
		g.kitchens.mcrib.g.modern.sheet = i
		g.queue_redraw()
		await process_frame
		await process_frame
		root.get_texture().get_image().save_png("%s/menu%d.png" % [OS.get_cmdline_user_args()[0],i+1])
	quit()
