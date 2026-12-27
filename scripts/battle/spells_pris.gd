class_name SpellsPris
## 骚灵三姐妹：露娜萨（中，小提琴）、梅露兰（左，小号）、莉莉卡（右，键盘）。v0.79。
## 三个人轮着在拍子上出弹；符卡名出自《东方妖妖梦》。只有弹幕按拍子走，不放旋律。

const IDS := ["pri0", "pri1", "pri2", "pri3"]
const BEAT := 0.46
const RAINBOW := [0, 7, 3, 2, 5, 1, 4]

## 一个音符：符头、符干、符尾
const NOTE := [Vector2(0, 0), Vector2(4.5, -6), Vector2(4.5, -10.5), Vector2(4.5, -15), Vector2(8.5, -12)]
## 飘在空中的小提琴、小号、键盘（骚灵的乐器会自己动）
const VIOLIN := [Vector2(-7, 0), Vector2(-2, 4), Vector2(-2, -4), Vector2(3, 0), Vector2(9, 0), Vector2(15, 0)]
const HORN := [Vector2(-9, 0), Vector2(-3, 0), Vector2(3, 0), Vector2(9, -4), Vector2(9, 4), Vector2(13, -8), Vector2(13, 8)]
const KEYS := [Vector2(-15, 0), Vector2(-10, 0), Vector2(-5, 0), Vector2(0, 0), Vector2(5, 0), Vector2(10, 0), Vector2(15, 0)]

static func _n(e, key: String) -> int:
	var k: int = e.tm.get(key, 0)
	e.tm[key] = k + 1
	return k

static func _note(b, at: Vector2, vel: Vector2, col: int) -> void:
	var a := SpellsTemple._shape(b, at, NOTE, 0.0, vel, 0.0, 0, col)
	a[0].shape = 1
	a[0].r = b.bullets.RADII[1]

