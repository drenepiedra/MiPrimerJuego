shader_type canvas_item;

// Agua de las trincheras inundadas: tonos planos y reflejos que corren a saltos.

uniform vec2 size = vec2(500.0, 120.0);
uniform vec3 deep : source_color = vec3(0.055, 0.25, 0.37);
uniform vec3 mid : source_color = vec3(0.07, 0.31, 0.40);
uniform vec3 light : source_color = vec3(0.13, 0.52, 0.56);
uniform vec3 spark : source_color = vec3(0.72, 0.98, 0.90);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0)), f.x), f.y);
}

void fragment() {
	vec2 px = floor(UV * size * 0.5);
	float t = floor(TIME * 9.0) / 9.0;
	float a = noise(px * vec2(0.055, 0.11) + vec2(t * 0.5, t * 0.16));
	float b = noise(px * vec2(0.09, 0.17) - vec2(t * 0.42, -t * 0.1) + 30.0);
	float wave = 1.0 - abs(a - b) * 4.0;
	vec3 c = mix(deep, mid, step(0.45, a));
	c = mix(c, light, step(0.72, wave) * step(0.42, a));
	c = mix(c, spark, step(0.95, wave) * step(0.60, b));
	COLOR = vec4(c, 1.0);
}
