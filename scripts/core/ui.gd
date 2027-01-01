class_name UI
static var overlay_closed_ms := -100000   # 最近一次关闭弹出层的时间

## 立绘鉴赏的角色表：id → [名字, 介绍]
const GALLERY := {
	"reimu": ["博丽灵梦", "博丽神社的巫女。为了查明这个漫长的夜晚是怎么回事，一路从雾之湖打到了境界的缝隙。"],
	"marisa": ["雾雨魔理沙", "住在魔法森林的普通魔法使。信奉「弹幕就是火力」，借东西从来不还。"],
	"renko": ["宇佐见莲子", "未来京都的大学生，专攻超统一物理学。看星星就知道时间，看月亮就知道地点。"],
	"merry": ["玛艾露贝莉·赫恩", "莲子的搭档，昵称梅莉。能看见境界的裂缝，在梦里走到别的世界。"],
	"sumireko": ["宇佐见堇子", "外面世界的高中生，也是超能力者。秘封俱乐部的初代会长。"],
	"suwako": ["洩矢诹访子", "守矢神社的另一位神明，统领土著神的祟神。看着像小孩子，其实比谁都年长。"],
	"letty": ["蕾蒂·霍瓦特洛克", "冬天才会出现的雪女，能让寒气变得更冷。别的季节都在睡觉，今晚被冷醒了。"],
	"wriggle": ["莉格露·奈特巴格", "萤火虫妖怪，能指挥各种虫子。很在意别人把她认成男孩子。"],
	"hina": ["键山雏", "收集人间厄运的流雏人偶，总是转着圈。她是好意才劝人别靠近。"],
	"medicine": ["梅蒂欣·梅兰可莉", "被丢在铃兰花田里的人偶，吸了太多毒，自己动了起来。想要解放所有人偶。"],
	"kagerou": ["今泉影狼", "住在迷途竹林的狼人，满月时会长毛，觉得很丢脸。月亮不动，她也变不回去。"],
	"yuiman": ["维缦·浅间", "很久以前一个小国的公主，喜欢猎鹿。能驱使蛇把脏东西吃掉，再变成别的东西。说话东一句西一句，自己觉得很有道理。"],
	"beiko": ["渡里贝子", "海里的贝壳妖怪，能造出海市蜃楼。漂到海里的消息她全都读了，也全都信了。"],
	"mayumi": ["杖刀偶磨弓", "埴轮兵长。对造出自己的神绝对忠诚，忠心有多少，力气就有多少。剑、弓、马样样都会，全是一千五百年前的打法。"],
	"keiki": ["埴安神袿姬", "造形神，能捏出偶像。畜生界的人类灵求她来救命，她就捏了一整支军队。手里总拿着雕刻刀，看见什么都想捏一个。"],
	"futotoji": ["物部布都＆苏我屠自古", "侍奉太子的尸解仙和亡灵。一个爱扔盘子、爱放火，一个爱打雷。一千四百年前她们是仇人，现在天天吵架，谁也没走。"],
	"miko": ["丰聪耳神子", "为了求长生睡了一千四百年的圣德王。能同时听十个人说话，也能听见人心里的愿望。戴着耳罩，是因为实在太吵了。"],
	"yuuma": ["饕餮尤魔", "刚欲同盟的盟主，什么都能吞下去：石头、怨灵、石油，还有别人的力气。看着个子小，其实比谁都会算计。"],
	"chimata": ["天弓千亦", "掌管集市的神明。东西一旦在她的集市上卖掉，就不再属于任何人。生意好的时候，彩虹会从她头上升起来。"],
	"sange": ["光之三妖精", "桑尼米尔克会让光拐弯，露娜切露德会把声音关掉，斯塔莎菲雅知道谁在哪里。三个人加起来，一次恶作剧也没成功过。"],
	"tsukumo": ["九十九弁弁＆九十九八桥", "琵琶和古筝变成的付丧神，因为小槌的魔力才结成姐妹。没人弹，就自己弹给自己听。"],
	"prismriver": ["普莉兹姆利巴三姐妹", "露娜萨拉小提琴，梅露兰吹小号，莉莉卡弹键盘。手不碰，乐器自己也会响。夜晚不结束，演出就一直加场。"],
	"yorigami": ["依神女苑＆依神紫苑", "疫病神妹妹和贫穷神姐姐。被妹妹缠上会把钱花光，被姐姐缠上会倒大霉。天不亮，店不关门，花得更快了。"],
	"seiran": ["清兰", "来自月都的兔子，现在在地上捣团子卖。能从别的次元射出子弹。"],
	"iku": ["永江衣玖", "龙宫的使者，平时在云海里游来游去。很会读气氛，也很会放电。"],
	"koishi": ["古明地恋", "觉的妹妹，闭上了读心的眼睛，在无意识里到处走。谁都看不见她，看见了也会忘。"],
	"wakasagi": ["若鹭姬", "住在雾之湖里的淡水人鱼。平时只爱唱歌和捡石头，今晚水面不太平，变得有点凶。"],
	"narumi": ["矢田寺成美", "魔法森林里的地藏，被森林的魔力养成了魔法使。能操纵生命力，性子比石头还稳。"],
	"yuuka": ["风见幽香", "四季鲜花之主，哪里有花开就到哪里去。笑得越温柔，越要小心。"],
	"sekibanki": ["赤蛮奇", "混在人间之里过日子的辘轳首，头能飞出去，而且不止一颗。最讨厌别人盯着她的脖子看。"],
	"yoshika": ["宫古芳香", "看守墓地的僵尸，关节弯不了，记性也不好。额头上的符写着主人的命令。"],
	"eiki": ["四季映姬·亚玛萨那度", "审判死者的阎魔，能明辨是非黑白。休息日也会到处走动，对活人讲上一整天的道理。"],
	"satori": ["古明地觉", "地灵殿的主人，胸前的第三只眼能读出别人的心。能说话的都怕她，不会说话的动物都喜欢她。"],
	"sanae": ["东风谷早苗", "从外面世界搬来的守矢神社风祝，能引发奇迹。"],
	"kogasa": ["多多良小伞", "被人遗忘的雨伞变成的妖怪，靠吓人填饱肚子，但总是吓不到人。"],
	"komachi": ["小野塚小町", "三途河的摆渡死神，能操纵距离。经常偷懒。"],
	"aya": ["射命丸文", "鸦天狗记者，发行《文文。新闻》。幻想乡最快的翅膀。"],
	"mokou": ["藤原妹红", "吃下蓬莱之药而不老不死的人类，能操纵火焰。平时在竹林里给迷路的人带路。"],
	"keine": ["上白泽慧音", "人间之里的老师，半人半兽。满月时会变成白泽，把幻想乡的历史重新写一遍。"],
	"mystia": ["米斯蒂娅·萝蕾拉", "夜雀妖怪，会用歌声让人夜盲。经营一间烤八目鳗的屋台。"],
	"chen": ["橙", "八云蓝的式神，猫妖怪。很想帮上忙，但是怕水。"],
	"youmu": ["魂魄妖梦", "白玉楼的庭师兼剑术指南，半人半灵。做事认真，容易被捉弄。"],
	"yuyuko": ["西行寺幽幽子", "白玉楼的亡灵公主，能操纵死亡。爱吃，爱赏花，说话总是绕弯子。"],
	"remilia": ["蕾米莉亚·斯卡蕾特", "红魔馆的主人，活了五百年的吸血鬼，能操纵命运。很讲究气派，但偶尔会露出孩子气的一面。"],
	"flandre": ["芙兰朵露·斯卡蕾特", "蕾米莉亚的妹妹，能把一切东西破坏掉。在地下室里住了四百九十五年。"],
	"koakuma": ["小恶魔", "在红魔馆图书馆帮忙的恶魔。书架永远收拾不完。"],
	"alice": ["爱丽丝·玛格特洛依德", "住在魔法森林的人偶使，能同时操纵许多人偶。魔理沙的邻居。"],
	"rumia": ["露米娅", "操纵黑暗的妖怪，常在夜里漫无目的地飘来飘去。"],
	"daiyousei": ["大妖精", "住在雾之湖附近的妖精，琪露诺的朋友。"],
	"cirno": ["琪露诺", "操纵冷气的冰之妖精，自称最强。"],
	"nitori": ["河城荷取", "擅长机械的河童，总在推销来路不明的发明。"],
	"rinnosuke": ["森近霖之助", "道具店「香霖堂」的店主，能看出道具的名字和用途，却不一定知道怎么用。"],
	"meiling": ["红美铃", "红魔馆的门番，擅长武术。"],
	"patchouli": ["帕秋莉·诺蕾姬", "住在红魔馆图书馆里的魔法使，精通属性魔法。"],
	"sakuya": ["十六夜咲夜", "红魔馆的女仆长，能够操纵时间。"],
	"tewi": ["因幡帝", "迷途竹林的妖怪兔，能给人带来好运，也很爱恶作剧。"],
	"reisen": ["铃仙·优昙华院·因幡", "永远亭的月兔，能操纵波长，让人陷入疯狂。"],
	"kaguya": ["蓬莱山辉夜", "住在永远亭的公主，曾给求婚者出过五道难题。"],
	"eirin": ["八意永琳", "永远亭的药师，来自月都的天才，什么药都能配。辉夜的老师，也是最护着辉夜的人。"],
	"ran": ["八云蓝", "九尾狐，八云紫的式神。"],
	"suika": ["伊吹萃香", "爱喝酒的鬼，能操纵密与疏：把东西聚到一起，或者散成一片雾。"],
	"yukari": ["八云紫", "能操纵境界的大妖怪，幻想乡的贤者之一。"],
	"doremy": ["哆来咪·苏伊特", "梦的支配者，看管所有人的梦。总是困困的，好奇心却不小，吃噩梦的时候最精神。"],
	"ringo": ["铃瑚", "月都的玉兔，和清兰一队。手里的团子从来没有断过，越吃越强是真的。"],
	"clownpiece": ["克劳恩皮丝", "住在地狱的妖精。盯着她的火把看会发疯，不过她本来就觉得发疯比较好玩。"],
	"nazrin": ["娜兹玲", "毘沙门天派来的小老鼠，擅长找东西。上司总是弄丢宝塔，所以她很忙。"],
	"ichirin": ["云居一轮", "命莲寺的尼姑，和入道云山是搭档。云山只对她小声说话，别人听不见。"],
	"murasa": ["村纱水蜜", "船幽灵，圣辇船的船长。看到船就想弄沉，看到水就想舀进去。"],
	"eternity": ["爱塔妮缇拉尔瓦", "接近神明的蝴蝶妖精。最喜欢夏天，说话想到哪儿飞到哪儿。"],
	"nemuno": ["坂田合欢", "住在山里的山姥，守着自己的地盘。菜刀很利，汤也很好喝。"],
	"aunn": ["高丽野阿吽", "狛犬。自作主张地守着各处的神社和寺庙，一个人就是一对。"],
	"maisatono": ["丁礼田舞＆尔子田里乃", "隐岐奈的两位童子，在别人背后跳舞，把力气从背后推出来。"],
	"shou": ["寅丸星", "毘沙门天的弟子，拿着会发光的宝塔。为人正直，就是有时候会丢三落四。"],
	"byakuren": ["圣白莲", "命莲寺的住持，身体强化的魔法使。待谁都温柔，拳头也很有说服力。"],
	"kisume": ["琪斯美", "住在桶里的钓瓶落。很内向，从来不开口，但是会很准地从你头顶掉下来。"],
	"kutaka": ["庭渡久侘歌", "看守地狱关口的鸡神。工作认真，记性不好，走三步就忘了自己拦过谁。"],
	"orin": ["火焰猫燐", "地灵殿的火车，推着小车搬运尸体。人缘很好，活人死人都喜欢她。大家叫她阿燐。"],
	"yuugi": ["星熊勇仪", "鬼的四天王之一，住在旧都。力气大得没道理，打架时手里的酒一滴都不洒。"],
	"utsuho": ["灵乌路空", "地灵殿的地狱鸦，吞下了八咫乌的力量，管着灼热地狱的核融合炉。大家叫她阿空。"],
	"yorihime": ["绵月依姬", "月之公主，能让八百万的神明降在自己身上。永琳的学生，认真到有点可怕。"],
	"momiji": ["犬走椛", "住在山上的白狼天狗，千里眼的哨兵。巡逻很认真，休息的时候和河童下一盘永远下不完的大将棋。"],
	"hatate": ["姬海棠极", "用手机念写的天狗记者，报纸叫《花果子念报》。以前不出门，自从开始不服气，就天天出门。"],
	"kanako": ["八坂神奈子", "从外面搬来的山神，守矢神社真正的主人。爱喝酒，爱新技术，说话像领导，其实很会照顾人。"],
	"kasen": ["茨木华扇", "住在云上的行者，养了一大群动物。每次来博丽神社都要说教，说教完会留下来吃饭。"],
	"takane": ["山城高岭", "山童的商人，做能力卡的买卖。什么都卖，就是不卖人情。山林越深，她的生意越好。"],
	"sannyo": ["驹草山如", "山女郎，在山腰开着赌场。自己种的花做成烟，抽上一口，谁都懒得生气了。"],
	"misumaru": ["玉造魅须丸", "从神代就在磨玉的神明，博丽的阴阳玉也是她做的。她能听见石头说话，也很爱替石头操心。"],
	"tsukasa": ["菅牧典", "住在竹管里的管狐，专门在人耳朵边上说好听的话。她说的不一定是假话，这一点最可怕。"],
	"momoyo": ["姬虫百百世", "吃龙的大蜈蚣，在虹龙洞的最深处挖矿，挖到的龙珠一半交货，一半自己吃掉。"],
	"eika": ["戎璎花", "赛之河原的水子之灵。鬼天天来推倒石头，她天天重新堆，已经是堆石头的第一名了。"],
	"urumi": ["牛崎润美", "住在三途河边的牛鬼。会让人抱她手里的石头婴儿，抱着抱着就沉下去了。平时养牛。"],
	"enoko": ["三头慧之子", "吃了不该吃的肉，从此死不掉的山犬。劲牙组的地上分队长，很会设陷阱，也很会摇尾巴。"],
	"yachie": ["吉吊八千慧", "鬼杰组的组长。和她说话的人，会不知不觉失去反抗的念头。从来不自己动手，也从来不吃亏。"],
	"sagume": ["稀神探女", "月都的贵人，只有一边翅膀。说出口的事会朝相反的方向发展，所以平时不说话。"],
	"junko": ["纯狐", "没有名字的神灵，恨着嫦娥。那份恨一点杂质都没有，所以连恨本身都很安静。"],
	"lily": ["莉莉霍瓦特", "报春的妖精。飞过哪里，哪里就开花。太激动的时候，会把花瓣当弹幕撒。"],
	"shizuha": ["秋静叶", "掌管红叶的神明，秋姐妹里的姐姐。负责的是秋天寂寞的那一半。"],
	"minoriko": ["秋穰子", "掌管丰收的神明，秋姐妹里的妹妹。身上总有一股甜甜的红薯香味。"],
	"kyouko": ["幽谷响子", "山彦，也就是山里的回声。在命莲寺扫地，听到什么都会大声喊回去。"],
	"yamame": ["黑谷山女", "住在地底的土蜘蛛，能操纵疾病，性格却很开朗。在地底很受欢迎。"],
	"parsee": ["水桥帕露西", "守着通往地底的桥的桥姬，能操纵嫉妒心。看见什么都能嫉妒一下。"],
	"kokoro": ["秦心", "六十六张能面变成的付丧神。脸上没有表情，心情全写在面具上。"],
	"seiga": ["霍青娥", "能穿墙的邪仙。喜欢强大的人，不管活的还是死的。芳香是她的作品。"],
	"raiko": ["堀川雷鼓", "太鼓变成的付丧神，后来换成了外面世界的鼓。她在的地方就有节奏。"],
	"tenshi": ["比那名居天子", "住在天界的天人，拿着绯想之剑，能操纵大地。天上太无聊，常常下来惹事。"],
	"seija": ["鬼人正邪", "什么都要反着来的天邪鬼，能把任何东西颠倒过来。说的话也要反着听。"],
	"shinmyo": ["少名针妙丸", "小人族的后代，戴着碗，拿着针。能用打出小槌把东西变大变小。"],
	"mike": ["豪德寺三花", "在山上做买卖的招财猫。招客人还是招钱，要看举的是哪只手。"],
	"saki": ["骊驹早鬼", "劲牙组的组长，跑得比谁都快的天马。为人爽快，看中谁就想拉谁入伙。"],
	"megumu": ["饭纲丸龙", "妖怪之山的大天狗，能操纵星空。晚上会扛着三脚架去拍星星。"],
	"okina": ["摩多罗隐岐奈", "后户之神，能在任何东西的背后开一扇门。也是幻想乡的贤者之一。"],
}
## 界面小工具：主题、标签、按钮、状态栏。

