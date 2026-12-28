class_name Keeper
extends RefCounted
## 看店的人（v0.102）：商店多半是香霖堂，也可能碰上别人摆的摊。各人的货和价钱不一样。
## 这一章会和她交手的不来，同一局不连着碰上同一位（香霖堂除外）。买过东西的记在 meta.keepers。

## 谁: {name 店名, tex, ids 同一个人的 Boss, rule 一句话规矩, mul 四个分页的价钱倍数, greet 普通招呼, by 六个角色专用}
const LIST := {
	"rinnosuke": {"name": "香霖堂", "tex": "c_rinnosuke", "ids": [], "rule": "", "mul": [1.0, 1.0, 1.0, 1.0],
		"greet": ["欢迎。今天进了些怪东西。", "又是你。别光看不买。", "这些可都是无缘冢的珍品。", "要赊账的话，门在那边。"],
		"by": {"sanae": ["又有外面的东西，正想请你看看。这个「遥控器」，遥控什么？", "守矢的风祝。你卖给我的那个计算器，还会算。"], "sakuya": ["你家要的茶叶到了。……没有，骗你的，船也停着。", "这只怀表，我修不了。它没有坏。"], "reimu": ["灵梦，上次的账……算了，说了也没用。", "巫女服的补丁还结实吗？"], "marisa": ["八卦炉用得还顺手？……先把手里那件放下。", "魔理沙，走正门是来买东西的意思吧？"], "remilia": ["夜里的贵客。茶杯这次没有缺口。", "外面世界的吸血鬼小说，要看看吗？"],
			"mokou": ["烧焦的东西恕不收购。", "你要的木炭，我留了一袋。"], "renko": ["你手里那块会发光的板子，卖不卖？", "外面来的人！这个东西叫什么？怎么用？"], "youmu": ["你家主人上次订的点心盒，还没付钱。", "半灵请不要穿过货架。"]}},
	"nitori": {"name": "河童的流动摊", "tex": "c_nitori", "ids": ["nitori"], "rule": "强化便宜三成，宝具贵两成", "mul": [1.0, 1.2, 1.0, 0.7],
		"greet": ["盟友！改装强化，今晚全场优惠！", "保修三天！爆炸不算！"],
		"by": {"sanae": ["早苗！插头的事搞定了！不过会冒一点点烟！"], "sakuya": ["自动洗碗机！三秒洗一百只！……你一秒就洗完了？"], "reimu": ["巫女来啦！赛钱箱要不要装个报警器？"], "marisa": ["借走的扳手先还我，再给你打折！"], "remilia": ["红魔馆的锅炉，下次也交给我修吧！"],
			"mokou": ["防火外壳！专门给你设计的！……虽然试验时烧光了。"], "renko": ["你是学那个什么超弦的？来来来，坐下聊！"], "youmu": ["剑也能改装哦！加个喷气口怎么样？"]}},
	"tewi": {"name": "幸运杂货摊", "tex": "c_tewi", "ids": ["tewi"], "rule": "每样东西的价钱都看她的心情", "mul": [1.0, 1.0, 1.0, 1.0],
		"greet": ["便宜的是真便宜，贵的嘛……也是真贵！", "看准了再掏钱哦，概不退换！"],
		"by": {"sanae": ["神明的亲戚！开光一下我这批护身符，分你两成！"], "sakuya": ["女仆长！不敢骗你，真的，这个打折！"], "reimu": ["巫女的零钱我也收，一文也是爱。"], "marisa": ["你可别顺手拿走，我数着呢，一共三十七件！"], "remilia": ["有钱人来啦！这件，对，就这件，特别适合您！"],
			"mokou": ["竹林邻居价！……只比平时贵一点点。"], "renko": ["你会算概率？那我得把价签换一换。"], "youmu": ["老实人！我最喜欢老实人了！"]}},
	"nazrin": {"name": "寻宝鼠的地摊", "tex": "c_nazrin", "ids": ["nazrin"], "rule": "宝具多两件、便宜一成；符札少一张", "mul": [1.0, 0.9, 1.0, 1.0],
		"greet": ["都是挖出来的，来路很干净。洗过了。", "丢了东西才想起我，是吧。"],
		"by": {"sanae": ["你弄丢的钥匙扣？……不在地底下。找过了。"], "sakuya": ["你丢的那只茶匙，不在我这里。大概在哪条缝里。"], "reimu": ["你神社的地底下什么也没有。我找过了。"], "marisa": ["你家的地底下倒是什么都有。都是别人的。"], "remilia": ["你丢的那颗扣子，三枚铜钱。"],
			"mokou": ["竹林里埋着好多你的旧东西。要看看吗？"], "renko": ["探测棒指着你的口袋。里面是什么？"], "youmu": ["又来找剑？在你背上。"]}},
	"chimata": {"name": "虹市分店", "tex": "c_chimata", "ids": ["chimata"], "rule": "能力卡进四张，全部半价", "mul": [1.0, 1.0, 1.0, 1.0],
		"greet": ["欢迎来到不属于任何人的市场。", "卡片就是要流通起来，才会有魔力。"],
		"by": {"sanae": ["守矢的护身符卡，卖得最好。下次多进一些吧。"], "sakuya": ["会用时间换东西的客人，最贵重了。"], "reimu": ["巫女，今天是来买卡的，不是来取缔的吧？"], "marisa": ["老顾客。上次买的，都用掉了吗？"], "remilia": ["整箱买的话，我亲自给您包起来。"],
			"mokou": ["用一次就没的东西。对你来说，很新鲜吧。"], "renko": ["外面的世界也有抽卡？那里的神明一定很有钱。"], "youmu": ["认真挑的样子真好。慢慢来，天还没亮。"]}},
	"kosuzu": {"name": "铃奈庵夜间部", "tex": "c_kosuzu", "ids": [], "rule": "秘符便宜三成；宝具只有一件", "mul": [1.0, 1.0, 1.0, 1.0],
		"greet": ["这几本是手抄的！……谁抄的？我也不太清楚。", "晚上开门的事，请不要告诉我爸妈。"],
		"by": {"sanae": ["早苗小姐！外面世界的漫画，下一卷是什么时候出？"], "sakuya": ["红魔馆的书，借期都是一百年吗？真羡慕。"], "reimu": ["灵、灵梦小姐！这些都不是妖魔书！真的！"], "marisa": ["魔理沙小姐，借书也要登记的哦？"], "remilia": ["您家的图书馆，能不能让我进去看一眼？就一眼！"],
			"mokou": ["您能给我讲讲这一页吗？好像是您那个年代的。"], "renko": ["外来的书我能读懂！要不要考考我？"], "youmu": ["鬼故事在左边……啊，对不起，您别看左边。"]}},
	"mamizou": {"name": "二岩当铺", "tex": "c_mamizou", "ids": [], "rule": "宝具可以当掉换钱（看「道具」页）", "mul": [1.05, 1.05, 1.05, 1.05],
		"greet": ["用不着的东西，老身收。价钱公道。", "放心，今天给的不是树叶。"],
		"by": {"sanae": ["小姑娘，那台不响的电话当不当？……舍不得啊。那就收好。"], "sakuya": ["姑娘，你那块表当不当？……眼神真吓人，老身不问了。"], "reimu": ["巫女的旧符也收。沾着灵气，好卖。"], "marisa": ["别人的东西可不能当哦，小姑娘。"], "remilia": ["五百岁？那还年轻。坐下，喝一杯再谈价钱。"],
			"mokou": ["你手里的老物件，随便一件都能镇店哪。"], "renko": ["佐渡你去过没有？跟老身讲讲现在的样子。"], "youmu": ["剑不收。你当了它，会哭的。"]}},
}
## 拿到手就生效过的宝具不能当，也不能拿去换新的
const STUCK := ["charm", "q_lunch", "cardbook", "cardtag", "peach", "greed"]
const PAWN := [45, 85]

