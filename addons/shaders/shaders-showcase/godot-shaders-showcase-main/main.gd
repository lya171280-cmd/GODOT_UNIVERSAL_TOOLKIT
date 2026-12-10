extends Control
## Showcase: lista de shaders a la izquierda, demo al centro y un control por uniform a la derecha.
## Para sumar un shader: agregá una entrada a SHADERS. Los controles salen solos de sus uniforms.
## Captura para el README: godot --path . -- --capture (guarda docs/<id>.png y sale).

const SHADERS := [
	{
		"id": "dissolve", "name": "Disolución", "path": "res://shaders/2d/dissolve.gdshader",
		"tex": "res://assets/slime.svg", "anim": "progress", "mode": "pingpong",
		"desc": "El sprite desaparece siguiendo un ruido, con borde brillante. Muerte, ruptura, teletransporte.",
	},
	{
		"id": "hit_flash", "name": "Flash de golpe", "path": "res://shaders/2d/hit_flash.gdshader",
		"tex": "res://assets/slime.svg", "anim": "flash_amount", "mode": "pulse",
		"desc": "Tiñe la silueta al recibir daño. Se anima con un Tween de 1 a 0 en ~0.1 s.",
	},
	{
		"id": "outline", "name": "Contorno con pulso", "path": "res://shaders/2d/outline.gdshader",
		"tex": "res://assets/slime.svg", "anim": "", "mode": "",
		"desc": "Contorno que respira: objetos interactuables, selección o power-up.",
	},
	{
		"id": "wind_sway", "name": "Viento", "path": "res://shaders/2d/wind_sway.gdshader",
		"tex": "res://assets/plant.svg", "anim": "", "mode": "",
		"desc": "Mece la punta y deja la base fija. Cada instancia se desfasa según su posición.",
	},
]

var _mat: ShaderMaterial
var _anim_range := Vector2.ZERO
var _anim_slider: HSlider
var _anim_label: Label
var _current := {}
var _t := 0.0

@onready var _list: ItemList = %List
@onready var _demo: TextureRect = %Demo
@onready var _params: VBoxContainer = %Params
@onready var _title: Label = %Title
@onready var _desc: Label = %Desc
@onready var _auto: CheckBox = %Auto


func _ready() -> void:
	for s in SHADERS:
		_list.add_item(s.name)
	_list.item_selected.connect(_select)
	_list.select(0)
	_select(0)
	if "--capture" in OS.get_cmdline_user_args():
		_capture_all()


func _process(delta: float) -> void:
	if not _auto.button_pressed or _current.anim == "":
		return
	_t += delta
	var k: float
	if _current.mode == "pulse":
		k = pow(1.0 - fmod(_t * 0.8, 1.0), 6.0)  # golpe seco y caída rápida, una vez por segundo y algo
	else:
		k = 0.5 - 0.5 * cos(_t * 1.2)
	var v := lerpf(_anim_range.x, _anim_range.y, k)
	_mat.set_shader_parameter(_current.anim, v)
	if _anim_slider:
		_anim_slider.set_value_no_signal(v)
		_anim_label.text = "%s: %.2f" % [_current.anim, v]


func _select(i: int) -> void:
	_current = SHADERS[i]
	_t = 0.0
	_mat = ShaderMaterial.new()
	_mat.shader = load(_current.path)
	_demo.texture = load(_current.tex)
	_demo.material = _mat
	_title.text = _current.name
	_desc.text = _current.desc
	_auto.visible = _current.anim != ""
	_build_params()


func _build_params() -> void:
	for c in _params.get_children():
		c.queue_free()
	_anim_slider = null
	_anim_label = null
	for u in _mat.shader.get_shader_uniform_list():
		var uname: String = u.name
		var value = RenderingServer.shader_get_parameter_default(_mat.shader.get_rid(), uname)
		match u.type:
			TYPE_FLOAT:
				_add_slider(uname, value, u.hint_string)
			TYPE_COLOR:
				_add_color(uname, value)
			TYPE_OBJECT:
				# Los samplers del showcase son ruido; en un juego se asigna la textura que haga falta.
				_mat.set_shader_parameter(uname, _make_noise())


func _add_slider(uname: String, value, hint: String) -> void:
	var r := hint.split(",")
	var lo := float(r[0]) if r.size() > 1 else 0.0
	var hi := float(r[1]) if r.size() > 1 else 1.0
	var label := Label.new()
	var slider := HSlider.new()
	slider.min_value = lo
	slider.max_value = hi
	slider.step = (hi - lo) / 200.0
	slider.value = value if value != null else lo
	label.text = "%s: %.2f" % [uname, slider.value]
	slider.value_changed.connect(func(v: float) -> void:
		_mat.set_shader_parameter(uname, v)
		label.text = "%s: %.2f" % [uname, v])
	_params.add_child(label)
	_params.add_child(slider)
	if uname == _current.anim:
		_anim_slider = slider
		_anim_label = label
		_anim_range = Vector2(lo, hi)


func _add_color(uname: String, value) -> void:
	var label := Label.new()
	label.text = uname
	var picker := ColorPickerButton.new()
	picker.color = value if value != null else Color.WHITE
	picker.custom_minimum_size.y = 28
	picker.color_changed.connect(func(c: Color) -> void: _mat.set_shader_parameter(uname, c))
	_params.add_child(label)
	_params.add_child(picker)


func _make_noise() -> NoiseTexture2D:
	var n := NoiseTexture2D.new()
	n.width = 256
	n.height = 256
	n.seamless = true
	n.noise = FastNoiseLite.new()
	n.noise.frequency = 0.02
	return n


func _capture_all() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://docs"))
	for i in SHADERS.size():
		_list.select(i)
		_select(i)
		# Animación quieta a mitad de rango: se ve el efecto (borde de la disolución, flash a medias).
		_auto.button_pressed = false
		if _anim_slider:
			_anim_slider.value = lerpf(_anim_range.x, _anim_range.y, 0.45)
		for f in 40:
			await get_tree().process_frame
		var img := get_viewport().get_texture().get_image()
		img.save_png(ProjectSettings.globalize_path("res://docs/%s.png" % SHADERS[i].id))
	get_tree().quit()
