shader_type canvas_item;

// Coordinates inside the guardian's standing portrait in the 3 × 2 atlas.
uniform float stride = 0.0;
uniform float pace = 0.0;

varying vec4 tint;
void vertex() {
	tint = COLOR;
}

void fragment() {
	vec2 cell = vec2(3.0, 2.0);
	vec2 portrait = UV * cell;
	vec2 source = UV;
	if (portrait.x < 1.0 && portrait.y < 1.0 && pace > 0.0) {
		float boots = smoothstep(0.61, 0.88, portrait.y);
		float leg = mix(-1.0, 1.0, smoothstep(0.46, 0.56, portrait.x));
		float swing = sin(stride) * leg;
		float lifted = max(0.0, cos(stride) * leg);
		vec2 offset = vec2(0.078 * swing, -0.055 * lifted * lifted);
		source = clamp(portrait - boots * pace * offset, vec2(0.001), vec2(0.999)) / cell;
	}
	COLOR = texture(TEXTURE, source) * tint;
}
