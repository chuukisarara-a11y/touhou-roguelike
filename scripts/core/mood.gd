class_name Mood
extends Sprite2D
## 立绘的表情（v0.110）：把 pf_名字.png 里的一格脸盖在立绘上。平常会眨眼，说话时嘴会动；
## 台词没有指定表情时，of() 按字句猜。要指定就在台词第三格写：["me", "……", "angry"]，写 "" 是平常的脸。
## 图由 tools/gen_art.py 的 mood_sheet() 画，顺序和 LIST 一样。两人一组的立绘没有脸图，只有小符号。

const LIST := ["blink", "talk", "smile", "angry", "shock", "trouble", "smug"]
const STILL := ["kokoro"]   # 从来没有表情的人：只眨眼

## 从上往下试，先中先算。写得窄一点：猜错比没表情更怪。词前面有 ^ 的，只认句子开头
const RULES := [
	["shock", ["？！", "！？", "什么！", "^咦", "^诶", "^欸", "怎么会", "^哇", "^呜哇", "呀！", "吓！", "不会吧", "真的吗", "啊！", "唔！", "居然", "竟然"]],
	["angry", ["可恶", "混蛋", "岂有此理", "住手", "火大。", "火大！", "放肆", "无礼", "我会生气", "我正生气", "休想", "别想走", "竟敢", "烦死", "吵死", "够了！", "哼！", "饶不了", "收拾你", "揍你", "站住！", "不可饶恕", "还没赔", "报仇", "不能让你", "不能放你", "到此为止了", "不许", "不可以！", "还我！"]],
	["trouble", ["对不起", "^抱歉", "万分抱歉", "^呜", "呜，", "糟了", "怎么办", "好痛", "好疼", "好冷", "好累", "好饿", "不行了", "救命", "麻烦了", "头疼。", "头痛", "好困", "困死", "^唉", "，唉", "唉，", "伤脑筋", "为难的", "没办法。", "没办法……", "冤枉", "没了，", "用完了。", "^完了"]],
	["smile", ["哈哈", "嘻", "嘿嘿", "太好了", "谢谢", "多谢", "好吃！", "超开心", "很高兴", "^欢迎", "喜欢！", "最喜欢", "真棒", "♪", "～", "恭喜", "辛苦了", "真漂亮", "干杯", "好耶", "最棒", "^哟", "^唷", "晚上好", "你好呀", "久仰"]],
	["smug", ["呵", "哼", "^哎呀", "，哎呀", "有意思", "不过如此", "本小姐", "天才", "老规矩", "尽管来", "放马过来", "^哦？", "当然是我", "那当然", "那还用说"]],
]
## 没有词中的时候，喊出来的句子（结尾是！）按各人的脾气给脸
const TEMPER := {
	"smile": ["cirno", "daiyousei", "chen", "mystia", "rumia", "suwako", "koishi", "yuyuko", "kogasa", "clownpiece", "ringo", "minoriko", "aki", "kyouko", "utsuho", "orin", "marisa", "sanae", "suika", "yuugi", "renko", "momoyo", "shinmyo", "chimata", "mai", "satono", "maisatono", "misumaru", "mamizou", "meiling", "koakuma", "hecatia", "eika", "futo", "yamame", "komachi", "aya", "hatate", "mike", "raiko", "murasa", "kutaka", "flandre", "eternity", "takane", "nitori", "nue", "kanako"],
	"angry": ["reimu", "mokou", "youmu", "momiji", "keine", "wriggle", "parsee", "tojiko", "kagerou", "sekibanki", "saki", "nazrin", "ichirin", "medicine", "ran", "nemuno", "yorigami", "eiki", "yorihime"],
	"smug": ["remilia", "yukari", "kaguya", "tewi", "seija", "tenshi", "yuuka", "okina", "seiga", "tsukasa", "miko", "eirin", "sannyo", "megumu", "yachie", "yuuma", "keiki"],
	"trouble": ["reisen", "seiran", "shou", "hina", "kisume"],
}

static func of(text: String, id := "") -> String:
	var who := id.get_slice("_", 0)
	if who in STILL:
		return ""
	var fix = MoodFix.find(text)
	if fix != null:
		return fix
	var t := text.strip_edges().trim_prefix("「")
	if t.contains("：「"):   # 两三个人一起说的：看第一个人说的话
		t = t.get_slice("：「", 1)
	for r in RULES:
		for w: String in r[1]:
			if t.begins_with(w.substr(1)) if w[0] == "^" else t.contains(w):
				return r[0]
	if t.begins_with("……") and t.length() <= 14 and not t.contains("？") and not t.contains("！"):   # 沉默一下
		return "blink"
	if t.trim_suffix("」").ends_with("！"):
		for k in TEMPER:
			if who in TEMPER[k]:
				return k
	return ""