static func run(e, id: String, dt: float, b) -> void:
	var t: float = e.pt
	var P: Vector2 = e.pos
	var W: float = G.FIELD_W
	var H: float = b.field_h
	var pp: Vector2 = b.player.position
	var merlin := P + Vector2(-22.0, 2.0)
	var lyrica := P + Vector2(22.0, 2.0)
	SpellsMid._tick_later(e, dt)
	match id:
		"pri0":  # 热身：三个人一人一拍，第四拍一起来
			if Spells.every(e, "a", BEAT, dt):
				var k := _n(e, "k")
				if k % 4 in [0, 3]:   # 小提琴：弯着走的长音
					for i in 5:
						var bl = Spells.shot(b, P, Spells.aim(b, P) + (i - 2) * 0.42, 66.0, 2, 7)
						bl.w = 0.34 if k % 8 < 4 else -0.34
				if k % 4 in [1, 3]:   # 小号：一口气吹出一圈
					Spells.ring(b, merlin, 16, 48.0, k * 0.21, 0, 4)
				if k % 4 in [2, 3]:   # 键盘：一排琴键
					for i in 6:
						b.bullets.add(Vector2(lyrica.x + (i - 2.5) * 17.0, lyrica.y + 6.0), Vector2((i - 2.5) * 9.0, 58.0), 6, 6 if i % 2 else 0)
		"pri1":  # 骚符「Live Poltergeist」：三件乐器自己飞出去，在半空轮流演奏
			var c := Vector2(W / 2.0, H * 0.27)
			var pos := []
			for i in 3:
				var a := t * 0.7 + TAU * i / 3.0
				pos.append(c + Vector2(cos(a) * W * 0.36, sin(a * 2.0) * H * 0.09))
			var on := [SpellsTemple._carry(e, b, "v", VIOLIN, pos[0], -0.6 + sin(t * 3.0) * 0.2, 0, 7, dt),
				SpellsTemple._carry(e, b, "h", HORN, pos[1], PI / 2.0 + sin(t * 2.0) * 0.3, 0, 4, dt),
				SpellsTemple._carry(e, b, "y", KEYS, pos[2], sin(t * 2.4) * 0.2, 6, 6, dt)]
			if Spells.every(e, "a", BEAT, dt):
				var k := _n(e, "k")
				var j := k % 3
				if on[j]:
					match j:
						0:
							for bl in Spells.ring(b, pos[0], 16, 58.0, k * 0.37, 2, 7):
								bl.w = 0.3 if k % 2 else -0.3
						1:
							Spells.fan(b, pos[1], PI / 2.0, 4, 1.5, 52.0, 1, 4)
							Spells.fan(b, pos[1], PI / 2.0, 5, 1.8, 66.0, 0, 1)
						2:
							for i in 7:
								b.bullets.add(pos[2] + KEYS[i] * 1.2, Vector2(KEYS[i].x * 1.4, 52.0 + 8.0 * (i % 2)), 6, 6 if i % 2 else 0)
			if Spells.every(e, "b", BEAT * 4.0, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.36, 76.0, 2, 3)
			if Spells.every(e, "z1", 1.2, dt):   # 三种音色混在一起
				Spells.ring(b, P, 18, 42.0, t * 0.6, 11, [7, 4, 6][int(t) % 3])
		"pri2":  # 合葬「棱镜协奏曲」：一束白光照进棱镜，散成七色，慢慢来回扫
			var c := Vector2(W / 2.0, H * 0.33)
			var tri := []
			for s in 3:
				var p0 := Vector2.from_angle(-PI / 2.0 + TAU * s / 3.0) * 24.0
				var p1 := Vector2.from_angle(-PI / 2.0 + TAU * (s + 1) / 3.0) * 24.0
				for i in 5:
					tri.append(p0.lerp(p1, i / 5.0))
			if not SpellsTemple._carry(e, b, "tri", tri, c, sin(t * 0.5) * 0.25, 0, 6, dt, 1.6):
				return
			if t > 0.8 and Spells.every(e, "in", 0.09, dt):   # 白光
				var bl = b.bullets.add(P + Vector2(0, 8), (c - P).normalized() * 120.0, 2, 6)
				bl.life = bl.age + (c - P).length() / 120.0
			if t > 1.6 and Spells.every(e, "out", 0.15, dt):
				var mid := PI / 2.0 + sin(t * 0.3) * 0.55
				for i in 7:
					Spells.shot(b, c + Vector2(0, 8), mid + (i - 3) * 0.31, 78.0, 2, RAINBOW[i])
			if Spells.every(e, "b", BEAT * 6.0, dt):   # 两边的妹妹接着伴奏
				var k := _n(e, "k")
				Spells.ring(b, merlin if k % 2 else lyrica, 14, 44.0, k * 0.3, 0, 4 if k % 2 else 0)
		"pri3":  # 大合葬「灵车大协奏曲怪」：两条五线谱从两边流过来，音符高高低低；小节线上留一个空
			if Spells.every(e, "a", BEAT, dt):
				var k := _n(e, "k")
				for s in 2:
					var dir := -1.0 if s == 0 else 1.0
					var top := H * (0.24 + 0.2 * s)
					var x := W + 6.0 if s == 0 else -6.0
					var v := Vector2(dir * 47.0, 20.0)
					if k % 6 == 5:   # 小节线
						var gap := (k / 6 + s * 2) % 4
						for i in 9:
							if absi(i - 1 - gap * 2) > 1:
								b.bullets.add(Vector2(x, top + i * 8.0), v, 0, 6)
					else:
						var row := posmod(int(round(2.0 + 2.4 * sin(k * 0.9 + s * 2.0))), 5)
						_note(b, Vector2(x, top + row * 16.0), v, RAINBOW[(k + s * 3) % 7])
				if k % 3 == 2:
					for bl in Spells.fan(b, P, Spells.aim(b, P), 7, 1.1, 66.0, 2, 7):
						bl.w = 0.1
				if k % 8 == 0:
					Spells.ring(b, merlin if k % 16 == 0 else lyrica, 20, 46.0, k * 0.17, 0, 4 if k % 16 == 0 else 0)
