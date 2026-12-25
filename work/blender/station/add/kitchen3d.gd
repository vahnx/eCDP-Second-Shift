extends SubViewport
# Draws the 3D props of the original's kitchens over our flat pictures. One screen is 256 x 192 DS pixels, 24 x 18 units,
# seen without perspective, as in the original. The props come from a file made by work/blender/station/export.py.
const UNIT = 0.09375
const LIMIT = 52 # most nodes in a model
const CODE = """shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled, CULLING;
uniform sampler2D tex : filter_nearest, repeat_disable;
uniform vec4 joint[156];
uniform vec4 seen[13];
uniform vec3 dif; uniform vec3 amb; uniform vec3 spe; uniform vec3 emi;
uniform vec2 lights; uniform vec2 again; uniform vec2 flip; uniform vec2 size;
varying vec3 shade;
vec3 lit(vec3 n, vec3 l, vec3 c) {
	float d = max(0.0, -dot(n, l)); float h = max(0.0, -dot(n, (l + vec3(0.0, 0.0, -1.0)) * 0.5));
	return c * (dif * d + amb + spe * max(0.0, 2.0 * h * h - 1.0));
}
void vertex() {
	int i = int(UV2.x + 0.5) * 3; int v = int(UV2.y + 0.5);
	vec4 p = vec4(VERTEX, 1.0); vec4 q = vec4(NORMAL, 0.0);
	vec3 n = normalize(vec3(dot(joint[i], q), dot(joint[i + 1], q), dot(joint[i + 2], q)) + vec3(0.0, 0.0, 1e-6));
	VERTEX = vec3(dot(joint[i], p), dot(joint[i + 1], p), dot(joint[i + 2], p));
	if (seen[v / 4][v % 4] < 0.5) VERTEX = vec3(0.0, 0.0, 9999.0);
	shade = COLOR.a > 0.5 ? COLOR.rgb : lights.x + lights.y < 0.5 ? dif : min(vec3(1.0), emi + lights.x * lit(n, vec3(0.3550, -0.7097, -0.6084), vec3(1.0)) + lights.y * lit(n, vec3(-0.7913, 0.1484, -0.5933), vec3(0.2903)));
}
void fragment() {
	vec2 u = UV / size; vec2 r = fract(u); vec2 m = mix(r, 1.0 - r, step(0.5, fract(u * 0.5)));
	vec2 w = mix(clamp(u, vec2(0.001), vec2(0.999)), mix(r, m, flip), again);
	vec4 c = texture(tex, w);
	if (c.a < 0.5) discard;
	ALBEDO = floor(c.rgb * shade * 63.0 + 0.5) / 63.0;
}"""
var data := {}
var numbers: PackedFloat32Array
var meshes := []
var shaders := {}
var camera := Camera3D.new()
var props := []
class Prop:
	var kit
	var model := 0
	var mesh: MeshInstance3D
	var skins := []
	var joints := [] # numbers of the movements this prop can play
	var shows := []
	var joint := -1
	var show := -1
	var frame := 0.0
	var show_frame := 0.0
	var playing := false
	var looping := false
	var show_playing := false
	var at := Vector3.ZERO # DS pixels, and depth in units
	var turn = null # degrees around x, y and z, or null to keep the movement's own
	var hidden := []
	var dirty := true
	var visible: bool:
		get: return mesh.visible
		set(v): mesh.visible = v
	func place(x, y, z = null):
		var p = Vector3(x, y, at.z if z == null else z)
		dirty = dirty or p != at
		at = p
	func rotate(x, y, z):
		var t = Vector3(x, y, z)
		dirty = dirty or turn != t
		turn = t
	func start(i, play := true, loop := false):
		joint = i
		frame = 0
		playing = play
		looping = loop
		dirty = true
	func reveal(i, play := true):
		show = i
		show_frame = 0
		show_playing = play
		dirty = true
	func hide(list):
		hidden = list
		dirty = true
	func seek(f):
		frame = f
		dirty = true
	func length(): return kit.data.joints[joints[joint]].frames if joint >= 0 else 1
	func done(): return frame >= length() - 1
	func advance(n):
		if playing:
			var before = frame
			frame += n
			if looping: frame = fmod(frame, length())
			else: frame = min(frame, length() - 1)
			dirty = dirty or int(frame) != int(before)
		if show_playing and show >= 0:
			show_frame = min(show_frame + n, kit.data.shows[shows[show]].frames - 1)
			dirty = true
	func update():
		if not dirty: return
		dirty = false
		var m = kit.data.models[model]
		var base = m.rest
		var root = m.root
		var count = int(m.nodes)
		if joint >= 0:
			var j = kit.data.joints[joints[joint]]
			var f = clampi(int(frame), 0, int(j.frames) - 1)
			base = int(j.at) + f * count * 12
			root = kit.numbers.slice(int(j.root) + f * 15, int(j.root) + f * 15 + 15)
		var R: Basis
		if turn != null: R = Basis(Vector3.RIGHT, deg_to_rad(turn.x)) * Basis(Vector3.UP, deg_to_rad(turn.y)) * Basis(Vector3.BACK, deg_to_rad(turn.z))
		else: R = Basis(Vector3(root[3], root[4], root[5]), Vector3(root[6], root[7], root[8]), Vector3(root[9], root[10], root[11]))
		R = R * Basis.from_scale(Vector3(root[12], root[13], root[14]))
		var T = Transform3D(R, Vector3(at.x * UNIT - 12, 9 - at.y * UNIT, at.z))
		var rows := PackedVector4Array()
		rows.resize(156)
		var n: PackedFloat32Array = kit.numbers
		for i in count:
			var o = int(base) + i * 12
			var w = T * Transform3D(Vector3(n[o], n[o+1], n[o+2]), Vector3(n[o+3], n[o+4], n[o+5]), Vector3(n[o+6], n[o+7], n[o+8]), Vector3(n[o+9], n[o+10], n[o+11]))
			for k in 3: rows[i * 3 + k] = Vector4(w.basis.x[k], w.basis.y[k], w.basis.z[k], w.origin[k])
		var seen := PackedVector4Array()
		seen.resize(13)
		var bits = -1
		if show >= 0:
			var s = kit.data.shows[shows[show]]
			bits = int(s.bits[clampi(int(show_frame), 0, int(s.frames) - 1)])
		for i in count:
			var on = (bits >> i) & 1 if show >= 0 else not m.hidden.has(float(i))
			seen[i / 4][i % 4] = 1.0 if on and not hidden.has(i) else 0.0
		for s in skins:
			s.set_shader_parameter("joint", rows)
			s.set_shader_parameter("seen", seen)
