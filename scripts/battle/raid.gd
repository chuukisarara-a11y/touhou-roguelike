class_name Raid
extends Node2D
## 普通战斗的「小插曲」（v0.80）：有的战斗节点多一个目标，做到了多一份奖励，没做到也不扣东西。
## 名字写在地图节点下面，点地图最下面那行小字看说明。做法和精英的妖气（aura.gd）一样。

## name、开场横幅、说明、奖励说明、奖励（Ops 的写法）、做到了 / 没做到时说的话、颜色
const LIST := {
	"parade": {"name": "夜行队伍", "say": "一长队妖怪走过来了", "desc": "一长队小妖怪不停地走过去，把大半都打倒", "win": "60 钱", "ops": [["money", 60]],
		"ok": "队伍散了，满地都是它们掉下的零钱。", "no": "队伍摇摇晃晃地走远了。", "col": Color(1.0, 0.75, 0.45)},
	"thief": {"name": "偷钱的狸猫", "say": "钱袋被叼走了！", "desc": "一只狸猫叼着钱袋到处跑，在它溜走之前打倒它", "win": "一件宝具", "ops": [["relic", 0]],
		"ok": "钱袋里除了钱，还有它从别处偷来的东西。", "no": "狸猫做了个鬼脸，钻进草丛里不见了。", "col": Color(0.75, 0.95, 0.5)},
	"lamp": {"name": "夜路灯", "say": "别让灯熄了", "desc": "路中间有一盏纸灯笼，它会替你挡弹，挡满 14 发就熄了。让它亮到最后", "win": "回 1 心，符卡槽 +1 格", "ops": [["heal", 1]],
		"ok": "灯笼晃了晃，把前面的路照亮了一小段。", "no": "灯灭了。四周又暗了下来。", "col": Color(1.0, 0.85, 0.5)},
	"swift": {"name": "赶夜路", "say": "钟声之前打完", "desc": "在时间用完之前打完全部敌人", "win": "强化一张攻符", "ops": [["upgrade"]],
		"ok": "钟还没响。省下来的时间，够把符纸重新描一遍。", "no": "钟响了。算了，慢慢走吧。", "col": Color(0.65, 0.85, 1.0)},
	"pages": {"name": "散落的书页", "say": "书页飘下来了", "desc": "小铃的书散了，书页从天上飘下来。碰到就能接住，接满 10 张", "win": "改造一张符札", "ops": [["mod"]],
		"ok": "小铃：「一页都没少！背面的咒文，就送给你啦！」", "no": "剩下的几页被风吹走了。小铃蹲在地上数页码。", "col": Color(1.0, 0.95, 0.8)},
}
const CHANCE := 0.22
const LAMP_HP := 14
const LAMP_R := 9.0
const THIEF_T := 26.0
const SWIFT_T := [37.0, 41.0, 49.0, 51.0]   # 各章的时限：和机器人平时打完的时间（37、40、49、52 秒）差不多
const PAGE_NEED := 10
const PAGE_CD := 2.3     # 隔多久飘下来一张
const PARADE_T := 26.0

var b
var id := ""
var t := 0.0
var done := false        # 已经分出结果
var good := false
var total := 0           # 夜行队伍：一共来了多少
var hp := LAMP_HP
var lamp := Vector2.ZERO
var thief = null
var pages := []         # 书页：[位置, 左右摆的相位]
var got := 0
var _pcd := 1.6
var _flash := 0.0

## 生成一章的地图之后调用；第一层和有天气的节点不放
static func roll() -> void:
	if G.run.has("rush"):
		return
	for n in G.run.map:
		if n.type == "battle" and n.f > 0 and n.get("wx", "") == "" and G.rng.randf() < CHANCE:
			n["rd"] = LIST.keys()[G.rng.randi_range(0, LIST.size() - 1)]

static func here() -> String:
	if G.run.has("rush") or not G.practice.is_empty() or G.run.pos < 0 or G.run.pos >= G.run.map.size():
		return ""
	var n: Dictionary = G.run.map[G.run.pos]
	return n.get("rd", "") if n.type == "battle" else ""

func setup(battle, rid: String) -> void:
	b = battle
	id = rid
	lamp = Vector2(G.FIELD_W / 2.0, b.field_h * 0.6)

