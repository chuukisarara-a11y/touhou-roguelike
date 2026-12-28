class_name Mids
## 道中乱入（v0.62）：普通战斗的最后，偶尔有人路过，放一张符卡。打倒有奖励，撑到时间到她也会自己走，不罚。
## 弹幕在 spells_mid.gd，符卡表在 data.gd 的 BOSSES（带 "mid": true 的）。

const CHANCE := 0.4        # 每场普通战斗遇到的几率（每章前两层没有）
const LIMIT := 30.0        # 撑这么久她就走
const HP := 1.25           # 体力倍率（和精英用同一套基数）
const COINS := 15          # 打倒时额外的钱，乘章数

## 每一章会来的人；第三章的月都另有一份
const POOL := {1: ["lily", "shizuha", "minoriko", "mike", "shinmyo"], 2: ["kyouko", "yamame", "parsee", "seija", "shinmyo"], 3: ["kokoro", "seiga", "seija", "megumu"], 4: ["raiko", "tenshi", "kokoro"], "beast": ["seiga", "seija", "raiko"], "cave": ["mike", "yamame", "seija"], "moon": ["seiga", "tenshi", "megumu"], "under": ["yamame", "parsee", "saki"], "temple": ["kyouko", "lily", "mike"], "yama": ["lily", "shinmyo", "kyouko"], "castle": ["seiga", "saki", "megumu", "mike"], "back": ["kokoro", "raiko", "lily", "saki"]}   # 数字是章，名字是另一条路

