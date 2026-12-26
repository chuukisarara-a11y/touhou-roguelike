class_name Allies
## 同行者：地图上的「偶遇」里挑一位，陪你打接下来的 BATTLES 场（普通、精英、Boss 都算，弹幕试炼不算）。
## 存在 run.ally = {"id", "n"：还剩几场}；战斗里的表现在 battle/ally.gd。
const BATTLES := 3
const SOLO := 1      # 一个人走：回几心

## tex 贴图、skill 本事的名字、desc 说明、col 弹和文字的颜色、join 答应同行时说的话、start 开战时的话（随机）、bye 分别时的话
const LIST := {
	"cirno": {"name": "琪露诺", "tex": "c_cirno_0", "skill": "冰墙", "desc": "每 7 秒把你身边的敌弹冻碎，碎冰会飞向敌人", "col": Color(0.6, 0.9, 1.0),
		"join": "哼哼，知道该找谁了吧？跟紧最强的我！", "start": ["看我的！", "全部冻起来！", "最强登场！"], "bye": "我要回去睡……不对，回去修行了！"},
	"reisen": {"name": "铃仙", "tex": "c_reisen", "skill": "狂气之瞳", "desc": "每 11 秒让全部敌弹慢下来 1.6 秒", "col": Color(1.0, 0.55, 0.65),
		"join": "送药正好顺路。……请不要一直盯着我的眼睛看。", "start": ["波长，对准了。", "药箱先放一边。", "我来干扰它们。"], "bye": "我还有三家的药要送。请多保重。"},
	"youmu": {"name": "妖梦", "tex": "c_youmu", "skill": "一闪", "desc": "每 4 秒冲到敌人面前斩一刀，沿途的敌弹也会斩断", "col": Color(0.75, 1.0, 0.85),
		"join": "幽幽子大人让我出来买宵夜。……店都关着，我陪您走一段吧。", "start": ["斩。", "请退后一步。", "没有斩不断的东西。……大概。"], "bye": "宵夜还没买到。那么，失礼了。"},
	"aya": {"name": "文", "tex": "c_aya", "skill": "天狗风", "desc": "每 9 秒刮一阵风：伤到全部敌人，把掉落的东西都吹到你身边", "col": Color(1.0, 0.85, 0.5),
		"join": "随行采访！您只管打，标题我来想。", "start": ["请看镜头！", "独家！独家！", "风向不错。"], "bye": "素材够写三版了！多谢款待！"},
	"suika": {"name": "萃香", "tex": "c_suika", "skill": "投石", "desc": "每 6 秒扔一块大石头，砸穿一路上的敌人", "col": Color(1.0, 0.75, 0.45),
		"join": "酒友加一！走走走，边打边喝。", "start": ["干杯！", "接着！", "喝高了才准。"], "bye": "葫芦空了，回去满上。下次你请！"},
	"sanae": {"name": "早苗", "tex": "c_sanae", "skill": "奇迹", "desc": "每场战斗开始时，你没有护身结界的话就给 1 层", "col": Color(0.6, 1.0, 0.7),
		"join": "奇迹就是为这种晚上准备的！我也一起去。", "start": ["奇迹会发生的！", "请交给守矢神社！", "常识先放一边！"], "bye": "神奈子大人在等我吃饭。祝您武运昌隆！"},
	"tewi": {"name": "帝", "tex": "c_tewi", "skill": "幸运", "desc": "打倒的敌人有一半机会多掉 1 钱", "col": Color(1.0, 0.75, 0.85),
		"join": "跟着我走，运气会变好哦。……真的，这次是真的。", "start": ["地上有钱！", "左边。不对，右边。", "今天宜打架。"], "bye": "嘿嘿，那我先走了。……看看钱包还在不在？"},
	"meiling": {"name": "美铃", "tex": "c_meiling", "skill": "护身", "desc": "站在你前面，每 5 秒能替你挡下 4 发敌弹", "col": Color(1.0, 0.8, 0.45),
		"join": "轮休！正想活动活动筋骨。前面交给我。", "start": ["站我后面。", "来吧！", "这点弹，挠痒痒。"], "bye": "该回去看门了。被咲夜小姐发现就糟了……"},
	"marisa": {"name": "魔理沙", "tex": "c_marisa", "skill": "小型魔炮", "desc": "每 8 秒朝正上方轰出一道光柱", "col": Color(1.0, 0.95, 0.5),
		"join": "有好戏看怎么能不叫我？走，一起去！", "start": ["火力全开！", "看好了，这叫魔法！", "弹幕就是火力！"], "bye": "我去图书馆借几本书。你先走，回头见！"},
	"mokou": {"name": "妹红", "tex": "c_mokou", "skill": "引火", "desc": "她的火会追着敌人飞，还会把敌人点燃", "col": Color(1.0, 0.6, 0.35),
		"join": "一个人走夜路？……我送你一段。", "start": ["烧起来了。", "别靠太近，烫。", "反正死不了。"], "bye": "前面的路很直，不会迷路了。走吧。"},
	"patchouli": {"name": "帕秋莉", "tex": "c_patchouli", "skill": "贤者的心得", "desc": "每 10 秒给你的符卡槽充一成五", "col": Color(0.85, 0.7, 1.0),
		"join": "……出来找一本没还的书。走慢一点，我会喘。", "start": ["咳……开始吧。", "这一页，念完了。", "安静点打。"], "bye": "书找到了。在你行李里。……开玩笑的，再见。"},
}
## 某个角色专用的「答应同行」：[同行者][角色]
const JOIN_BY := {
	"cirno": {"marisa": "魔理沙！上次借我的青蛙还没还！……算了，这次先一起走。", "mokou": "火？！离我远一点走！……不过一起去可以。"},
	"reisen": {"mokou": "妹、妹红小姐。……公主没有让我跟着您，是我自己要来的。", "renko": "外面来的人？请不要看我的眼睛，会走不直的。"},
	"youmu": {"reimu": "灵梦小姐也没睡。……正好，请让我见识一下博丽的步法。", "renko": "半个幽灵很奇怪吗？……请不要拿尺子量它。"},
	"aya": {"reimu": "巫女小姐出勤！夜间版的头条有着落了！", "remilia": "红魔馆的大小姐亲自出门！这张一定要大图。"},
	"suika": {"reimu": "灵梦！神社的酒喝完了，我来陪你出门找酒。"},
	"sanae": {"reimu": "灵梦小姐！今晚不谈信仰，只比谁打得多。", "renko": "外面的世界来的？！车站前那家可丽饼店，还开着吗？"},
	"tewi": {"mokou": "哎呀，邻居。今晚坑都填好了，放心走。……大部分。", "marisa": "顺手牵羊的，和卖护身符的，正好凑一对。"},
	"meiling": {"remilia": "大、大小姐！我没有睡觉！……请让我护送您！", "marisa": "今天不拦你，今天是同路。……书还是要还的。"},
	"marisa": {"reimu": "哟，灵梦。异变归你，好东西归我，老规矩！", "remilia": "大小姐出门散步？借书的账先记着，今晚我出力。"},
	"mokou": {"renko": "外面来的？……跟着我的火走，别踩到坑。"},
	"patchouli": {"remilia": "蕾咪，你出门又不带伞。……走吧，我看着你。", "marisa": "小偷。……今晚先休战，咳，走吧。"},
}

