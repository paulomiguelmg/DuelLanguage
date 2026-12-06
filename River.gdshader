shader_type canvas_item;
void fragment() {
	vec2 uv = UV;
	vec3 paint = texture(TEXTURE, uv).rgb;
	float water = smoothstep(0.06, 0.33, paint.b-paint.r) * smoothstep(0.02,0.18,paint.g-paint.r);
	float mask = water * max(smoothstep(0.62,0.75,uv.y),1.0-smoothstep(0.15,0.28,uv.y));
	uv.x += mask * 0.0009*sin(uv.y*150.0+TIME*1.7);
	uv.y += mask * 0.0005*cos(uv.x*100.0+TIME*1.4);
	COLOR = texture(TEXTURE,uv);
}