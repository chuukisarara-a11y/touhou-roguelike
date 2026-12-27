class_name Riddles
## 难题：别人出的题，每道是固定的几条规则，通关就算解开。只记「解开过」和当时用的角色，不给数值奖励。
## 做法和自选规则一样（借用 run.daily 的框架），多记一个 riddle。成绩存在 meta.riddle：{题目: [角色, …]}

## [编号, 出题人的贴图, 出题人, 题目, 规则, 异变等级, 出题时说的, 解开以后说的]
const LIST := [
	["two", "c_cirno_0", "琪露诺", "最强只要两张牌", ["c_duo"], 0,
		"牌带那么多，手拿得下吗？我只用两张就是最强的！你也来试试看啊！",
		"两张就够了吧？我早就说过了！……顺便问一下，你带的是哪两张？"],
	["power", "c_marisa", "雾雨魔理沙", "不许按符卡", ["r_nobomb", "d_arms"], 0,
		"总靠符卡收尾可不行。火力要从头到尾都开着才像样，对吧？符卡我先替你收着，会还的，死后就还。",
		"看吧，火力够了就不用收尾。符卡？哦，那个再借我一阵子。"],
	["dark", "c_patchouli", "帕秋莉", "图书馆熄灯以后", ["c_dark", "d_charge"], 0,
		"灯油用完了，小恶魔去买了，还没回来。……你想借的书在最里面。自己摸黑去拿。",
		"拿到了？那本其实是食谱。……别那样看我，灯油钱从你那份茶点里扣。"],
	["sky", "c_sanae", "东风谷早苗", "天气由我决定", ["c_sky", "d_alt"], 0,
		"神奈子大人说今晚我可以随便祈祷！我就每场都祈祷一次吧。会来什么天气，我也不知道！",
		"每一场都有奇迹！……虽然有几场是冰雹。冰雹也是奇迹的一种，我是这么认为的。"],
	["feast", "c_suika", "伊吹萃香", "不许歇脚的酒席", ["c_elite", "d_norest", "c_hp"], 0,
		"喝酒最怕中途有人说要回去睡觉。今晚谁都不许歇，能打的我也都叫来了。来，先干一杯！",
		"哈哈，一桌人全让你喝趴下了！鬼不说谎：你是好酒量。"],
	["poor", "c_tewi", "因幡帝", "幸运是要花钱的", ["r_poor", "d_shop", "c_loot"], 0,
		"我给你一件好东西，白送的哦。作为交换，路上掉的钱归我。公平吧？非常公平。",
		"诶，真的走完啦？……那件好东西其实是从你自己口袋里拿的。开玩笑的啦。大概。"],
	["news", "c_aya", "射命丸文", "头条要赶早", ["d_fast", "d_rate", "c_hp"], 0,
		"截稿时间就在天亮前，所以今晚一切都要快！弹幕也请快一点，慢的拍出来不好看。",
		"号外、号外！「一夜之间全部解决」！……啊，标题比你先写好了，幸亏你没让它变成假新闻。"],
	["lamp", "c_yuyuko", "西行寺幽幽子", "风里的一盏灯", ["c_glass"], 0,
		"只点一盏灯，从这头走到那头，不让它灭。我生前好像也玩过这个呢。……啊，记不得有没有走到了。",
		"灯还亮着呀。真好看。要不要顺便留下来吃点东西？"],
	["bowl", "c_kaguya", "蓬莱山辉夜", "佛御石之钵", ["r_noheal", "c_hp"], 0,
		"第一道。佛的石钵，磕掉一块就再也长不回来。带着它走到天亮，我就承认是真的。",
		"磕了几个缺口，不过还盛得住水。上一位求婚的人拿来的，连光都没有。"],
	["robe", "c_kaguya", "蓬莱山辉夜", "火鼠的皮衣", ["c_double", "d_rate"], 0,
		"第二道。真的皮衣丢进火里也不会着。所以今晚的火会烧得久一点，烫到的话，也会疼两倍。",
		"没有烧起来。那么是真的了。……妹红要是看见，大概会很想再试一次吧。"],
	["shell", "c_kaguya", "蓬莱山辉夜", "燕的子安贝", ["c_dark", "c_sky", "r_few"], 0,
		"第三道。燕子的巢在屋檐最高的地方，要摸着黑爬上去，风还不停。手里拿不了太多东西哦。",
		"握着的是真的贝，不是燕子的粪。你比那位中纳言运气好多了。"],
	["jewel", "c_kaguya", "蓬莱山辉夜", "龙颈之玉", ["c_elite", "c_lw", "d_frail"], 0,
		"第四道。龙的脖子上挂着五色的玉。去拿的人都说，还没见到龙，就先遇上了一海的风浪。",
		"五种颜色都在发光。大纳言回来的时候，可是连眼睛都肿成了两颗李子。"],
	["branch", "c_kaguya", "蓬莱山辉夜", "蓬莱的玉枝", ["r_solo", "r_nobomb", "c_lw"], 1,
		"最后一道。只折一枝，别的什么也不要带。……永远亭很久没有人把五道题都答完了。我会等到天亮的，反正我有的是时间。",
		"……是真的呢。根是银的，茎是金的，结着白玉。从前那一位拿来的，工匠还上门讨过工钱。这一次，该我认输了。"]]

static func get_def(id: String) -> Array:
	for r in LIST:
		if r[0] == id:
			return r
	return []

static func done(id: String) -> Array:
	return G.meta.get("riddle", {}).get(id, [])

static func total() -> int:
	return LIST.filter(func(r): return not done(r[0]).is_empty()).size()

## 辉夜的五道要先解开别人的三道，最后一道要先解开前四道
static func open(id: String) -> bool:
	if G.meta.dev:
		return true
	var i := LIST.find(get_def(id))
	if i < 8:
		return true
	if i == LIST.size() - 1:
		return range(8, i).all(func(k): return not done(LIST[k][0]).is_empty())
	return total() >= 3

static func need(id: String) -> String:
	return "解开辉夜的前四道后开放" if id == "branch" else "解开任意三道后开放（现在 %d 道）" % total()

static func start(id: String, ch: String, kit: int) -> void:
	var r := get_def(id)
	G.main.start_run(ch, r[5], {"custom": true, "date": "", "char": ch, "asc": r[5], "kit": kit, "rules": r[4].duplicate(), "riddle": id})

## 通关时记一笔；返回这是不是第一次解开
static func note() -> bool:
	var id: String = G.run.daily.get("riddle", "")
	if id == "":
		return false
	var m: Dictionary = G.meta.get_or_add("riddle", {})
	var had: Array = m.get_or_add(id, [])
	var first := had.is_empty()
	if not had.has(G.run.char):
		had.append(G.run.char)
	G.ach("riddle1")
	if total() >= 8:
		G.ach("riddle8")
	if LIST.slice(8).all(func(r): return not done(r[0]).is_empty()):
		G.ach("riddle5")
	G.save_meta()
	return first
