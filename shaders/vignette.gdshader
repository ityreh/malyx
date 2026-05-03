shader_type canvas_item;

void fragment() {
	// Dark elliptical vignette — alpha 0 at center, 0.92 at corners
	vec2 center = vec2(0.5, 0.5);
	vec2 vig_uv = (UV - center) / vec2(0.7, 0.7);
	float vig_dist = length(vig_uv);
	float vig_alpha = smoothstep(0.0, 1.0, vig_dist * vig_dist) * 0.92;

	// Warm ember bloom at bottom-center UV(0.5, 1.0)
	// EMBER_DEEP = #9c7e3a, radius 0.4×0.3, intensity 0.25
	vec2 bloom_center = vec2(0.5, 1.0);
	vec2 bloom_uv = (UV - bloom_center) / vec2(0.4, 0.3);
	float bloom_dist = length(bloom_uv);
	float bloom_mask = smoothstep(1.0, 0.0, bloom_dist) * 0.25;
	vec3 ember_deep = vec3(0.612, 0.494, 0.227);  // #9c7e3a

	// Composite: dark vignette + warm ember bloom
	vec3 vignette_color = vec3(0.0, 0.0, 0.0);
	vec3 final_color = mix(vignette_color, ember_deep, bloom_mask);
	float final_alpha = max(vig_alpha, bloom_mask);

	COLOR = vec4(final_color, final_alpha);
}