static func install_theme(root: Window) -> void:
	var th := Theme.new()
	th.default_font = G.font
	th.default_font_size = 12
	var cols := {
		"normal": [Color(0.16, 0.12, 0.30, 0.95), Color(0.62, 0.55, 0.85)],
		"hover": [Color(0.22, 0.17, 0.40, 0.95), Color(0.85, 0.78, 1.0)],
		"pressed": [Color(0.36, 0.20, 0.42, 1.0), Color(1.0, 0.8, 0.9)],
		"disabled": [Color(0.10, 0.09, 0.16, 0.9), Color(0.3, 0.28, 0.4)],
		"focus": [Color(0, 0, 0, 0), Color(0, 0, 0, 0)],
	}
	for st in cols:
		var sb := StyleBoxFlat.new()
		sb.bg_color = cols[st][0]
		sb.border_color = cols[st][1]
		sb.set_border_width_all(1)
		sb.set_content_margin_all(4)
		th.set_stylebox(st, "Button", sb)
	th.set_color("font_color", "Button", Color(0.95, 0.93, 1.0))
	th.set_color("font_hover_color", "Button", Color.WHITE)
	th.set_color("font_pressed_color", "Button", Color(1, 0.9, 0.95))
	th.set_color("font_disabled_color", "Button", Color(0.45, 0.43, 0.55))
	root.theme = th

