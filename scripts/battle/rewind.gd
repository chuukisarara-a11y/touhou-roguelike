class_name Rewind
extends RefCounted
## 「回看」（v0.102）：战斗时一直记着最近 4 秒（每 0.05 秒一格），倒下以后可以慢放，看清是哪颗弹、从哪边来的。
## 只留在内存里，不进存档。

const STEP := 0.05
const KEEP := 80
const N := 6         # 每颗弹 6 个数：位置、速度（两格之间按它推算）、朝向、形状和颜色
static var clip := {}   # 最近一次倒下：{frames, hit, foe, h}

var frames := []     # 每格 {p 自机, b 弹, l 激光, e 敌人}
var hit := []        # 打中自机的那颗：[位置, 形状（-1 是激光）, 颜色, 谁放的]
var _t := 0.0

func tick(dt: float, battle) -> void:
	_t += dt
	if _t < STEP:
		return
	_t = fmod(_t, STEP)
	snap(battle)

func snap(battle) -> void:
	var a := PackedFloat32Array()
	var bl: Array = battle.bullets.list
	a.resize(bl.size() * N)
	var i := 0
	for b in bl:
		a[i] = b.pos.x
		a[i + 1] = b.pos.y
		a[i + 2] = b.vel.x if b.delay <= 0.0 else 0.0
		a[i + 3] = b.vel.y if b.delay <= 0.0 else 0.0
		a[i + 4] = b.age * 5.0 if b.shape == 4 else b.face + PI / 2.0
		a[i + 5] = b.shape * 8 + b.col
		i += N
	var ls := []
	for l in battle.bullets.lasers:
		ls.append([l.o, l.o + Vector2.from_angle(l.a) * l.length, l.cur_w(), l.col])
	var es := []
	for e: EnemyLayer.Enemy in battle.enemies.list:
		if e.dead:
			continue
		var tn: String = e.tex if not e.is_boss else e.phases[e.phase_i].get("tex", e.def.tex)
		if (e.anim if not e.is_boss else e.def.get("anim", false)):
			tn += "_0"
		es.append([e.pos, tn, e.scale])
	frames.append({"p": battle.player.position, "b": a, "l": ls, "e": es})
	if frames.size() > KEEP:
		frames.pop_front()

## 倒下了：把这 4 秒封起来
func seal(battle) -> void:
	snap(battle)
	var foe := ""
	var by: String = hit[3] if hit.size() > 3 else ""
	if Db.BOSSES.has(by):
		foe = Db.BOSSES[by].name
	elif by != "":
		foe = MobDex.name_of(by)
	clip = {"frames": frames.duplicate(), "hit": hit.duplicate(), "foe": foe, "h": battle.field_h, "ch": G.run.char}

const SHAPE := ["小圆弹", "大圆弹", "米粒弹", "小刀", "星弹", "蝴蝶弹", "札弹", "人偶弹", "花瓣", "火焰", "冰晶", "音符", "鳞弹", "灵弹", "心弹"]
const DIR := ["右边", "右下方", "下面", "左下方", "左边", "左上方", "上面", "右上方"]

## 一句话说明：哪种弹、从哪边来
static func words() -> String:
	var ht: Array = clip.hit
	if ht.is_empty():
		return "没看清是什么打中的。"
	var who: String = "%s的" % clip.foe if clip.foe != "" else ""
	if int(ht[1]) == -2:
		return "你撞上了%s。" % (clip.foe if clip.foe != "" else "敌人")
	if int(ht[1]) < 0:
		return "%s激光扫中了你。" % who
	var v: Vector2 = ht[4]
	var from := ""
	if v.length() > 4.0:
		from = "从%s飞来，" % DIR[posmod(roundi((-v).angle() / (PI / 4.0)), 8)]
	return "%s%s，%s打中了你。" % [who, SHAPE[ht[1]], from] if from != "" else "%s%s停在原地，你碰上了它。" % [who, SHAPE[ht[1]]]

static func open(parent: Node) -> UI.Overlay:
	var h := G.field_h()
	var k: float = minf((h - 104.0) / clip.h, 0.86)
	var vw := roundf(G.FIELD_W * k)
	var vh := roundf(clip.h * k)
	var ov := UI.Overlay.new("倒下前的 4 秒", vh + 92.0)
	parent.add_child(ov)
	var v := View.new()
	v.k = k
	v.position = Vector2(roundf((G.FIELD_W - vw) / 2.0), 22)
	v.size = Vector2(vw, vh)
	ov.panel.add_child(v)
	ov.y = 24.0 + vh
	var l := UI.label(ov.panel, words(), ov.y, 10, Color(1.0, 0.8, 0.75), 8, G.FIELD_W - 16.0)
	ov.y += maxf(26.0, l.size.y) + 2.0
	var w := (G.FIELD_W - 28.0) / 3.0
	var sb: Button = null
	var bs := [sb]
	bs[0] = UI.button(ov.panel, v.SPEEDS[v.sp][0], ov.y, func():
		v.sp = (v.sp + 1) % v.SPEEDS.size()
		UI.set_text(bs[0], v.SPEEDS[v.sp][0]), 24.0, false, {}, 8.0, w)
	UI.button(ov.panel, "停 / 放", ov.y, func(): v.stop = not v.stop, 24.0, false, {}, 14.0 + w, w)
	UI.button(ov.panel, "关闭", ov.y, func(): ov.close(), 24.0, false, {}, 20.0 + w * 2.0, w)
	return ov