## 放符卡那一刻的脸：稳得住的人得意，急性子的人瞪眼
static func fight(tex_name: String) -> String:
	var who := tex_name.trim_prefix("p_").get_slice("_", 0)
	if who in STILL:
		return ""
	return "angry" if who in TEMPER.angry or who in TEMPER.trouble else "smug"

## 整张带表情的立绘（半透明地画时用：盖两层会透出底下的眼睛）
static func whole(tex_name: String, m: String) -> Texture2D:
	var f := "res://assets/sprites/pf_%s.png" % tex_name.trim_prefix("p_")
	if m == "" or not tex_name.begins_with("p_") or not ResourceLoader.exists(f):
		return G.tex(tex_name)
	var key := tex_name + "#" + m
	if not G._tex.has(key):
		var im: Image = (load("res://assets/sprites/%s.png" % tex_name) as Texture2D).get_image()
		var fc: Image = (load(f) as Texture2D).get_image()
		if im.is_compressed():
			im.decompress()
		if fc.is_compressed():
			fc.decompress()
		fc.convert(im.get_format())
		im.blit_rect(fc, Rect2i(112 * LIST.find(m), 0, 112, 88), Vector2i(40, 104))
		var it := ImageTexture.create_from_image(im)
		it.set_size_override(Vector2i(im.get_width() / 2, im.get_height() / 2))
		G._tex[key] = it
	return G._tex[key]

var mood := ""
var speaking := false   # 字还在一个个往外跳
var _t := 0.0
var _next := 1.8
var _pop := 9.0         # 小符号出现了多久
var _mark := ""

## 给一张立绘装上脸。没有脸图的也装，只出小符号
static func attach(pic: Sprite2D, tex_name: String) -> Mood:
	var m := Mood.new()
	m.centered = false
	m.hframes = LIST.size()
	m.position = Vector2(20, 52)   # 脸那一块在立绘里左右对称，翻过来也还在原处
	m.flip_h = pic.flip_h
	pic.add_child(m)
	m.wear(tex_name)
	return m

func wear(tex_name: String) -> void:
	var f := "pf_" + tex_name.trim_prefix("p_")
	texture = G.tex(f) if ResourceLoader.exists("res://assets/sprites/%s.png" % f) else null
	mood = ""
	_mark = ""

func show_mood(m: String) -> void:
	mood = m
	_mark = m if m in MARKS else ""
	_pop = 0.0
	_t = 0.0

func _process(dt: float) -> void:
	_t += dt
	_pop += dt
	var fr := -1
	if mood != "":
		fr = LIST.find(mood)
	elif speaking:
		fr = 1 if fmod(_t, 0.2) < 0.1 else -1
	elif _t > _next:
		fr = 0
		if _t > _next + 0.13:
			_t = 0.0
			_next = randf_range(1.6, 4.6)
	self_modulate.a = 0.0 if fr < 0 else 1.0
	frame = maxi(0, fr)
	queue_redraw()

## 头旁边的小符号。一个字一个像素：# 主色，o 浅色
const MARKS := {
	"shock": [Color(1.0, 0.86, 0.4), ["##", "##", "##", "##", "##", "", "##", "##"]],
	"angry": [Color(1.0, 0.36, 0.4), ["  #  #  ", "  #  #  ", "###  ###", "", "", "###  ###", "  #  #  ", "  #  #  "]],
	"trouble": [Color(0.5, 0.8, 1.0), ["   #   ", "  ##   ", "  ###  ", " ##### ", " #o### ", " #o### ", "  ###  "]],
	"blink": [Color(0.86, 0.84, 1.0), ["", "", "", "", "## ## ##", "## ## ##"]],
	"smile": [Color(1.0, 0.66, 0.8), ["   ####", "   #  #", "   #  #", "   #  #", " ### ###", " ### ###"]],
}

func _draw() -> void:
	if _mark == "" or _pop > 1.5:
		return
	var d: Array = MARKS[_mark]
	var u := 2.0 if _pop > 0.12 else 2.0 + (0.12 - _pop) * 12.0   # 冒出来的时候大一下
	var a := clampf((1.5 - _pop) / 0.3, 0.0, 1.0)
	var w: int = d[1].reduce(func(m, r): return maxi(m, r.length()), 0)
	var at := Vector2(74.0 if flip_h else -18.0 - w * 2.0, -18.0 - (2.0 * sin(_pop * 7.0) if _mark == "smile" else 0.0) + (3.0 * _pop if _mark == "trouble" else 0.0))
	for y in d[1].size():
		var row: String = d[1][y]
		for x in row.length():
			if row[x] != " ":
				draw_rect(Rect2(at + Vector2(x, y) * u - Vector2.ONE, Vector2(u, u) + Vector2(2, 2)), Color(0.12, 0.07, 0.2, a))
	for y in d[1].size():
		var row: String = d[1][y]
		for x in row.length():
			if row[x] != " ":
				var c: Color = d[0] if row[x] == "#" else Color.WHITE
				draw_rect(Rect2(at + Vector2(x, y) * u, Vector2(u, u)), Color(c, a))
