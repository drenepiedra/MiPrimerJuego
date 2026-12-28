shader_type canvas_item;

// Destello en cruz del golpe: dos cortes largos que se cruzan y se afinan.

uniform float progress = 0.0;
uniform float angle = 1.4;
uniform float reach = 74.0;
uniform float cells = 200.0;
uniform vec3 one : source_color = vec3(0.35, 0.98, 0.90);
uniform vec3 two : source_color = vec3(1.0, 0.24, 0.40);

vec2 cut(vec2 p, float turn, float len, float wide) {
	vec2 d = vec2(cos(turn), sin(turn));
	float along = abs(dot(p, d)) / len;
	float off = abs(dot(p, vec2(-d.y, d.x)));
	float w = wide * max(0.0, 1.0 - along);
	return vec2(step(off, w) * step(along, 1.0), off / max(w, 0.01));
}

void fragment() {
	vec2 p = floor(UV * cells) + 0.5 - cells * 0.5;
	float open = 1.0 - pow(1.0 - min(progress * 4.0 + 0.45, 1.0), 2.0);
	float thin = 1.0 - smoothstep(0.25, 1.0, progress);
	vec2 a = cut(p, angle, reach * open, 5.0 * thin);
	vec2 b = cut(p, angle + 1.72, reach * 0.62 * open, 4.0 * thin);
	vec3 c = vec3(0.0);
	float alpha = max(a.x, b.x);
	if (b.x > 0.0) c = b.y < 0.5 ? vec3(1.0) : two;
	if (a.x > 0.0) c = a.y < 0.5 ? vec3(1.0) : one;
	float ball = 11.0 * thin * (1.0 - progress * 0.5);
	if (length(p) < ball) { c = vec3(1.0); alpha = 1.0; }
	COLOR = vec4(c, alpha);
}
