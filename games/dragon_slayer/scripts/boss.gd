extends CharacterBody3D
## Boss dragon loader: merges SK_Dragon_Sakura mesh + animations at runtime.

var hp := 400
var max_hp := 400
var phase := 1
var attack_timer := 2.0
var hover_t := 0.0
var dead := false
var player: Node3D
var boss_name := "Sakura Dragon"
var visual: Node3D
var anim_player: AnimationPlayer

func _ready() -> void:
	add_to_group("enemies")
	add_to_group("boss")
	player = get_tree().get_first_node_in_group("player")
	GameState.boss_active.emit(boss_name)
	GameState.boss_health.emit(hp, max_hp)
	_build_visual()

func _build_visual() -> void:
	# try real dragon model (mesh fbx + anims fbx merged)
	var mesh_ps: PackedScene = load("res://assets/dragon/SK_Dragon_Sakura.fbx")
	var anims_ps: PackedScene = load("res://assets/dragon/SK_Dragon_Sakura_Anims.fbx")
	if mesh_ps:
		visual = mesh_ps.instantiate()
		visual.scale = Vector3.ONE * 0.06   # fbx cm -> m
		add_child(visual)
		$Mesh.visible = false   # real dragon replaces the placeholder box
		# collect animation player from either scene
		var mp := _find_anim_player(visual)
		if anims_ps:
			var anims_root = anims_ps.instantiate()
			var ap := _find_anim_player(anims_root)
			if ap and mp == null:
				# move the animation player onto our visual root
				anims_root.remove_child(ap)
				visual.add_child(ap)
				mp = ap
			elif ap and mp:
				# copy animations across (same rig bone names)
				for anim_name in ap.get_animation_list():
					mp.get_animation_library("").add_animation(anim_name, ap.get_animation(anim_name))
				anims_root.queue_free()
		anim_player = mp
		if anim_player and anim_player.has_animation("fly"):
			anim_player.play("fly")
		elif anim_player and anim_player.get_animation_list().size() > 0:
			anim_player.play(anim_player.get_animation_list()[0])

func _find_anim_player(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer: return n
	for c in n.get_children():
		var r := _find_anim_player(c)
		if r: return r
	return null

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
	var target_y := 2.2 + sin(hover_t * 1.5) * 0.8
	global_position.y = lerp(global_position.y, target_y, 0.03)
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
	if anim_player:
		if anim_player.has_animation("attack"):
			anim_player.play("attack")
		elif anim_player.has_animation("bite"):
			anim_player.play("bite")
	if dist < 7.0:
		if player and player.has_method("take_damage"):
			player.take_damage(15 + phase * 6)
	else:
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
