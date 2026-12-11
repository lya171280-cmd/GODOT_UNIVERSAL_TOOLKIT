extends Node
## Sound manager (autoload): pooled AudioStreamPlayers for SFX.

const AnimLibPreload := "" # (keep file self-contained)

var pool: Array[AudioStreamPlayer] = []
var sounds := {}
const SFX := {
	"swing": ["swing1", "swing2"],
	"hit": ["hit", "clank1", "clank2"],
	"coins": ["coins"],
	"equip": ["equip"],
	"levelup": ["levelup"],
	"hurt": ["hurt"],
	"spell": ["spell1", "spell2"],
	"wave": ["wave_start"],
	"click": ["click"],
	"gameover": ["gameover"],
}

func _ready() -> void:
	for k in SFX:
		sounds[k] = []
		for n in SFX[k]:
			var st = load("res://assets/audio/%s.ogg" % n)
			if st is AudioStream: sounds[k].append(st)
	for i in range(12):
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		pool.append(p)

func play(key: String, pitch := 1.0, volume_db := 0.0) -> void:
	var arr: Array = sounds.get(key, [])
	if arr.is_empty(): return
	for p in pool:
		if not p.playing:
			p.stream = arr[randi() % arr.size()]
			p.pitch_scale = pitch + randf_range(-0.06, 0.06)
			p.volume_db = volume_db
			p.play()
			return
