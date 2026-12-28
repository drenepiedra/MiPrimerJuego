shader_type canvas_item;

// Contorno claro de un pixel del dibujo (el dibujo viene ampliado x2) y blanco
// total al recibir un golpe.

uniform vec4 line : source_color = vec4(0.0);
uniform float white = 0.0;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 s = TEXTURE_PIXEL_SIZE * 2.0;
	float near = max(max(texture(TEXTURE, UV + vec2(s.x, 0.0)).a, texture(TEXTURE, UV - vec2(s.x, 0.0)).a),
		max(texture(TEXTURE, UV + vec2(0.0, s.y)).a, texture(TEXTURE, UV - vec2(0.0, s.y)).a));
	if (c.a < 0.5 && near > 0.5 && line.a > 0.0) {
		COLOR = line;
	} else {
		COLOR = vec4(mix(COLOR.rgb, vec3(1.0), white), COLOR.a);
	}
}
