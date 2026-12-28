class_name ACard
## 能力卡：用一次就没的小卡片，战斗里点一下就生效。带在 run.cards 里，最多 cap() 张；一场里可以连用，不算放符卡。
## 卡名和主人都出自《东方虹龙洞》的能力卡；效果按这个游戏重新做，写在 battle/acardfx.gd。

const LIST := {
	"ac_drum": {"name": "重低音大鼓", "who": "堀川雷鼓", "rar": 0, "desc": "咚的一声：震碎身边一大圈敌弹，附近的敌人愣住一会儿"},
	"ac_stone": {"name": "忍耐的要石", "who": "比那名居天子", "rar": 0, "desc": "在头顶立起一块要石，替你挡弹 9 秒"},
	"ac_mallet": {"name": "万宝槌", "who": "少名针妙丸", "rar": 0, "desc": "正前方的敌弹全部变成钱（最多 18 枚）"},
	"ac_vial": {"name": "灵力的标本瓶", "who": "菅牧典", "rar": 0, "desc": "符卡槽立刻多 1 格"},
	"ac_rice": {"name": "大天狗的麦饭", "who": "饭纲丸龙", "rar": 0, "desc": "这一场的伤害 +30%"},
	"ac_gap": {"name": "画面的界线", "who": "八云紫", "rar": 0, "desc": "这一场里，屏幕的左右两边是连着的。穿过去的瞬间不会被打中"},
	"ac_halo": {"name": "崇高的威光", "who": "丰聪耳神子", "rar": 1, "desc": "光从背后照出来，全屏的敌弹消掉八成，变成灵点"},
	"ac_moon": {"name": "疯狂之月", "who": "克劳恩皮丝", "rar": 1, "desc": "往前推出一轮大月亮，一路碾碎敌弹，贴着敌人就停下来磨"},
	"ac_fang": {"name": "Vampire Fang", "who": "蕾米莉亚", "rar": 1, "desc": "朝面前狠狠咬一口。够得着的距离很短，伤害很高，嘴里的敌弹也一起咬碎"},
	"ac_lily": {"name": "道具的季节", "who": "莉莉白", "rar": 1, "desc": "莉莉白从屏幕上飞过，边飞边撒花，掉下钱和 P 点。运气好还会掉 1 颗心"},
	"ac_psy": {"name": "Psychokinesis", "who": "宇佐见堇子", "rar": 1, "desc": "6 秒内，靠近你的敌弹全部掉头，飞回去打它的主人"},
	"ac_ghost": {"name": "弹幕的亡灵", "who": "西行寺幽幽子", "rar": 1, "desc": "这一场里，每擦弹 5 次，身边的敌弹就有几发变成蝴蝶，追着敌人飞"},
	"ac_sun": {"name": "地底的太阳", "who": "灵乌路空", "rar": 2, "desc": "头顶升起一颗越来越大的太阳，烧 5 秒。敌弹碰到就没，全场的敌人都被烤到"},
	"ac_med": {"name": "死秽回避之药", "who": "八意永琳", "rar": 2, "desc": "这一场里，接下来 2 次被弹都不算，而且会把身边的弹炸开"},
	"ac_tail": {"name": "不死鸟之尾", "who": "藤原妹红", "rar": 2, "desc": "立刻回 2 心。心满的时候，换成 2 层护身结界"},
	"ac_hat": {"name": "小石子帽子", "who": "古明地恋", "rar": 2, "desc": "6 秒内谁也注意不到你，敌弹直接穿过去"},
	"ac_ice": {"name": "Ice Fairy", "who": "琪露诺", "rar": 0, "desc": "把身前的敌弹冻在半空（最多 36 发）。过一会儿一起碎开，冰片飞向敌人"},
	"ac_frog": {"name": "爆裂赤蛙", "who": "洩矢诹访子", "rar": 0, "desc": "六只红蛙跳出去，落在敌人身上就炸开，敌弹也一起炸掉"},
	"ac_geta": {"name": "疾风木屐", "who": "射命丸文", "rar": 0, "desc": "10 秒内判定点缩小一半，身边一直刮着风，把靠近的敌弹吹开"},
	"ac_turtle": {"name": "鬼杰组长的恐吓", "who": "吉吊八千慧", "rar": 0, "desc": "瞪一眼，全场的敌人吓得好一会儿不敢动，还会交出一点钱"},
	"ac_blank": {"name": "空白卡牌", "who": "天弓千亦", "rar": 0, "desc": "上面什么也没画。用掉以后，变成两张随机的能力卡"},
	"ac_doll": {"name": "上海人偶", "who": "爱丽丝", "rar": 1, "desc": "三个人偶飞到敌人身边，替你刺上 14 秒"},
	"ac_ufo": {"name": "恼人的UFO", "who": "封兽鵺", "rar": 1, "desc": "三架飞碟绕着你转 14 秒，碰到的敌弹都收走。飞走时按收走的数量丢下钱"},
	"ac_centi": {"name": "暴食的蜈蚣", "who": "姬虫百百世", "rar": 1, "desc": "这一场里伤害越打越高，40 秒涨到 +60%。被弹一次就从头涨起"},
	"ac_usagi": {"name": "幸运兔脚", "who": "因幡天为", "rar": 1, "desc": "这一场里，每次被弹都有四成机会不算"},
	"ac_coin": {"name": "有钱能使鬼推磨", "who": "四季映姬", "rar": 2, "desc": "这一场里，被弹时自动付 30 钱，就当没发生过。每付一次贵 15 钱"},
}
const PRICE := [35, 55, 90]
const SELL := 15   # 带不下、不想要的，换成这么多钱