func _init(path, large := false):
	size = Vector2i(512, 384) if large else Vector2i(256, 192)
	transparent_bg = true
	own_world_3d = true
	render_target_update_mode = UPDATE_ALWAYS
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 18
	camera.near = 1
	camera.far = 100
	camera.position.z = 70
	add_child(camera)
	var raw = FileAccess.get_file_as_bytes(path)
	raw = raw.slice(4).decompress(raw.decode_u32(0), FileAccess.COMPRESSION_DEFLATE)
	var length = raw.decode_u32(0)
	data = JSON.parse_string(raw.slice(4, 4 + length).get_string_from_utf8())
	numbers = raw.slice(4 + length).to_float32_array()
	var pictures = []
	for p in data.pictures:
		var im = Image.new()
		im.load_png_from_buffer(Marshalls.base64_to_raw(p.png))
		pictures.append(ImageTexture.create_from_image(im))
	for m in data.models:
		var mesh = ArrayMesh.new()
		var skins = []
		for s in m.surfaces:
			var a = []
			a.resize(Mesh.ARRAY_MAX)
			var v = PackedVector3Array(); var n = PackedVector3Array(); var c = PackedColorArray(); var u = PackedVector2Array(); var k = PackedVector2Array()
			for i in int(s.count):
				var o = int(s.at) + i * 13
				v.append(Vector3(numbers[o], numbers[o+1], numbers[o+2]))
				n.append(Vector3(numbers[o+3], numbers[o+4], numbers[o+5]))
				c.append(Color(max(0, numbers[o+6]), max(0, numbers[o+7]), max(0, numbers[o+8]), 1.0 if numbers[o+6] >= 0 else 0.0))
				u.append(Vector2(numbers[o+9], numbers[o+10]))
				k.append(Vector2(numbers[o+11], numbers[o+12]))
			a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_COLOR] = c; a[Mesh.ARRAY_TEX_UV] = u; a[Mesh.ARRAY_TEX_UV2] = k
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
			var cull = ["cull_disabled", "cull_front", "cull_back", "cull_disabled"][int(s.cull)]
			if not shaders.has(cull):
				shaders[cull] = Shader.new()
				shaders[cull].code = CODE.replace("CULLING", cull)
			var q = ShaderMaterial.new()
			q.shader = shaders[cull]
			q.set_shader_parameter("tex", pictures[int(s.picture)])
			for w in ["dif", "amb", "spe", "emi"]: q.set_shader_parameter(w, Vector3(s[w][0], s[w][1], s[w][2]))
			q.set_shader_parameter("lights", Vector2(int(s.lights) & 1, int(s.lights) >> 1 & 1))
			q.set_shader_parameter("again", Vector2(s.repeat[0], s.repeat[1]))
			q.set_shader_parameter("flip", Vector2(s.flip[0], s.flip[1]))
			q.set_shader_parameter("size", Vector2(s.size[0], s.size[1]))
			skins.append(q)
		mesh.custom_aabb = AABB(Vector3(-999, -99, -99), Vector3(1998, 198, 198))
		meshes.append([mesh, skins])
func add(model, joints := [], shows := [], z := 0.0) -> Prop:
	var p = Prop.new()
	p.kit = self
	p.model = model
	p.joints = joints
	p.shows = shows
	p.at.z = z
	p.mesh = MeshInstance3D.new()
	p.mesh.mesh = meshes[model][0]
	for i in meshes[model][1].size():
		var s = meshes[model][1][i].duplicate()
		p.mesh.set_surface_override_material(i, s)
		p.skins.append(s)
	add_child(p.mesh)
	props.append(p)
	return p
func scroll(x): camera.position.x = x * UNIT # station scroll in DS pixels
func advance(n):
	for p in props: p.advance(n)
func update():
	for p in props:
		if p.visible: p.update()