static func pick() -> String:
	for a in OS.get_cmdline_user_args():   # 测试：--shop=mamizou
		if a.begins_with("--shop="):
			return a.trim_prefix("--shop=")
	var last: String = G.run.get("keeper", "")
	var id := "rinnosuke"
	if G.run.has("keeper") and not G.off("keeper") and G.rng.randf() < 0.65:   # 一局的第一家总是香霖堂
		var c: Dictionary = G.chap(G.run.chapter)
		var foes: Array = c.get("elites", []) + [c.get("boss", ""), c.get("boss2", "")]
		var left := LIST.keys().filter(func(k): return k != "rinnosuke" and k != last and not LIST[k].ids.any(func(x): return foes.has(x)))
		id = left[G.rng.randi_range(0, left.size() - 1)]
	G.run["keeper"] = id
	return id

static func greet(id: String) -> String:
	var d: Dictionary = LIST[id]
	var l: Array = d.greet
	if G.rng.randf() < 0.6:
		l = d.by.get(G.run.char, d.greet)
	return l[G.rng.randi_range(0, l.size() - 1)]

## 可以当掉的宝具
static func pawnable() -> Array:
	return G.run.relics.filter(func(r): return Db.RELICS[r].rar < 2 and not Db.RELICS[r].has("chars") and not STUCK.has(r))

static func bought(id: String) -> void:
	if G.bot:
		return
	var m: Array = G.meta.get_or_add("keepers", [])
	if not m.has(id):
		m.append(id)
		G.save_meta()
	if m.size() >= LIST.size():
		G.ach("shop_all")
