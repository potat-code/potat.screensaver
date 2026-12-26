shader_type canvas_item;

void fragment() {
	float brightness = UV.x * 0.5 + 0.5;
	brightness *= 0.1;
	
	COLOR = vec4(
		COLOR.r + (1.0 - COLOR.r) * brightness,
		COLOR.g + (1.0 - COLOR.g) * brightness,
		COLOR.b + (1.0 - COLOR.b) * brightness,
		1
	);
}
