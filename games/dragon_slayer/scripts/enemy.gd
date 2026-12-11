extends CharacterBody3D
## Enemy: chase player, melee attacks, death -> XP + gold drops.

const AnimLib := preload("res://scripts/anim_lib.gd")

var hp := 30
var max_hp := 30
var atk := 8
var speed := 3.2
var attack_cd := 0.0
var dead := false
var player: Node3D
var anim: AnimationPlayer
var anim_state := ""

func _ready() -> void:
	add_to_group("enemies")
	player = get_tree().get_first_node_in_group("player")
	# real survival model if imported (keeps capsule as fallback)
	var mp: PackedScene = load("res://assets/characters/survival.fbx")
	if mp:
		var m = mp.instantiate()
		m.scale = Vector3.ONE * 0.01
		add_child(m)
		$Mesh.visible = false
		anim = AnimLib.attach_ual(m)
		if anim: anim.play("Jog_Fwd", -1, 0.2)

func setup(p_hp: int, p_atk: int, p_speed: float) -> void:
	max_hp = p_hp; hp = p_hp; atk = p_atk; speed = p_speed

func _physics_process(delta: float) -> void:
	if dead: return
	attack_cd = max(0.0, attack_cd - delta)
	if player == null or not is_instance_valid(player): return
	var to_p := player.global_position - global_position
	to_p.y = 0
	var dist := to_p.length()
	if dist > 2.2:
		velocity = to_p.normalized() * speed
		$Mesh.rotation.y = lerp_angle($Mesh.rotation.y, atan2(to_p.x, to_p.z), 0.15)
	else:
		velocity = Vector3.ZERO
		attack_player()
	velocity.y -= 12.0 * delta
	move_and_slide()

func attack_player() -> void:
	if attack_cd > 0 or dead: return
	attack_cd = 1.1
	if anim and anim.has_animation("Punch_Cross"):
		anim.play("Punch_Cross", -1, 0.12)
	if player and player.has_method("take_damage"):
		if global_position.distance_to(player.global_position) < 3.0:
			player.take_damage(atk)

func take_damage(n: int) -> void:
	if dead: return
	hp -= n
	if anim and anim.has_animation("Hit_Chest"):
		anim.play("Hit_Chest", -1, 0.1)
	if hp <= 0:
		die()

func die() -> void:
	if dead: return
	dead = true
	GameState.kills += 1
	GameState.add_xp(12 + GameState.wave * 2)
	GameState.add_gold(3 + GameState.wave)
	SoundManager.play("coins", 1.2)
	if anim and anim.has_animation("Death01"):
		anim.play("Death01", -1, 0.1)
		# remove after the death animation plays
		var t := get_tree().create_timer(1.6)
		t.timeout.connect(queue_free)
	else:
		queue_free()
