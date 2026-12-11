extends CharacterBody3D
## Boss dragon: hover + fireball volleys + ground slam phases.

var hp := 400
var max_hp := 400
var phase := 1
var attack_timer := 2.0
var hover_t := 0.0
var dead := false
var player: Node3D
var boss_name := "Dragon Hatchling"

func _ready() -> void:
	add_to_group("enemies")
	add_to_group("boss")
	player = get_tree().get_first_node_in_group("player")
	GameState.boss_active.emit(boss_name)
	GameState.boss_health.emit(hp, max_hp)

func setup(p_hp: int, p_name: String) -> void:
	max_hp = p_hp; hp = p_hp; boss_name = p_name
	GameState.boss_active.emit(boss_name)
	GameState.boss_health.emit(hp, max_hp)

func _physics_process(delta: float) -> void:
	if dead: return
	hover_t += delta
	attack_timer -= delta
	if player == null or not is_instance_valid(player): return
	var to_p := player.global_position - global_position
	to_p.y = 0
	$Mesh.rotation.y = lerp_angle($Mesh.rotation.y, atan2(to_p.x, to_p.z), 0.06)

	# hover above ground
	var target_y := 2.2 + sin(hover_t * 1.5) * 0.8
	global_position.y = lerp(global_position.y, target_y, 0.03)

	# drift toward player
	if to_p.length() > 6.0:
		velocity = to_p.normalized() * 3.5
	else:
		velocity = Vector3.ZERO
	velocity.y = 0
	move_and_slide()

	if attack_timer <= 0:
		attack_timer = max(1.2, 3.0 - phase * 0.5)
		_do_attack(to_p.length())

func _do_attack(dist: float) -> void:
	if dist < 7.0:
		# ground slam: area damage
		if player and player.has_method("take_damage"):
			player.take_damage(15 + phase * 6)
	else:
		# fireball volley: ranged hits
		if player and player.has_method("take_damage"):
			player.take_damage(10 + phase * 4)

func take_damage(n: int) -> void:
	if dead: return
	hp -= n
	GameState.boss_health.emit(hp, max_hp)
	var pct := float(hp) / float(max_hp)
	if pct < 0.66 and phase == 1: phase = 2
	if pct < 0.33 and phase == 2: phase = 3
	if hp <= 0:
		die()

func die() -> void:
	dead = true
	GameState.add_xp(300)
	GameState.add_gold(200)
	GameState.boss_health.emit(0, max_hp)
	queue_free()