## 文字按给定宽度断行后的高度（用和 Label 相同的断行方式实际排一遍，保证不会算少）
## 按宽度手动折行：标点不落在行首、左括号不留在行尾、数字和英文单词不拆开
const NO_HEAD := "，。、；：！？）」』〕》”…%％～·）"
const NO_TAIL := "（「『〔《“"
static var _cw := {}
static func _char_w(c: String, size: int) -> float:
	var k := c + str(size)
	if not _cw.has(k):
		_cw[k] = (G.font10 if size <= 10 else G.font).get_string_size(c, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	return _cw[k]

static func fold(text: String, width: float, size := 12) -> String:
	var fsz := 10 if size <= 10 else size
	var out := PackedStringArray()
	for para in text.split("\n"):
		out.append_array(_even(para, width, fsz))
	return "\n".join(out)

## 最后一行只剩一两个字很难看：行数不变的前提下，把整段折窄一点，匀几个字下来
static func _even(para: String, width: float, fsz: int) -> PackedStringArray:
	var out := _fold(para, width, fsz)
	var least := minf(fsz * 2.6, width * 0.4)   # 图鉴里那种一行四个字的名字，两个字就算够了
	if out.size() < 2 or _tail_w(out[-1], fsz) >= least:
		return out
	for k in range(1, 9):
		var w := width - fsz * 0.5 * k
		if w < width * 0.7:
			break
		var o2 := _fold(para, w, fsz)
		if o2.size() != out.size():
			break
		if _tail_w(o2[-1], fsz) >= least:
			return o2
	return out

## 最后一行有多宽，末尾的标点不算
static func _tail_w(s: String, fsz: int) -> float:
	return _line_w(s.rstrip("，。、；：！？）」』〕》”…"), fsz)

static func _line_w(s: String, fsz: int) -> float:
	var w := 0.0
	for c in s:
		w += _char_w(c, fsz)
	return w

const UNITS := "钱秒格发次颗心张层场倍个件支只波枚"   # 「20 钱」不拆开
const PAIR := ["伤害", "敌弹", "敌人", "攻符", "秘符", "宝具", "符卡", "符札", "射速", "体力", "结界", "灵力", "流星", "使魔", "擦弹", "被弹", "减速", "范围", "追踪", "战斗", "精英", "消除", "额外", "时间", "半径"]   # 说明里最常见的词，不从中间断开

static func _fold(para: String, width: float, fsz: int) -> PackedStringArray:
	var out := PackedStringArray()
	var line := ""
	var lw := 0.0
	for i in para.length():
		var c := para[i]
		var cw := _char_w(c, fsz)
		if lw + cw > width and line != "":
			var cut := line.length()
			var next := c
			var unit := false
			while cut > 1 and line.length() - cut < 8:
				var prev := line[cut - 1]
				var glue: bool = NO_HEAD.contains(next) or NO_TAIL.contains(prev) or (_word(prev) and _word(next)) or (next == "%" or (prev == "+" or prev == "-") and _word(next))
				if prev == " " and UNITS.contains(next) and _digit(line[cut - 2]):
					unit = true
					glue = true
				elif unit and next == " ":
					glue = true
				elif _digit(prev) and UNITS.contains(next) or PAIR.has(prev + next):
					glue = true
				if not glue:
					break
				cut -= 1
				next = prev
			var dot := line.rfind(" · ")   # 「移动快 · 伤害高」尽量在点后面断
			if dot > 0 and dot + 3 < cut and cut - dot - 3 <= 3:
				cut = dot + 3
			var par := line.rfind("（")   # 括号刚开头就到行尾：整个括号挪到下一行
			if par > 1 and par < cut and cut - par <= 4 and not line.substr(par).contains("）"):
				cut = par
			if cut <= 1 or line.length() - cut >= 8:   # 实在找不到好的断点就硬断
				cut = line.length()
			var head := line.substr(0, cut).strip_edges(false, true)
			out.append(head.trim_suffix(" ·"))   # 换了行就不用再点一下
			line = line.substr(cut).strip_edges(true, false)
			lw = _line_w(line, fsz)
			if c == " " and line == "":
				continue
		line += c
		lw += cw
	out.append(line)
	return out

static func _digit(c: String) -> bool:
	return c >= "0" and c <= "9"

static func _word(c: String) -> bool:
	var u := c.unicode_at(0)
	return (u >= 48 and u <= 57) or (u >= 65 and u <= 90) or (u >= 97 and u <= 122) or c == "." or c == "_"

static func text_h(text: String, width: float, size := 12) -> float:
	text = fold(text, width, size)
	var f: Font = G.font10 if size <= 10 else G.font
	return (text.count("\n") + 1) * (f.get_height(size) + 2.0)

## 字号自适应：12 号字放不进 max_h 就换成 10 号字；返回实际高度
static func fit(l: Label, max_h: float) -> float:
	var w: float = l.size.x
	var raw: String = l.get_meta("raw", l.text)
	var hh := text_h(raw, w, 12)
	if hh > max_h:
		l.add_theme_font_override("font", G.font10)
		l.add_theme_font_size_override("font_size", 10)
		hh = text_h(raw, w, 10)
		l.text = fold(raw, w, 10)
	else:
		l.text = fold(raw, w, 12)
		l.add_theme_font_override("font", G.font)
		l.add_theme_font_size_override("font_size", 12)
	l.size.y = maxf(l.size.y, hh)
	return hh

static func label(parent: Node, text: String, y: float, size := 12, color := Color.WHITE, x := 0.0, w := -1.0) -> Label:
	var l := Label.new()
	l.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY   # 折行主要由 fold() 负责；之后换字请用 put()
	var width := w if w > 0.0 else G.FIELD_W - x * 2.0
	# 字号也要先设好：否则按默认 12 号字折行，算出来的高度会偏大
	l.add_theme_font_size_override("font_size", size)
	if size <= 10:
		l.add_theme_font_override("font", G.font10)
	l.text = fold(text, width, size)
	l.set_meta("raw", text)
	l.position = Vector2(x, y)
	l.custom_minimum_size = Vector2(width, 0)
	l.size = Vector2(width, text_h(text, width, size))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("line_spacing", 2)
	parent.add_child(l)
	l.update_minimum_size()   # 进树后字体才生效，之前按默认字体算的尺寸会偏大，重设一次
	l.size = Vector2(width, text_h(text, width, size))
	if not (parent is Button):
		_appear(l, parent, 0.0)
	return l

## 按钮：文字用内嵌 Label 显示（Button 自带的换行宽度不可靠），高度按文字自动撑开。
## 调用方用 b.size.y 排版；禁用/改字请用 set_disabled / set_text。
static func button(parent: Node, text: String, y: float, cb: Callable, h := 26.0, left := false, icon := {}, x := 8.0, width := -1.0) -> Button:
	var b := Button.new()
	var w := G.FIELD_W - 16.0 if width < 0.0 else width
	var ix := 0.0 if icon.is_empty() else 20.0
	var th := text_h(text, w - 10.0 - ix)
	b.position = Vector2(x, y)
	b.custom_minimum_size = Vector2(w, maxf(h, th + 8.0))
	b.size = b.custom_minimum_size
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func(): Au.sfx("click"))
	b.pressed.connect(cb)
	parent.add_child(b)
	b.pivot_offset = b.size / 2.0
	b.button_down.connect(func(): b.create_tween().tween_property(b, "scale", Vector2(0.96, 0.96), 0.06))
	b.button_up.connect(func(): b.create_tween().tween_property(b, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))
	_appear(b, parent, 14.0)
	var l := label(b, text, roundf((b.size.y - th) / 2.0) + 1.0, 12, Color(0.95, 0.93, 1.0), 5.0 + ix, w - 10.0 - ix)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if left:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	if not icon.is_empty():
		var ic := Icon.new()
		ic.spec = icon
		ic.position = Vector2(4, 4)
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(ic)
	return b

