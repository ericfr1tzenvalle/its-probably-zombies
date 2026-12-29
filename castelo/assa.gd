extends SceneTree
## Calcula a luz das velas uma vez e grava num volume (luz.bytes).
func _initialize():
	var c: Dictionary = load("res://castelo.gd").monta()
	var caixa := AABB(); var prim := true
	for nome in c.junta:
		var a: AABB = c.junta[nome].commit().get_aabb(); caixa = a if prim else caixa.merge(a); prim = false
	var d := Vector3i(72, 48, 96); var buf := PackedByteArray(); buf.resize(d.x * d.y * d.z * 3); var i := 0
	for z in d.z:
		for y in d.y:
			for x in d.x:
				var p := caixa.position + caixa.size * (Vector3(x, y, z) + Vector3(0.5, 0.5, 0.5)) / Vector3(d); var s := Vector3.ZERO
				for k in c.lz.size():
					var l: Vector4 = c.lz[k]; var r2 := Vector3(l.x - p.x, l.y - p.y, l.z - p.z).length_squared() / (l.w * l.w)
					if r2 < 1.0: s += c.lc[k] * (1.0 - r2) * (1.0 - r2)
				s *= 0.62
				s /= Vector3.ONE + s * 1.5
				for q in 3: buf[i] = clampi(int(s[q] / 1.3 * 255.0 + 0.5), 0, 255); i += 1
	var f := FileAccess.open("res://luz.bytes", FileAccess.WRITE); f.store_buffer(buf); f.close()
	var j := FileAccess.open("res://luz.json", FileAccess.WRITE); j.store_string(JSON.stringify({d = [d.x, d.y, d.z], o = [caixa.position.x, caixa.position.y, caixa.position.z], s = [caixa.size.x, caixa.size.y, caixa.size.z]})); j.close()
	print(caixa, " luzes ", c.lz.size()); quit()
