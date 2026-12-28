shader_type canvas_item;

// Lava de Las Forjas: el dibujo se desliza y se ondula a saltos, como pixel art.

uniform vec2 tile = vec2(128.0);
uniform float flow = 9.0;

void fragment() {
	float t = floor(TIME * 8.0) / 8.0;
	vec2 px = UV / TEXTURE_PIXEL_SIZE;
	px.x += floor(sin(px.y * 0.09 + t * 1.3) * 3.0 + 0.5);
	px.y += floor(sin(px.x * 0.07 + t * 1.1) * 2.0 + t * flow + 0.5);
	vec4 c = texture(TEXTURE, fract((floor(px) + 0.5) / tile));
	float beat = 0.94 + 0.08 * sin(t * 2.4 + px.x * 0.02);
	COLOR = vec4(c.rgb * beat, 1.0);
}