static func held() -> Array:
	return G.run.get("cards", [])

static func cap() -> int:
	return 3 if G.has("cardbook") else 2

static func text(id: String) -> String:
	return "%s〔能力卡·%s〕\n%s" % [LIST[id].name, Db.RAR[LIST[id].rar], LIST[id].desc]

static func roll(skip := []) -> String:
	var ids: Array = LIST.keys().filter(func(k): return not held().has(k) and not skip.has(k))
	if ids.is_empty():   # 全都有了：随便给一张
		ids = LIST.keys()
	return ids[G._weighted(ids.map(func(k): return [6.0, 3.6, 1.6][LIST[k].rar]))]

## 收下一张。可能会超过能带的数量，回到地图时由 trim() 问要丢哪张
static func gain(id: String) -> void:
	G.run["cards"] = held() + [id]
	G.codex(id)
	if G.bot and held().size() > cap():
		G.run.cards.pop_front()

## 打完一场掉不掉：Boss 有自己的奖励，不掉；连战没有别的来路，多掉一点
static func drop(info: Dictionary) -> String:
	if G.off("acard") or info.get("skipped", false) or info.has("encore"):
		return ""
	if G.rookie(2):   # 第一次玩的头两场不掉，一次少教一样
		return ""
	var p: float = 0.45 if G.run.has("rush") else {"battle": 0.2, "elite": 0.45}.get(info.kind, 0.0)
	if G.has("cardbook"):
		p += 0.15
	return roll() if G.rng.randf() < p else ""

## 用掉第 i 张之后记一笔
static func spent(id: String) -> void:
	G.run["cards_used"] = int(G.run.get("cards_used", 0)) + 1
	if G.bot:
		return
	G.ach("card1")
	if int(G.run.cards_used) >= 8:
		G.ach("card8")
	var all: Dictionary = G.meta.get_or_add("cards_used", {})
	if not all.has(id):
		all[id] = true
		G.save_meta()
	if all.size() >= LIST.size():
		G.ach("card_all")

## 带多了：挑一张换成钱
static func trim(parent: Node) -> void:
	if held().size() <= cap():
		return
	var ids := held()
	var hh := 0.0
	for id in ids:
		hh += maxf(43.0, 24.0 + UI.text_h(LIST[id].desc, G.FIELD_W - 52.0, 10)) + 4.0
	var ov := UI.Overlay.new("能力卡最多带 %d 张" % cap(), 56.0 + hh)
	ov.must = true
	parent.add_child(ov)
	var l := ov.add_label("选一张不要的，换 %d 钱。" % SELL)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for i in ids.size():
		var n := i
		var row := UI.card_row(ov.panel, ov.y, ["acard", ids[i]], text(ids[i]))
		var tap := UI.button(ov.panel, "", ov.y, func():
			G.run.cards.remove_at(n)
			G.run.money += SELL
			Au.sfx("coin")
			ov.close()
			G.main.toast("换成了 %d 钱" % SELL)
			trim(parent), row, false, {}, 6, G.FIELD_W - 12.0)
		tap.self_modulate.a = 0.0
		ov.y += row + 4.0