## 开打之前改编队：夜行队伍整场换成一长队
func shape(waves: Array) -> Array:
	if id != "parade":
		return waves
	var w := []
	var ch: int = clampi(G.run.chapter, 1, 4)
	var per: int = [3, 4, 5, 6][ch - 1]
	var tm := 0.6
	var row := 0
	while tm < PARADE_T:
		var s := 1.0 if row % 2 else -1.0
		var big := row % 5 == 4   # 每五排有一只大的压阵
		for i in (2 if big else per):
			var y: float = 26.0 + (row % 3) * 22.0
			w.append({"t": tm + i * 0.34, "kind": Waves._mobs[2 if big else (row / 2) % 2], "opts": {"hp_k": 0.5},
				"move": {"type": "drift", "pos": Vector2(G.FIELD_W / 2.0 - s * (G.FIELD_W / 2.0 + 10.0), y), "vel": Vector2(s * 40.0, 13.0)}})
		tm += 1.25
		row += 1
	w.sort_custom(func(a, c): return a.t < c.t)
	total = w.size()
	return [w]

func tick(dt: float) -> void:
	queue_redraw()
	_flash = maxf(0.0, _flash - dt)
	if id == "" or b.state != "play":
		return
	t += dt
	if done:
		return
	match id:
		"swift":
			if t >= limit():
				_end(false)
		"lamp":
			for bl in b.bullets.list:
				if not bl.dead and bl.pos.distance_squared_to(lamp) < (LAMP_R + bl.r) * (LAMP_R + bl.r):
					bl.dead = true
					hp -= 1
					_flash = 0.15
					b.fx.burst(lamp, LIST.lamp.col, 5, 12.0)
			if hp <= 0:
				b.fx.burst(lamp, Color(0.6, 0.6, 0.7), 18, 26.0)
				_end(false)
		"pages":
			_pcd -= dt
			if _pcd <= 0.0:
				_pcd = PAGE_CD
				pages.append([Vector2(randf_range(20.0, G.FIELD_W - 20.0), -6.0), randf() * TAU])
			var pp: Vector2 = b.player.position
			for p in pages:
				p[1] += dt * 2.0
				p[0] += Vector2(cos(p[1]) * 22.0, 40.0 + sin(p[1] * 2.0) * 12.0) * dt
				if p[0].distance_to(pp) < (24.0 if G.has("magnet") else 15.0):
					got += 1
					p[0].y = 9999.0
					Au.sfx("card", -8.0, 0.0, 1.0 + got * 0.04)
					b.fx.text(pp + Vector2(0, -16), "%d/%d" % [got, PAGE_NEED], LIST.pages.col)
			pages = pages.filter(func(p): return p[0].y < b.field_h + 8.0)
			if got >= PAGE_NEED:
				_end(true)
		"thief":
			if thief == null:
				if t > 1.5:
					thief = b.enemies.spawn("r_thief", {"type": "raid", "x0": -10.0}, b.get_meta("hp_mult"))
				return
			if thief.dead:
				b.items.drop_coins(thief.pos, 6)
				_end(true)
				return
			var u := t - 1.5
			if u >= THIEF_T:   # 溜走
				thief.gone = true
				b.fx.text(thief.pos, "溜走了", Color(0.8, 0.8, 0.9))
				_end(false)
				return
			var want := Vector2(G.FIELD_W * (0.5 + 0.4 * sin(u * 1.1)), b.field_h * (0.2 + 0.11 * sin(u * 1.9)))
			var hop := absf(sin(u * 5.0)) * 5.0
			thief.pos = thief.pos.move_toward(want - Vector2(0, hop), 150.0 * dt)

func limit() -> float:
	return SWIFT_T[clampi(G.run.chapter, 1, 4) - 1]

func _end(ok: bool) -> void:
	done = true
	good = ok
	b.banner = ("%s：成功！" if ok else "%s：没赶上") % LIST[id].name if id == "swift" else ("%s：成功！" if ok else "%s：失手了") % LIST[id].name
	b.banner_t = 1.4
	Au.sfx("card" if ok else "deny", -4.0)