## 换攻符时，每张旧攻符下面写什么：换来的几级、会一起没掉的东西
static func arm_note(w: Dictionary) -> String:
	var gone: Array = w.get("mods", []).map(func(m): return Db.MODS[m].name)
	return "换来的从 Lv%d 开始%s" % [G.trade_lv(w), "" if gone.is_empty() else "；改造「%s」不会留下" % "」「".join(gone)]

## 从手上的秘符（arms：攻符）里挑一张（交换、遗忘用）：每张都写着效果，长了可以拖。选中后关掉弹层再回调
static func pick_old(parent: Node, arms: bool, title: String, cb: Callable) -> Overlay:
	var h: float = G.field_h() - 24.0
	var ov := Overlay.new(title, h)
	parent.add_child(ov)
	var sc := Scroll.new(Vector2(0, 30), Vector2(G.FIELD_W, h - 30.0 - 34.0))
	ov.panel.add_child(sc)
	var cy := 0.0
	for it in (G.run.weapons if arms else G.run.skills):
		var id: String = it.id if arms else it
		var txt: String = G.card_text({"kind": "skill", "id": id}).trim_prefix("秘符·") if not arms else "%s Lv%d%s\n%s" % [Db.WEAPONS[id].name, it.lv, "·觉醒" if it.get("awake", false) else "", arm_note(it)]
		var rh := card_row(sc.content, cy, ["weapon" if arms else "skill", id], txt)
		sc.add_tap(Rect2(6, cy, G.FIELD_W - 12.0, rh), func():
			ov.close()
			cb.call(id))
		cy += rh + 4.0
	sc.content_h = cy
	ov.y = h - 29.0
	ov.add_button("算了", func(): ov.close())
	return ov

