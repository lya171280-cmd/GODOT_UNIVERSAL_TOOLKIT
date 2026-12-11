extends Node3D
## Wave spawner: infinite progressive waves, boss every 5th, endless scaling.

@export var player_path: NodePath
var wave_timer := 3.0
var enemies_left := 0
var spawn_cd := 0.0
var in_boss_wave := false
var boss_ref: Node3D
var running := true

const ENEMY_SCENE := preload("res://scenes/enemy.tscn")
const BOSS_SCENE := preload("res://scenes/boss.tscn")
const BOSS_NAMES := ["Dragon Hatchling", "Ember Drake", "Silver Dragon", "Maned Dragon", "Death Dragon", "Xianzhou Dragon"]

func _ready() -> void:
	GameState.wave += 1
	GameState.wave_changed.emit(GameState.wave)

func _physics_process(delta: float) -> void:
	if not running: return
	spawn_cd = max(0.0, spawn_cd - delta)
	wave_timer -= delta

	if in_boss_wave:
		if boss_ref == null or not is_instance_valid(boss_ref):
			# boss defeated -> next wave after pause
			in_boss_wave = false
			wave_timer = 4.0
			GameState.wave += 1
			GameState.wave_changed.emit(GameState.wave)
			GameState.heal(GameState.max_hp / 2)
		return

	if wave_timer <= 0 and enemies_left <= 0:
		_start_wave()
	elif wave_timer <= 0 and spawn_cd <= 0 and enemies_left > 0:
		_spawn_enemy()
		spawn_cd = 0.8

func _start_wave() -> void:
	var w: int = GameState.wave
	if w % 5 == 0:
		in_boss_wave = true
		var b = BOSS_SCENE.instantiate()
		var hp := 350 + w * 60
		var bname: String = BOSS_NAMES[(int(w / 5.0) - 1) % BOSS_NAMES.size()]
		b.setup(hp, bname)
		var angle := randf() * TAU
		b.position = Vector3(cos(angle) * 18, 3, sin(angle) * 18)
		add_child(b)
		boss_ref = b
	else:
		enemies_left = 3 + w * 2
		wave_timer = 999.0

func _spawn_enemy() -> void:
	enemies_left -= 1
	var e = ENEMY_SCENE.instantiate()
	var w: int = GameState.wave
	e.setup(25 + w * 8, 6 + w * 2, 3.0 + min(w * 0.12, 2.5))
	var angle := randf() * TAU
	var dist := 12.0 + randf() * 8.0
	e.position = Vector3(cos(angle) * dist, 1, sin(angle) * dist)
	add_child(e)
	if enemies_left <= 0:
		wave_timer = 3.5
