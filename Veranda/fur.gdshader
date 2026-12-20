shader_type canvas_item;

uniform float silver = 0.0;
uniform float cutoff = 0.1;
// Positive converts Lio's green leaves to gold, negative converts Pip's gold to green.
uniform int leaves = 0;

void fragment() {
	COLOR.a = smoothstep(cutoff, 0.92, COLOR.a);
	if (leaves != 0) {
		vec3 c = COLOR.rgb;
		vec2 cell = fract(UV * 3.0);
		float lightness = dot(c, vec3(0.299, 0.587, 0.114));
		float chroma = max(c.r - c.b, 0.001);
		float leaf = smoothstep(0.53, 0.78, (c.g - c.b) / chroma);
		leaf *= smoothstep(0.04, 0.12, chroma);
		// Isolate the head from the curled fern tail.
		leaf *= 1.0 - smoothstep(0.49, 0.68, cell.y);
		if (leaves > 0) {
			COLOR.rgb = mix(c, vec3(1.76, 1.16, 0.22)*lightness, leaf);
		} else {
			COLOR.rgb = mix(c, vec3(0.65, 0.73, 0.29)*lightness, leaf);
		}
	}
	COLOR.rgb = mix(COLOR.rgb, vec3(0.96, 0.93, 0.83), silver);
}
