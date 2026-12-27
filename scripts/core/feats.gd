class_name Feats
## 战评：打赢一场战斗后，按这一场的表现给最多两个称号，每个附一点钱。拿过的记在 meta.feats，图鉴「成就」页最下面能看。
## 只看这一场里已经在记的数，不影响战斗本身。

## id: [名字, 怎么拿到, 钱]，越靠前越优先
const LIST := {
	"allcap": ["照单全收", "收取对手的每一张符卡（至少两张）", 10],
	"butterfly": ["穿花蝴蝶", "没被弹，并且擦弹 120 次以上", 8],
	"bare": ["赤手空拳", "打赢精英或 Boss，没被弹，也没放符卡", 8],
	"thread": ["命悬一线", "只剩 1 心，没有护身结界，打赢精英或 Boss", 8],
	"combo": ["一口气", "擦弹连击 100 以上", 6],
	"bell": ["满场铃声", "打掉提铃的，一次散掉 80 发敌弹", 6],
	"none_left": ["一个不漏", "普通战斗里没有放跑任何小怪", 6],
	"duel": ["针锋相对", "在「对决」的时机放出符卡", 5],
	"quick": ["速战速决", "20 秒内打完普通战斗，或 25 秒内打赢精英", 5],
	"sweep": ["一扫而空", "一次符卡清掉 200 发敌弹", 5],
	"daring": ["越线拾遗", "在上面的虚线以上待满 8 秒", 5],
	"tamer": ["专治有本事的", "一场打倒 5 只带标记的小怪", 5],
	"fireworks": ["火力全开", "一场放 3 次以上符卡", 4],
	"long": ["磨也磨赢了", "打了 100 秒以上，没被弹", 6],
	"graze": ["贴着走", "擦弹 250 次以上", 5],
}

static func check(id: String, b) -> bool:
	var big: bool = b.kind != "battle"
	match id:
		"allcap": return big and b.boss != null and b.caps >= 2 and b.caps >= b.boss.phases.filter(func(p): return p.name != "").size()
		"butterfly": return b.hits == 0 and b.grazes >= 120
		"bare": return big and b.hits == 0 and b.bombs == 0
		"thread": return big and G.run.hearts == 1 and G.run.shield == 0 and G.run.max_hearts > 1
		"combo": return b.top_combo >= 100
		"bell": return b.feat.get("bell", 0) >= 80
		"none_left": return b.kind == "battle" and b.feat.get("fled", 0) == 0 and b.kills >= 15
		"duel": return b.feat.get("duel", 0) > 0
		"quick": return G.battle_t < 20.0 if not big else (b.kind == "elite" and G.battle_t < 25.0)
		"sweep": return b.top_sweep >= 200
		"daring": return b.feat.get("high", 0.0) >= 8.0
		"tamer": return b.feat.get("mech", 0) >= 5
		"fireworks": return b.bombs >= 3
		"long": return G.battle_t >= 100.0 and b.hits == 0
		"graze": return b.grazes >= 250
	return false

## 这一场的称号，最多两个；没拿过的优先
static func of(b) -> Array:
	var got: Array = LIST.keys().filter(func(k): return check(k, b))
	var had: Dictionary = G.meta.get("feats", {})
	return (got.filter(func(k): return not had.has(k)) + got.filter(func(k): return had.has(k))).slice(0, 2)

## 发钱、记账，返回奖励页上那一行字
static func award(ids: Array) -> String:
	if ids.is_empty():
		return ""
	var c := 0
	var names := []
	for k in ids:
		c += LIST[k][2]
		names.append("「%s」" % LIST[k][0])
		G.run.get_or_add("feats", {})[k] = int(G.run.get("feats", {}).get(k, 0)) + 1
		if not G.bot:
			var m: Dictionary = G.meta.get_or_add("feats", {})
			m[k] = int(m.get(k, 0)) + 1
	G.run.money += c
	if not G.bot:
		G.save_meta()
		if G.meta.feats.size() >= 8:
			G.ach("feat8")
		if G.meta.feats.size() >= LIST.size():
			G.ach("feat_all")
	return "%s +%d 钱" % ["".join(names), c]
