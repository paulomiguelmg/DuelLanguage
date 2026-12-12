shader_type canvas_item;
uniform int world = 0;

void fragment() {
	vec2 uv = UV;
	vec3 paint = texture(TEXTURE, uv).rgb;
	float water = smoothstep(0.06, 0.33, paint.b-paint.r) * smoothstep(0.02,0.18,paint.g-paint.r);
	float mask = water * max(smoothstep(0.62,0.75,uv.y),1.0-smoothstep(0.15,0.28,uv.y));
	uv.x += mask * 0.0009*sin(uv.y*150.0+TIME*1.7);
	uv.y += mask * 0.0005*cos(uv.x*100.0+TIME*1.4);
	vec3 scene = texture(TEXTURE,uv).rgb;
	if (world == 1) {
		float mist = sin(uv.x*12.0 + TIME*0.29) * 0.024 + sin(uv.x*21.0 - TIME*0.42) * 0.016;
		float fog = 1.0 - smoothstep(0.01,0.22,abs(uv.y - 0.31 + mist));
		scene = mix(scene * vec3(0.64,0.85,0.97),vec3(0.70,0.87,0.98),0.11+fog*0.40);
	} else if (world == 2) {
		scene = scene * vec3(0.64,0.55,0.91) + vec3(0.07,0.025,0.14);
	} else if (world == 3) {
		float glow = 1.0 - smoothstep(0.0,0.24,length((uv-vec2(0.88,0.27))*vec2(1.78,1.0)));
		scene = mix(scene * vec3(1.0,0.74,0.60),vec3(1.0,0.61,0.23),glow*0.43);
	}
	COLOR = vec4(scene,1.0);
}