## 一行卡片：左边小卡面，右边名字、说明、配合提示。text 是「名字〔类型〕\n说明」。返回这一行的高度
static func card_row(parent: Node, y: float, card: Array, text: String, hint := "") -> float:
	if card[0] == "relic" and hint == "":
		hint = Twins.hint(card[1])
	var cut := text.find("\n")
	var title := text.substr(0, cut)
	var desc := text.substr(cut + 1)
	var tag := ""
	var k := title.rfind("〔")
	if k > 0:
		tag = title.substr(k + 1, title.length() - k - 2)
		title = title.substr(0, k)
	var w := G.FIELD_W - 52.0
	var tw := G.font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	var gw := G.font10.get_string_size(tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
	if tag != "" and tw + gw + 6.0 > w:   # 名字那一行放不下类型，就写到说明前面
		desc = "〔%s〕%s" % [tag, desc]
		tag = ""
	var ts := 12 if tw <= w else 10   # 名字太长：先换小字，还放不下就折两行，说明跟着往下挪
	var top := 16.0 + (0.0 if ts == 12 else maxf(0.0, text_h(title, w, 10) - 13.0))
	var dh := text_h(desc, w, 10)
	var rh := maxf(43.0, top + 4.0 + dh + (maxf(14.0, text_h("★ " + hint, w, 10)) if hint != "" else 0.0) + 4.0)
	var col: Color = RAR_COL[ACard.LIST[card[1]].rar] if card[0] == "acard" else RAR_COL[(Db.SKILLS[card[1]] if card[0] == "skill" else Db.RELICS[card[1]]).rar] if card[0] in ["skill", "relic"] else Color(0.8, 0.6, 1.0)
	var bg := ColorRect.new()
	bg.color = Color(0.15, 0.11, 0.28, 0.95)
	bg.position = Vector2(6, y)
	bg.size = Vector2(G.FIELD_W - 12.0, rh)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(bg)
	var bar := ColorRect.new()
	bar.color = col
	bar.size = Vector2(2, rh)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.add_child(bar)
	var cv := Card.new(card[0], card[1], Vector2(27, 36))
	cv.position = Vector2(5, 3.5)
	bg.add_child(cv)
	var tl := label(bg, title, 3, ts, Color(0.97, 0.95, 1.0), 36, w)
	tl.autowrap_mode = TextServer.AUTOWRAP_OFF
	var ls := [tl, label(bg, desc, top + 3.0, 10, Color(0.8, 0.8, 0.94), 36, w)]
	if hint != "":
		ls.append(label(bg, "★ " + hint, top + 4.0 + dh, 10, Color(1.0, 0.85, 0.4), 36, w))
	for l in ls:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	if tag != "":
		var gl := label(bg, tag, 5, 10, col, 36, w)
		gl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return rh

## 入场动效：按创建顺序依次淡入，按钮带一点横向滑入
static func _appear(c: CanvasItem, parent: Node, slide: float) -> void:
	var n: int = parent.get_meta("ui_n", 0)
	parent.set_meta("ui_n", n + 1)
	c.modulate.a = 0.0
	var tw := c.create_tween().set_parallel()
	var delay := minf(0.035 * n, 0.4)
	tw.tween_property(c, "modulate:a", 1.0, 0.18).set_delay(delay)
	if slide != 0.0:
		var x: float = c.position.x
		c.position.x = x + slide
		tw.tween_property(c, "position:x", x, 0.26).set_delay(delay).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

## 给已有的 Label 换字，同样处理折行
static func put(l: Label, text: String) -> void:
	l.set_meta("raw", text)
	l.text = fold(text, l.size.x, l.get_theme_font_size("font_size"))

static func set_disabled(b: Button, d: bool) -> void:
	b.disabled = d
	b.get_child(0).modulate.a = 0.4 if d else 1.0

static func set_text(b: Button, text: String) -> void:
	var l := b.get_child(0) as Label
	l.text = fold(text, l.size.x, 12)
	l.set_meta("raw", text)

static func picture(parent: Node, tex_name: String, y: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = G.tex(tex_name)
	s.centered = false
	s.position = Vector2(roundf((G.FIELD_W - s.texture.get_width()) / 2.0), y)
	parent.add_child(s)
	_appear(s, parent, 0.0)
	return s

## 16x16 图标：稀有度底板 + 贴图或单字
class Icon extends Control:
	var spec := {}
	func _draw() -> void:
		draw_texture(G.tex(spec.tile), Vector2.ZERO)
		if spec.has("tex"):
			var t := G.tex(spec.tex)
			var sz := t.get_size()
			if spec.get("full", false):   # 宝具图标本身就是 16×16，缩小会糊
				draw_texture(t, Vector2.ZERO)
			elif sz.x > 12 or sz.y > 12:
				var k := 12.0 / maxf(sz.x, sz.y)
				draw_texture_rect(t, Rect2((Vector2(16, 16) - sz * k) / 2.0, sz * k), false)
			else:
				draw_texture(t, ((Vector2(16, 16) - sz) / 2.0).round())
		else:
			draw_string(G.font, Vector2(2, 13), spec.glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)

static func backdrop(parent: Node) -> Background:
	var bg := Background.new()
	parent.add_child(bg)
	bg.setup(G.field_h())
	bg.auto = true
	bg.show_behind_parent = true
	return bg

## 长屏手机上把整屏内容往下挪一些，按钮离大拇指近一点；背景和顶上的状态栏不动。
## 在 backdrop、status 之后调用；之后「屏幕底」要用 room()，不能再用 G.field_h()。
static func low(parent: Node2D, on := true) -> void:
	var k := G.field_h() - room() if on else 0.0
	parent.position.y = k
	for c in parent.get_children():
		if c is Background or c is Status:
			c.position.y = -k

## 挪过以后，这一屏自己的坐标里还有多高（最短的屏幕就是 356，不挪）
static func room() -> float:
	return G.field_h() - floorf(clampf((G.field_h() - 356.0) * 0.5, 0.0, 60.0))

## 左上角的心、护身结界层数、妹红剩余重生次数。结界和重生多于 2 个时画一个加数字；数量多时自动收窄，不压住中间的文字
static func draw_life(ci: CanvasItem) -> void:
	var run: Dictionary = G.run
	var step := _life_step()
	for i in run.max_hearts:
		ci.draw_texture(G.tex("heart") if i < run.hearts else G.tex("heart_empty"), Vector2(4 + i * step, 4))
	var x: float = 4.0 + run.max_hearts * step
	for it in [[run.get("shield", 0), "shield"], [run.get("rebirth", 0), "fire"]]:
		var n: int = it[0]
		for i in (n if n <= 2 else 1):
			if it[1] == "shield":
				ci.draw_arc(Vector2(x + 5, 8), 3.5, 0, TAU, 14, Color(0.55, 0.9, 1.0), 1.5)
			else:
				ci.draw_texture(G.tex("fire"), Vector2(x + 2, 3))
			x += step if n <= 2 else 11.0
		if n > 2:
			ci.draw_string(G.font, Vector2(x, 12), str(n), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.75, 0.95, 1.0) if it[1] == "shield" else Color(1, 0.75, 0.45))
			x += 6.0 * str(n).length() + 1.0

static func _life_step() -> float:
	var n: int = G.run.max_hearts
	for k in ["shield", "rebirth"]:
		n += mini(2, G.run.get(k, 0))
	return minf(10.0, 70.0 / maxf(n, 1.0))

## 左上角这一排画到哪里为止（地图标题从这后面开始排）
static func life_w() -> float:
	var x: float = 4.0 + G.run.max_hearts * _life_step()
	for k in ["shield", "rebirth"]:
		var n: int = G.run.get(k, 0)
		x += n * _life_step() if n <= 2 else 12.0 + 6.0 * str(n).length()
	return x

static func status(parent: Node) -> Status:
	var s := Status.new()
	parent.add_child(s)
	return s

## 顶部状态栏：心与钱
class Status extends Node2D:
	func _process(_dt: float) -> void:
		queue_redraw()
	func _draw() -> void:
		if G.run.is_empty():
			return
		UI.draw_life(self)
		draw_texture(G.tex("coin"), Vector2(G.FIELD_W - 62, 6))
		draw_string(G.font, Vector2(G.FIELD_W - 54, 15), str(G.run.money), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1, 0.9, 0.5))

