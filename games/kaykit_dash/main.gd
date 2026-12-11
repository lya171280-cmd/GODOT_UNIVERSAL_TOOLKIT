extends Node3D
# ============================================================
# KayKit Dash — عداء الكنوز
# Quick endless runner. ALL art = downloaded packs (CC0):
#   characters/kaykit_adventurers, environments/kaykit_dungeon_remastered,
#   hdri/, ui/fonts (OFL), audio/ (Kenney CC0). No generated art.
# ============================================================

const LANE_X := [-2.6, 0.0, 2.6]
const SEG_LEN := 24.0
const TILE_SPACING := 4.0
const AHEAD := 60.0          # spawn/maintain world this far ahead
const KEEP_BEHIND := 24.0    # recycle objects past this

enum State { READY, RUNNING, GAMEOVER }

var state: int = State.READY
var speed := 10.0
var score := 0.0
var coins := 0
var best := 0
var lane := 1
var target_x := 0.0
var next_seg_z := -SEG_LEN
var dist := 0.0

var player: CharacterBody3D
var anim: AnimationPlayer
var cam: Camera3D
var ground_body: StaticBody3D
var ui_score: Label
var ui_best: Label
var ui_speed: Label
var ui_center: Label
var ui_sub: Label
var ui_panel: Control

var coin_scene: PackedScene
var barrel_scene: PackedScene
var crates_scene: PackedScene
var spike_scene: PackedScene
var tile_scenes: Array = []
var active_objects: Array = []
var tiles: Array = []

var sfx_coin: AudioStream
var sfx_jump: AudioStream
var sfx_hit: AudioStream
var sfx_jingle: AudioStream
var player_audio: AudioStreamPlayer
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()
	best = _load_best()
	_build_environment()
	_build_ground()
	_build_player()
	_build_camera()
	_build_ui()
	_build_audio()
	_preload_scenes()
	_fill_world()
	_update_ui()

# ------------------------------------------------------------
# world building (all meshes = pack assets)
# ------------------------------------------------------------
func _build_environment() -> void:
	var env := Environment.new()
	var sky := Sky.new()
	var mat := PanoramaSkyMaterial.new()
	mat.panorama = load("res://assets/sky/autumn_forest_01_2k.hdr")
	sky.sky_material = mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 1.0
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -28, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)

func _build_ground() -> void:
	# physics ground (invisible collision — physics, not art)
	var body := StaticBody3D.new()
	ground_body = body
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(14, 1, 500)
	col.shape = box
	body.add_child(col)
	body.position = Vector3(0, -0.5, -180)
	add_child(body)
	# visual tiles from the dungeon pack
	var pack := load("res://assets/env/floor_dirt_large.gltf.glb") as PackedScene
	var weeds := load("res://assets/env/floor_dirt_small_weeds.gltf.glb") as PackedScene
	tile_scenes = [pack, weeds]
	for i in 28:
		var t: Node3D
		if i % 7 == 3:
			t = weeds.instantiate()
		else:
			t = pack.instantiate()
		add_child(t)
		tiles.append(t)

func _build_player() -> void:
	player = CharacterBody3D.new()
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.7
	col.shape = cap
	col.position.y = 0.9
	player.add_child(col)
	var visual := (load("res://assets/chars/Barbarian.glb") as PackedScene).instantiate()
	player.add_child(visual)
	anim = visual.find_child("AnimationPlayer", true, false)
	add_child(player)
	player.position = Vector3(0, 0.05, 0)
	target_x = 0.0
	if anim:
		anim.play("Running_A")
		anim.speed_scale = 1.25

