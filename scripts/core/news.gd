class_name News
## 标题画面「更新内容」：最新的写在最前面。每次打包加一条，几句话就好。[版本, [一句, 一句, …]]
const LIST := [
	["v0.57", ["第一、二章每个地方多了一组小怪，一共 40 种。", "六种新的编队：翻筋斗、车队、方阵……", "每个角色在每一章都有自己的专属事件，一共加了 12 个。"]],
	["v0.56", ["新玩法「文花帖」：用射命丸文给符卡拍照，一共 40 张，在「其他玩法」里。", "第一、二章的每位精英各多了一张新符卡。"]],
	["v0.55", ["地图新房间「偶遇」：挑一位熟面孔同行，陪你打 3 场，一共 11 位，还送见面礼。她们认识对手的话，会插两句嘴。", "第三章、终章的每位精英各多了一张新符卡。", "异变等级重新排过，前几级没有那么陡了。", "标题画面加了这一页。"]],
	["v0.54", ["图鉴新增「妖怪」一页：小怪和对手的名字、介绍。"]],
	["v0.53", ["第三章、终章加了 7 个随机事件和两组小怪。", "第一章偏难的符卡放软了；灵梦伤害 +15%。"]],
	["v0.52", ["新精英：清兰（第三章）、永江衣玖（终章）。"]],
	["v0.51", ["「其他玩法」里的自选规则：24 条规则随意搭。", "两种新的弹幕试炼。"]],
	["v0.50", ["终章的另一位 Boss：摩多罗隐岐奈。", "设置里可以调战斗背景的亮度。"]],
	["v0.48～0.49", ["弹幕试炼：只躲不打的小房间。", "两章之间的幕间对话。"]],
	["v0.47", ["章末 Boss 会留下战利品。", "新难度「轻松」。"]],
	["v0.46", ["同系列的攻符凑齐会有共鸣。", "边玩边学的教学提示。"]],
	["v0.42～0.44", ["Last Word：高异变等级里 Boss 的压箱底符卡。", "Extra 关：对手是藤原妹红。"]],
	["v0.41", ["地图左上角的委托。"]],
	["v0.35～0.39", ["符卡连战；第一、二章的 Boss 和精英都多了人。"]],
	["v0.30～0.33", ["每个角色的第二套装备、道中天气、宝箱、新系列「斩」。"]],
	["v0.24～0.29", ["符卡练习、每局统计、战绩、求签。"]],
	["v0.18～0.21", ["三位新角色：蕾米莉亚、藤原妹红、宇佐见莲子。"]],
]

static func unread() -> bool:
	return G.meta.get("news", "") != G.VER

static func open(parent: Node) -> void:
	G.meta["news"] = G.VER
	G.save_meta()
	var h: float = G.field_h() - 60.0
	var ov := UI.Overlay.new("更新内容", h)
	parent.add_child(ov)
	var box := h - 22.0 - 44.0
	var sc := UI.Scroll.new(Vector2(0, ov.y), Vector2(G.FIELD_W, box))
	ov.panel.add_child(sc)
	var y := 0.0
	for n in LIST:
		var a := UI.label(sc.content, n[0], y, 12, Color(1, 0.85, 0.55), 12, G.FIELD_W - 24.0)
		a.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		y += 16.0
		for s in n[1]:
			var l := UI.label(sc.content, "・" + s, y, 10, Color(0.9, 0.9, 1.0), 12, G.FIELD_W - 28.0)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			y += UI.text_h("・" + s, G.FIELD_W - 28.0, 10) + 2.0
		y += 6.0
	sc.content_h = y
	ov.y += box + 6.0
	ov.add_close()
	ov.add_button("知道了", func(): ov.close(), 26.0)
