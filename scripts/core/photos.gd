class_name Photos
## 文花帖：用射命丸文给对手的符卡拍照。每一页五张，拍成三张就开下一页。
## 每一张 [对手, 弹幕 id, 登报的标题, 出弹快慢（可省略）, 对手和敌弹整个放慢到几成（可省略，最难的几张才有）]；符卡名、弹幕快慢都跟着 BOSSES 里的那一张走。

const PAGES := [
	{"name": "湖边晨报", "ch": 1, "need": 4, "list": [
		["rumia", "rumia3", "湖畔惊现两根光柱，附近居民以为天亮了"],
		["daiyousei", "dai3", "妖精捉迷藏大会，参赛者自己也找不到自己"],
		["letty", "let3", "冬天的妖怪种花？花期只有两秒"],
		["wriggle", "wri3", "虫群龙卷来袭，请关好门窗"],
		["cirno", "cirno2", "独家：完美冻结的完美之处"]]},
	{"name": "人里晚报", "ch": 1, "need": 4, "list": [
		["mystia", "mys3", "烤八目鳗的摊子，为什么总在掉粉"],
		["kogasa", "kog3", "唐伞成功吓到人！本报记者表示并没有"],
		["wakasagi", "wak4", "湖水涨潮，罪魁祸首正在唱歌"],
		["sekibanki", "sek3", "目击证词：“我看到了九个头”"],
		["keine", "kei1", "寺子屋公开课，学生全部迟到"]]},
	{"name": "红魔馆特辑", "ch": 2, "need": 4, "list": [
		["meiling", "mei3", "门卫的七彩一刻（非睡眠时间）"],
		["koakuma", "koa3", "图书馆催书新手段，借书人连夜搬家"],
		["patchouli", "pat3", "魔女室内放水，地下室已成泳池"],
		["sakuya_e", "saku5", "女仆长的钟，一天有几个小时？"],
		["remilia", "rem2", "夜之王接受采访：“拍好看一点”"]]},
	{"name": "妖怪之山内参", "ch": 2, "need": 5, "list": [
		["nitori", "nit3", "河童的黄瓜太大了，运不下山"],
		["hina", "hin3", "流放人偶漂流记，请勿打捞"],
		["komachi", "kom3", "三途河今日有雨，渡船照常停运"],
		["sanae", "san2", "白昼现客星，守矢神社称是奇迹"],
		["suwako", "suw3", "青蛙合唱团彻夜排练，邻居投诉"]]},
	{"name": "彼岸副刊", "ch": 2, "need": 5, "list": [
		["youmu", "you3", "一刀二百由旬，实测十五米"],
		["chen", "chen3", "凤凰？不，是猫", 0.7, 0.76],
		["medicine", "med3", "铃兰田一日游，本报不承担医药费"],
		["yuyuko", "yyk2", "亡灵公主的蝴蝶，一只也没有数清", 0.6, 0.76],
		["satori", "sat4", "“你在想头版标题。”——她猜对了"]]},
	{"name": "永夜竹林号外", "ch": 3, "need": 5, "list": [
		["tewi", "tewi3", "祖传蒲穗疗法，治好了一只兔子"],
		["reisen", "rei3", "近视患者请勿观看本版照片"],
		["kagerou", "kag3", "狼女远吠扰民，本人称毛发问题"],
		["seiran", "sei3", "团子摊老板的副业曝光"],
		["kaguya", "kagu1", "难题悬赏：请拍清楚这只会发光的碗"]]},
	{"name": "缝隙增刊", "ch": 4, "need": 5, "list": [
		["ran", "ran3", "九尾狐的计算题，答案是全都要炸", 0.8],
		["suika", "sui3", "地面温度异常，附近有酒气"],
		["koishi", "koi3", "照片里明明有人，记者却毫无印象"],
		["iku", "iku3", "天气预报：雷，雷，雷，雷", 0.82, 0.84],
		["yukari", "yuk2", "缝隙里的眼睛，也在拍我们", 0.6]]},
	{"name": "记者的私房照", "ch": 4, "need": 5, "list": [
		["flandre", "fla4", "地下室的星星，每一颗都会碎", 0.8],
		["yuuka", "yuu3", "近距离拍摄向日葵的惨痛教训"],
		["eirin", "eir2", "登月火箭发射成功，记者差点一起上去", 0.65],
		["okina", "okn3", "背后的门开了，相机里多了一张自己"],
		["mokou_ex", "mok2", "不死鸟的正面照，底片已经烤焦", 0.55, 0.8]]},
	{"name": "路上采访", "ch": 2, "need": 5, "list": [
		["lily", "lily1", "本报提前宣布春天到来，气象台拒绝评论"],
		["kyouko", "kyo1", "记者提问之后，收到三遍同样的提问"],
		["parsee", "par1", "桥姬专访：她嫉妒本报的销量（独家）"],
		["kokoro", "kok2", "一人分饰四角，观众不知道该哭该笑"],
		["tenshi", "ten2", "天界直射强光，本报镜头当场报销"]]},
	{"name": "合订本・上", "ch": 1, "need": 5, "list": [
		["cirno", "cirno5", "每一片雪花都不一样？本报数了十片"],
		["alice", "alice5", "人偶绕场三周，操偶师手指抽筋"],
		["narumi", "nar5", "地藏的脚印有多大？记者亲身丈量"],
		["yuuka", "yuu5", "葵花籽共计六十四颗，已核对两遍"],
		["yoshika", "yos5", "猫抓？僵尸抓！鉴定结果出炉"]]},
	{"name": "合订本・下", "ch": 3, "need": 5, "list": [
		["flandre", "fla5", "恋之迷宫攻略：跟着出口跑就对了"],
		["yuyuko", "yyk5", "不开的樱花开了，冥界连夜设摊"],
		["kaguya", "kagu5", "寻找燕子的贝壳，悬赏金额面议", 0.75],
		["yukari", "yuk5", "妖怪贤者神隐，三秒后被本报找到", 0.7],
		["okina", "okn5", "请注意身后，以及左边，以及右边", 0.75]]},
	{"name": "月面特派", "ch": 3, "way": "moon", "need": 5, "list": [
		["doremy", "dor2", "捕梦网捕到记者一名，梦里还在赶稿"],
		["ringo", "rin3", "月亮上看不见月亮，兔子决定自己做一个"],
		["clownpiece", "clo1", "地狱观测到月食，观众全员精神亢奋", 0.8],
		["sagume", "sag3", "被采访人全程沉默，本报理解为默认", 0.82, 0.85],
		["junko", "jun2", "百合花展今晚开幕，请勿触碰展品", 0.75]]},
	{"name": "地狱特派", "ch": 3, "bg": "hell", "need": 5, "list": [
		["clownpiece_ex", "cex1", "星条旗落成典礼，记者误入条纹之间", 0.8],
		["hecatia_ex", "hec1", "黄昏持续了一整晚，下班时间无法确定", 0.55],
		["hecatia_ex", "hec3", "请勿对着镜子使用闪光灯（血的教训）", 0.7],
		["hecatia_ex", "hec4", "地狱的空气质量：不理想", 0.8],
		["hecatia_ex", "hec7", "三位受访者同时发言，录音完全没法听", 0.62]]},
	{"name": "地底特派", "ch": 2, "way": "under", "need": 5, "list": [
		["kisume", "kis1", "桶从天降，记者的相机盖因此报废"],
		["kutaka", "kut2", "受访者看了记者一眼，又看了一眼", 0.9],
		["orin", "ori1", "追拍一只猫需要几卷胶卷？答案是七卷"],
		["yuugi", "yug3", "三步必杀，本报记者站在第四步的位置", 0.8, 0.88],
		["utsuho", "uts3", "地底日出独家照片，请勿直视本页", 0.8]]},
	{"name": "寺庙特派", "ch": 1, "way": "temple", "need": 5, "list": [
		["nazrin", "naz3", "寻物启事：谁在月亮上挂了三只灵摆"],
		["ichirin", "ich1", "云山先生亲切地挥了挥手，记者飞出两里"],
		["murasa", "mur3", "幽灵船今日三班，均不靠岸"],
		["shou", "sho1", "宝塔开光仪式，请自备墨镜"],
		["byakuren", "bya2", "魔法之蝶展翅，翼展超出本报版面"]]},
	{"name": "背面特派", "ch": 4, "way": "back", "need": 5, "list": [
		["eternity", "ete1", "夏天的神明？受访蝴蝶表示「大概是」"],
		["nemuno", "nem2", "山姥教你磨刀，第一步：请后退"],
		["aunn", "aun3", "狛犬一呼一吸，本报摄影师来回三趟", 0.82, 0.87],
		["maisatono", "mst3", "天狗的脸哪有这么红，本报严正抗议", 0.82, 0.76],
		["okina_b", "okb4", "后台独家：四个季节里最冷的那一扇"]]},
	{"name": "夜空特派", "ch": 3, "bg": "heian", "need": 5, "list": [
		["mamizou_ex", "mam2", "兔子与青蛙赛跑，裁判是一只狸猫"],
		["nue_ex", "nue1", "京城今晚多云转怪叫，请关好门窗"],
		["nue_ex", "nue3", "天上爬过三条蛇，目击者说是三条绳子", 0.8, 0.58],
		["nue_ex", "nue5", "头是猴子，尾巴是蛇，中间是本报的镜头", 0.85, 0.9],
		["nue_ex", "nue10", "千年前射下来的那支箭，今晚又射了一次", 0.8]]},
	{"name": "姐妹特派", "ch": 2, "need": 5, "list": [
		["sange", "sge2", "花在半空里开了，本报怀疑有人看不见"],
		["sange", "sge4", "三只妖精转圈，记者跟着转，吐了"],
		["tsukumo", "ttk3", "琴弦与琴弦合奏，路人纷纷投币"],
		["prismriver", "pri3", "灵车巡演一票难求，活人请走侧门", 0.78, 0.78],
		["yorigami", "yrg3", "记者钱包失窃，嫌疑人就在照片正中央"]]},
	{"name": "仙界特派", "ch": 3, "bg": "senkai", "need": 5, "list": [
		["futo_ex", "ftj1", "陶器市场大甩卖，送货方式为空投"],
		["futo_ex", "ftj3", "佛寺失火疑云：现场目击一名笑容满面的道士", 0.75, 0.62],
		["miko_ex", "mik2", "独家：太阳在室内升起，原因正在调查"],
		["miko_ex", "mik4", "一千四百年前的天文仪器，至今走时准确"],
		["miko_ex", "mik8", "神灵集体夜游，本报记者许愿涨薪未果"]]},
	{"name": "路人特派", "ch": 2, "need": 5, "list": [
		["seija", "sja1", "本页照片拿反了？没有。真的没有"],
		["shinmyo", "shm2", "受访者身高一寸，照片已放大二十倍"],
		["mike", "mke2", "三花猫砸出小判数枚，记者捡到即归还"],
		["saki", "sky1", "追拍劲牙组组长，相机跑丢了镜头盖"],
		["megumu", "mgm1", "上司亲自出镜，背后的火光不是修图"]]},
	{"name": "灵长园特派", "ch": 3, "bg": "primate", "need": 5, "list": [
		["mayumi_ex", "mym1", "阅兵式直击：士兵站得笔直，因为是陶的"],
		["mayumi_ex", "mym4", "队伍长得看不到头，合影分四十张拍", 0.55, 0.62],
		["keiki_ex", "hny4", "方块裂成四块，再裂成四块，记者数丢了", 0.6, 0.7],
		["keiki_ex", "hny7", "空中赛马开跑，记者押了第三匹"],
		["keiki_ex", "hny8", "鬼脸忽然张嘴，记者拍到了它的喉咙", 0.85]]},
	{"name": "畜生特派", "ch": 3, "way": "beast", "need": 5, "list": [
		["eika", "eka2", "圣诞树提前上市，本报确认是石头做的", 0.55, 0.5],
		["urumi", "uru3", "牛奶促销活动现场，记者被热情包围"],
		["saki_b", "skb2", "马一叫就打雷，气象台表示没有收到通知"],
		["yachie", "yac1", "龟甲花纹墙纸大流行，记者在里面迷了路"],
		["saki_b", "skb1", "天马起跑的瞬间，连拍四十张只拍到脚印"]]},
	{"name": "矿山特派", "ch": 2, "way": "cave", "need": 5, "list": [
		["misumaru", "msm1", "玉匠甩出七颗样品，记者接住了零颗"],
		["momoyo", "mmy1", "独家：大虫吃小虫，小虫又长成大虫"],
		["sannyo", "sny3", "低头的花忽然抬头，记者也跟着抬头"],
		["megumu_b", "mgb1", "本报上司的风，今日为七色"],
		["megumu_b", "mgb2", "山火？不，是上司心情好"]]},
	{"name": "本山特派", "ch": 1, "way": "yama", "need": 5, "list": [
		["momiji_b", "inu2", "满山的叶子忽然掉头，记者被埋在里面"],
		["hatate", "hat3", "偷拍正在偷拍的人，这才是记者", 0.75, 0.75],
		["kasen", "kas1", "山顶惊现巨龙！华扇：是我家养的"],
		["kanako", "kan5", "泉水自己开成一朵花，参拜人数暴增"],
		["kanako", "kan1", "御柱从天而降，请勿在下面停车"]]},
	{"name": "倒城特派", "ch": 4, "way": "castle", "need": 5, "list": [
		["kokoro_b", "kkb3", "大车轮上街，车主表示没有表情"],
		["tsukumo_b", "tkb3", "姐妹合奏，星星听得掉了下来"],
		["tenshi_b", "tnb3", "要石坠落现场，记者站位略有失误"],
		["shinmyo_b", "smb6", "小人军团夜间操练，步伐整齐得吓人"],
		["seija_b", "sjb4", "金字塔倒过来盖，工头是天邪鬼"]]},
	{"name": "虚构都市特派", "ch": 3, "bg": "mirage", "need": 5, "list": [
		["yuiman_ex", "yui1", "天上跑鹿，地上有人拉弓，记者趴下了"],
		["beiko_ex", "bko1", "三角形里的眼睛，拍它的时候它也在拍你"],
		["beiko_ex", "bko4", "白弹集体变绿，目击者称「早就知道了」"],
		["beiko_ex", "bko10", "恐怖大王如期从天而降，只迟到了几十年"],
		["beiko_ex", "bko9", "巧克力河实拍，记者的手帐黏住了"]]}
]