static func cur() -> Dictionary:
	return G.run.get("ally", {})

## 这一章能遇到的人：不会是自己，也不会是这一章要打的精英和 Boss
static func pool() -> Array:
	var c: Dictionary = G.chap(G.run.chapter)
	var foes: Array = c.elites + [c.boss, c.get("boss2", "")]
	foes = foes.filter(func(x): return Db.BOSSES.has(x)).map(func(x): return Db.BOSSES[x].tex)
	return LIST.keys().filter(func(id): return id != G.run.char and id != cur().get("id", "") and not foes.has(LIST[id].tex.trim_suffix("_0")))

static func roll(n := 3) -> Array:
	var p := pool()
	var out := []
	while out.size() < n and not p.is_empty():
		out.append(p.pop_at(G.rng.randi_range(0, p.size() - 1)))
	return out

static func join_line(id: String) -> String:
	return JOIN_BY.get(id, {}).get(G.run.char, LIST[id].join)

static func take(id: String) -> void:
	G.run["ally"] = {"id": id, "n": BATTLES}

## 打赢一场：走满了就道别
static func after_battle() -> void:
	var a := cur()
	if a.is_empty() or a.get("rest", false):   # 上一场是她自己人，她没有出手，不算
		a.erase("rest")
		return
	a.n = int(a.n) - 1
	if a.n > 0:
		return
	G.run.erase("ally")
	G.run["ally_bye"] = a.id   # 回到地图时道别
	if G.bot:
		return
	var seen: Dictionary = G.meta.get_or_add("allies", {})
	seen[a.id] = int(seen.get(a.id, 0)) + 1
	G.ach("ally1")
	if seen.size() >= LIST.size():
		G.ach("ally_all")
	G.save_meta()
