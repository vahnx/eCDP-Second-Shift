# Lists the words of the named Modern activities that a language lacks:  godot --headless --path outputs/source --script work/b33/list.gd -- <file> <language>
extends SceneTree
func _initialize():
	var a = OS.get_cmdline_user_args()
	var m = load("res://main.tscn").instantiate()
	root.add_child(m)
	await process_frame
	await process_frame
	var have = JSON.parse_string(FileAccess.get_file_as_string("res://%s/strings.dat"%a[1]))
	var out = {}
	var seen = {}
	for k in ["mcrib","hotcakes","happy","rush","nuggets","drinks","donuts","wraps","pies","pizza","flurry","shaker"]:
		out[k] = []
		for s in m.kitchens[k].words():
			if not have.has(s) and not seen.has(s):
				seen[s] = true
				out[k].append(s)
	FileAccess.open(a[0],FileAccess.WRITE).store_string(JSON.stringify(out,"",false))
	print("LISTED ",seen.size())
	quit()
