extends Node2D
## 文花帖：射命丸文的相册。一页五张，点一张去拍；拍回来的照片就贴在这里。

var _back := {}
static var page := 0
var _fresh := false

func setup(arg: Dictionary) -> void:
	_back = arg
	if arg.has("page"):
		page = arg.page
	if arg.get("ok", false):   # 这时已经退出练习状态，成就才算数
		_fresh = Photos.note(Photos.key(arg.page, arg.idx), arg.score, arg.hits == 0, arg.img)

func _ready() -> void:
	var h := G.field_h()
	UI.backdrop(self)
	page = clampi(page, 0, Photos.PAGES.size() - 1)
	var p: Dictionary = Photos.PAGES[page]
	UI.label(self, "文花帖　%d / %d 张" % [Photos.total(), Photos.PAGES.size() * 5], 6, 12, Color(1, 0.85, 0.55))
	UI.button(self, "◀", 22, func(): _turn(-1), 22.0, false, {}, 6, 26)
	UI.button(self, "▶", 22, func(): _turn(1), 22.0, false, {}, G.FIELD_W - 32, 26)
	var open: bool = Photos.open(page)
	UI.label(self, "第 %d 页　%s" % [page + 1, p.name if open else "？？？"], 27, 12, Color(0.95, 0.92, 0.85), 34, G.FIELD_W - 68)
	UI.button(self, "返回", h - 30, func(): G.main.goto("chars", {"tab": 1}), 24.0)
	if not open:
		UI.label(self, "上一页拍成 3 张才能看。\n（现在 %d 张）" % Photos.done(page - 1), 120, 12, Color(0.8, 0.8, 0.92), 16)
		return
	var sc := UI.Scroll.new(Vector2(0, 48), Vector2(G.FIELD_W, h - 48 - 34))
	add_child(sc)
	var y := 0.0
	var l := UI.label(sc.content, "每张要拍 %d 次，对手要在取景框里。" % p.need, y, 10, Color(0.8, 0.85, 1.0), 6)
	y += l.size.y + 4.0
	for i in p.list.size():
		y = _row(sc, i, y)
	sc.content_h = y
	if _back.has("ok"):
		_show.call_deferred()
	elif G.meta.get("photos", {}).is_empty():
		_help.call_deferred()

func _turn(d: int) -> void:
	page = posmod(page + d, Photos.PAGES.size())
	G.main.goto("photos")

## 贴在相册里的一张照片；没拍过是黑影
func _photo(parent: Node, k: String, bid: String, r: Rect2) -> void:
	var paper := ColorRect.new()
	paper.color = Color(0.94, 0.92, 0.86)
	paper.position = r.position - Vector2(2, 2)
	paper.size = r.size + Vector2(4, 4)
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(paper)
	var tr := TextureRect.new()
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.position = r.position
	tr.size = r.size
	tr.clip_contents = true
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var img: Image = null
	if not Photos.best(k).is_empty() and FileAccess.file_exists(Photos.path(k)):
		img = Image.load_from_file(Photos.path(k))
	if img != null and not img.is_empty():
		tr.texture = ImageTexture.create_from_image(img)
		tr.stretch_mode = TextureRect.STRETCH_SCALE
	else:
		var dark := ColorRect.new()
		dark.color = Color(0.13, 0.12, 0.22)
		dark.position = r.position
		dark.size = r.size
		dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(dark)
		var tn: String = Db.BOSSES[bid].tex
		tr.texture = G.tex(tn if ResourceLoader.exists("res://assets/sprites/%s.png" % tn) else tn + "_0")   # 有的角色贴图分两帧
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.modulate = Color(0.35, 0.33, 0.5) if Photos.best(k).is_empty() else Color.WHITE
	parent.add_child(tr)

func _row(sc: UI.Scroll, i: int, y: float) -> float:
	var it: Array = Photos.PAGES[page].list[i]
	var k: String = it[1]
	var b := Photos.best(k)
	var bg := ColorRect.new()
	bg.color = Color(0.2, 0.17, 0.3, 0.92)
	bg.position = Vector2(6, y)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sc.content.add_child(bg)
	_photo(sc.content, k, it[0], Rect2(12, y + 6, 58, 42))
	var nm: String = Photos.phase(page, i).name
	var a := UI.label(sc.content, "%s\n%s" % [Photos.who(page, i), nm], y + 4, 12, Color(0.96, 0.95, 1.0), 76, G.FIELD_W - 86)
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var yy := y + 4.0 + a.size.y
	var t := "还没拍到" if b.is_empty() else "最高 %d 分%s" % [b.s, "　无伤" if b.get("g", false) else ""]
	var s := UI.label(sc.content, t, yy, 10, Color(0.62, 0.6, 0.75) if b.is_empty() else Color(1, 0.84, 0.4) if b.get("g", false) else Color(0.7, 0.92, 1.0), 76, G.FIELD_W - 86)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var hh := maxf(54.0, yy + s.size.y - y + 4.0)
	bg.size = Vector2(G.FIELD_W - 12, hh)
	sc.add_tap(Rect2(6, y, G.FIELD_W - 12, hh), func(): G.main.start_photo(page, i))
	return y + hh + 5.0

func _help() -> void:
	var txt := "射命丸文趁着长夜出来找头条。\n\n她不攻击，只拍照：按「拍」，取景框里的弹会消失，对手也在框里才算一张。\n\n胶卷要等它卷好；慢慢移动、擦弹，会卷得快一些。\n\n拍满张数就成功，被弹 %d 次或者 %d 秒到了就失败。" % [PhotoShoot.HEARTS, int(PhotoShoot.LIMIT)]
	var ov := UI.Overlay.new("文花帖", 66.0 + UI.text_h(txt, G.FIELD_W - 24.0))
	add_child(ov)
	ov.add_label(txt)
	ov.add_button("知道了", func(): ov.close(), 26.0)

func _show() -> void:
	var it: Array = Photos.PAGES[_back.page].list[_back.idx]
	var ok: bool = _back.ok
	var txt: String = ("《文文。新闻》\n「%s」\n\n%d 分%s%s" % [it[2], _back.score, "　新纪录" if _fresh else "", "　无伤" if _back.hits == 0 else ""]) if ok else "%s。拍到 %d / %d 张。\n\n文：「%s」" % [_back.why, _back.n, Photos.PAGES[_back.page].need, "那就……改成明天的头条！" if _back.why.begins_with("截稿") else "没关系，离截稿还早！"]
	var ph := 96.0 if ok and _back.img != null else 0.0
	var ov := UI.Overlay.new("取材成功" if ok else "取材失败", 98.0 + ph + UI.text_h(txt, G.FIELD_W - 24.0))
	add_child(ov)
	if ph > 0.0:
		var r := Rect2(G.FIELD_W / 2.0 - 60.0, ov.y + 2.0, 120.0, 87.0)
		var paper := ColorRect.new()
		paper.color = Color(0.94, 0.92, 0.86)
		paper.position = r.position - Vector2(3, 3)
		paper.size = r.size + Vector2(6, 6)
		ov.panel.add_child(paper)
		var tr := TextureRect.new()
		tr.texture = ImageTexture.create_from_image(_back.img)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.position = r.position
		tr.size = r.size
		ov.panel.add_child(tr)
		ov.y += ph
	ov.add_label(txt)
	ov.add_button("再拍一次", func(): G.main.start_photo(_back.page, _back.idx), 26.0)
	ov.add_button("回到相册", func(): ov.close(), 26.0)

## 自动测试用
func bot_step() -> void:
	G.main.start_photo(page, 0)
