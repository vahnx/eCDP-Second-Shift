extends Node2D
# Live test: basket.glb over the kitchen picture. Drag it; it pours over the tray at the left.
# --shots  same frames as the original, saved to user://   --speed  frame times   --follow  does it keep up with the finger
var view := SubViewport.new()
var world := Node3D.new()
var player: AnimationPlayer
var motion: Dictionary
var rest: Vector3
var start: Transform3D # the basket at frame 0 of the pour
var pouring := -1.0
var held := false
var args := OS.get_cmdline_user_args()
var times := []
var copies := []
func _ready():
	motion = JSON.parse_string(FileAccess.get_file_as_string("res://motion.json"))
	var last = motion.pour[-1].at
	rest = Vector3(last[0], -last[1], 0)
	var ds = "--ds" in args # the DS's own 256 x 192, shown enlarged like the rest of the original art
	view.size = Vector2i(256, 192) if ds else Vector2i(512, 384)
	view.transparent_bg = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(view)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 192
	cam.position = Vector3(128, -96, 600)
	cam.far = 2000
	view.add_child(cam)
	view.add_child(world)
	player = add_basket(world)
	picture("bg_table", 384)
	var t := TextureRect.new()
	t.texture = view.get_texture()
	t.position = Vector2(0, 384)
	t.scale = Vector2(2, 2) if ds else Vector2(1, 1)
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(t)
	picture("scoop", 384)
	pose(0)
	start = world.find_child("basket", true, false).transform
	if "--shots" in args: shots()
	elif "--follow" in args: follow()
	elif "--speed" in args or OS.has_feature("web"): speed()
	else: carry(Vector2(68, 100))
func add_basket(parent) -> AnimationPlayer:
	var s = load("res://basket.glb").instantiate()
	parent.add_child(s)
	for m in s.find_children("*", "MeshInstance3D", true, false):
		for i in m.mesh.get_surface_count():
			var k := ShaderMaterial.new()
			k.shader = load("res://ds.gdshader")
			k.set_shader_parameter("tex", load("res://basket.png"))
			k.set_shader_parameter("lit", m.mesh.surface_get_material(i).resource_name == "steel")
			m.set_surface_override_material(i, k)
	return s.find_child("AnimationPlayer", true, false)
func picture(name, y):
	var s := Sprite2D.new()
	s.texture = load("res://%s.png" % name)
	s.centered = false
	s.scale = Vector2(2, 2)
	s.position.y = y
	add_child(s)
func pose(f, p := player):
	p.play(p.get_animation_list()[0])
	p.seek(f / 60.0, true)
	p.pause()
# The basket upright in the hand with its bottom front edge at a DS position; it turns with x as in the original.
func carry(at: Vector2):
	pose(0)
	var b := Basis(Vector3.RIGHT, deg_to_rad(7)) * Basis(Vector3.UP, deg_to_rad(at.x / 16.0 - 8.0))
	world.transform = Transform3D(b, Vector3(at.x, -at.y, 0)) * start.affine_inverse()
func _input(e):
	if e is InputEventMouseButton: held = e.pressed
	if held and pouring < 0 and e is InputEventMouse:
		var p = Vector2(e.position.x / 2, (e.position.y - 384) / 2 + 30)
		carry(p)
		if p.y > 150 and p.x < 110:
			pouring = 0
			world.transform = Transform3D(Basis(), rest)
	elif not held and pouring > 84: pouring = -1
func _process(d):
	if pouring >= 0:
		pouring += d * 60
		pose(min(pouring, 84))
func grab() -> Image:
	await RenderingServer.frame_post_draw
	return get_window().get_texture().get_image()
func shots():
	var to = "user://shots_ds/" if "--ds" in args else "user://shots/"
	DirAccess.make_dir_recursive_absolute(to)
	for r in motion.carry:
		carry(Vector2(r.at[0], r.at[1]))
		var R = r.R
		world.transform = Transform3D(Basis(Vector3(R[0][0],R[1][0],R[2][0]),Vector3(R[0][1],R[1][1],R[2][1]),Vector3(R[0][2],R[1][2],R[2][2])), Vector3(r.at[0], -r.at[1], 0)) * start.affine_inverse()
		(await grab()).save_png(to + r.picture + ".png")
	world.transform = Transform3D(Basis(), rest)
	for r in motion.pour:
		pose(r.frame)
		(await grab()).save_png(to + r.picture + ".png")
	print("SHOTS ", ProjectSettings.globalize_path("user://shots"))
	get_tree().quit()
func follow():
	# Move the basket, take the picture of that same frame, and see where the grey rim starts.
	var worst = 0
	for x in [60, 90, 140, 75, 200, 110, 160]:
		carry(Vector2(x, 90))
		var im = await grab()
		var s = view.get_texture().get_image()
		var left = 999
		for px in range(512):
			for y in range(384):
				if s.get_pixel(px, y).a > .5: left = min(left, px)
		var want = 0
		if copies.is_empty(): copies = [left - x * 2]
		want = x * 2 + copies[0]
		worst = max(worst, abs(left - want))
		print("FOLLOW x ", x * 2, " left edge ", left, " expected ", want, " +- 6 for the turn")
	print("FOLLOW largest difference ", worst)
	get_tree().quit()
func speed():
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var players = [player]
	world.transform = Transform3D(Basis(), rest)
	for many in [0, 1, 4, 12]:
		while players.size() < many:
			var w := Node3D.new()
			w.position = rest + Vector3(12 * players.size(), 6 * players.size(), 0)
			view.add_child(w)
			players.append(add_basket(w))
		world.visible = many > 0
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS if many else SubViewport.UPDATE_DISABLED
		for i in 20: await get_tree().process_frame
		var list = []
		var t = Time.get_ticks_usec()
		var began = t
		var n = 0
		while Time.get_ticks_usec() - began < 4000000:
			for p in players.slice(0, many): pose(n % 85, p)
			await get_tree().process_frame
			var q = Time.get_ticks_usec()
			list.append((q - t) / 1000.0)
			t = q
			n += 1
		list.sort()
		print("SPEED baskets ", many, " frames ", n, " average ms ", snapped(4000.0 / n, .01), " slowest 1% ms ", snapped(list[int(list.size() * .99)], .01), " draw calls ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	print("SPEED renderer ", RenderingServer.get_video_adapter_name())
	if not OS.has_feature("web"): get_tree().quit()
