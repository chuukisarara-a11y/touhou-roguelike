class_name PhotoShoot
extends Trial
## 文花帖的一场取材：不攻击，按「拍」把取景框里的弹抹掉；对手在框里才算一张。
## 拍满张数就成功；被弹 HEARTS 次或者时间到就失败。胶卷自己会卷，慢慢移动、擦弹时卷得更快。

const LIMIT := 90.0
const HEARTS := 4
const SIZE := Vector2(96, 70)
const AHEAD := 92.0          # 取景框中心在自机前方多远
const WIND := 4.2            # 卷一次胶卷几秒

var page := 0
var idx := 0
var key := ""
var film := 0.4
var shots := []              # 拍成的 [分数, Image, 图案]
var total := 0
var pace := 1.0             # 最难的几张：对手和敌弹整个放慢（photos.gd 每行的第五项）
var flash := 0.0
var last_txt := ""
var _busy := false
var _pop := 0.0
var _g0 := 0
var _why := ""

func setup_photo(b, p: int, i: int) -> void:
	battle = b
	page = p
	idx = i
	key = Photos.key(p, i)
	var bid: String = Photos.PAGES[p].list[i][0]
	id = bid
	def = {"goal": "photo", "name": Photos.phase(p, i).name, "who": Db.BOSSES[bid].name, "tex": Db.BOSSES[bid].tex}
	G.run.hearts = HEARTS
	G.run.max_hearts = HEARTS

func boss_def() -> Dictionary:
	var d: Dictionary = Db.BOSSES[id].duplicate()
	var ph: Dictionary = Photos.phase(page, idx).duplicate()
	var it: Array = Photos.PAGES[page].list[idx]
	pace = it[4] if it.size() > 4 else 1.0
	ph["hp"] = 1.0
	ph["time"] = LIMIT
	ph["ease"] = ph.get("ease", 1.0) * (it[3] if it.size() > 3 else 0.92 if page < 4 else 0.82)   # 要凑到跟前去拍，出弹放慢一点
	ph.erase("alt")
	d["coins"] = 0
	d["phases"] = [ph]
	return d

func need() -> int:
	return Photos.PAGES[page].need

func rank() -> int:
	return 0 if shots.size() < need() else 2 if battle.hits == 0 else 1

func hud_text() -> String:
	return "照片 %d/%d　%d 分" % [shots.size(), need(), total]

func frame() -> Rect2:
	var c: Vector2 = battle.player.position + Vector2(0, -AHEAD)
	c.x = clampf(c.x, SIZE.x / 2.0, G.FIELD_W - SIZE.x / 2.0)
	c.y = maxf(c.y, SIZE.y / 2.0 + 20.0)
	return Rect2(c - SIZE / 2.0, SIZE)

func in_frame() -> bool:
	return battle.boss != null and not battle.boss.dead and frame().grow(-6.0).has_point(battle.boss.pos)

func tick(dt: float) -> void:
	queue_redraw()
	flash = move_toward(flash, 0.0, dt * 3.0)
	_pop = move_toward(_pop, 0.0, dt * 1.6)
	if battle.state != "play" or battle.boss == null or battle.boss.pause > 0.0:
		return
	_t += dt
	var was := film
	film = minf(1.0, film + dt / WIND * (1.5 if G.focus_on else 1.0) + (battle.grazes - _g0) * 0.03)
	_g0 = battle.grazes
	if was < 1.0 and film >= 1.0:
		Au.sfx("click", -4.0, 0.0, 1.5)
	if G.bot and film >= 1.0 and in_frame():
		shutter()

func on_hit() -> void:
	G.run.hearts -= 1
	if G.run.hearts <= 0:
		lose("相机摔坏了")

func lose(why: String) -> void:
	if battle.state != "play":
		return
	_why = why
	battle.state = "lost"
	battle.end_t = 1.6
	battle.banner = why
	battle.banner_t = 1.6

