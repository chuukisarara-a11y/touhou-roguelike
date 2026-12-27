extends Node2D
## 符卡连战：两场之间的准备界面。列出全部对手和进度，可以看行囊，准备好了再开打。

func _ready() -> void:
	var h := G.field_h()
	var r: Dictionary = G.run.rush
	UI.backdrop(self)
	UI.status(self)
	UI.label(self, "%s　%d / %d" % [G.extra_name() if G.is_extra() else "符卡连战", r.i + 1, r.list.size()], 26, 12, Color(1, 0.85, 0.55))
	var cur: Dictionary = r.list[r.i]
	var pic := UI.picture(self, cur.pic if cur.id == "" else "p_" + Db.BOSSES[cur.id].tex.trim_prefix("c_"), 40)
	UI.label(self, "下一个对手：" + (cur.name if cur.id == "" else Db.BOSSES[cur.id].name), 162, 12, Color(1, 0.75, 0.8))
	# 对手一览：打过的变暗，当前的有框，之后的只露剪影
	var n: int = r.list.size()
	var step := (G.FIELD_W - 12.0) / n
	for i in n:
		var x := 6.0 + step * i
		var bg := ColorRect.new()
		bg.color = Color(0.62, 0.3, 0.45) if i == r.i else Color(0.16, 0.12, 0.30, 0.95)
		bg.position = Vector2(x + 1, 184)
		bg.size = Vector2(step - 2, 38)
		add_child(bg)
		var foe: Dictionary = r.list[i] if r.list[i].id == "" else Db.BOSSES[r.list[i].id]
		var t: Texture2D = G.tex(foe.tex + ("_0" if foe.get("anim", false) else ""))
		var s := Sprite2D.new()
		s.texture = t
		s.scale = Vector2.ONE * minf(1.0, minf((step - 4.0) / t.get_width(), 34.0 / t.get_height()))
		s.position = Vector2(x + step / 2.0, 203)
		s.modulate = Color(1, 1, 1, 0.35) if i < r.i else (Color.WHITE if i == r.i else Color(0, 0, 0, 0.8))
		add_child(s)
	UI.label(self, "被弹 %d 次　用时 %s" % [G.run.get("stats", {}).get("hits", 0), G.clock(G.run.get("stats", {}).get("time", 0.0))], 230, 10, Color(0.8, 0.8, 0.95))
	pic.modulate.a = 1.0
	UI.button(self, Bag.summary(), h - 84, func(): Bag.open(self), 24.0)
	ACard.trim.call_deferred(self)
	UI.button(self, "开打", h - 56, _fight, 28.0)
	UI.label(self, "退出后可以从「继续游戏」接着打", h - 18, 10, Color(0.6, 0.6, 0.75))

func _fight() -> void:
	G.main.rush_fight()

func on_back() -> void:
	G.main.goto("title")

func bot_step() -> void:
	_fight()
