class_name Mids
## 道中乱入（v0.62）：普通战斗的最后，偶尔有人路过，放一张符卡。打倒有奖励，撑到时间到她也会自己走，不罚。
## 弹幕在 spells_mid.gd，符卡表在 data.gd 的 BOSSES（带 "mid": true 的）。

const CHANCE := 0.4        # 每场普通战斗遇到的几率（每章前两层没有）
const LIMIT := 30.0        # 撑这么久她就走
const HP := 1.25           # 体力倍率（和精英用同一套基数）
const COINS := 15          # 打倒时额外的钱，乘章数

## 每一章会来的人；第三章的月都另有一份
const POOL := {1: ["lily", "shizuha", "minoriko"], 2: ["kyouko", "yamame", "parsee"], 3: ["kokoro", "seiga"], 4: ["raiko", "tenshi", "kokoro"], "moon": ["seiga", "tenshi"], "under": ["yamame", "parsee"], "temple": ["kyouko", "lily"], "back": ["kokoro", "raiko", "lily"]}   # 数字是章，名字是另一条路

## in：冲出来时说的（对某个角色有专门的一句）；win：被打倒时；bye：时间到了自己走
const LINES := {
	"lily": {"in": "春天来了哟——！", "win": "春天……先回去一下哟——", "bye": "春天来过了哟——！",
		"reimu": "神社也要春天了哟——！", "mokou": "暖暖的人！春天来了哟——！", "youmu": "春天的庭师哟——！那棵不开花的树，今年也不开哟——！"},
	"shizuha": {"in": "月亮这么亮，叶子的颜色都看不准了。", "win": "落得这么快，还没染完呢。", "bye": "你身上还没有红叶，我记下了。",
		"marisa": "你那座森林的叶子，是我一片一片染的。踩的时候轻一点。", "remilia": "你家的墙，红得不错。是谁染的？", "youmu": "你扫掉的叶子，有一半是我刚染好的。"},
	"minoriko": {"in": "今年的收成还没谢过我，就想从田边走过去？", "win": "唔，肚子饿了，使不上劲。", "bye": "天快亮了就去收稻子。……今晚天不会亮，对吧？",
		"mokou": "又是你！上次烤的那些红薯，有没有先供一个给我？", "reimu": "丰收的时候拜我，平时也拜拜我呀！", "youmu": "你家主人一顿，就是我一整片田。……别告诉她我在这里。"},
	"kyouko": {"in": "晚——上——好——！", "win": "输——掉——了——！", "bye": "再——见——！",
		"marisa": "你刚才喊「要上了」！要——上——了——！", "renko": "两个人的脚步声！哒——哒——哒——哒——！", "youmu": "半个脚步声！哒……哒……另一半是飘着的——！"},
	"yamame": {"in": "上面的路亮得刺眼，我结张网遮一遮。", "win": "哎呀，网破了。你手劲真大。", "bye": "网先留着，回头再来收。",
		"remilia": "有翅膀的，最容易粘在网上了。", "mokou": "你不会生病吧？那就不客气了。", "youmu": "白的那团也会粘住吗？试试看。"},
	"parsee": {"in": "大半夜还有地方可去，真让人嫉妒。", "win": "连输都输得这么干脆……我嫉妒的是你。", "bye": "说走就走的人，真让人嫉妒。",
		"renko": "两个人一起走夜路。啊啊，真让人嫉妒。", "remilia": "有人给你撑伞、给你泡茶。真让人嫉妒。", "reimu": "谁都跑来找你喝茶，真让人嫉妒。", "youmu": "连自己都有两个可以作伴，真让人嫉妒。"},
	"kokoro": {"in": "这是「我要和你打一场」的表情。", "win": "这是「不甘心」的表情。……看得出来吗？", "bye": "这是「下次再说」的表情。",
		"marisa": "你的表情真多。借我几张？", "renko": "你脸上的，是「好奇」。我也有一张，在这里。", "youmu": "你现在的脸，是「害怕」，外面贴了一张「我不怕」。"},
	"seiga": {"in": "墙挡不住我，路自然也挡不住。陪我玩一会儿？", "win": "身子骨真好。考虑过死后的事吗？", "bye": "今天看够了，改天再来挑你。",
		"mokou": "不会死的身体！哎呀，可惜，那就做不成僵尸了。", "remilia": "活了五百年的，还是头一回这么近看。", "youmu": "已经死了一半！那剩下的一半，要不要交给我？"},
	"raiko": {"in": "夜这么长，正好开一场。跟得上拍子吗？", "win": "这一段你抢拍了。不过，好听！", "bye": "中场休息！",
		"reimu": "巫女小姐，下次祭典的太鼓，交给我怎么样？", "renko": "你们的步子是四四拍，不错！", "youmu": "出刀的节奏不错，就是每次都抢半拍。"},
	"tenshi": {"in": "天上太闲了，下来找个人打。就你吧。", "win": "痛痛痛！……再来一次，再来一次嘛。", "bye": "哼，先玩到这里。",
		"reimu": "神社上次修好了吧？那我就放心了。", "marisa": "黑白的，这次可别光顾着偷桃子。", "remilia": "天人和吸血鬼，都是住得高的。来比比谁更高？", "youmu": "冥界的庭师，天界的院子也缺人扫，来不来？"},
}

## 她最早在哪一章出现：[章, 路]
static func chapter(id: String) -> Array:
	for k in [1, 2, 3, "moon", 4]:
		if POOL[k].has(id):
			return [3, "moon"] if k is String else [k, ""]
	return [3, ""]

static func say(id: String, key: String) -> String:
	var l: Dictionary = LINES[id]
	var s: String = l.get(G.run.char, l["in"]) if key == "in" else l[key]
	return "%s：「%s」" % [Db.BOSSES[id].name, s]

## 这场普通战斗有没有人来；没有就返回 ""。连战、练习、试炼不来，一局里每个人只来一次
static func roll() -> String:
	for a in OS.get_cmdline_user_args():   # 测试：--mid=lily
		if a.begins_with("--mid="):
			return a.trim_prefix("--mid=")
	if G.run.has("rush") or not G.practice.is_empty() or G.run.floor < 3:
		return ""
	if G.rng.randf() >= CHANCE:
		return ""
	var seen: Array = G.run.get_or_add("mids", [])
	var w: String = G.run.get("way", "")
	var key = w if Db.WAYS.get(int(G.run.chapter), {}).has(w) else int(G.run.chapter)
	var left: Array = POOL.get(key, []).filter(func(x): return not seen.has(x))
	if left.is_empty():
		return ""
	var who: String = left[G.rng.randi_range(0, left.size() - 1)]
	seen.append(who)
	return who
