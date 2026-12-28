class_name Host
extends RefCounted
## 神社的主人（v0.102）：每座神社今晚由一位神明（或看门的）守着，除了休息和祈愿，还能「拜托她」，三样选一样。
## 一局里不重复；这一章会和她交手的不来。记在 run.host = [神社的编号, 谁]，见过的记在 run.hosts，拜托过的记在 meta.hosts。

## 谁: {place 地方, tex 小人, ids 和她是同一个人的 Boss, do 拜托的事, desc 效果, cost 钱, ops, hello 见面, by 六个角色专用, bye 办完以后}
const LIST := {
	"aunn": {"place": "博丽神社的分社", "tex": "c_aunn", "ids": ["aunn"], "do": "请她一起看门", "desc": "2 层护身结界，符卡槽充满", "cost": 0, "ops": [["shield", 2], ["bomb"]],
		"hello": "这座神社今晚归我守！坐吧坐吧，坏人一个也进不来！", "bye": "左边交给我，右边也交给我！",
		"by": {"sanae": "早苗小姐！我周三和周日去你们那边看门，是真的吧！", "sakuya": "红魔馆的看门人是我朋友！她说你的脚步声一点都没有，最可怕了！", "reimu": "灵梦小姐！分社一切正常！赛钱箱也……一切正常，是空的！", "marisa": "魔理沙！进门可以，出门我要数东西哦！", "remilia": "吸血鬼小姐也可以进！我闻过了，是来休息的！",
			"mokou": "你身上有焦味！先在外面拍一拍火星再进来！", "renko": "帽子上有好远好远的味道！你是从很远的地方来的吧！", "youmu": "你也是看门的吧！我一闻就知道！我们是同行！"}},
	"hina": {"place": "水边的流雏祠", "tex": "c_hina", "ids": ["hina"], "do": "把厄运交给她", "desc": "回 1 心，一张秘符换成更稀有的", "cost": 0, "ops": [["heal", 1], ["trade"]],
		"hello": "别靠得太近。你身上的厄运，我隔着水也能接过来。", "bye": "都流走了。今晚接下来的路，应该会顺一点。",
		"by": {"sanae": "你总是很有精神，厄运都追不上你。真好。", "sakuya": "你自己的厄运只有一点点。其他的，都是替别人拿着的。", "reimu": "巫女的厄运好少。是因为穷得连厄神都不忍心吗？", "marisa": "你这一身厄运……是从别人家借来没还的吧？", "remilia": "五百年的厄运，有点沉呢。请让我慢慢转。",
			"mokou": "你的厄运已经结成块了。……没关系，我转久一点。", "renko": "你的厄运不多，只是总在迟到的时候冒出来。", "youmu": "一半是厄运，一半是半灵。啊，抱歉，差点把它也转走。"}},
	"sanae": {"place": "守矢神社的分社", "tex": "c_sanae", "ids": ["sanae"], "do": "请她行一个奇迹", "desc": "宝具、强化、心上限、刻印，随机一样", "cost": 40, "ops": [["wonder"]],
		"hello": "欢迎来到守矢神社的分社！第一次参拜的客人，赠送奇迹体验装！", "bye": "看到了吗！刚才那个，就是货真价实的奇迹！",
		"by": {"sanae": "（镜子里的自己）欢迎光临！……咦，是我。", "sakuya": "咲夜小姐！会停时间，那也算奇迹吧？要不要考虑转职？", "reimu": "灵梦小姐是来考察的吧？没关系，随便看！我们的赛钱箱可是有声音的！", "marisa": "魔理沙小姐，奇迹是不能外借的哦。", "remilia": "吸血鬼来参拜神社！这本身就已经是奇迹了呢！",
			"mokou": "不死之身也可以许愿哦！比如，明天的早饭很好吃！", "renko": "啊，是外面的人！手机！你带手机了吗！", "youmu": "妖梦小姐，请不要把奇迹切成两半。"}},
	"kanako": {"place": "风神的磐座", "tex": "c_kanako", "ids": ["kanako"], "do": "借一份神德", "desc": "伤害永久 +10%", "cost": 0, "ops": [["power"]],
		"hello": "坐到风口上来。想要力量，就光明正大地说出来。", "bye": "拿去用。记得跟别人说，是哪家神社给的。",
		"by": {"sanae": "早苗，走到这里来了。坐一会儿再走，我替你看着风。", "sakuya": "端茶的手，稳得像在行礼。这一份神德，不会洒。", "reimu": "博丽的巫女来借神德。这消息明天可以上报纸了。", "marisa": "神德可不是蘑菇，摘走了还会长。用完记得来还愿。", "remilia": "夜之王来到风神面前。好，今晚我们平起平坐。",
			"mokou": "活了这么久，还没向神明开过口吧。凡事都有第一次。", "renko": "你在用眼睛算风速？有意思，山上正缺你这样的人。", "youmu": "剑拿得很直。风会喜欢你的。"}},
	"suwako": {"place": "石蛙的神龛", "tex": "c_suwako", "ids": ["suwako"], "do": "和她打个赌", "desc": "护身结界 1 层；下一场被弹不超过 1 次，得稀有宝具", "cost": 0, "ops": [["shield", 1], ["bet"]],
		"hello": "呱。来得正好，我闲得都数起石阶来了。打个赌吧？", "bye": "说定了哦。反悔的人，会被青蛙追着跑。",
		"by": {"sanae": "呱。早苗，帽子别往上看，它在数你今天摔了几次。", "sakuya": "你走过来的时候，青蛙都没有叫。好厉害，教教我。", "reimu": "灵梦的运气一直很好，和你赌好吃亏。不过我就喜欢吃亏的赌。", "marisa": "魔理沙要是输了，就把借走的那只青蛙还回来。", "remilia": "你能看见命运？那，猜猜我帽子上的眼睛今晚眨几次。",
			"mokou": "我也活了很久很久。久到打赌，都要找没赌过的事。", "renko": "输赢各一半？才不是，青蛙说是六四开。", "youmu": "一个半人，那就下一注半好了。"}},
	"minoriko": {"place": "田边的丰收祠", "tex": "c_minoriko", "ids": ["aki", "minoriko"], "do": "吃一桌秋天", "desc": "心的上限 +1，回 1 心", "cost": 50, "ops": [["maxhp", 1], ["heal", 1]],
		"hello": "红薯刚出锅，栗子饭也好了！收一点点米钱，管饱！", "bye": "再添一碗？……好吧，路上慢慢消化。",
		"by": {"sanae": "山上的风祝！上次祭典的米，磨成粉了吗？来，先吃！", "sakuya": "红魔馆的厨娘！南瓜的切法，先从背面下刀，知道吗？", "reimu": "巫女，你上一顿正经的饭，是什么时候吃的？快坐下！", "marisa": "森林里的蘑菇吃腻了吧？来，换换口味！", "remilia": "没有红茶，不过有大麦茶。意外地合你的口味哦？",
			"mokou": "烤红薯的火候，我和你可以聊一整晚！", "renko": "你瘦成这样，大学里没有秋天吗？", "youmu": "妖梦，这份带回去给你家主人。……这一车也是。"}},
	"shizuha": {"place": "红叶下的小祠", "tex": "c_shizuha", "ids": ["aki", "shizuha"], "do": "请她染一张符札", "desc": "随机改造一张攻符，另得 25 钱", "cost": 0, "ops": [["mod"], ["money", 25]],
		"hello": "……安静一点。叶子正在决定，要变成什么颜色。", "bye": "染好了。落下来之前，都是最好看的时候。",
		"by": {"sanae": "你家的风，今年轻一点吹，好吗？叶子还想多待几天。", "sakuya": "你的影子，比叶子还安静。坐吧，叶子会慢慢落的。", "reimu": "你的衣服，已经是很好的红色了。不用我帮忙。", "marisa": "黑和白……真可惜。至少让我把你的符染一染。", "remilia": "你是夜里的红。我是傍晚的红。今天就当是同类吧。",
			"mokou": "白发上落了红叶。……别动，很好看。", "renko": "你在数叶子？一共四百二十一片。我每天都数。", "youmu": "你扫院子的时候，扫得很温柔。樱花跟我说的。"}},
	"shou": {"place": "毘沙门堂", "tex": "c_shou", "ids": ["shou"], "do": "求财", "desc": "得 90 钱", "cost": 0, "ops": [["money", 90]],
		"hello": "欢迎参拜。财宝自然会聚过来，这是我唯一不用操心的事。……咦，宝塔呢？", "bye": "请收好。啊，还有，要是在路上看见一座小小的宝塔……",
		"by": {"sanae": "早苗小姐，早课的时候，请您不要在门口发传单……可以在门里发。", "sakuya": "供品摆得真整齐……请问，能顺便帮我找一下宝塔吗？", "reimu": "灵梦小姐，请不要一直盯着我们的赛钱箱看。", "marisa": "宝塔真的不在你那里吗？真的吗？请看着我的眼睛说。", "remilia": "您家的东西总是不见？……我完全明白那种心情。",
			"mokou": "长生不老，财宝却带不走太多吧。那就当今晚的零花钱。", "renko": "你的眼睛能看出时间和地点……能不能，看出宝塔在哪？", "youmu": "你也常被主人使唤着找东西吧。我是使唤的那一边……真对不起娜兹玲。"}},
	"byakuren": {"place": "命莲寺的别院", "tex": "c_byakuren", "ids": ["byakuren"], "do": "跟她抄一卷经", "desc": "秘符栏位 +1", "cost": 60, "ops": [["slot"]],
		"hello": "夜路辛苦了。笔墨都备好了，抄一卷经，心就能多放下一件事。", "bye": "字写得很好。空出来的那一格，请放些重要的东西。",
		"by": {"sanae": "欢迎回来考察。今天请不要客气，慢慢看。", "sakuya": "一直在照顾别人的人，也请让我照顾一下。", "reimu": "灵梦小姐，寺里和神社里，风都是一样的。请不要客气。", "marisa": "这卷经可以带走。看完请还回来，这句话我已经写在封面上了。", "remilia": "吸血鬼也好，人类也好，在这里都只是客人。请坐。",
			"mokou": "一千多年，我也曾经害怕过。您愿意的话，慢慢说给我听。", "renko": "您的字里有好多我不认识的符号。是外面的经文吗？", "youmu": "坐得真端正。写到第三行再打瞌睡，也没有关系。"}},
	"keiki": {"place": "埴轮的小祠", "tex": "c_keiki", "ids": ["keiki_ex"], "do": "让她重捏一张符札", "desc": "一张攻符变成别的，再强化一张", "cost": 0, "ops": [["reforge"], ["upgrade"]],
		"hello": "欢迎光临我的临时工房。手里有什么看腻了的吗？我给它换个形状。", "bye": "完成。不满意也不能退，因为我很满意。",
		"by": {"sanae": "蛇和青蛙，都捏好了。你来看看，像不像她们。", "sakuya": "你站着的样子，不用捏，已经是成品了。", "reimu": "你的阴阳玉圆得真好。让我摸一下，就一下。", "marisa": "你的炉子不错，形状嘛……下次我给你捏个更好看的。", "remilia": "多好的翅膀。站着别动，我要给你捏一个，放在门口。",
			"mokou": "你的火温度刚好。要不要来我这里管窑？", "renko": "你看我的手，像在看公式。造型可没有标准答案。", "youmu": "半灵！没有形状的形状！……今晚不睡了。"}},
	"okina": {"place": "没有门的后户堂", "tex": "c_okina", "ids": ["okina", "okina_b"], "do": "推开背后的门", "desc": "失去 1 心，得一件稀有宝具", "cost": 0, "ops": [["hurt", 1], ["relic", 1]],
		"hello": "别回头。你背后有一扇门，打开它要付一点代价，里面的东西归你。", "bye": "门已经关上了。你确定，它真的开过吗？",
		"by": {"sanae": "你背后的两扇门，今晚都开着。她们一直在往这边看。", "sakuya": "你从来不走正门。所以，这里的门你一定找得到。", "reimu": "博丽的巫女。你家神社的后门，今天也忘了锁。", "marisa": "你进别人家总走窗户。偶尔也走走后门吧。", "remilia": "命运从正面来。我嘛，从背面来。",
			"mokou": "长生的人，背后的门总是最多。挑一扇吧。", "renko": "你和你那位朋友，两个人的背后是同一扇门。真少见。", "youmu": "你的半灵比你先发现我。好孩子。"}},
	"narumi": {"place": "路口的地藏堂", "tex": "c_narumi", "ids": ["narumi"], "do": "供上一顶斗笠", "desc": "得 1 个替身人偶", "cost": 70, "ops": [["doll"]],
		"hello": "下雪天有人给地藏戴过斗笠。那份人情，我记到现在。", "bye": "放心走吧。真出了什么事，有人替你挨那一下。",
		"by": {"sanae": "地藏也收传单的。……垫在脚下，刚好不凉。", "sakuya": "走得这么快，会错过很多好风景哦。坐一秒，也算坐。", "reimu": "灵梦也会来拜地藏？……啊，是来借地方坐的呀。", "marisa": "魔理沙，森林里的路灯又坏了一盏。是你撞的吧？", "remilia": "怕流水的话，坐我这边。石头这一侧很干。",
			"mokou": "你帮迷路的人带过好多次路吧。地藏都看在眼里哦。", "renko": "夜里走三途川边的人，更该供一顶斗笠。真的。", "youmu": "你怕黑吧？没事的，我一整夜都站在这里。"}},
}
const WONDER := [["relic", 0], ["maxhp", 1], ["upgrade2"], ["engrave"]]

