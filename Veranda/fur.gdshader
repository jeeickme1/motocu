shader_type canvas_item;

// Keep the fine translucent tips, discard the faint paper haze on Lio's sheet.
uniform float cutoff = 0.1;
void fragment() {
	COLOR.a = smoothstep(cutoff, 0.92, COLOR.a);
}