## in：冲出来时说的（对某个角色有专门的一句）；win：被打倒时；bye：时间到了自己走
const LINES := {
	"lily": {"in": "春天来了哟——！", "win": "春天……先回去一下哟——", "bye": "春天来过了哟——！",
		"sanae": "会吹风的姐姐——！春天跟着你的风一起来了哟——！", "sakuya": "家里的地毯要换成花的了哟——！", "reimu": "神社也要春天了哟——！", "mokou": "暖暖的人！春天来了哟——！", "youmu": "春天的庭师哟——！那棵不开花的树，今年也不开哟——！"},
	"shizuha": {"in": "月亮这么亮，叶子的颜色都看不准了。", "win": "落得这么快，还没染完呢。", "bye": "你身上还没有红叶，我记下了。",
		"sanae": "山顶的那阵风，是你吹的吧。我的叶子，今年落得早了三天。", "sakuya": "落在你家院子里的叶子，每次都是一眨眼就没有了。我还没有看够。", "marisa": "你那座森林的叶子，是我一片一片染的。踩的时候轻一点。", "remilia": "你家的墙，红得不错。是谁染的？", "youmu": "你扫掉的叶子，有一半是我刚染好的。"},
	"minoriko": {"in": "今年的收成还没谢过我，就想从田边走过去？", "win": "唔，肚子饿了，使不上劲。", "bye": "天快亮了就去收稻子。……今晚天不会亮，对吧？",
		"sanae": "山上的风祝！秋祭的位置，今年要给我留在正中间！", "sakuya": "番薯要慢慢烤！停住时间烤的，不算！", "mokou": "又是你！上次烤的那些红薯，有没有先供一个给我？", "reimu": "丰收的时候拜我，平时也拜拜我呀！", "youmu": "你家主人一顿，就是我一整片田。……别告诉她我在这里。"},
	"kyouko": {"in": "晚——上——好——！", "win": "输——掉——了——！", "bye": "再——见——！",
		"sanae": "早上六点！开——门——！……我帮你喊了——！", "sakuya": "没有脚步声！没——有——脚——步——声——！", "marisa": "你刚才喊「要上了」！要——上——了——！", "renko": "两个人的脚步声！哒——哒——哒——哒——！", "youmu": "半个脚步声！哒……哒……另一半是飘着的——！"},
	"yamame": {"in": "上面的路亮得刺眼，我结张网遮一遮。", "win": "哎呀，网破了。你手劲真大。", "bye": "网先留着，回头再来收。",
		"sanae": "你的风，每次都把我的网吹破。这次可要赔哦。", "sakuya": "家里的网，都是你扫掉的吧？一张都不留，真狠心。", "remilia": "有翅膀的，最容易粘在网上了。", "mokou": "你不会生病吧？那就不客气了。", "youmu": "白的那团也会粘住吗？试试看。"},
	"parsee": {"in": "大半夜还有地方可去，真让人嫉妒。", "win": "连输都输得这么干脆……我嫉妒的是你。", "bye": "说走就走的人，真让人嫉妒。",
		"sanae": "年轻，开朗，还有两位神明疼你。啊啊，嫉妒死了。", "sakuya": "什么都做得完美。真让人嫉妒，从头嫉妒到脚。", "renko": "两个人一起走夜路。啊啊，真让人嫉妒。", "remilia": "有人给你撑伞、给你泡茶。真让人嫉妒。", "reimu": "谁都跑来找你喝茶，真让人嫉妒。", "youmu": "连自己都有两个可以作伴，真让人嫉妒。"},
	"kokoro": {"in": "这是「我要和你打一场」的表情。", "win": "这是「不甘心」的表情。……看得出来吗？", "bye": "这是「下次再说」的表情。",
		"sanae": "你的「高兴」，亮得我要眯起眼睛。能借我一张吗？", "sakuya": "你没有表情。……前辈？", "marisa": "你的表情真多。借我几张？", "renko": "你脸上的，是「好奇」。我也有一张，在这里。", "youmu": "你现在的脸，是「害怕」，外面贴了一张「我不怕」。"},
	"seiga": {"in": "墙挡不住我，路自然也挡不住。陪我玩一会儿？", "win": "身子骨真好。考虑过死后的事吗？", "bye": "今天看够了，改天再来挑你。",
		"sanae": "现人神呀。你要是当了仙人，信徒会多一倍哦。骗你的。", "sakuya": "活不长的人类里，你是最让我可惜的一个。要不要聊聊？", "mokou": "不会死的身体！哎呀，可惜，那就做不成僵尸了。", "remilia": "活了五百年的，还是头一回这么近看。", "youmu": "已经死了一半！那剩下的一半，要不要交给我？"},
	"raiko": {"in": "夜这么长，正好开一场。跟得上拍子吗？", "win": "这一段你抢拍了。不过，好听！", "bye": "中场休息！",
		"sanae": "外面世界的小妹妹！那边现在流行什么曲子？", "sakuya": "秒针一样的节拍！你一个人就是一套鼓！", "reimu": "巫女小姐，下次祭典的太鼓，交给我怎么样？", "renko": "你们的步子是四四拍，不错！", "youmu": "出刀的节奏不错，就是每次都抢半拍。"},
	"tenshi": {"in": "天上太闲了，下来找个人打。就你吧。", "win": "痛痛痛！……再来一次，再来一次嘛。", "bye": "哼，先玩到这里。",
		"sanae": "你上次说天界无聊，我回去想了三天。……你说得对！", "sakuya": "女仆！先打一场，再给我泡茶！", "reimu": "神社上次修好了吧？那我就放心了。", "marisa": "黑白的，这次可别光顾着偷桃子。", "remilia": "天人和吸血鬼，都是住得高的。来比比谁更高？", "youmu": "冥界的庭师，天界的院子也缺人扫，来不来？"},
	"seija": {"in": "我不是来捣乱的！……这句是反话，听懂了没有？", "win": "输得好！我可一点都不生气！", "bye": "绝对不要记住我！千万不要！",
		"sanae": "你的传单，我全都倒过来贴好了！……你别谢我！", "sakuya": "听说今晚是你干的？——这话就是我传的，嘻嘻！", "reimu": "巫女赢，妖怪输。这种规矩，早就该颠倒了！", "remilia": "高高在上的吸血鬼！我最喜欢你了！……反话！", "mokou": "死不掉的人，倒过来是什么？……活不成？", "youmu": "一半活、一半死，颠倒过来还是一样。你真没劲！"},
	"shinmyo": {"in": "站住！不许因为看不见我就踩过来！", "win": "还、还能打！只是针弯了……", "bye": "今天放过你！我走回去还要走很久！",
		"sanae": "你的青蛙发饰好厉害！它吃不吃虫子？……不、不要靠过来！", "sakuya": "你、你走路怎么没有声音！差一点就踩到我了！", "reimu": "灵梦！我的虫笼有没有好好收着？", "marisa": "你那顶帽子好大，够我盖一间房子了！", "renko": "外面世界的人！你们那边的针，也这么亮吗？", "youmu": "你也带着和自己差不多长的刀！握手！"},
	"mike": {"in": "招财招福，也招弹幕。你想先要哪个？", "win": "喵！福气给你，坏运气也要一起拿走哦。", "bye": "今天的生意就到这里，欢迎再来。",
		"sanae": "同行！左手举高一点，再高一点，对，客人就来了！", "sakuya": "有钱人家的管家！进来看看嘛，猫咪不收小费！", "reimu": "那个空空的赛钱箱，要不要请我去坐一坐？", "marisa": "你欠了很多东西没还吧？猫都知道。", "remilia": "有钱人的味道！请进请进！……咦，是我在外面？", "youmu": "旁边那团白白的，我可以拍一下吗？就一下。"},
	"saki": {"in": "跑得不错！要不要来我劲牙组？先过我这一脚！", "win": "哈哈哈！痛快！这一脚算你赢！", "bye": "我还要跑完一整圈地狱呢，先走了！",
		"sanae": "早饭的邀请！收到了！天马从来不迟到！", "sakuya": "听说你比我快？不可能！再比一次！", "marisa": "你的扫帚和我比一圈？输的请喝酒！", "remilia": "你的翅膀也是黑的。就是小了一点！", "mokou": "踢不死的？那我可就不收力了！", "youmu": "半死不活也能跑这么快，我看中你了！"},
	"megumu": {"in": "山上的大天狗亲自下来看星星，你运气不错。", "win": "嗯，今晚拍到了好照片。", "bye": "曝光时间到了。让开一点，别挡镜头。",
		"sanae": "当年批给你们的那块地，现在有风也有人声了。挺好。", "sakuya": "把天空停住的人，听说是你。……不像。你的眼睛里，只有明天的早饭。", "reimu": "巫女，山上的生意，也请多关照。", "marisa": "星星不是用来扔的，是用来数的。", "renko": "看一眼星星就知道时间？……这个人，我想挖过来。", "remilia": "你的夜晚很漂亮。借我布置一下星空。"},
}

