class_name Outfit
## 换装：每个角色三套别的衣服，只换样子，不影响数值。图是 c_角色_n.png 和 p_角色_n.png（tools/gen_art.py 的 OUTFITS）。
## 解锁靠已有的记录算出来，不另外存：1 通关一次；2 异变等级解锁到 3；3 打通任意一个 Extra 关，或者走进长夜第二夜。
const NEED := ["", "通关一次", "异变等级解锁到 3", "打通任意 Extra 关，或长夜走到第二夜"]
const LIST := {
	"reimu": [["平时的巫女服", "两边的袖子是分开的，夏天凉快，冬天也凉快。"], ["冬夜的外套", "把赛钱箱里的钱倒出来数了三遍，才买下的。"], ["夏祭的浴衣", "本来该在神社里看摊子的人，自己先逛起来了。"], ["旧日的巫女", "很久以前的样子。那时候还骑着乌龟飞。"]],
	"marisa": [["普通的魔法使", "围裙的口袋里什么都有，包括别人家的东西。"], ["冬夜的外套", "围巾是借来的。会还的，等死了以后。"], ["夏祭的浴衣", "上面的星星是自己缝的，数一数是单数。"], ["旧日的魔法使", "红头发，紫袍子，说话的语气也不太一样。她不愿意提。"]],
	"remilia": [["红魔馆的主人", "帽子上的月亮是真银的，所以从来不摸。"], ["冬夜的外套", "五百岁的吸血鬼不怕冷。只是咲夜坚持要她穿。"], ["夏祭的浴衣", "蝙蝠的花样是特别订做的。翅膀的开口也是。"], ["夜会的女王", "王冠歪了。没有人敢告诉她。"]],
	"mokou": [["竹林的向导", "贴满了符。不贴的话，自己会先烧起来。"], ["冬夜的羽织", "慧音给的。里子上缝着「小心火烛」。"], ["夏祭的浴衣", "烟火大会上，她负责点火。"], ["藤原家的小姐", "一千三百年前的样子。头发还是黑的。"]],
	"renko": [["秘封俱乐部", "帽子不能摘，摘了就不像在做社团活动了。"], ["冬夜的风衣", "口袋里有两张车票。一张是梅莉的。"], ["夏祭的浴衣", "花样是夏季的大三角，位置画得非常准确。"], ["物理学的白大褂", "实验室规定不能穿出门。所以现在是半夜。"]],
	"youmu": [["白玉楼的庭师", "两把刀都带着。半灵也带着。甩不掉。"], ["冬夜的外套", "半灵也想要一条围巾，被幽幽子大人织好了。"], ["夏祭的浴衣", "上面的樱花不会凋谢。会凋谢的那棵在家里。"], ["清晨的道场", "天不亮就起来练剑。天亮了还要做早饭。三人份。"]],
}

static func open(ch: String, i: int) -> bool:
	if i == 0 or G.meta.dev:
		return true
	if i == 1:
		return G.cleared(ch)
	if i == 2:
		return int(G.meta.asc.get(ch, 0)) >= 3
	for k in ["extra", "extra2", "extra3"]:
		if int(G.meta.get(k, {}).get(ch, {}).get("i", 0)) >= 3:
			return true
	return int(G.meta.get("night", {}).get(ch, 0)) >= 20

## 现在穿着哪一套（没解锁的不算）
static func on(ch: String) -> int:
	var i := int(G.meta.get("outfit", {}).get(ch, 0))
	return i if i > 0 and i < 4 and LIST.has(ch) and open(ch, i) else 0

static func wear(ch: String, i: int) -> void:
	if not G.meta.has("outfit"):
		G.meta["outfit"] = {}
	G.meta.outfit[ch] = i
	G.save_meta()

## 贴图名：kind 是 "c_"（小人）或 "p_"（立绘）
static func tex(kind: String, ch: String, i := -1) -> String:
	var n := on(ch) if i < 0 else i
	return kind + ch + ("_%d" % n if n > 0 else "")

static func total() -> int:
	var n := 0
	for ch in LIST:
		for i in range(1, 4):
			n += 1 if open(ch, i) else 0
	return n