## 画面：照着记下来的数据重画，不重新算弹幕
class View extends Control:
	const SPEEDS := [["最慢", 0.25], ["慢放", 0.5], ["原速", 1.0]]
	var k := 1.0
	var t := 0.0
	var sp := 1
	var stop := false
	func _init() -> void:
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func total() -> float:
		return Rewind.clip.frames.size() * STEP
	func _process(dt: float) -> void:
		if stop:
			return
		var left := total() - t
		t += dt * (SPEEDS[sp][1] if left > 0.0 else 1.0)   # 放到最后定住 2 秒，再从头来
		if t > total() + 2.0:
			t = 0.0
		queue_redraw()
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.04, 0.12))
		var fr: Array = Rewind.clip.frames
		if fr.is_empty():
			return
		var i := mini(int(t / STEP), fr.size() - 1)
		var d := clampf(t - i * STEP, 0.0, STEP) if i < fr.size() - 1 else 0.0
		var f: Dictionary = fr[i]
		var base := Transform2D(0.0, Vector2(k, k), 0.0, Vector2.ZERO)
		draw_set_transform_matrix(base)
		for l in f.l:
			var c: Color = BulletLayer.COLORS[l[3]]
			if l[2] <= 0.0:
				draw_line(l[0], l[1], Color(c.r, c.g, c.b, 0.4), 1.0)
			else:
				draw_line(l[0], l[1], Color(c.r, c.g, c.b, 0.85), l[2])
				draw_line(l[0], l[1], Color(1, 1, 1, 0.95), l[2] * 0.45)
		for e in f.e:
			var tx := G.tex(e[1])
			var sz: Vector2 = tx.get_size() * e[2]
			draw_texture_rect(tx, Rect2(e[0] - sz / 2.0, sz), false)
		var tr := PackedVector2Array()   # 自机走过的路
		for j in range(maxi(0, i - 24), i + 1):
			tr.append(fr[j].p)
		if tr.size() >= 2:
			draw_polyline(tr, Color(0.6, 1.0, 0.8, 0.5), 1.5)
		var pt := G.tex(Outfit.tex("c_", Rewind.clip.ch))
		var pp: Vector2 = f.p if i >= fr.size() - 1 else (f.p as Vector2).lerp(fr[i + 1].p, d / STEP)
		draw_texture(pt, pp - pt.get_size() / 2.0, Color(1, 1, 1, 0.8))
		var atlas := G.tex("bullets", true)
		var a: PackedFloat32Array = f.b
		var j := 0
		while j < a.size():
			var p := Vector2(a[j] + a[j + 2] * d, a[j + 1] + a[j + 3] * d)
			var sc := int(a[j + 5])
			var shape := sc / 8
			draw_set_transform_matrix(base * Transform2D(a[j + 4] if shape == 4 or shape in BulletLayer.ROT_SHAPES else 0.0, p))
			draw_texture_rect_region(atlas, Rect2(-8, -8, 16, 16), Rect2((sc % 8) * 32, shape * 32, 32, 32))
			j += N
		draw_set_transform_matrix(base)
		draw_circle(pp, 2.6, Color(1, 0.25, 0.3))
		draw_circle(pp, 1.5, Color.WHITE)
		var ht: Array = Rewind.clip.hit
		if i >= fr.size() - 1 and not ht.is_empty():   # 最后一格：圈出打中你的那颗
			var o := t - total()
			var rad := 9.0 + 5.0 * absf(sin(o * 5.0))
			if int(ht[1]) >= 0:
				draw_set_transform_matrix(base * Transform2D(ht[5], ht[0]))
				draw_texture_rect_region(atlas, Rect2(-10, -10, 20, 20), Rect2(int(ht[2]) * 32, int(ht[1]) * 32, 32, 32))
				draw_set_transform_matrix(base)
				var v: Vector2 = ht[4]
				if v.length() > 4.0:
					draw_dashed_line(ht[0] - v.normalized() * 60.0, ht[0] - v.normalized() * 10.0, Color(1, 0.9, 0.4), 1.5, 4.0)
			draw_arc(ht[0], rad, 0, TAU, 28, Color(1, 0.9, 0.4), 1.8)
		draw_set_transform_matrix(Transform2D.IDENTITY)
		draw_rect(Rect2(0, size.y - 2.0, size.x, 2), Color(0.25, 0.22, 0.4))
		draw_rect(Rect2(0, size.y - 2.0, size.x * minf(1.0, t / total()), 2), Color(1, 0.8, 0.5))
