shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// The DS multiplies texture and light on screen values; the two lights are those of the original kitchens.
uniform sampler2D tex : filter_nearest, repeat_disable;
uniform bool lit = true;
varying vec3 n;
void vertex() { n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() {
	vec4 c = texture(tex, UV);
	if (c.a < 0.5) discard;
	vec3 m = n.z < 0.0 ? -n : n; // both sides of a face are lit; the camera looks straight along z
	if (lit) c.rgb *= min(1.0, 0.38 + clamp(dot(m, vec3(-0.355, 0.710, 0.609)) * 0.78, 0.0, 1.0) + clamp(dot(m, vec3(0.791, -0.148, 0.592)) * 0.26, 0.0, 1.0));
	// a SubViewport shown on the 2D screen keeps these values as they are
	ALBEDO = c.rgb;
}
