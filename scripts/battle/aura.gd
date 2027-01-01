class_name Aura
extends Node2D
## 精英的「妖气」（v0.71）：地图上有的精英带着一种妖气，打起来多一样麻烦，打赢多一份奖励。
## 名字写在地图节点下面，点地图最下面那行小字看说明。通关过一次之后才出现。

## name、开场横幅的四个字、说明、奖励说明、奖励（Ops 的写法）、颜色
const LIST := {
	"gale": {"name": "疾", "say": "出弹更快", "desc": "出弹更快", "win": "强化一张攻符", "ops": [["upgrade"]], "col": Color(0.5, 0.95, 0.75)},
	"stone": {"name": "坚", "say": "体力更多", "desc": "体力更多", "win": "70 钱", "ops": [["money", 70]], "col": Color(0.85, 0.75, 0.55)},
	"wind": {"name": "风", "say": "弹随风摆", "desc": "敌弹被风吹得左右摇摆", "win": "回 2 心", "ops": [["heal", 2]], "col": Color(0.6, 0.85, 1.0)},
	"tide": {"name": "潮", "say": "脚下涨潮", "desc": "隔一阵子，脚下升起一排弹，只留一个缺口", "win": "心的上限 +1", "ops": [["maxhp", 1]], "col": Color(0.4, 0.65, 1.0)},
	"shade": {"name": "影", "say": "身后留影", "desc": "隔一阵子，你刚站过的地方会炸开一圈弹", "win": "多一件宝具", "ops": [["relic", 0]], "col": Color(0.75, 0.5, 1.0)},
	"ember": {"name": "残", "say": "余弹不散", "desc": "身边不断留下慢慢散开的弹", "win": "伤害永久 +10%", "ops": [["power"]], "col": Color(1.0, 0.6, 0.4)},
}
const CHANCE := 0.4      # 每个精英节点带妖气的概率
const GAP := 46.0        # 「潮」的缺口有多宽
const WARN := 1.1

var b
var id := ""
var cd := 3.0
var t := 0.0
var marks := []          # 影：[位置, 还有几秒]

static func open() -> bool:
	return G.meta.wins > 0 or G.meta.dev or G.bot

## 生成一章的地图之后调用
static func roll() -> void:
	if not open() or G.off("aura") or G.run.has("rush"):
		return
	for n in G.run.map:
		if n.type == "elite" and G.rng.randf() < CHANCE:
			n["au"] = LIST.keys()[G.rng.randi_range(0, LIST.size() - 1)]

## 现在所在的节点带什么妖气
static func here() -> String:
	if G.run.has("rush") or not G.practice.is_empty() or G.run.pos < 0 or G.run.pos >= G.run.map.size():
		return ""
	var n: Dictionary = G.run.map[G.run.pos]
	return n.get("au", "") if n.type == "elite" else ""

func setup(battle, aid: String) -> void:
	b = battle
	id = aid

func on_boss(e) -> void:
	if id == "gale":
		e.ease_ch *= 1.18

func tick(dt: float) -> void:
	queue_redraw()
	if id == "" or b.state != "play" or b.boss == null or b.boss.dead:
		return
	t += dt
	if id == "wind":
		var w := sin(t * 1.15) * 15.0 * dt
		for bl: BulletLayer.Bullet in b.bullets.list:
			if not bl.dead and bl.delay <= bl.age:
				bl.pos.x += w
	for m in marks:
		m[1] -= dt
		if m[1] <= 0.0:
			Spells.ring(b, m[0], 9 + 2 * mini(3, G.run.chapter), 46.0, randf() * TAU, 0, 4)
			b.fx.burst(m[0], LIST.shade.col, 10, 20.0)
	marks = marks.filter(func(m): return m[1] > 0.0)
	if b.boss.pause > 0.0:   # 换符卡的空档不添乱
		return
	cd -= dt
	if cd > 0.0:
		return
	match id:
		"tide":
			cd = 5.5
			var pp: Vector2 = b.player.position
			var gx := clampf(pp.x + randf_range(-60.0, 60.0), GAP * 0.6, G.FIELD_W - GAP * 0.6)
			var x := 5.0
			while x < G.FIELD_W:
				if absf(x - gx) > GAP / 2.0:
					var bl = b.bullets.add(Vector2(x, b.field_h - 4.0), Vector2(0, -44.0), 2, 1)
					Spells.hold(bl, WARN)
				x += 9.5
			Au.sfx("beat", -8.0, 0.0, 1.4)
		"shade":
			cd = 3.6
			marks.append([b.player.position, WARN])
		"ember":
			cd = 2.6
			Spells.ring(b, b.boss.pos, 12 + 2 * mini(3, G.run.chapter), 27.0, randf() * TAU, 1, 0)

func _draw() -> void:
	if id == "" or b == null:
		return
	var col: Color = LIST[id].col
	if b.boss != null and not b.boss.dead:
		var p: Vector2 = b.boss.pos
		for i in 3:
			var k := fmod(t * 0.6 + i / 3.0, 1.0)
			draw_arc(p, 14.0 + 22.0 * k, 0, TAU, 28, Color(col, 0.45 * (1.0 - k)), 1.5)
		draw_circle(p, 18.0, Color(col, 0.12))
	for m in marks:
		var q: float = m[1] / WARN
		draw_circle(m[0], 13.0, Color(col, 0.18))
		draw_arc(m[0], 13.0 + 12.0 * q, 0, TAU, 26, Color(col, 0.85), 1.2)
