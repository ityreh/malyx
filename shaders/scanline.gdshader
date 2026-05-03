shader_type canvas_item;

void fragment() {
	// 1px scanlines every 3px, alpha 0.012, black
	float on = step(mod(floor(FRAGCOORD.y), 3.0), 0.5) * 0.012;
	COLOR = vec4(0.0, 0.0, 0.0, on);
}