func shutter() -> void:
	if film < 1.0 or _busy or battle.state != "play" or battle.boss == null or battle.boss.pause > 0.0:
		return
	_busy = true
	film = 0.0
	var r := frame()
	var ok := in_frame()
	var img: Image = null
	if DisplayServer.get_name() != "headless":   # 照片就是真的截图：藏起界面和取景框，画一帧再截
		visible = false
		battle.hud.visible = false
		await RenderingServer.frame_post_draw
		if not is_inside_tree():
			return
		var full := get_viewport().get_texture().get_image()
		visible = true
		battle.hud.visible = true
		if full != null:
			var k := full.get_width() / float(G.FIELD_W)
			img = full.get_region(Rect2i(Vector2i(r.position * k), Vector2i(r.size * k)))
			img.resize(int(SIZE.x) * 2, int(SIZE.y) * 2, Image.INTERPOLATE_BILINEAR if k > 2.0 else Image.INTERPOLATE_NEAREST)
	_busy = false
	if battle.state != "play" or battle.boss == null:   # 等那一帧的时候，场次刚好结束了
		return
	flash = 1.0
	Au.sfx("camera")
	G.buzz(20)
	var n := 0
	var near := 99.0
	for bl: BulletLayer.Bullet in battle.bullets.list:
		if bl.dead:
			continue
		near = minf(near, bl.pos.distance_to(battle.player.position))
		if r.has_point(bl.pos):
			bl.dead = true
			battle.bullets._van(bl)
			n += 1
	battle.bullet_slow_t = maxf(battle.bullet_slow_t, 0.6)
	if not ok:
		film = 0.35   # 没拍到人：胶卷只用掉一部分
		battle.fx.text(battle.player.position + Vector2(0, -26), "没拍到人", Color(0.8, 0.8, 0.9))
		return
	var pts := 200 + mini(n, 60) * 10
	var tags := PackedStringArray()
	var off: float = battle.boss.pos.distance_to(r.get_center())
	if off < 12.0:
		pts += 200
		tags.append("正中央")
	if n >= 30:
		pts += 200
		tags.append("弹幕如花")
	if near < 11.0:
		pts += 200
		tags.append("千钧一发")
	if battle.player.position.distance_to(battle.boss.pos) < 84.0:
		pts += 150
		tags.append("贴脸")
	total += pts
	shots.append([pts, img, ImageTexture.create_from_image(img) if img != null else null])
	last_txt = "%d 分　%s" % [pts, "・".join(tags)]
	_pop = 1.0
	if shots.size() >= need():
		battle.boss.dead = true
		battle.boss = null
		battle._win()
		battle.banner = "取材成功"

## 这次最好的一张
func best_shot() -> Image:
	var b = null
	for s in shots:
		if b == null or s[0] > b[0]:
			b = s
	return null if b == null else b[1]

func result() -> Dictionary:
	return {"page": page, "idx": idx, "ok": battle.state == "won", "why": _why, "score": total, "n": shots.size(), "hits": battle.hits, "img": best_shot()}

func _draw() -> void:
	var f := G.font
	if battle.state == "play" and battle.boss != null:
		var r := frame()
		var c := Color(0.75, 0.75, 0.85, 0.45)
		if film >= 1.0:
			c = Color(1.0, 0.85, 0.35, 0.95) if in_frame() else Color(1, 1, 1, 0.75)
		var l := 12.0
		for sx in [0.0, 1.0]:
			for sy in [0.0, 1.0]:
				var p := r.position + Vector2(sx, sy) * r.size
				draw_line(p, p + Vector2(l * (1.0 - 2.0 * sx), 0), c, 1.5)
				draw_line(p, p + Vector2(0, l * (1.0 - 2.0 * sy)), c, 1.5)
		var m := r.get_center()
		draw_line(m - Vector2(4, 0), m + Vector2(4, 0), c, 1.0)
		draw_line(m - Vector2(0, 4), m + Vector2(0, 4), c, 1.0)
		if film < 1.0:   # 胶卷：框底下的一条
			draw_rect(Rect2(r.position.x, r.end.y + 2, r.size.x, 2), Color(0, 0, 0, 0.5))
			draw_rect(Rect2(r.position.x, r.end.y + 2, r.size.x * film, 2), Color(0.6, 0.9, 1.0, 0.9))
		if flash > 0.0:
			draw_rect(r, Color(1, 1, 1, flash * 0.7))
	# 拍好的照片贴在左下角，刚拍的那张从大变小
	for i in shots.size():
		var t: Texture2D = shots[i][2]
		var w := 22.0
		var at := Rect2((50.0 if battle.hud.bomb_rect.position.x < 50.0 else 4.0) + i * 25.0, battle.field_h - 21.0, w, w * SIZE.y / SIZE.x)
		if i == shots.size() - 1 and _pop > 0.0:
			var k := clampf(_pop * 1.6 - 0.6, 0.0, 1.0)
			k = k * k * (3.0 - 2.0 * k)
			var big := Rect2(at.position.x, battle.field_h - 66.0, 82.0, 82.0 * SIZE.y / SIZE.x)   # 放在最底下，不挡弹
			at = Rect2(at.position.lerp(big.position, k), at.size.lerp(big.size, k))
		draw_rect(at.grow(1.5), Color(0.96, 0.95, 0.9, 0.95))
		if t != null:
			draw_texture_rect(t, at, false)
		else:
			draw_rect(at, Color(0.2, 0.2, 0.35))
	if _pop > 0.0 and last_txt != "":
		draw_string(f, Vector2(0, battle.field_h - 72.0), last_txt, HORIZONTAL_ALIGNMENT_CENTER, G.FIELD_W, 12, Color(1, 0.92, 0.55, minf(1.0, _pop * 2.0)))
