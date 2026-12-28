class_name Twins
## 成对的宝具：来历相关的两件一起带着，多一份数值加成。效果只有 KEYS 里这几种，都由 total() 汇总。

## id: [名字, 宝具, 宝具, 加成种类, 数值]
const LIST := {
	"shrine": ["博丽神社", "saisen", "gohei", "coin", 12],
	"hourai": ["不死的两人", "elixir", "phoenix", "bomb", 0.5],
	"chazuke": ["一碗茶泡饭", "onigiri", "tea", "charge", 0.25],
	"tengu": ["天狗的行头", "fan", "geta", "dmg", 0.12],
	"hifuu": ["秘封俱乐部", "oozora", "bouyu", "dmg", 0.3],
	"maid": ["女仆长的口袋", "dagger", "bullet_time", "cd", 0.1],
	"scarlet": ["红魔馆的下午茶", "redtea", "laevatein", "dmg", 0.2],
	"seek": ["寻宝的主从", "pagoda", "rod", "coin", 15],
	"moriya": ["两位神明", "snake", "l_moriya", "bomb", 0.5],
	"celestial": ["不良天人", "peach", "keystone", "dmg", 0.15],
	"oni": ["鬼的酒宴", "gourd", "l_sake", "dmg", 0.15],
	"kappa": ["河童的工坊", "gear", "camo", "cd", 0.08],
	"rabbit": ["兔子的好运", "lucky", "clover", "coin", 12],
	"kourin": ["香霖堂的常客", "interest", "member", "shop", 0.1],
	"myouren": ["命莲寺的早课", "mokugyo", "fuda_leaf", "charge", 0.25],
	"scoop": ["头版头条", "news", "elite_hunter", "spell", 0.25],
	"tsukumo": ["付丧神的觉醒", "heart_coin", "hand_drum", "spell", 0.2],
	"zen": ["心如止水", "slow_dmg", "slow_graze", "graze", 0.2],
	"boo": ["吓你一跳", "karakasa", "ladle", "charge", 0.2],
	"moon": ["赏月的点心", "dango", "sprout", "dmg", 0.1],
	"spark": ["恋色的火力", "hakkero", "bomb_big", "spell", 0.2],
	"amulets": ["一串护身符", "charm", "bomb_start", "bomb", 0.5],
	"abduct": ["被吸上天", "magnet", "ufo", "charge", 0.2],
	"strike": ["先发制人", "burst_cd", "first_strike", "dmg", 0.1],
	"dollmaker": ["人偶师的一套", "doll_box", "l_ribbon", "dmg", 0.12],
	"eyes": ["不该对上的视线", "berserk", "l_eye", "graze", 0.25],
	"hoard": ["越攒越多", "greed", "l_lotus", "coin", 20],
	"riddle": ["辉夜的难题", "jewel", "l_scroll", "spell", 0.25],
	"notes": ["读书笔记", "leaf_mark", "l_book", "dmg", 0.12],
	"kitchen": ["厨房里的大家伙", "spork", "cleaver_k", "dmg", 0.12],
	"seven": ["七种颜色", "rainbow_band", "sage", "dmg", 0.12],
	"prince": ["圣德王的行头", "mimi", "crown12", "spell", 0.25],
	"dance": ["蝶之舞", "hairpin", "l_fan", "graze", 0.25],
	# 各角色的两件专属宝具
	"q_reimu": ["没有参拜客的午后", "q_box", "q_tea", "coin", 15],
	"q_marisa": ["普通的魔法使", "q_hat", "q_grim", "bomb", 0.5],
	"q_remilia": ["出门散步的大小姐", "q_umb", "q_cap", "dmg", 0.12],
	"q_mokou": ["竹林的烧炭人", "q_coal", "q_smoke", "dmg", 0.12],
	"q_renko": ["深夜的秘封活动", "q_late", "q_disc", "graze", 0.25],
	"q_youmu": ["跑腿的庭师", "q_lunch", "q_saya", "cd", 0.08],
	"q_sanae": ["蛇和蛙的发饰", "sn_frogcard", "sn_snakecard", "charge", 0.25],
	"q_sakuya": ["分秒不差的女仆长", "q_spring", "q_silver", "charge", 0.25],
}
const KEYS := {
	"dmg": "伤害 +%d%%", "cd": "所有攻符的发射间隔 -%d%%", "charge": "擦弹充能 +%d%%", "graze": "擦弹范围 +%d%%",
	"spell": "符卡的伤害 +%d%%", "shop": "香霖堂再便宜 %d%%",
	"coin": "每打赢一场战斗，多得 %d 钱", "bomb": "每场战斗开始时符卡槽 +%s 格",
}

static func desc(id: String) -> String:
	var t: Array = LIST[id]
	match t[3]:
		"coin": return KEYS.coin % t[4]
		"bomb": return KEYS.bomb % str(t[4])
	return KEYS[t[3]] % roundi(t[4] * 100.0)

static func active(id: String) -> bool:
	return G.has(LIST[id][1]) and G.has(LIST[id][2])

static func on() -> Array:
	return LIST.keys().filter(active)

static func total(key: String) -> float:
	var s := Mids.gift(key)   # 路人的谢礼用同样的几种效果
	for t in LIST.values():
		if t[3] == key and G.has(t[1]) and G.has(t[2]):
			s += t[4]
	return s

## 这件宝具属于哪一对；没有就返回 ""
static func of(rid: String) -> String:
	for id in LIST:
		if LIST[id][1] == rid or LIST[id][2] == rid:
			return id
	return ""

static func mate(rid: String) -> String:
	var id := of(rid)
	return "" if id == "" else LIST[id][2] if LIST[id][1] == rid else LIST[id][1]

## 另一半已经带在身上时的提示（选宝具、买宝具、拿到宝具时都用这句）
static func hint(rid: String) -> String:
	var m := mate(rid)
	if m == "" or not G.has(m):
		return ""
	return "和「%s」成对：%s" % [Db.RELICS[m].name, desc(of(rid))]

## 拿到一件宝具之后：凑成了就提示，并记进图鉴
static func got(rid: String) -> void:
	var id := of(rid)
	if id == "" or not active(id) or G.bot:
		return
	if G.main != null:
		G.main.toast("宝具成对：" + LIST[id][0])
	var seen: Dictionary = G.meta.get_or_add("twins", {})
	seen[id] = true
	G.ach("twin1")
	if seen.size() >= 10:
		G.ach("twin10")
	G.save_meta()
