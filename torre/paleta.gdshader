shader_type canvas_item;

// Vuelve a pintar la piedra de la torre con los seis tonos del piso: el claroscuro
// del dibujo elige el tono (ver "floor" en mundo/ambiente/estilos.gd).

uniform vec4 tones[6] : source_color;
uniform float low = 0.06;   // luz del dibujo que da el tono mas oscuro
uniform float high = 0.40;  // y la que da el mas claro

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float light = dot(c.rgb, vec3(0.3, 0.59, 0.11));
	float k = clamp((light - low) / (high - low), 0.0, 0.999) * 6.0;
	COLOR = vec4(tones[int(k)].rgb, c.a);
}