# ---------------------------------------------------------------- 弹出层
## 弹出层：盖在任何界面上（包括暂停中的战斗），自带半透明底和面板。
## 用 add_button / add_label 往里加东西，y 自动往下排。
class Overlay extends CanvasLayer:
	var panel: Control
	var y := 0.0
	var _h := 356.0
	var must := false          # 必须选一个：返回键关不掉
	var on_back := Callable()  # 返回键关掉之后要做的事（和点按钮一样往下走）
	func _init(title: String, height := 220.0) -> void:
		add_to_group("overlay")
		layer = 20
		process_mode = Node.PROCESS_MODE_ALWAYS
		_h = G.field_h()
		var dim := ColorRect.new()
		dim.color = Color(0.02, 0.01, 0.06, 0.72)
		dim.size = Vector2(G.FIELD_W, _h)
		add_child(dim)
		panel = Control.new()
		panel.position = Vector2(0, roundf((_h - height) / 2.0))
		panel.size = Vector2(G.FIELD_W, height)
		add_child(panel)
		var bg := ColorRect.new()
		bg.color = Color(0.09, 0.07, 0.19, 0.97)
		bg.position = Vector2(4, 0)
		bg.size = Vector2(G.FIELD_W - 8, height)
		panel.add_child(bg)
		for yy in [0.0, height - 1.0]:
			var ln := ColorRect.new()
			ln.color = Color(0.62, 0.55, 0.85)
			ln.position = Vector2(4, yy)
			ln.size = Vector2(G.FIELD_W - 8, 1)
			panel.add_child(ln)
		y = 8.0
		if title != "":
			UI.label(panel, title, y, 12, Color(1, 0.85, 0.55))
			y += 22.0
	## 后打开的弹出层盖在先打开的上面（行囊 → 物品详情）
	func _enter_tree() -> void:
		var top := 19
		for o in get_tree().get_nodes_in_group("overlay"):
			if o != self and not o.is_queued_for_deletion():
				top = maxi(top, o.layer)
		layer = top + 1
	## 弹出层打开时，触摸不再传给下面的界面（地图、对话等用 _unhandled_input 的界面）
	func _unhandled_input(ev: InputEvent) -> void:
		if ev is InputEventScreenTouch or ev is InputEventScreenDrag or ev is InputEventMouseButton:
			get_viewport().set_input_as_handled()
	## 右上角的关闭键
	func add_close() -> void:
		var b := UI.button(panel, "×", 3, close, 20.0, false, {}, G.FIELD_W - 32, 24)
		b.z_index = 5
	func add_label(text: String, color := Color(0.9, 0.9, 1.0)) -> Label:
		var l := UI.label(panel, text, y, 12, color, 12)
		y += l.size.y + 6.0
		return l
	func add_button(text: String, cb: Callable, h := 24.0) -> Button:
		var b := UI.button(panel, text, y, cb, h)
		y += b.size.y + 4.0
		return b
	func close() -> void:
		UI.overlay_closed_ms = Time.get_ticks_msec()
		queue_free()
	## 手机返回键
	func back() -> void:
		if must:
			return
		close()
		if on_back.is_valid():
			on_back.call()
	func _exit_tree() -> void:
		UI.overlay_closed_ms = Time.get_ticks_msec()

## 游戏说明：一页一页翻。done 在看完（或关掉）后调用
## 第一次进入某个界面时的说明框
static func tip_box(parent: Node, title: String, text: String) -> void:
	var ov := Overlay.new(title, text_h(text, G.FIELD_W - 24.0, 12) + 74.0)
	parent.add_child(ov)
	var l := ov.add_label(text)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	ov.add_button("知道了", func(): ov.close())

static func tutorial(parent: Node, page := 0, done := Callable(), only := false) -> void:
	var t: Array = Db.TUTORIAL[page].duplicate()
	if t[0] == "搭配":
		t[1] = "两种攻符一起带，会有额外的效果。会凑成搭配的牌，选牌时有金色小字提示。\n\n" + "\n\n".join(Db.PAIRS.values().map(func(p): return "「%s」%s\n%s" % [p.name, p.need, p.desc]))
	elif t[0] == "成对的宝具":
		t[1] = "来历相关的两件宝具一起带着，会多一份加成。已经带着一件时，另一件更容易出现，选的时候有金色小字提示。\n\n" + "\n\n".join(Twins.LIST.keys().map(func(k): return "「%s」%s + %s\n%s" % [Twins.LIST[k][0], Db.RELICS[Twins.LIST[k][1]].name, Db.RELICS[Twins.LIST[k][2]].name, Twins.desc(k)]))
	elif t[0] == "有本事的小怪":
		t[1] = "普通战斗里，头上带标记、颜色不一样的那几只各有一手。\n\n" + "\n\n".join(MobDex.GROUPS[-1][1].map(func(m): return "「%s」%s" % [m[1], MobDex.MEET[m[0]]]))
	var th := text_h(t[1], G.FIELD_W - 24.0, 12)
	var ex := 74.0 if only or page == Db.TUTORIAL.size() - 1 else 96.0   # 标题和按钮占的高度
	var max_th := G.field_h() - 40.0 - ex   # 弹窗不超过屏幕；放不下就让正文可以上下拖
	var ov := Overlay.new(t[0] if only else "%s（%d / %d）" % [t[0], page + 1, Db.TUTORIAL.size()], minf(th, max_th) + ex)
	parent.add_child(ov)
	if th <= max_th:
		var l := ov.add_label(t[1])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	else:
		var sc := Scroll.new(Vector2(0, ov.y), Vector2(G.FIELD_W, max_th))
		ov.panel.add_child(sc)
		var l2 := UI.label(sc.content, t[1], 0, 12, Color(0.9, 0.9, 1.0), 12)
		l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		sc.content_h = th + 6.0
		ov.y += max_th + 6.0
	var last := only or page == Db.TUTORIAL.size() - 1
	ov.add_button("知道了" if last else "下一页", func():
		ov.close()
		if last:
			if done.is_valid():
				done.call()
		else:
			tutorial(parent, page + 1, done))
	if not last:
		ov.add_button("跳过", func():
			ov.close()
			if done.is_valid():
				done.call(), 20.0)