## 谢礼（v0.86）：赶走她以后，接下来 GIFT_N 场战斗的一点小加成。同时只留一份，新的换掉旧的。
## id: [名字, 效果, 数值, 说明]；heal、shield 当场生效；slow、hit、boss 由 game.gd 和 player.gd 读，其余和成对宝具（Twins.total）加在一起
const GIFT_N := 3
const GIFTS := {
	"lily": ["春风", "graze", 0.25, "擦弹范围 +25%"],
	"shizuha": ["红叶书签", "slow", 0.07, "敌弹慢 7%"],
	"minoriko": ["烤红薯", "heal", 1, "回复 1 心"],
	"kyouko": ["大嗓门", "cd", 0.08, "攻符发射间隔 -8%"],
	"yamame": ["结实的蛛丝", "slow", 0.08, "敌弹慢 8%"],
	"parsee": ["嫉妒", "boss", 0.18, "精英、Boss 伤害 +18%"],
	"kokoro": ["借来的面具", "spell", 0.3, "符卡伤害 +30%"],
	"seiga": ["墙上的小洞", "shield", 1, "护身结界 +1"],
	"raiko": ["好拍子", "cd", 0.1, "攻符发射间隔 -10%"],
	"tenshi": ["天界的桃子", "dmg", 0.15, "伤害 +15%"],
	"seija": ["说反了的诅咒", "dmg", 0.12, "伤害 +12%"],
	"shinmyo": ["变小吧", "hit", 0.25, "判定点缩小 25%"],
	"mike": ["招财", "coin", 20, "每场战斗多得 20 钱"],
	"saki": ["冲劲", "bomb", 0.5, "每场开始符卡 +0.5 格"],
	"megumu": ["星空的照片", "charge", 0.25, "擦弹充能 +25%"],
}

static func gift(key: String) -> float:
	var g: Dictionary = G.run.get("gift", {})
	return float(GIFTS[g.id][2]) if not g.is_empty() and GIFTS[g.id][1] == key else 0.0

## 收下谢礼，返回一行说明
static func give(id: String) -> String:
	var g: Array = GIFTS[id]
	match g[1]:
		"heal":
			G.heal(g[2])
			return "「%s」%s" % [g[0], g[3]]
		"shield":
			G.run.shield += g[2]
			return "「%s」%s" % [g[0], g[3]]
	G.run["gift"] = {"id": id, "n": GIFT_N, "new": true}
	return "「%s」%s" % [g[0], g[3]]

## 一场打完：刚收到的这一场不算
static func gift_tick() -> void:
	var g: Dictionary = G.run.get("gift", {})
	if g.is_empty():
		return
	if g.has("new"):
		g.erase("new")
		return
	g.n = int(g.n) - 1
	if g.n <= 0:
		G.run.erase("gift")

static func gift_text() -> String:
	var g: Dictionary = G.run.get("gift", {})
	return "" if g.is_empty() else "%s的「%s」：%s，还剩 %d 场" % [Db.BOSSES[g.id].name, GIFTS[g.id][0], GIFTS[g.id][3], int(g.n)]

## 她最早在哪一章出现：[章, 路]
static func chapter(id: String) -> Array:
	for k in [1, 2, "under", 3, "moon", "beast", 4]:
		if POOL[k].has(id):
			return [{"under": 2, "moon": 3, "beast": 3}[k], k] if k is String else [k, ""]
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
	if G.off("mids") or G.run.has("rush") or not G.practice.is_empty() or G.run.floor < 3:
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
