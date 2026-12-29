# Monta res://assets/parceiro.scn (o boneco do cooperativo) a partir de fontes/parceiro/Corpo_vestido.glb,
# só com as peças vestidas e as animações usadas, para pesar pouco no navegador.
# Uso: godot --headless --path . --script res://ferramentas/parceiro.gd
extends SceneTree
const FORA := ["Torso", "Pernas", "Pes", "Palmas", "Tornozelos"]
const ANIMS := ["Idle_Loop", "Walk_Loop", "Jog_Fwd_Loop", "Death01", "Pistol_Idle_Loop", "Pistol_Shoot", "Fixing_Kneeling"]
func _init() -> void:
	var d := GLTFDocument.new(); var st := GLTFState.new()
	d.append_from_file(ProjectSettings.globalize_path("res://fontes/parceiro/Corpo_vestido.glb"), st)
	var r: Node = d.generate_scene(st)
	for n in FORA:
		var m := r.find_child(n, true, false); m.get_parent().remove_child(m); m.free()
	var ap: AnimationPlayer = r.find_children("*", "AnimationPlayer", true, false)[0]
	for lib in ap.get_animation_library_list():
		var l := ap.get_animation_library(lib)
		for a in l.get_animation_list():
			if not a in ANIMS: l.remove_animation(a)
	print("animações: ", ap.get_animation_list())
	var ps := PackedScene.new(); ps.pack(r); print("salvo: ", ResourceSaver.save(ps, "res://assets/parceiro.scn", ResourceSaver.FLAG_COMPRESS)); quit()
