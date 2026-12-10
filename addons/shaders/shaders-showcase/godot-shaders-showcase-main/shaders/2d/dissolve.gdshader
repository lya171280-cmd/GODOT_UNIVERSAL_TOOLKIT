shader_type canvas_item;
// Disolución con borde brillante: el sprite desaparece siguiendo una textura de ruido.
// Usos: enemigo que muere, plataforma que se rompe, teletransporte, aparición.

// 0 = entero, 1 = desaparecido.
uniform float progress : hint_range(0.0, 1.0) = 0.0;
// Ruido en escala de grises (NoiseTexture2D con FastNoiseLite sirve).
uniform sampler2D noise_texture : repeat_enable;
uniform float noise_scale : hint_range(0.25, 4.0) = 1.0;
// Ancho del borde, en unidades del ruido (0-1).
uniform float edge_width : hint_range(0.0, 0.3) = 0.08;
uniform vec4 edge_color : source_color = vec4(1.0, 0.55, 0.1, 1.0);
// > 1 hace que el borde brille con Glow (solo si el entorno lo usa).
uniform float edge_intensity : hint_range(1.0, 4.0) = 1.5;

void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	float n = texture(noise_texture, UV * noise_scale).r;
	// Corre el umbral para que en 0 no haya borde y en 1 no quede nada.
	float cut = mix(-edge_width, 1.0, progress);
	float alive = step(cut, n);
	float edge = alive * (1.0 - step(cut + edge_width, n));
	c.rgb = mix(c.rgb, edge_color.rgb * edge_intensity, edge);
	c.a *= alive;
	COLOR = c;
}