## 这两张弹幕 v0.103 改过编号（以前和别的 Boss 撞了）；存档里的照片还是用老编号
const OLD_KEY := {"eka2": "eik2", "yui1": "yma1"}

static func key(p: int, i: int) -> String:
	var k: String = PAGES[p].list[i][1]
	return OLD_KEY.get(k, k)

static func phase(p: int, i: int) -> Dictionary:
	for ph in Db.BOSSES[PAGES[p].list[i][0]].phases:
		if ph.pat == PAGES[p].list[i][1]:
			return ph
	return {}

static func who(p: int, i: int) -> String:
	return Db.BOSSES[PAGES[p].list[i][0]].name

## 最好成绩：{"s": 分数, "g": 拍成且没被弹}；没拍成过是空的
static func best(k: String) -> Dictionary:
	return G.meta.get("photos", {}).get(k, {})

static func done(p: int) -> int:
	return range(PAGES[p].list.size()).filter(func(i): return not best(key(p, i)).is_empty()).size()

static func open(p: int) -> bool:
	return p == 0 or G.dev_god or done(p - 1) >= 3

static func total() -> int:
	var n := 0
	for p in PAGES.size():
		n += done(p)
	return n

static func path(k: String) -> String:
	return "user://photos/%s.png" % k

## 拍成了：记分，新纪录就把这次最好的一张照片留下来。返回是不是新纪录
static func note(k: String, score: int, clean: bool, img: Image) -> bool:
	if G.bot:
		return false
	var all: Dictionary = G.meta.get_or_add("photos", {})
	var b: Dictionary = all.get(k, {})
	var fresh: bool = score > b.get("s", 0)
	all[k] = {"s": maxi(score, b.get("s", 0)), "g": clean or b.get("g", false)}
	if (fresh or not FileAccess.file_exists(path(k))) and img != null:
		DirAccess.make_dir_recursive_absolute("user://photos")
		img.save_png(path(k))
	G.ach("photo1")
	if total() >= 20:
		G.ach("photo20")
	var n := 0
	for p in PAGES.size():
		n += PAGES[p].list.size()
	if total() >= n:
		G.ach("photo_all")
	G.save_meta()
	return fresh