static func key() -> int:
	return G.run.chapter * 100 + G.run.pos

## 今晚是谁守着这座神社：第一次来的时候定下来，退出重进也不变
static func who() -> String:
	var h: Array = G.run.get("host", [])
	if h.size() == 2 and int(h[0]) == key() and LIST.has(h[1]):
		return h[1]
	var seen: Array = G.run.get_or_add("hosts", [])
	var c: Dictionary = G.chap(G.run.chapter)
	var foes: Array = c.get("elites", []) + [c.get("boss", ""), c.get("boss2", "")]
	var left := LIST.keys().filter(func(k): return k != G.run.char and not seen.has(k) and not LIST[k].ids.any(func(x): return foes.has(x)))
	if left.is_empty():
		seen.clear()
		left = LIST.keys()
	for a in OS.get_cmdline_user_args():   # 测试：--host=hina
		if a.begins_with("--host="):
			left = [a.trim_prefix("--host=")]
	var id: String = left[G.rng.randi_range(0, left.size() - 1)]
	seen.append(id)
	G.run["host"] = [key(), id]
	return id

static func hello(id: String) -> String:
	return LIST[id].by.get(G.run.char, LIST[id].hello)

## 现在能不能拜托她；不能就说为什么
static func why_not(id: String) -> String:
	var d: Dictionary = LIST[id]
	if G.run.money < d.cost:
		return "钱不够"
	match id:
		"okina":
			if G.run.hearts < 2:
				return "只剩 1 心，她不让你开"
		"hina":
			if G.run.skills.is_empty():
				return "还没有秘符"
		"byakuren":
			if G.run.max_skills >= 8:
				return "栏位已经最多了"
		"narumi":
			if G.run.get("night", 1) > 1 and G.run.dolls >= G.NIGHT_DOLL:
				return "长夜里只能带一个"
	return ""

static func ask(id: String) -> Array:
	var d: Dictionary = LIST[id]
	G.run.money -= d.cost
	var lines := []
	for op in d.ops:
		if op[0] != "wonder":
			lines.append_array(Ops.apply([op]))
			continue
		var w: Array = WONDER[G.rng.randi_range(0, WONDER.size() - 1)]
		lines.append_array(Ops.apply([["upgrade"], ["upgrade"]] if w[0] == "upgrade2" else [w, ["heal", 1]] if w[0] == "maxhp" else [w]))
	if not G.bot:
		var m: Array = G.meta.get_or_add("hosts", [])
		if not m.has(id):
			m.append(id)
		G.ach("host1")
		if m.size() >= LIST.size():
			G.ach("host_all")
		G.save_meta()
	return lines