## 「◀ 数值 ▶」式的调节行
static func stepper(ov: Overlay, label: String, get_v: Callable, set_v: Callable, lo: int, hi: int, fmt := "%s") -> void:
	var row := Control.new()
	row.position = Vector2(0, ov.y)
	row.size = Vector2(G.FIELD_W, 24)
	ov.panel.add_child(row)
	var l := UI.label(row, "", 4, 12, Color(0.92, 0.92, 1.0), 14, 100)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var refresh := func(): l.text = "%s　%s" % [label, fmt % str(get_v.call())]
	refresh.call()
	UI.button(row, "◀", 0, func():
		set_v.call(clampi(get_v.call() - 1, lo, hi)); refresh.call(), 22.0, false, {}, G.FIELD_W - 80, 32)
	UI.button(row, "▶", 0, func():
		set_v.call(clampi(get_v.call() + 1, lo, hi)); refresh.call(), 22.0, false, {}, G.FIELD_W - 44, 32)
	ov.y += 26.0

## 设置界面（标题、暂停菜单共用）
static func open_settings(parent: Node) -> Overlay:
	var notched: bool = G.main.screen_name == "title" and G.main.notch_size() > 0.0   # 有刘海的手机才多这一行，只能在标题画面改
	var ov := Overlay.new("设置", 352.0)
	parent.add_child(ov)
	var st: Dictionary = G.meta.settings
	stepper(ov, "音乐音量", func(): return st.bgm, func(v):
		st.bgm = v; Au.apply_volume(), 0, 10)
	stepper(ov, "音效音量", func(): return st.sfx, func(v):
		st.sfx = v; Au.apply_volume(); Au.sfx("coin"), 0, 10)
	stepper(ov, "手指灵敏度", func(): return int(st.get("touch", 10)), func(v):
		st["touch"] = v, 5, 20)
	stepper(ov, "己方子弹浓淡", func(): return int(st.get("shot", 7)), func(v):
		st["shot"] = v, 2, 10)
	stepper(ov, "战斗背景亮度", func(): return int(st.get("bg", 10)), func(v):
		st["bg"] = v, 3, 10)
	var onoff := func(k): return "开" if st.get(k, true) else "关"
	var hw := (G.FIELD_W - 20.0) / 2.0
	var opts := [
		[func(): return "画面震动：" + onoff.call("shake"), func(): st.shake = not st.shake],
		[func(): return "慢动作：" + onoff.call("slowmo"), func(): st.slowmo = not st.slowmo],
		[func(): return "手机振动：" + onoff.call("vib"), func():
			st["vib"] = not st.get("vib", true)
			G.buzz(40)],
		[func(): return "符卡键：" + ("左边" if st.get("left", false) else "右边"), func(): st["left"] = not st.get("left", false)],
		[func(): return "锁 60 帧：" + ("开" if st.get("eco", false) else "关"), func():
			st["eco"] = not st.get("eco", false)
			G.main.apply_view()],
		[func(): return "显示帧率：" + ("开" if st.get("fps", false) else "关"), func():
			st["fps"] = not st.get("fps", false)
			G.main.apply_view()],
		[func(): return "双指放符：" + ("开" if st.get("tap2", false) else "关"), func():
			st["tap2"] = not st.get("tap2", false)
			if st.tap2:
				G.main.toast("一根手指移动时，另一根点一下屏幕就放符卡")],
		[func(): return "敌弹声音：" + onoff.call("eshot"), func(): st["eshot"] = not st.get("eshot", true)],
		[func(): return "残血心跳：" + onoff.call("beat"), func(): st["beat"] = not st.get("beat", true)]]
	if notched:
		opts.append([func(): return "避开刘海：" + onoff.call("notch"), func():
			st["notch"] = not st.get("notch", true)
			G.save_meta()
			ov.close()
			G.main.apply_notch.call_deferred()])
	for i in opts.size():   # 开关两个一排
		var o: Array = opts[i]
		var bx := []   # lambda 按值捕获局部变量，用数组装按钮以便回调里改文字
		bx.append(UI.button(ov.panel, o[0].call(), ov.y, func():
			o[1].call()
			UI.set_text(bx[0], o[0].call()), 24.0, false, {}, 8.0 + (i % 2) * (hw + 4.0), hw))
		if i % 2 == 1 or i == opts.size() - 1:
			ov.y += 27.0
	UI.button(ov.panel, "导出存档码", ov.y, func(): _export_save(ov), 22.0, false, {}, 8.0, hw)
	UI.button(ov.panel, "导入存档码", ov.y, func(): _import_save(ov), 22.0, false, {}, 12.0 + hw, hw)
	ov.y += 25.0
	ov.add_button("返回", func():
		G.save_meta(); ov.close())
	return ov

static func _export_save(parent: Node) -> void:
	G.save_meta()
	DisplayServer.clipboard_set(G.export_code())
	var ov := Overlay.new("已复制存档码", 150.0)
	parent.add_child(ov)
	ov.add_label("整个存档（图鉴、成就、解锁、当前这一局）已经复制到剪贴板。\n粘贴到备忘录或发给自己的微信保存好；重装游戏或换手机后，用「导入存档码」恢复。")
	ov.add_button("知道了", func(): ov.close())

static func _import_save(parent: Node) -> void:
	var ov := Overlay.new("导入存档码", 170.0)
	parent.add_child(ov)
	var tip := ov.add_label("先把存档码复制到剪贴板，再点下面的按钮。\n注意：会覆盖现在的存档。")
	ov.add_button("从剪贴板粘贴并导入", func():
		var code := DisplayServer.clipboard_get()
		confirm(ov, "确定用这串存档码覆盖现在的存档吗？", func():
			var err: String = G.import_code(code)
			if err == "":
				Au.sfx("phase")
				G.main.apply_view()
				G.main.toast("存档已恢复")
				G.main.goto("title")
			else:
				tip.text = err + "。\n请确认复制了完整的存档码。"
				tip.add_theme_color_override("font_color", Color(1, 0.55, 0.55))))
	ov.add_button("取消", func(): ov.close())

## 二次确认
static func confirm(parent: Node, text: String, yes: Callable) -> void:
	var ov := Overlay.new("", 120.0)
	parent.add_child(ov)
	ov.y = 14.0
	ov.add_label(text)
	ov.add_button("确定", func():
		ov.close(); yes.call())
	ov.add_button("取消", func(): ov.close())