## 打赢之后：返回奖励画面上写的话；没有小插曲就返回 ""
func result() -> String:
	if id == "":
		return ""
	if not done:   # 撑到打完才算的几种
		good = id in ["lamp", "swift"] or (id == "parade" and b.kills >= need())
	var d: Dictionary = LIST[id]
	if not good:
		return "「%s」%s" % [d.name, d.no]
	if id == "lamp":
		G.run.bomb = minf(float(G.bomb_max()), G.run.bomb + 1.0)
	if not G.bot:
		var n: Dictionary = G.meta.get_or_add("raids", {})
		n[id] = int(n.get(id, 0)) + 1
		G.ach("raid1")
		if n.size() >= LIST.size():
			G.ach("raid_all")
		G.save_meta()
	return "「%s」%s\n%s" % [d.name, d.ok, "　".join(Ops.apply(d.ops))]

func need() -> int:
	return ceili(total * [0.6, 0.65, 0.72, 0.78][clampi(G.run.chapter, 1, 4) - 1])   # 后面的章火力强，要多打一些

## 左上角写着现在的进度
func hud_text() -> String:
	if id == "" or b.state != "play":
		return ""
	if done:
		return ""
	match id:
		"parade": return "打倒 %d/%d" % [b.kills, need()]
		"thief": return "狸猫 还有 %d 秒" % ceili(maxf(0.0, THIEF_T + 1.5 - t))
		"lamp": return "灯 %d/%d" % [hp, LAMP_HP]
		"pages": return "书页 %d/%d" % [got, PAGE_NEED]
		"swift": return "还有 %d 秒" % ceili(maxf(0.0, limit() - t))
	return ""

func _draw_pages() -> void:
	for p in pages:
		draw_set_transform(p[0], sin(p[1]) * 0.5, Vector2(0.55 + 0.45 * absf(cos(p[1])), 1.0))   # 翻着飘
		draw_circle(Vector2.ZERO, 11.0, Color(LIST.pages.col, 0.13))
		draw_rect(Rect2(-5, -6.5, 10, 13), Color(0.35, 0.25, 0.2))
		draw_rect(Rect2(-4, -5.5, 8, 11), Color(1.0, 0.97, 0.86))
		for i in 4:
			draw_line(Vector2(-2.5, -3.5 + i * 2.2), Vector2(2.8 if i < 3 else 0.5, -3.5 + i * 2.2), Color(0.55, 0.42, 0.4), 0.7)
	draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	if b != null and id == "pages" and not done:
		_draw_pages()
	if b == null or id != "lamp" or (done and not good):
		return
	var k := float(hp) / LAMP_HP
	var glow := 26.0 + 8.0 * k + sin(t * 2.4) * 2.0
	var c: Color = LIST.lamp.col
	for i in 3:
		draw_circle(lamp, glow * (1.0 - i * 0.26), Color(c, 0.07 + 0.05 * k))
	var sway := Vector2(sin(t * 1.7) * 1.5, 0)
	var p := lamp + sway
	draw_line(p + Vector2(0, -13), p + Vector2(0, -9), Color(0.35, 0.25, 0.2), 1.5)
	draw_rect(Rect2(p + Vector2(-5, -10), Vector2(10, 2)), Color(0.3, 0.2, 0.2))
	var body: Color = Color(1.0, 0.9, 0.62).lerp(Color(0.45, 0.4, 0.45), 1.0 - k) if _flash <= 0.0 else Color.WHITE
	draw_set_transform(p, 0.0, Vector2(1.0, 1.12))
	draw_circle(Vector2.ZERO, 7.5, body)
	draw_circle(Vector2(0, 0.5), 4.0, Color(1.0, 0.65, 0.3, 0.35 + 0.5 * k))
	draw_set_transform(Vector2.ZERO)
	for i in 3:
		draw_line(p + Vector2(-6.4, -4 + i * 4.0), p + Vector2(6.4, -4 + i * 4.0), Color(0.6, 0.35, 0.25, 0.55), 0.8)
	draw_rect(Rect2(p + Vector2(-5, 8), Vector2(10, 2)), Color(0.3, 0.2, 0.2))
	draw_arc(lamp, 15.0, -PI / 2.0, -PI / 2.0 + TAU * k, 28, Color(c, 0.75), 1.2)
