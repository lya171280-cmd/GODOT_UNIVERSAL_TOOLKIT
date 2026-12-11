extends Node
## GameState autoload: player progression, save/load, weapons, spells.

signal hp_changed(hp, max_hp)
signal xp_changed(xp, xp_need)
signal gold_changed(gold)
signal wave_changed(wave)
signal player_died
signal boss_health(hp, max_hp)
signal boss_active(name)

const SAVE_PATH := "user://save_game.json"

const CHARACTERS := [
	{"name": "Rogue", "scene": "res://assets/characters/rogue.fbx", "cost": 0},
	{"name": "Survivor", "scene": "res://assets/characters/survival.fbx", "cost": 500},
]
var char_idx := 0

var level := 1
var xp := 0
var gold := 0
var hp := 100
var max_hp := 100
var attack_power := 10
var speed := 5.0
var crit_chance := 0.1
var wave := 0
var kills := 0
var weapon_idx := 0
var unlocked_weapons := [0]
var unlocked_chars := [0]
var spell_power := 1.0

const WEAPONS := [
	{"name": "Rusty Sword", "atk": 0, "speed": 1.0},
	{"name": "Viking Axe", "atk": 6, "speed": 0.9},
	{"name": "Knight Blade", "atk": 12, "speed": 1.0},
	{"name": "Shadow Katana", "atk": 18, "speed": 1.25},
	{"name": "Dragon Slayer", "atk": 30, "speed": 1.1},
]
const SPELLS := [
	{"name": "Fireball", "cost": 20, "dmg": 25},
	{"name": "Ice Storm", "cost": 30, "dmg": 35},
	{"name": "Thunder", "cost": 45, "dmg": 55},
]

func xp_needed() -> int:
	return 50 + level * 40

func add_xp(n: int) -> void:
	xp += n
	while xp >= xp_needed():
		xp -= xp_needed()
		level += 1
		max_hp += 15
		hp = max_hp
		attack_power += 3
		speed += 0.1
	xp_changed.emit(xp, xp_needed())

func add_gold(n: int) -> void:
	gold += n
	gold_changed.emit(gold)

func take_damage(n: int) -> void:
	hp = max(0, hp - n)
	hp_changed.emit(hp, max_hp)
	if hp <= 0:
		player_died.emit()

func heal(n: int) -> void:
	hp = min(max_hp, hp + n)
	hp_changed.emit(hp, max_hp)

func current_weapon() -> Dictionary:
	return WEAPONS[weapon_idx]

func total_attack() -> int:
	return attack_power + WEAPONS[weapon_idx]["atk"]

func buy_weapon(idx: int, cost: int) -> bool:
	if gold >= cost and idx not in unlocked_weapons:
		gold -= cost
		gold_changed.emit(gold)
		unlocked_weapons.append(idx)
		weapon_idx = idx
		return true
	elif idx in unlocked_weapons:
		weapon_idx = idx
		return true
	return false

func save_game() -> void:
	var d := {
		"level": level, "xp": xp, "gold": gold, "max_hp": max_hp,
		"attack_power": attack_power, "wave": wave, "kills": kills,
		"weapon_idx": weapon_idx, "unlocked_weapons": unlocked_weapons,
		"unlocked_chars": unlocked_chars,
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(d))

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH): return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f: return
	var d = JSON.parse_string(f.get_as_text())
	if d is Dictionary:
		level = int(d.get("level", 1)); xp = int(d.get("xp", 0))
		gold = int(d.get("gold", 0)); max_hp = int(d.get("max_hp", 100))
		hp = max_hp
		attack_power = int(d.get("attack_power", 10))
		wave = int(d.get("wave", 0)); kills = int(d.get("kills", 0))
		weapon_idx = int(d.get("weapon_idx", 0))
		unlocked_weapons = d.get("unlocked_weapons", [0])
		unlocked_chars = d.get("unlocked_chars", [0])
