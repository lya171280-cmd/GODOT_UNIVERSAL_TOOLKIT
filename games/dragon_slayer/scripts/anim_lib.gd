class_name AnimLib
## Binds UAL (Universal Animation Library) animations onto any
## Unreal-named skeleton (rogue/survival/most Fab characters).

static func bind_anims(new_ap: AnimationPlayer, src_ap: AnimationPlayer, skel_path: NodePath, drop_root_motion := true) -> void:
	var lib := AnimationLibrary.new()
	for aname in src_ap.get_animation_list():
		var src: Animation = src_ap.get_animation(aname)
		if src == null: continue
		var anim := src.duplicate() as Animation
		# drop root-translation tracks (engine moves the body instead)
		var to_remove: Array[int] = []
		for t in range(anim.get_track_count()):
			var p := str(anim.track_get_path(t))
			var colon := p.find(":")
			if colon > 0:
				var bone := p.substr(colon + 1)
				if drop_root_motion and (bone == "root" or bone == "Root"):
					to_remove.append(t)
					continue
				var suffix := p.substr(colon)   # ":BoneName..."
				anim.track_set_path(t, NodePath(str(skel_path) + suffix))
		for i in range(to_remove.size() - 1, -1, -1):
			anim.remove_track(to_remove[i])
		lib.add_animation(aname, anim)
	new_ap.add_animation_library("", lib)

static func find_skeleton(n: Node) -> Skeleton3D:
	if n is Skeleton3D: return n
	for c in n.get_children():
		var r := find_skeleton(c)
		if r: return r
	return null

static func find_anim_player(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer: return n
	for c in n.get_children():
		var r := find_anim_player(c)
		if r: return r
	return null

static func attach_ual(character_root: Node) -> AnimationPlayer:
	## Load UAL once per call (cheap: cached by resource loader) and
	## create a bound AnimationPlayer under character_root.
	var ual_ps: PackedScene = load("res://assets/animations/ual.glb")
	if ual_ps == null: return null
	var ual := ual_ps.instantiate()
	var src := find_anim_player(ual)
	var skel := find_skeleton(character_root)
	if src == null or skel == null:
		ual.queue_free()
		return null
	var ap := AnimationPlayer.new()
	character_root.add_child(ap)
	# path from ap (child of character_root) to skeleton
	var skel_path := character_root.get_path_to(skel)
	bind_anims(ap, src, skel_path)
	ual.queue_free()
	return ap
