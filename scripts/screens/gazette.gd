class_name Gazette
## 文文。号外：把这一局写成射命丸文的一版报纸（结算画面「看号外」）。只读 G.run，不存档。
## 每一段都从这局真正发生过的事里挑；同一局反复打开，写的都一样。

const INK := Color(0.16, 0.13, 0.12)
const RED := Color(0.62, 0.12, 0.14)
const ADS := [
	"【招租】隙间一处，冬暖夏暖，面积不明。看房请找八云家的狐狸。",
	"【寻物】红魔馆图书馆：外借未还的书共三百二十一本，知情者有红茶。",
	"【广告】迷途竹林向导，随叫随到，走丢了不收钱。",
	"【广告】雾雨魔法店今日营业。明日是否营业，看店主起不起得来。",
	"【启事】博丽神社的赛钱箱是空的，请不要再来调查了。",
	"【招聘】三途河渡船，急招船夫一名。原来的那位还在，只是在睡觉。",
	"【广告】夜雀的烤八目鳗，对夜盲症有效。夜盲症也由本店提供。",
	"【更正】昨日本报称「天亮在即」，与事实不符，特此致歉。",
]
const REF := {"reimu": "博丽的巫女", "marisa": "普通的魔法使", "remilia": "红魔馆的大小姐", "mokou": "竹林的向导", "renko": "秘封俱乐部的两人", "youmu": "白玉楼的庭师", "sakuya": "红魔馆的女仆长", "sanae": "守矢神社的风祝"}

## [标题, [段落, …], 广告]
static func compose(win: bool, true_end: bool, who_did: String, src_name: Callable) -> Array:
	var run: Dictionary = G.run
	var st: Dictionary = run.get("stats", {"dmg": {}, "hits": 0, "graze": 0, "time": 0.0})
	var r := RandomNumberGenerator.new()
	r.seed = hash([run.kills, run.battles, run.money, int(st.time)])
	var pick := func(a: Array): return a[r.randi_range(0, a.size() - 1)]
	var me: String = REF.get(run.char, "某人")
	var name: String = G.cdef().short
	var night: int = run.get("night", 1)
	var head := ""
	if run.has("rush"):
		head = ("一夜连战！%s把对手全打了一遍" if win else "%s连战途中倒下，围观者表示意犹未尽") % name
	elif night > 1:
		head = "%s仍未回家，今晚已是%s" % [name, load("res://scripts/screens/night.gd").num(night)]
	elif true_end and win:
		head = pick.call(["月亮动了！%s解决异变", "幕后黑手落网！独家专访%s", "天终于要亮了，%s先去睡了"]) % name
	elif win:
		head = pick.call(["异变告破？月亮好像还差一点", "%s凯旋，记者却闻到了内情"])
		if head.contains("%s"):
			head = head % name
	else:
		head = pick.call(["%s倒下了，目击者只有本报", "突发！%s在路边睡着了", "%s惜败，本报拍下全过程"]) % name
	var ps := []
	var mins := maxi(1, int(st.time) / 60)
	if run.has("rush"):
		ps.append("昨夜，%s一场接一场地打，%d 分钟没有停过手。" % [me, mins])
	else:
		ps.append("昨夜，%s一路打到%s，前后 %d 场，光是交手就花了 %d 分钟。" % [me, G.chap(run.chapter).name.get_slice(" ", 1), run.battles, mins])
	if not win and who_did != "":
		ps.append("最后拦下%s的，是%s。对方表示：「%s」" % [name, who_did, pick.call(["只是路过。", "请写得威风一点。", "照片能给我一张吗？", "无可奉告。", "下次还来吗？"])])
	var sum := {}
	var tot := 0.0
	for k in st.dmg:
		var n: String = src_name.call(k)
		sum[n] = sum.get(n, 0.0) + st.dmg[k]
		tot += st.dmg[k]
	if tot > 0.0:
		var ks := sum.keys()
		ks.sort_custom(func(a, c): return sum[a] > sum[c])
		ps.append(pick.call(["据目击者称，全程最抢眼的是「%s」，十成伤害里有%s成是它打的。", "现场到处是「%s」留下的痕迹，约占全部伤害的%s成。"]) % [ks[0], ["不到一", "一", "两", "三", "四", "五", "六", "七", "八", "九", "十"][clampi(roundi(sum[ks[0]] / tot * 10.0), 0, 10)]])
	if st.hits == 0:
		ps.append("全程毫发无伤。本报编辑部一度怀疑照片是合成的。")
	elif st.hits <= 5:
		ps.append("途中只被打中 %d 次，衣服基本完好。" % st.hits)
	elif st.hits <= 14:
		ps.append("途中被打中 %d 次，本人坚称「那是故意的」。" % st.hits)
	else:
		ps.append("途中被打中 %d 次。永远亭已预留床位。" % st.hits)
	if st.graze >= 800:
		ps.append("擦弹 %d 次。专家提醒：读者请勿模仿。" % st.graze)
	elif st.graze >= 200:
		ps.append("敌弹从身边擦过 %d 次，裙角的损失正在统计。" % st.graze)
	if run.relics.size() >= 15:
		ps.append("随身行李多达 %d 件，走起路来叮当作响。" % run.relics.size())
	elif run.relics.size() > 0:
		ps.append("当事人随身带着「%s」，拒绝说明来历。" % Db.RELICS[pick.call(run.relics)].name)
	var al: Dictionary = run.get("ally", {})
	if not al.is_empty():
		ps.append("同行的%s补充说：「%s」" % [Allies.LIST[al.id].name, Allies.LIST[al.id].bye])
	var hs: Array = run.get("hosts", [])
	if not hs.is_empty() and Host.LIST.has(hs[-1]):
		ps.append("途中曾在%s落脚。%s" % [Host.LIST[hs[-1]].place, pick.call(["那里的主人表示，香客许了什么愿，不便透露。", "记者随后也去许了愿：头条。", "据说走的时候，脸色好了不少。"])])
	if run.get("keeper", "rinnosuke") != "rinnosuke":
		ps.append("有人看见当事人在「%s」掏钱。%s" % [Keeper.LIST[run.keeper].name, pick.call(["老板笑得合不拢嘴。", "买了什么，本报仍在调查。"])])
	if run.money >= 300:
		ps.append("钱包里还剩 %d 钱。博丽神社方面对此十分关注。" % run.money)
	elif run.money < 20:
		ps.append("事后清点，钱包里只剩 %d 钱，本报采访费因此未能收取。" % run.money)
	return [head, ps, pick.call(ADS)]

