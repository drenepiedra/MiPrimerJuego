shader_type canvas_item;

// Convierte el dibujo en una silueta clara que conserva los detalles;
// el color y la transparencia vienen de "modulate", que cambia player.gd.
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float light = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
	COLOR = vec4(tint.rgb * (0.25 + 1.1 * light), tex.a * tint.a);
}
