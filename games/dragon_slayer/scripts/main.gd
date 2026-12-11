extends Node3D
## Main game manager: menu -> play -> game over / next level.

var game_started := false

func _ready() -> void:
	GameState.load_game()
	GameState.player_died.connect(_on_player_died)
	%MenuScreen.visible = true
	%GameOverScreen.visible = false

func _on_start_btn_pressed() -> void:
	%MenuScreen.visible = false
	game_started = true
	if not get_tree().get_nodes_in_group("player").is_empty():
		var p := get_tree().get_first_node_in_group("player")
		p.set_physics_process(true)

func _on_player_died() -> void:
	%GameOverScreen.visible = true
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
