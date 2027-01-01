class_name SpellsTsuku
## 九十九姐妹：弁弁（左，琵琶）和八桥（右，古筝）。v0.79。符卡名出自《东方辉针城》。

const IDS := ["ttk0", "ttk1", "ttk2", "ttk3"]
const STR := 9   # 琴弦的数目

static func _n(e, key: String) -> int:
	var k: int = e.tm.get(key, 0)
	e.tm[key] = k + 1
	return k

static func run(e, id: String, dt: float, b) -> void:
	var t: float = e.pt
	var P: Vector2 = e.pos
	var W: float = G.FIELD_W
	var H: float = b.field_h
	var ben := P + Vector2(-14.0, 4.0)
	var yatsu := P + Vector2(14.0, 4.0)
	SpellsMid._tick_later(e, dt)
	match id:
		"ttk0":  # 热身：琵琶一拨四根弦，古筝从一头刮到另一头
			if Spells.every(e, "flw", 2.5, dt):   # 弦上弹出来的花，里外两层
				var fo := randf() * TAU
				Spells.flower(b, P, 5, 35, 52.0, fo, 2, 5)
				Spells.flower(b, P, 5, 17, 35.0, fo + PI / 5.0, 0, 3)
			if Spells.every(e, "a", 1.1, dt):
				var a := Spells.aim(b, ben)
				for i in 4:
					Spells.fan(b, ben, a, 3 + i % 2, 0.9, 54.0 + i * 9.0, 2, [4, 5, 4, 6][i])
			if Spells.every(e, "b", 0.12, dt):
				var k := _n(e, "k") % 26
				if k < 13:
					Spells.shot(b, yatsu, PI * (0.12 + 0.76 * k / 12.0), 60.0, 0, 7)
				elif k > 13:
					Spells.shot(b, yatsu, PI * (0.88 - 0.76 * (k - 14) / 11.0), 60.0, 0, 0)
		"ttk1":  # 平曲「祇园精舍的钟声」：两口钟轮流响，钟声一圈套一圈；沙罗双树的花慢慢往下落
			if Spells.every(e, "_a", 1.7, dt):
				var k := _n(e, "k")
				var c := Vector2(W * (0.24 if k % 2 else 0.76), H * 0.2)
				var off := randf() * TAU
				for j in 3:
					e.tm.get_or_add("later", []).append([0.01 + j * 0.26, func():
						Spells.ring(b, c, 23, 58.0, off + j * TAU / 69.0, [1, 0, 0][j], [7, 7, 6][j])])
			if Spells.every(e, "b", 0.42, dt):
				var k2 := _n(e, "k2")
				var bl = b.bullets.add(Vector2(fposmod(k2 * 61.0, W - 16.0) + 8.0, -4.0), Vector2(randf_range(-10, 10), 38.0), 5, 5 if k2 % 3 else 6)
				bl.w = 0.12 if k2 % 2 else -0.12
			if Spells.every(e, "c", 2.6, dt):
				Spells.fan(b, ben, Spells.aim(b, ben), 5, 0.8, 72.0, 2, 4)
		"ttk2":  # 琴符「诸行无常的琴声」：九根弦从一边刮到另一边，音符顺着弦滑下来；每一趟有两根弦不响
			if Spells.every(e, "note", 2.8, dt):   # 一个大大的音符
				Spells.stamp(b, Vector2(randf_range(38.0, W - 38.0), P.y + 4.0), ["..555555", "..5....5", "..5....5", "..5....5", "555..555", "555..555"], Vector2(randf_range(-9.0, 9.0), 42.0), 6.0, 0.4)
			if Spells.every(e, "_a", 0.17, dt):
				var k := _n(e, "k")
				var step := k % (STR + 3)
				var lap := k / (STR + 3)
				if step == 0:
					e.tm["mute"] = randi() % (STR - 1)
				var mute: int = e.tm.get("mute", 0)
				if step < STR and step != mute and step != mute + 1:
					var i := step if lap % 2 == 0 else STR - 1 - step
					var x := 12.0 + (W - 24.0) * i / (STR - 1)
					for j in 4:
						e.tm.get_or_add("later", []).append([0.01 + j * 0.11, func():
							b.bullets.add(Vector2(x + sin(j * 1.6) * 3.0, H * 0.12), Vector2(0, 74.0), 2, [4, 5, 0, 7, 3, 2, 1, 4, 5][i])])
			if Spells.every(e, "c", 1.5, dt):
				Spells.ring(b, ben, 24, 44.0, randf() * TAU, 11, 4)
		"ttk3":  # 乐符「Double Score」：两张五线谱从两边垂下来，左右摆着交错；谱上隔一会儿断开一截，可以穿过去
			if Spells.every(e, "_a", 0.13, dt):
				var k := _n(e, "k")
				if k % 13 < 8:
					for s in 2:
						var side := -1.0 if s == 0 else 1.0
						var from := ben if s == 0 else yatsu
						var a := PI / 2.0 - side * (0.42 + 0.5 * sin(t * 0.7))
						var nor := Vector2.from_angle(a + PI / 2.0)
						for i in 5:
							Spells.shot(b, from + nor * (i - 2) * 8.0, a, 78.0, 2, 4 if s == 0 else 7)
						if k % 4 == 1:   # 谱上的音符
							Spells.shot(b, from + nor * ((k / 4 * 3 + s) % 5 - 2) * 8.0, a, 78.0, 1, [0, 3, 1][(k / 4) % 3])
			if Spells.every(e, "b", 1.9, dt):
				Spells.ring(b, P, 18, 46.0, randf() * TAU, 0, 5)
