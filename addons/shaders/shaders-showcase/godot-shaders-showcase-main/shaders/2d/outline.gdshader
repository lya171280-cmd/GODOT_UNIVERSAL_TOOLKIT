shader_type canvas_item;
// Contorno 2D con pulso: marca objetos interactuables, seleccionados o con power-up.
// El contorno se dibuja en el margen transparente: la textura necesita al menos width píxeles libres.

uniform vec4 outline_color : source_color = vec4(1.0, 0.9, 0.3, 1.0);
// Grosor en píxeles de la textura.
uniform float width : hint_range(0.0, 16.0) = 4.0;
// 0 = fijo; > 0 hace que el contorno respire.
uniform float pulse_speed : hint_range(0.0, 10.0) = 3.0;
uniform float pulse_min : hint_range(0.0, 1.0) = 0.35;

const vec2 DIRS[8] = {
	vec2(1, 0), vec2(-1, 0), vec2(0, 1), vec2(0, -1),
	vec2(0.707, 0.707), vec2(-0.707, 0.707), vec2(0.707, -0.707), vec2(-0.707, -0.707)
};

void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	float around = 0.0;
	for (int i = 0; i < 8; i++) {
		around = max(around, texture(TEXTURE, UV + DIRS[i] * width * TEXTURE_PIXEL_SIZE).a);
	}
	float pulse = pulse_speed > 0.0 ? mix(pulse_min, 1.0, 0.5 + 0.5 * sin(TIME * pulse_speed)) : 1.0;
	float outline = clamp(around - c.a, 0.0, 1.0) * outline_color.a * pulse;
	// Mezcla "por debajo" del sprite: el contorno solo aparece donde el sprite es transparente.
	COLOR = vec4(mix(outline_color.rgb, c.rgb, c.a), max(c.a, outline));
}