# ---------------------------------------------------------------- 滚动区域
## 自己处理触摸拖动的滚动区域（自带惯性）。内容放进 content；
## 可点击的格子用 add_tap(区域, 回调) 注册：手指几乎没移动才算点击，拖动不会误触。
class Scroll extends Control:
	var content: Control
	var taps := []
	var content_h := 0.0
	var _press := false
	var _moved := 0.0
	var _vel := 0.0
	var _bar: Control  # 右边的细滚动条和底下的小箭头：告诉玩家还能往下拖
	var _bar_y := INF
	var _depth := -1   # 创建时已有几层弹出层；之后再多出来的才算「被挡住」
	func _ready() -> void:
		_depth = get_tree().get_nodes_in_group("overlay").size()
	func _init(pos: Vector2, sz: Vector2) -> void:
		position = pos
		size = sz
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		content = Control.new()
		content.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(content)
		_bar = Control.new()
		_bar.size = sz
		_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_bar.draw.connect(_draw_bar)
		add_child(_bar)
	func _draw_bar() -> void:
		var m := _max_scroll()
		if m < 4.0:
			return
		var h := maxf(12.0, size.y * size.y / content_h)
		var y := -content.position.y / m * (size.y - h)
		_bar.draw_rect(Rect2(size.x - 2, y, 1.5, h), Color(0.75, 0.7, 1.0, 0.55))
		if -content.position.y < m - 4.0:
			var c := Vector2(size.x / 2.0, size.y - 2.0)
			var c0 := Color(0.06, 0.04, 0.14, 0.0)   # 底边一条渐暗，半截字淡下去，箭头不再压在字上
			var c1 := Color(0.06, 0.04, 0.14, 0.95)
			var y0 := size.y - 20.0
			var y1 := size.y - 8.0
			_bar.draw_polygon([Vector2(0, y0), Vector2(size.x - 3, y0), Vector2(size.x - 3, y1), Vector2(0, y1)], [c0, c0, c1, c1])
			_bar.draw_rect(Rect2(0, y1, size.x - 3, 8.0), c1)
			_bar.draw_colored_polygon([c + Vector2(-5, -5), c + Vector2(5, -5), c], Color(1, 0.9, 0.6, 0.9))
	func add_tap(r: Rect2, cb: Callable) -> void:
		taps.append([r, cb])
	func _max_scroll() -> float:
		return maxf(0.0, content_h - size.y)
	func scroll_by(dy: float) -> void:
		content.position.y = clampf(content.position.y + dy, -_max_scroll(), 0.0)
	func _blocked() -> bool:
		return get_tree().get_nodes_in_group("overlay").filter(func(o): return not o.is_queued_for_deletion()).size() > _depth
	func _input(ev: InputEvent) -> void:
		# 弹出层刚关掉的 0.35 秒内不接受点击：防止点「关闭」的那一下穿透到下面又打开别的东西
		if not is_visible_in_tree() or _blocked() or Time.get_ticks_msec() - UI.overlay_closed_ms < 350:
			_press = false
			return
		if ev is InputEventScreenTouch:
			if ev.pressed and get_global_rect().has_point(ev.position):
				_press = true
				_moved = 0.0
				_vel = 0.0
			elif not ev.pressed and _press:
				_press = false
				if _moved < 8.0 and not ev.canceled:   # 系统收走的触摸（下拉通知栏之类）不算点
					_tap(ev.position)
		elif ev is InputEventScreenDrag and _press:
			_moved += ev.relative.length()
			scroll_by(ev.relative.y)
			_vel = ev.relative.y * 60.0
		elif ev is InputEventMouseButton and ev.pressed and get_global_rect().has_point(ev.position):
			if ev.button_index == MOUSE_BUTTON_WHEEL_UP:
				scroll_by(30.0)
			elif ev.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				scroll_by(-30.0)
	func _process(dt: float) -> void:
		if _bar_y != content.position.y + content_h * 10.0:
			_bar_y = content.position.y + content_h * 10.0
			_bar.queue_redraw()
		if not _press and absf(_vel) > 5.0:
			scroll_by(_vel * dt)
			_vel = move_toward(_vel, 0.0, 900.0 * dt)
	func _tap(p: Vector2) -> void:
		var local := p - global_position - content.position
		for t in taps:
			if t[0].has_point(local):
				Au.sfx("click")
				t[1].call()
				return

# ---------------------------------------------------------------- 物品卡面
const ARCH_KEY := {"高速": "burst", "擦弹": "graze", "符卡": "bomb", "爆发": "burst", "使魔": "fam", "低速": "slow"}
const RAR_COL := [Color(0.72, 0.75, 0.9), Color(0.4, 0.7, 1.0), Color(1.0, 0.82, 0.35), Color(1.0, 0.45, 0.5)]

## 一张物品卡：kind = weapon / skill / relic。任意尺寸都能画（行囊里的小卡、详情页的大卡）
class Card extends Control:
	var kind := "relic"
	var id := ""
	func _init(k: String, i: String, sz: Vector2) -> void:
		kind = k
		id = i
		size = sz
		custom_minimum_size = sz
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var bgk := "atk"
		var border := Color(0.8, 0.6, 1.0)
		var d := {}
		if kind == "util":
			d = {"g": id, "rar": 0}
		elif kind == "acard":
			d = ACard.LIST[id]
			bgk = "burst"
			border = UI.RAR_COL[d.rar]
		elif kind != "weapon":
			d = Db.SKILLS[id] if kind == "skill" else Db.RELICS[id]
			bgk = UI.ARCH_KEY.get(d.get("arch", ""), "misc")
			border = UI.RAR_COL[d.rar]
		draw_texture_rect(G.tex("card_" + bgk), Rect2(Vector2.ZERO, size), false)
		draw_rect(Rect2(Vector2.ZERO, size), border, false, maxf(1.0, size.x / 36.0))
		if kind == "weapon":
			var t := G.tex(Db.WEAPON_ICON.get(id, id))
			var k := minf(size.x * 0.62 / t.get_width(), size.y * 0.6 / t.get_height())
			var sz := t.get_size() * k
			draw_texture_rect(t, Rect2((size - sz) / 2.0 - Vector2(0, size.y * 0.06), sz), false)
			var w = G.weapon(id)
			if w != null:
				var n: int = w.lv
				var r := maxf(1.5, size.x / 20.0)
				for i in 3:
					draw_circle(Vector2(size.x / 2.0 + (i - 1) * r * 3.0, size.y - r * 2.5), r, Color(1, 0.9, 0.5) if i < n else Color(0, 0, 0, 0.45))
				var ms: Array = w.get("mods", [])
				for i in ms.size():
					draw_rect(Rect2(2 + i * (r * 2 + 1), 2, r * 2, r * 2), Color(0.5, 0.9, 1.0))
				if w.get("awake", false):
					draw_rect(Rect2(Vector2.ONE, size - Vector2(2, 2)), Color(1, 0.85, 0.3), false, 1.0)
		elif kind == "relic" or kind == "acard":   # 宝具、能力卡：16×16 像素物件，按整数倍放大保持像素整齐
			var t := G.tex("relic_" + id if kind == "relic" else id)
			var k := maxf(1.0, floorf(minf(size.x * 0.9 / 16.0, size.y * 0.7 / 16.0)))
			var sz := Vector2(16, 16) * k
			var o := ((size - sz) / 2.0).round()
			draw_circle(size / 2.0, sz.x * 0.62, Color(0.05, 0.03, 0.1, 0.45))
			draw_texture_rect(t, Rect2(o, sz), false)
		else:
			var fs := int(12 * maxf(1.0, floorf(size.x / 20.0)))
			var gw := G.font.get_string_size(d.g, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			var pos := Vector2((size.x - gw) / 2.0, size.y / 2.0 + fs * 0.36)
			draw_string(G.font, pos + Vector2(1, 1), d.g, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0, 0, 0, 0.6))
			draw_string(G.font, pos, d.g, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
