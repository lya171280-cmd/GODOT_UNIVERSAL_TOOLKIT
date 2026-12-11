extends CharacterBody3D
## Player: touch joystick + attack + dodge + spell. WASD/mouse for desktop testing.

const SPEED := 5.0
const DASH_SPEED := 14.0
const GRAVITY := 18.0
var joy := Vector2.ZERO
var attack_timer := 0.0
var dash_timer := 0.0
var invincible := 0.0
var facing := Vector3.FORWARD
var enemies_in_range: Array = []
var spell_cd := 0.0

@onready var cam: Camera3D = $Camera3D
@onready var hit_area: Area3D = $HitArea
@onready var anim: AnimationPlayer = get_node_or_null("AnimationPlayer")

func _ready() -> void:
	GameState.hp_changed.emit(GameState.hp, GameState.max_hp)
	# real Rogue model if imported (capsule stays as fallback/collision)
	var mp: PackedScene = load("res://assets/characters/rogue.fbx")
	if mp:
		var m = mp.instantiate()
		m.scale = Vector3.ONE * 0.01
		$Mesh.add_child(m)
		$Mesh.mesh = null

func _physics_process(delta: float) -> void:
	attack_timer = max(0.0, attack_timer - delta)
	dash_timer = max(0.0, dash_timer - delta)
	invincible = max(0.0, invincible - delta)
	spell_cd = max(0.0, spell_cd - delta)

	# movement: virtual joystick or WASD
	var v := joy
	if v == Vector2.ZERO:
		v = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var dir := Vector3(v.x, 0, v.y)
	if dir.length() > 0.15:
		dir = dir.normalized()
		facing = dir
		var sp := DASH_SPEED if dash_timer > 0 else SPEED * (1.0 + GameState.speed * 0.03)
		velocity.x = dir.x * sp
		velocity.z = dir.z * sp
		$Mesh.rotation.y = lerp_angle($Mesh.rotation.y, atan2(dir.x, dir.z), 0.25)
		if anim and anim.has_animation("run") and not anim.is_playing():
			anim.play("run")
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
		if anim and anim.has_animation("idle") and attack_timer <= 0:
			anim.play("idle")

	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	move_and_slide()

func do_attack() -> void:
	if attack_timer > 0: return
	attack_timer = 0.45 / GameState.current_weapon().get("speed", 1.0)
	if anim and anim.has_animation("attack"):
		anim.play("attack")
	# damage all enemies in front arc
	for e in get_tree().get_nodes_in_group("enemies"):
		if global_position.distance_to(e.global_position) < 3.2:
			var to_e: Vector3 = (e.global_position - global_position).normalized()
			if to_e.dot(facing) > -0.2:
				var dmg := GameState.total_attack()
				if randf() < GameState.crit_chance: dmg = int(dmg * 2.0)
				e.take_damage(dmg)

func do_dodge() -> void:
	if dash_timer > 0: return
	dash_timer = 0.35
	invincible = 0.5
	velocity.x = facing.x * DASH_SPEED
	velocity.z = facing.z * DASH_SPEED

func do_spell() -> void:
	if spell_cd > 0: return
	var sp = GameState.SPELLS[0]
	spell_cd = 1.2
	for e in get_tree().get_nodes_in_group("enemies"):
		if global_position.distance_to(e.global_position) < 6.0:
			e.take_damage(int(sp["dmg"] * GameState.spell_power + GameState.total_attack()))

func take_damage(n: int) -> void:
	if invincible > 0: return
	invincible = 0.4
	GameState.take_damage(n)

func _on_hit_area_body_entered(body: Node3D) -> void:
	if body.is_in_group("enemies") and body.has_method("attack_player"):
		body.attack_player()