func _build_camera() -> void:
	cam = Camera3D.new()
	add_child(cam)
	cam.position = Vector3(0, 4.2, 7.5)
	cam.fov = 62

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var font_big := load("res://assets/ui/LilitaOne.ttf") as FontFile
	var font_pix := load("res://assets/ui/PressStart2P.ttf") as FontFile

	var top := HBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 24; top.offset_top = 18; top.offset_right = -24; top.offset_bottom = 90
	top.add_theme_constant_override("separation", 42)
	layer.add_child(top)

	ui_score = _label(top, "النقاط  0", font_big, 30, Color(1, 0.9, 0.4))
	ui_best = _label(top, "الأفضل  0", font_big, 30, Color(0.7, 0.9, 1))
	ui_speed = _label(top, "السرعة  ×1.0", font_big, 30, Color(0.8, 1, 0.7))

	ui_panel = CenterContainer.new()
	ui_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(ui_panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	ui_panel.add_child(v)
	ui_center = _label(v, "⚔️  KayKit Dash — عداء الكنوز", font_big, 52, Color(1, 0.85, 0.35))
	ui_center.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui_sub = _label(v, "استخدم الأزرار على الشاشة أو اسحب\nيمين/يسار للتبديل — اسحب للأعلى للقفز", font_pix, 18, Color.WHITE)
	ui_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui_action = Button.new()
	ui_action.text = "▶  ابدأ اللعب"
	ui_action.add_theme_font_override("font", font_big)
	ui_action.add_theme_font_size_override("font_size", 34)
	ui_action.custom_minimum_size = Vector2(340, 92)
	ui_action.pressed.connect(_on_action_btn)
	v.add_child(ui_action)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	_build_touch_controls(layer, font_big)

var ui_action: Button

func _build_touch_controls(layer: CanvasLayer, font: Font) -> void:
	# phone-first: big thumb buttons (◀ ▶ left side, jump right side)
	btn_left = _touch_btn(layer, "◀", font, Vector2(28, -28), Vector2(150, 150), Control.PRESET_BOTTOM_LEFT, _tap_move.bind(-1))
	btn_right = _touch_btn(layer, "▶", font, Vector2(198, -28), Vector2(150, 150), Control.PRESET_BOTTOM_LEFT, _tap_move.bind(1))
	btn_jump = _touch_btn(layer, "⤒", font, Vector2(-28, -28), Vector2(170, 170), Control.PRESET_BOTTOM_RIGHT, _tap_jump)

var btn_left: Button
var btn_right: Button
var btn_jump: Button

func _touch_btn(layer: CanvasLayer, txt: String, font: Font, off: Vector2, sz: Vector2, preset: int, cb: Callable) -> Button:
	var b := Button.new()
	b.text = txt
	b.add_theme_font_override("font", font)
	b.add_theme_font_size_override("font_size", 52)
	b.custom_minimum_size = sz
	if preset == Control.PRESET_BOTTOM_LEFT:
		b.position = Vector2(off.x, 720 + off.y - sz.y)
	else:
		b.position = Vector2(1280 + off.x - sz.x, 720 + off.y - sz.y)
	b.pressed.connect(cb)
	layer.add_child(b)
	return b

func _on_action_btn() -> void:
	if state == State.READY:
		_start_game()
	elif state == State.GAMEOVER:
		get_tree().reload_current_scene()

func _tap_move(d: int) -> void:
	if state == State.RUNNING:
		lane = clampi(lane + d, 0, 2)

func _tap_jump() -> void:
	if state == State.READY:
		_start_game()
	elif state == State.RUNNING and player.is_on_floor():
		player.velocity.y = 8.4
		_play(sfx_jump)

var swipe_start := Vector2.ZERO

func _label(parent: Node, text: String, font: Font, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 6)
	parent.add_child(l)
	return l

func _build_audio() -> void:
	sfx_coin = load("res://assets/sfx/coin.ogg")
	sfx_jump = load("res://assets/sfx/jump.ogg")
	sfx_hit = load("res://assets/sfx/hit.ogg")
	sfx_jingle = load("res://assets/sfx/jingle.ogg")
	player_audio = AudioStreamPlayer.new()
	add_child(player_audio)

func _preload_scenes() -> void:
	coin_scene = load("res://assets/env/coin.gltf.glb")
	barrel_scene = load("res://assets/env/barrel_large.gltf.glb")
	crates_scene = load("res://assets/env/crates_stacked.gltf.glb")
	spike_scene = load("res://assets/env/floor_tile_big_spikes.glb")

# ------------------------------------------------------------
# endless track: spawn segments ahead, recycle behind
# ------------------------------------------------------------
func _fill_world() -> void:
	while next_seg_z > player.position.z - AHEAD - SEG_LEN:
		_spawn_segment()
		next_seg_z -= SEG_LEN

func _spawn_segment() -> void:
	var z0 := next_seg_z
	# obstacle lanes: keep at least one lane free
	var obs_lanes: Array = []
	for l in 3:
		if rng.randf() < 0.28 and obs_lanes.size() < 2:
			obs_lanes.append(l)
	for l in 3:
		var r := rng.randf()
		if l in obs_lanes:
			var kind := rng.randf()
			var scene: PackedScene = barrel_scene if kind < 0.5 else (crates_scene if kind < 0.8 else spike_scene)
			var ob := scene.instantiate()
			add_child(ob)
			ob.position = Vector3(LANE_X[l], 0, z0 - rng.randf_range(2, SEG_LEN - 4))
			ob.set_meta("obstacle", true)
			var area := Area3D.new()
			var cs := CollisionShape3D.new()
			var sh := BoxShape3D.new()
			sh.size = Vector3(1.5, 1.8, 1.5) if kind < 0.8 else Vector3(2.2, 0.9, 2.2)
			cs.shape = sh
			cs.position.y = 0.9 if kind < 0.8 else 0.45
			area.add_child(cs)
			ob.add_child(area)
			area.body_entered.connect(_on_obstacle_hit.bind(ob))
			active_objects.append(ob)
		elif r < 0.75:
			# coin arc in this lane
			var base_z := z0 - rng.randf_range(2, SEG_LEN - 10)
			for k in 4:
				var c := coin_scene.instantiate()
				add_child(c)
				c.position = Vector3(LANE_X[l], 1.05, base_z - k * 2.2)
				c.set_meta("coin", true)
				var area := Area3D.new()
				var cs := CollisionShape3D.new()
				var sh := SphereShape3D.new()
				sh.radius = 0.8
				cs.shape = sh
				area.add_child(cs)
				c.add_child(area)
				area.body_entered.connect(_on_coin_collected.bind(c))
				active_objects.append(c)

func _recycle() -> void:
	var pz := player.position.z
	# ground collision follows the player (endless)
	ground_body.position.z = pz - 180
	for i in range(active_objects.size() - 1, -1, -1):
		var o: Node3D = active_objects[i]
		if not is_instance_valid(o):
			active_objects.remove_at(i)
		elif o.position.z > pz + KEEP_BEHIND:
			o.queue_free()
			active_objects.remove_at(i)

func _layout_tiles() -> void:
	var pz := player.position.z
	for i in tiles.size():
		var t: Node3D = tiles[i]
		t.position.x = ((i % 3) - 1) * 4.0
		t.position.y = 0
		t.position.z = snappedf(pz - 70 + i * TILE_SPACING, TILE_SPACING)

# ------------------------------------------------------------
# gameplay loop
# ------------------------------------------------------------
func _physics_process(delta: float) -> void:
	_layout_tiles()
	_recycle()
	if state == State.RUNNING:
		speed = minf(speed + delta * 0.45, 24.0)
		dist += speed * delta
		score = dist * 0.5 + coins * 10
		# forward
		player.velocity.z = -speed
		# lane switch
		target_x = LANE_X[lane]
		player.velocity.x = (target_x - player.position.x) * 8.0
		# gravity + jump
		if not player.is_on_floor():
			player.velocity.y -= 22.0 * delta
		player.move_and_slide()
		# animation states
		if anim:
			if not player.is_on_floor():
				if player.velocity.y > 0.5 and anim.current_animation != "Jump_Start":
					anim.play("Jump_Start")
				elif player.velocity.y <= 0.5 and anim.current_animation != "Jump_Full_Short":
					anim.play("Jump_Full_Short")
			elif anim.current_animation != "Running_A":
				anim.play("Running_A")
				anim.speed_scale = speed / 8.0
		# camera follow
		cam.position = cam.position.lerp(Vector3(player.position.x * 0.55, 4.2, player.position.z + 7.5), 0.09)
		cam.look_at(Vector3(player.position.x * 0.5, 1.4, player.position.z - 6))
		_fill_world()
		_update_ui()
	elif state == State.READY:
		# idle jog-in-place, gentle camera drift
		cam.position = cam.position.lerp(Vector3(0, 4.2, 7.5), 0.05)
		if anim and anim.current_animation != "Idle":
			anim.play("Idle")
	elif state == State.GAMEOVER:
		cam.position = cam.position.lerp(Vector3(player.position.x + 3.5, 3.2, player.position.z + 5.5), 0.04)
		cam.look_at(player.position + Vector3(0, 1, 0))

func _unhandled_input(event: InputEvent) -> void:
	# phone-first: swipe controls
	if event is InputEventScreenTouch:
		if event.pressed:
			swipe_start = event.position
			if state == State.READY:
				_start_game()
		else:
			var d: Vector2 = event.position - swipe_start
			if absf(d.x) > 60 and absf(d.x) > absf(d.y):
				_tap_move(1 if d.x > 0 else -1)
			elif d.y < -60:
				_tap_jump()
		return
	if event.is_action_pressed("move_left") and state == State.RUNNING:
		lane = maxi(lane - 1, 0)
	elif event.is_action_pressed("move_right") and state == State.RUNNING:
		lane = mini(lane + 1, 2)
	elif event.is_action_pressed("jump"):
		_tap_jump()
	elif event.is_action_pressed("restart") and state == State.GAMEOVER:
		get_tree().reload_current_scene()

func _start_game() -> void:
	state = State.RUNNING
	speed = 10.0
	ui_panel.visible = false
	if anim:
		anim.play("Running_A")

func _on_coin_collected(body: Node3D, coin: Node3D) -> void:
	if body != player or state != State.RUNNING:
		return
	coins += 1
	_play(sfx_coin, 1.0 + rng.randf_range(-0.12, 0.18))
	coin.queue_free()

func _on_obstacle_hit(body: Node3D, _ob: Node3D) -> void:
	if body != player or state != State.RUNNING:
		return
	state = State.GAMEOVER
	_play(sfx_hit)
	_play(sfx_jingle)
	if anim:
		anim.play("Death_A")
	if score > best:
		best = int(score)
		_save_best(best)
	_update_ui()
	ui_center.text = "💀 انتهت اللعبة!"
	ui_sub.text = "النقاط: %d   |   العملات: %d   |   الأفضل: %d" % [int(score), coins, best]
	ui_action.text = "↺  إعادة اللعب"
	ui_panel.visible = true

func _play(s: AudioStream, pitch := 1.0) -> void:
	if s == null:
		return
	player_audio.stream = s
	player_audio.pitch_scale = pitch
	player_audio.play()

func _update_ui() -> void:
	ui_score.text = "النقاط  %d" % int(score)
	ui_best.text = "الأفضل  %d" % best
	ui_speed.text = "السرعة  ×%.1f" % (speed / 10.0)

func _load_best() -> int:
	var f := FileAccess.open("user://best.cfg", FileAccess.READ)
	if f:
		return int(f.get_as_text())
	return 0

func _save_best(v: int) -> void:
	var f := FileAccess.open("user://best.cfg", FileAccess.WRITE)
	if f:
		f.store_string(str(v))
