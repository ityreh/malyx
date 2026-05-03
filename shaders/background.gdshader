shader_type canvas_item;

void fragment() {
	float y = UV.y;

	// Linear gradient base: #080a0e → #0e1015 → #1e1208
	// Split: 0→0.6 maps to first two stops, 0.6→1.0 maps to last two.
	vec3 col_top    = vec3(0.031, 0.039, 0.055);  // #080a0e
	vec3 col_mid    = vec3(0.055, 0.063, 0.082);  // #0e1015
	vec3 col_bottom = vec3(0.118, 0.071, 0.031);  // #1e1208

	vec3 base;
	if (y < 0.6) {
		base = mix(col_top, col_mid, y / 0.6);
	} else {
		base = mix(col_mid, col_bottom, (y - 0.6) / 0.4);
	}

	// Radial cool wash — oklch(0.14 0.012 250) ≈ #161b22
	// Center UV(0.5, 0.3), ellipse 0.6×0.5
	vec2 cool_center = vec2(0.5, 0.3);
	vec2 cool_uv = (UV - cool_center) / vec2(0.6, 0.5);
	float cool_dist = length(cool_uv);
	float cool_mask = smoothstep(1.0, 0.0, cool_dist);
	vec3 cool_color = vec3(0.086, 0.106, 0.133);  // #161b22
	base = mix(base, cool_color, cool_mask * 0.55);

	// Radial warm ember glow — below screen at UV(0.5, 1.1)
	// Ellipse 0.8×0.6, color #3c1806 at 0.55 alpha, additive
	vec2 emb_center = vec2(0.5, 1.1);
	vec2 emb_uv = (UV - emb_center) / vec2(0.8, 0.6);
	float emb_dist = length(emb_uv);
	float emb_mask = smoothstep(1.0, 0.0, emb_dist) * 0.55;
	vec3 emb_color = vec3(0.235, 0.094, 0.024);  // #3c1806
	base = base + emb_color * emb_mask;

	COLOR = vec4(base, 1.0);
}
