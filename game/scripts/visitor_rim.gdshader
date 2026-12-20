shader_type canvas_item;
void fragment() {
	vec2 step_uv = TEXTURE_PIXEL_SIZE * 4.5;
	vec4 base = texture(TEXTURE, UV);
	float edge = max(texture(TEXTURE, UV - step_uv).a, texture(TEXTURE, UV + step_uv).a);
	edge = max(edge, texture(TEXTURE, UV + vec2(step_uv.x, -step_uv.y)).a);
	edge = max(edge, texture(TEXTURE, UV + vec2(-step_uv.x, step_uv.y)).a);
	vec3 gold = vec3(1., 0.90, 0.68);
	COLOR = vec4(mix(gold, COLOR.rgb, base.a), max(COLOR.a, edge * 0.78));
}
