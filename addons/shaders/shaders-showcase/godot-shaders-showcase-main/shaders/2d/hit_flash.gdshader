shader_type canvas_item;
// Flash de golpe: tiñe todo el sprite de un color y respeta su silueta.
// Animá flash_amount de 1 a 0 en ~0.1 s con un Tween al recibir daño.

uniform vec4 flash_color : source_color = vec4(1.0);
uniform float flash_amount : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	c.rgb = mix(c.rgb, flash_color.rgb, flash_amount);
	COLOR = c;
}