static func open(parent: Node, win: bool, true_end: bool, who_did: String, src_name: Callable) -> void:
	var h := G.field_h() - 16.0
	var ov := UI.Overlay.new("", h)
	parent.add_child(ov)
	Au.sfx("card")
	var paper := ColorRect.new()
	paper.color = Color(0.93, 0.89, 0.78)
	paper.position = Vector2(8, 5)
	paper.size = Vector2(G.FIELD_W - 16, h - 40.0)
	ov.panel.add_child(paper)
	var c := compose(win, true_end, who_did, src_name)
	var t := UI.label(ov.panel, "文文。新闻", 10, 24, INK, 10)
	t.scale.y = 1.0
	for y in [38.0, 53.0]:
		_line(ov.panel, y)
	UI.label(ov.panel, "号外　%s　射命丸文 报道" % G.today().substr(5), 40, 10, INK, 10)
	var sc := UI.Scroll.new(Vector2(0, 56), Vector2(G.FIELD_W, h - 40.0 - 53.0))
	ov.panel.add_child(sc)
	var y := 2.0
	var hl := UI.label(sc.content, c[0], y, 12, RED, 14, G.FIELD_W - 28.0)
	y += hl.size.y + 4.0
	# 照片：角色站在这一章的背景前，框一圈白边
	var fr := ColorRect.new()
	fr.color = Color(0.99, 0.98, 0.94)
	fr.position = Vector2(48, y)
	fr.size = Vector2(104, 62)
	sc.content.add_child(fr)
	var clip := Control.new()
	clip.clip_contents = true
	clip.position = Vector2(51, y + 3)
	clip.size = Vector2(98, 56)
	sc.content.add_child(clip)
	var sky := ColorRect.new()
	sky.color = Color(0.36, 0.34, 0.42)
	sky.size = clip.size
	clip.add_child(sky)
	var tex := G.tex(Outfit.tex("p_", G.run.char))
	var p := TextureRect.new()
	p.texture = tex
	p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	p.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	p.position = Vector2(14, -2) if win else Vector2(20, 66)
	p.size = Vector2(70, 70)
	if not win:   # 输了的照片是横着的
		p.rotation = -PI / 2.0
	p.modulate = Color(0.92, 0.88, 0.8)
	clip.add_child(p)
	for x in [fr, clip, sky, p, paper]:
		x.mouse_filter = Control.MOUSE_FILTER_IGNORE
	y += 66.0
	for s in c[1]:
		var l := UI.label(sc.content, "　　" + s, y, 10, INK, 14, G.FIELD_W - 28.0)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		y += l.size.y + 3.0
	_line(sc.content, y + 2.0)
	var ad := UI.label(sc.content, c[2], y + 6.0, 10, Color(0.36, 0.3, 0.26), 14, G.FIELD_W - 28.0)
	ad.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	sc.content_h = y + ad.size.y + 12.0
	UI.button(ov.panel, "收好", h - 30.0, func(): ov.close(), 24.0)

static func _line(parent: Node, y: float) -> void:
	var l := ColorRect.new()
	l.color = INK
	l.position = Vector2(14, y)
	l.size = Vector2(G.FIELD_W - 28.0, 1)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
