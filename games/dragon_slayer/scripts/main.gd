extends Node3D
## Main v1.1: HDRI night arena, real models, weapon pickups, shop.

var game_started := false

func _ready() -> void:
	GameState.load_game()
	GameState.player_died.connect(_on_player_died)
	%MenuScreen.visible = true
	%GameOverScreen.visible = false
	%ShopPanel.visible = false
	_build_weapon_pickups()
	_build_char_select()

func _build_char_select() -> void:
	for c in %CharList.get_children(): c.queue_free()
	for i in range(GameState.CHARACTERS.size()):
		var ch: Dictionary = GameState.CHARACTERS[i]
		var b := Button.new()
		var owned: bool = i in GameState.unlocked_chars
		var cost: int = int(ch["cost"])
		b.text = "%s  %s" % [ch["name"], ("✓" if owned else "%d G" % cost)]
		b.disabled = (not owned) and GameState.gold < cost
		b.pressed.connect(_on_pick_char.bind(i, cost))
		%CharList.add_child(b)

func _on_pick_char(idx: int, cost: int) -> void:
	if idx in GameState.unlocked_chars:
		GameState.char_idx = idx
	elif GameState.gold >= cost:
		GameState.gold -= cost
		GameState.gold_changed.emit(GameState.gold)
		GameState.unlocked_chars.append(idx)
		GameState.char_idx = idx
	SoundManager.play("equip")
	_build_char_select()
	%CharSelect.visible = false

func _on_chars_btn_pressed() -> void:
	%CharSelect.visible = not %CharSelect.visible
	_build_char_select()

func _on_start_btn_pressed() -> void:
	%MenuScreen.visible = false
	game_started = true
	SoundManager.play("wave")

func _build_weapon_pickups() -> void:
	# floating spinning axes around the arena
	var axe_scene: PackedScene = load("res://assets/weapons/viking_axe.glb")
	if axe_scene == null: return
	for i in range(8):
		var a = axe_scene.instantiate()
		a.name = "Axe%d" % i
		var angle := TAU * i / 8.0
		a.position = Vector3(cos(angle) * 14, 1.4, sin(angle) * 14)
		a.scale = Vector3.ONE * 1.2
		%Pickups.add_child(a)

func _process(delta: float) -> void:
	# spin the pickups
	for c in %Pickups.get_children():
		c.rotate_y(delta * 1.6)

func _on_shop_btn_pressed() -> void:
	%ShopPanel.visible = not %ShopPanel.visible
	_refresh_shop()

func _refresh_shop() -> void:
	for c in %ShopList.get_children():
		c.queue_free()
	for i in range(GameState.WEAPONS.size()):
		var w: Dictionary = GameState.WEAPONS[i]
		var cost: int = 100 * (i + 1) * (i + 1)
		var b := Button.new()
		var owned: bool = i in GameState.unlocked_weapons
		b.text = "%s  (+%d ATK)  %s" % [w["name"], w["atk"], ("OWNED" if owned else "%d G" % cost)]
		b.disabled = (not owned) and GameState.gold < cost
		b.pressed.connect(_on_buy.bind(i, cost))
		%ShopList.add_child(b)

func _on_buy(idx: int, cost: int) -> void:
	if GameState.buy_weapon(idx, cost):
		SoundManager.play("equip")
		_refresh_shop()

func _on_player_died() -> void:
	%GameOverScreen.visible = true
	SoundManager.play("gameover")
	%FinalStats.text = "Level %d • Wave %d • Kills %d • Gold %d" % [
		GameState.level, GameState.wave, GameState.kills, GameState.gold]
	GameState.save_game()

func _on_restart_btn_pressed() -> void:
	GameState.hp = GameState.max_hp
	GameState.wave = 0
	get_tree().reload_current_scene()

func _on_quit_btn_pressed() -> void:
	GameState.save_game()
	get_tree().quit()
