extends Node2D
# The lamps in START! and FINISH! for the languages whose words the game writes itself. A child of main.gd, so that
# the shader only touches these letters.
var words = []

func _init():
	var shader = Shader.new()
	shader.code = """shader_type canvas_item;
varying vec2 at;
void vertex() { at = VERTEX; }
void fragment() {
	vec2 cell = mod(at,4.0);
	if (cell.x<2.0 && cell.y<2.0) COLOR.rgb = vec3(1.0,0.88,0.94);
}"""
	material = ShaderMaterial.new()
	material.shader = shader

func clear():
	if words.size()>0:
		words.clear()
		queue_redraw()

func show_words(text,at,font,size,color,center,stretch):
	# center is not zero for FINISH!, which opens up around it.
	words.append([text,at,font,size,color,center,stretch])
	queue_redraw()

func _draw():
	for w in words:
		if w[5]!=Vector2.ZERO:
			draw_set_transform(Vector2(130,574-40*w[6]),0,Vector2(1,w[6]))
		# A thin outline in the same colour makes the strokes heavy enough for the lamps.
		draw_string_outline(w[2],w[1],w[0],HORIZONTAL_ALIGNMENT_LEFT,-1,w[3],7,w[4])
		draw_string(w[2],w[1],w[0],HORIZONTAL_ALIGNMENT_LEFT,-1,w[3],w[4])
		draw_set_transform(Vector2.ZERO)
