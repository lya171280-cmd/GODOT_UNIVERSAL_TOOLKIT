extends CanvasLayer
## HUD + touch controls: virtual joystick, attack/dodge/spell buttons, bars.

var joy_touch := -1
var joy_origin := Vector2.ZERO
var joy_vec := Vector2.ZERO

@onready var hp_bar: ProgressBar = %HPBar
@onready var xp_bar: ProgressBar = %XPBar
@onready var hp_label: Label = %HPLabel
@onready var wave_label: Label = %WaveLabel
@onready var gold_label: Label = %GoldLabel
@onready var level_label: Label = %LevelLabel
@onready var boss_box: Control = %BossBox
@onready var boss_bar: ProgressBar = %BossBar
@onready var boss_name_label: Label = %BossName
@onready var joystick_base: Control = %JoystickBase
@onready var joystick_knob: Control = %JoystickKnob

func _ready() -> void:
	GameState.hp_changed.connect(_on_hp)
	GameState.xp_changed.connect(_on_xp)
	GameState.gold_changed.connect(_on_gold)
	GameState.wave_changed.connect(_on_wave)
	GameState.boss_health.connect(_on_boss_hp)
	GameState.boss_active.connect(_on_boss_active)
	_on_hp(GameState.hp, GameState.max_hp)
	_on_gold(GameState.gold)
	_on_wave(GameState.wave)
	boss_box.visible = false

func _on_hp(hp: int, mx: int) -> void:
	hp_bar.max_value = mx; hp_bar.value = hp
	hp_label.text = "%d / %d" % [hp, mx]

func _on_xp(xp: int, need: int) -> void:
	xp_bar.max_value = need; xp_bar.value = xp
	level_label.text = "Lv %d" % GameState.level

func _on_gold(g: int) -> void:
	gold_label.text = "%d G" % g

func _on_wave(w: int) -> void:
	wave_label.text = "Wave %d" % w

func _on_boss_active(n: String) -> void:
	boss_box.visible = true
	boss_name_label.text = n

func _on_boss_hp(hp: int, mx: int) -> void:
	boss_bar.max_value = mx; boss_bar.value = hp
	if hp <= 0: boss_box.visible = false

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x < get_viewport().get_visible_rect().size.x * 0.45:
			if joy_touch == -1:
				joy_touch = event.index
				joy_origin = event.position
				joystick_base.global_position = joy_origin - joystick_base.size / 2
				joystick_base.visible = true
		elif not event.pressed and event.index == joy_touch:
			joy_touch = -1; joy_vec = Vector2.ZERO
			joystick_knob.position = joystick_base.size / 2 - joystick_knob.size / 2
			joystick_base.visible = false
	elif event is InputEventScreenDrag and event.index == joy_touch:
		var d: Vector2 = (event.position - joy_origin).limit_length(90.0)
		joy_vec = d / 90.0
		joystick_knob.position = joystick_base.size / 2 - joystick_knob.size / 2 + d
		var p := get_tree().get_first_node_in_group("player") as Node3D
		if p: p.joy = joy_vec

func _on_attack_btn_pressed() -> void:
	var p := get_tree().get_first_node_in_group("player")
	if p: p.do_attack()

func _on_dodge_btn_pressed() -> void:
	var p := get_tree().get_first_node_in_group("player")
	if p: p.do_dodge()

func _on_spell_btn_pressed() -> void:
	var p := get_tree().get_first_node_in_group("player")
	if p: p.do_spell()
