shader_type canvas_item;

// Media luna del tajo, a pixeles gruesos. "progress" va de 0 a 1.

uniform float progress = 0.0;
uniform float aim = 0.0;
uniform float side = 1.0;
uniform float radius = 40.0;
uniform float cells = 128.0;
uniform vec3 core : source_color = vec3(1.0, 1.0, 1.0);
uniform vec3 body : source_color = vec3(0.45, 0.98, 0.92);
uniform vec3 edge : source_color = vec3(0.98, 0.20, 0.36);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9, 78.2))) * 43758.5);
}

void fragment() {
	vec2 cell = floor(UV * cells);
	vec2 p = cell + 0.5 - cells * 0.5;
	float r = length(p);
	float a = mod(atan(p.y, p.x) - aim + PI, TAU) - PI;
	a *= side;
	float head = mix(-1.5, 1.35, 1.0 - pow(1.0 - min(progress * 2.2, 1.0), 3.0));
	float tail = mix(-1.6, 1.2, smoothstep(0.30, 1.0, progress));
	float k = (a - tail) / max(head - tail, 0.01);
	float along = clamp(k, 0.0, 1.0);
	float wide = 17.0 * pow(along, 0.8) * (1.0 - smoothstep(0.86, 1.0, along)) * (1.0 - 0.6 * progress);
	float depth = radius - r;
	float inside = step(0.0, k) * step(k, 1.0) * step(0.0, depth) * step(depth, wide);
	// Se deshace por la cola.
	inside *= step(progress * 1.25 - 0.45 - along * 0.35, hash(floor(cell / 2.0)));
	float d = depth / max(wide, 0.01);
	vec3 c = d < 0.34 ? core : (d < 0.72 ? body : edge);
	COLOR = vec4(c, inside);
}
