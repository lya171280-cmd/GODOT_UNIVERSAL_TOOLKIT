shader_type canvas_item;
// Viento: mece la parte de arriba del sprite y deja la base fija (pasto, plantas, banderas, pelo).
// Desplaza los píxeles en horizontal según la altura (no los vértices: un sprite tiene solo 4 y
// se inclinaría entero en vez de curvarse). La textura necesita margen a los lados para no recortar.
// Cada instancia se desfasa según su posición en el mundo: un campo de pasto no se mueve en bloque.

// Desplazamiento máximo de la punta, en píxeles de la textura.
uniform float strength : hint_range(0.0, 48.0) = 14.0;
// Radianes por segundo.
uniform float speed : hint_range(0.0, 8.0) = 2.0;
// Cuánto cambia la fase entre sprites vecinos.
uniform float world_phase : hint_range(0.0, 0.1) = 0.02;
// Ráfagas: segunda onda más lenta que se suma a la principal.
uniform float gust : hint_range(0.0, 1.0) = 0.4;
// Altura (UV.y) de la base fija: 1 = borde inferior.
uniform float anchor : hint_range(0.0, 1.0) = 1.0;

varying float v_phase;

void vertex() {
	v_phase = MODEL_MATRIX[3].x * world_phase;
}

void fragment() {
	float wave = sin(TIME * speed + v_phase) + gust * sin(TIME * speed * 0.37 + v_phase * 2.0);
	float h = clamp((anchor - UV.y) / max(anchor, 0.001), 0.0, 1.0);
	// h al cuadrado: la base casi no se mueve y la punta se curva.
	float px = wave * strength * h * h;
	COLOR = texture(TEXTURE, UV - vec2(px * TEXTURE_PIXEL_SIZE.x, 0.0)) * COLOR;
}
