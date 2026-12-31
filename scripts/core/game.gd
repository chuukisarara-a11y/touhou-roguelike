extends Node
## 全局单例：常量、输入映射、本局状态（run）与通用规则。

const FIELD_W := 200.0
const MAX_WEAPONS := 4
const TEX_SCALE := 2
const VER := "v0.121"
# 难度系数（v0.4：整体压力约 +50%）
const DIFF_SPEED := 1.25    # 敌弹速度
const DIFF_RATE := 1.3      # 敌人射击频率
const DIFF_HP := 1.2        # 杂鱼血量
const DIFF_BOSS_HP := 1.25  # 精英/Boss 血量
const BOSS_HP_CH := [1.45, 1.95, 2.35, 2.4]   # 章末 Boss 血量再乘（第 1～4 章）
const HP_FIX := {"yoshika": 1.15, "sumireko": 1.12, "patchouli_b": 1.1, "sanae": 1.18, "satori": 1.12, "suwako": 1.18,
	"hina": 1.2, "nitori": 1.25, "medicine": 1.2, "ringo": 1.25, "yorihime": 1.22, "sakuya_e": 1.12, "orin": 1.25, "kisume": 1.1, "kutaka": 1.1, "yuugi": 1.1}   # 比同章的人明显短的，再乘
const ELITE_HP := [1.65, 1.95, 2.4, 2.3]   # 精英血量再乘（第 1～4 章）
const EASE_CH := {"elite": [0.74, 0.83, 1.46, 2.15], "boss": [0.73, 0.85, 1.4, 2.15], "mob": [0.87, 0.89, 1.38, 1.9]}   # 出弹快慢按章再乘，让难度一章一章往上走
const EASE_NIGHT := {"elite": 1.84, "boss": 1.82, "mob": 1.62}   # 「长夜」的起点（v0.110 终章加密以后，长夜不跟着变）

var touch_mode := false  # 手机/平板为 true（决定是否启用松手慢动作）
var place_on := false     # 「看月知位」生效中
var beat_on := false      # 付丧神的节拍：这两秒射速翻倍
var push_k := 0.0         # 寸步不让：离上方多近（0～1）
var clean_t := 0.0        # 行云流水：多少秒没被弹
var chain_n := 0          # 渐入佳境：这场放过几次符卡
var me_pos := Vector2.ZERO   # 自机在哪（山姥的菜刀用）
var plate_t := 0.0        # 一叠平瓮：还有几秒
var knob_t := 0.0         # 后户的门把手：还有几秒
var dense := 0            # 凤蝶的发夹：屏幕上的敌弹每 20 颗算一层
var own_k := 0.0          # 莲子「趁教授没来」的伤害加成（own.gd 每帧写）
var youmu_k := 0.0        # 妖梦「其实怕黑」的伤害加成（youmu_fx.gd 每帧写）
var way_k := 0.0          # 岔路秘符的伤害加成（way_fx.gd 每帧写）
var way_graze := 1.0      # 同上：擦弹充能的倍数
var ground := 0.0         # 地利给的伤害加成（battle/ground.gd 每帧更新）
var turf_on := false      # 站在同行者合欢的地盘里（战斗里每帧更新）
var torch_on := false     # 同行者皮丝举着火把（战斗里每帧更新）
var moon_on := false      # 「满月之夜」生效中（战斗里每帧更新）
var bot := false         # 自动测试模式
var practice := {}       # 符卡练习：{"boss", "phase", "char"}；非空时不存档、不记成就
var bot_pat := {}        # 测试统计：每张符卡 [秒数, 被弹]
var bot_mortal := false  # --mortal：自动测试时机器人会真的扣血、会死
var main
var run := {}
var rng := RandomNumberGenerator.new()
var font: Font
var font10: Font   # 小一号的像素字体（文字放不下时用）
var _tex := {}

# ---------- 常驻数据（设置、立绘解锁、开发者模式）与局内存档 ----------
const META_PATH := "user://meta.dat"
const RUN_PATH := "user://run.dat"
const DEV_PASS := "gensokyo"   # 开发者模式口令（标题画面点月亮输入）
var meta := {"settings": {"bgm": 8, "sfx": 8, "shake": true, "slowmo": true}, "seen": {"reimu": true}, "chars": {"reimu": true}, "dev_char": "reimu", "asc": {}, "ach": {}, "codex": {}, "spells": {}, "kills": 0, "caps": 0, "tut": false, "tips": {}, "dev": false, "runs": 0, "wins": 0}
var dev_god := false     # 开发者：无敌
var combo := 0           # 当前擦弹连击（战斗里实时更新，供伤害计算用）
var focus_on := false    # 专注状态（缓慢移动或静止）
var nd_full := false     # 封魔针系：集中满 5 层
var eng_haste := 0.0     # 刻印「余威」剩余秒数
var after_t := 0.0       # 「残心」剩余秒数
var battle_t := 0.0      # 本场战斗已进行的秒数
var rice := false         # 能力卡「大天狗的麦饭」：这一场伤害 +30%
var centi := 0.0          # 能力卡「暴食的蜈蚣」：现在涨到多少
var card_t := 0.0        # 秘符「卡组连击」还剩几秒
var mush := -1           # 「魔法蘑菇」本场的增益：0 伤害 1 移速 2 符卡
var spirit_lv := 0       # 本场战斗的灵压等级（吸收灵点提升，战斗结束清零）
var resume := {}         # 读档后要回到的界面 {"screen", "arg"}

func _ready() -> void:
	_add_keys("move_left", [KEY_LEFT, KEY_A])
	_add_keys("move_right", [KEY_RIGHT, KEY_D])
	_add_keys("move_up", [KEY_UP, KEY_W])
	_add_keys("move_down", [KEY_DOWN, KEY_S])
	_add_keys("slow", [KEY_SHIFT])
	_add_keys("bomb", [KEY_X, KEY_SPACE])
	touch_mode = OS.has_feature("mobile")
	bot = OS.get_cmdline_user_args().has("--autotest")
	font = load("res://assets/fonts/fusion12.ttf")
	font10 = load("res://assets/fonts/fusion10.ttf")
	font10.fallbacks = [font]   # 小字体缺的字（霁、枭、贽、辔）用大一号的补，不靠手机自带的字体
	rng.randomize()
	load_meta()

func _add_keys(action: String, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)

func field_h() -> float:
	return get_viewport().get_visible_rect().size.y - notch

## 刘海、挖孔占掉的高度（逻辑像素，没有就是 0）。整个画面往下挪这么多，见 main.gd 的 apply_notch
var lite := 0             # 手机跑不动时自动减特效：0 全开、1 关掉飘着的东西和一半火花、2 连子弹的柔光也关。只管这一次运行
var notch := 0.0

## 贴图按 2 倍像素密度绘制：加载后把显示尺寸设为一半，逻辑坐标不变。
## raw=true 时不改尺寸（图集按真实像素取区域时用）。
func tex(n: String, raw := false) -> Texture2D:
	var key := n + ("#raw" if raw else "")
	if not _tex.has(key):
		var src: Texture2D = load("res://assets/sprites/%s.png" % n)
		if raw:
			_tex[key] = src
		else:
			var it := ImageTexture.create_from_image(src.get_image())
			var sc := 4 if n.begins_with("c_") else TEX_SCALE   # c_ 开头的角色贴图是 4 倍密度
			it.set_size_override(Vector2i(src.get_width() / sc, src.get_height() / sc))
			_tex[key] = it
	return _tex[key]

func load_meta() -> void:
	if not FileAccess.file_exists(META_PATH):
		return
	var f := FileAccess.open(META_PATH, FileAccess.READ)
	if f == null:
		return
	var d = f.get_var()
	f.close()
	if d is Dictionary:
		DirAccess.copy_absolute(META_PATH, META_PATH + ".bak")   # 读得出来就留一份备份
	elif FileAccess.file_exists(META_PATH + ".bak"):   # 存档写到一半被系统杀掉：用备份
		d = FileAccess.open(META_PATH + ".bak", FileAccess.READ).get_var()
	if d is Dictionary:
		for k in d:
			if meta.has(k) and meta[k] is Dictionary and d[k] is Dictionary:
				meta[k].merge(d[k], true)
			else:
				meta[k] = d[k]
		if d.get("tut", false) and not d.has("tips"):   # 早就看过完整说明的老玩家，不再提示
			meta.tips["all"] = true
		_rename_spells()
	if meta.wins > 0:   # 已经通关过的旧存档，直接解锁蕾米莉亚
		meta.chars["remilia"] = true
	if cleared_n() >= 2:   # 两个角色通关过：解锁妹红
		meta.chars["mokou"] = true
	if meta.ach.has("true_end"):   # 到过真结局：解锁莲子
		meta.chars["renko"] = true
	if youmu_ok():
		meta.chars["youmu"] = true
	if sakuya_ok():
		meta.chars["sakuya"] = true
	if sanae_ok():
		meta.chars["sanae"] = true

## 符卡改过译名：旧名字下的记录并到新名字
func _rename_spells() -> void:
	var ws: Dictionary = meta.get("ways", {})   # v0.120 以前：没有岔路可选的章会把上一章的路记进来（"4moon"），并回原路
	for k in ws.keys():
		var c := int(k.left(1))
		if k.length() > 1 and not Db.WAYS.get(c, {}).has(k.substr(1)):
			ws[str(c)] = int(ws.get(str(c), 0)) + int(ws[k])
			ws.erase(k)
	for old in Db.SPELL_OLD:
		if not meta.spells.has(old):
			continue
		var key: String = old.get_slice(":", 0) + ":" + Db.SPELL_OLD[old]
		var rec: Dictionary = meta.spells.get(key, {})
		for f in meta.spells[old]:
			rec[f] = rec.get(f, 0) + meta.spells[old][f]
		meta.spells[key] = rec
		meta.spells.erase(old)

func save_meta() -> void:
	_write(META_PATH, meta)

## 先写到临时文件再改名：中途断电、被系统杀掉也不会留下半个存档
func _write(path: String, v) -> void:
	var f := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if f == null:
		return
	f.store_var(v)
	var ok := f.get_error() == OK
	f.close()
	if ok:
		DirAccess.rename_absolute(path + ".tmp", path)

func see(id: String) -> void:
	if not meta.seen.get(id, false) and not practice.has("check"):   # 手机体检里露脸的不算见过
		meta.seen[id] = true
		save_meta()

func has_save() -> bool:
	return FileAccess.file_exists(RUN_PATH)

## 进入每个界面时自动存档：保存「进入这个界面之前」的状态与界面名。
## 中途退出后读档，会从这个界面的开头重来（战斗从头打，商店重新进货）。
func save_run(screen: String, arg: Dictionary) -> void:
	if run.is_empty() or bot or not practice.is_empty():
		return
	_write(RUN_PATH, {"run": run, "screen": screen, "arg": arg, "ver": 1})

func load_run() -> bool:
	if not has_save():
		return false
	var f := FileAccess.open(RUN_PATH, FileAccess.READ)
	if f == null:
		return false
	var d = f.get_var()
	if not (d is Dictionary) or not d.has("run"):
		return false
	run = d.run
	# 旧存档补上新版本才有的字段
	for k in [["sh", [false, false, false]], ["grazes_ch", 0], ["seen_ev", []], ["shards", 0], ["skills", []], ["max_skills", 6], ["char", "reimu"], ["asc", 0]]:
		if not run.has(k[0]):
			run[k[0]] = k[1]
	for r in run.relics.duplicate():   # 旧版本里算宝具、现在是秘符的，挪过去
		if Db.SKILLS.has(r):
			run.relics.erase(r)
			run.skills.append(r)
	run.skills = run.skills.filter(func(x): return Db.SKILLS.has(x))   # 删掉已经移除的秘符（如护卫式神）
	run.relics = run.relics.filter(func(x): return Db.RELICS.has(x))
	run.weapons = run.weapons.filter(func(w): return Db.WEAPONS.has(w.id))
	resume = {"screen": d.get("screen", "map"), "arg": d.get("arg", {})}
	return true

# ---------- 存档码：把存档变成一串文字，方便备份到备忘录 / 微信，或换手机、换电脑 ----------
const CODE_HEAD := "THYK1:"

func export_code() -> String:
	var m := meta.duplicate()
	m.erase("log")   # 战斗记录不放进存档码，免得太长
	var d := {"v": 1, "meta": m}
	if has_save():
		var f := FileAccess.open(RUN_PATH, FileAccess.READ)
		if f != null:
			d["run"] = f.get_var()
	var raw := var_to_bytes(d)
	return CODE_HEAD + str(raw.size()) + ":" + Marshalls.raw_to_base64(raw.compress(FileAccess.COMPRESSION_GZIP))

## 读存档码：成功返回 ""，失败返回原因
func import_code(code: String) -> String:
	code = code.strip_edges().replace("\n", "").replace("\r", "").replace(" ", "")
	var i := code.find(CODE_HEAD)
	if i < 0:
		return "这不是存档码"
	code = code.substr(i + CODE_HEAD.length())
	var parts := code.split(":", true, 1)
	if parts.size() < 2 or not parts[0].is_valid_int():
		return "存档码不完整"
	var n := int(parts[0])
	var z := Marshalls.base64_to_raw(parts[1])
	if z.is_empty() or n <= 0 or n > 8000000:
		return "存档码不完整"
	var raw := z.decompress(n, FileAccess.COMPRESSION_GZIP)
	if raw.size() != n:
		return "存档码不完整（可能没复制全）"
	var d = bytes_to_var(raw)
	if not (d is Dictionary) or not d.has("meta") or not (d.meta is Dictionary):
		return "存档码已损坏"
	for k in d.meta:
		if k == "settings" and d.meta[k] is Dictionary:   # 旧存档码里可能没有新加的设置项
			meta.settings.merge(d.meta[k], true)
		else:
			meta[k] = d.meta[k]
	_rename_spells()
	save_meta()
	clear_run()
	if d.has("run") and d.run is Dictionary:
		_write(RUN_PATH, d.run)
	return ""

## 手机振动（设置里可关）
func buzz(ms: int) -> void:
	if meta.settings.get("vib", true) and not bot:
		Input.vibrate_handheld(ms)

func clear_run() -> void:
	if has_save():
		DirAccess.remove_absolute(RUN_PATH)

# ---------- 本局状态 ----------

## 开发者菜单里的试玩调参：spd 敌弹速度、hp 敌人体力（1.0 = 正常）
func tune(k: String) -> float:
	return meta.get("dev_" + k, 10) / 10.0 if meta.dev and not bot else 1.0

## 开发者菜单的「系统开关」（v0.103）：觉得花样太多时，关掉几样比比看。测试：--off=raid,ground
## 编号: [名字, 说明]。关掉以后不再出现，已经拿到手的不收走
const SYSTEMS := {
	"raid": ["小插曲", "普通战斗里顺手做的小事"], "ground": ["地利", "每个地方自己的机关"], "wx": ["天气", "约四成普通战斗带天气"], "aura": ["妖气", "精英身上的附加本事"],
	"mids": ["路过的人", "普通战斗中途闯进来的"], "acard": ["能力卡", "一次性的小卡片"], "duo": ["助阵", "章末 Boss 叫来熟人"], "engr": ["刻印", "打赢 Boss 后在符卡上添一笔"],
	"quest": ["委托", "左上角的卷轴"], "feats": ["战评", "打完给的称号和零钱"], "ally": ["偶遇", "同行者"], "fair": ["夜市", "三个摊子的小游戏"], "host": ["神社的主人", "神社的第三个选择"], "keeper": ["换人看店", "关掉就永远是香霖堂"],
}
## 第一次玩的人，这些花样从第几局开始出现（v0.104）。通关过、开发者模式、机器人和带参数的测试都不受影响
const LATER := {"wx": 2, "feats": 2, "fair": 2, "acard": 2, "ground": 3, "quest": 3, "engr": 3, "keeper": 3, "raid": 4, "mids": 4}
## 开放时说的一句话
const LATER_TIP := {
	"wx": "天气：地图上带小图标的战斗，会刮风、下雨、起雾。", "feats": "战评：打得漂亮，会得到称号和零钱。", "fair": "夜市：灯笼标记的房间，玩一次小游戏赢奖品。", "acard": "能力卡：只能用一次的小卡片，战斗里点一下小图标就用掉。",
	"ground": "地利：每个地方都有自己的机关，只帮忙，不伤人。", "quest": "委托：地图左上角的卷轴，顺手做完有谢礼。", "engr": "刻印：打赢章末 Boss 后，在符卡上添一笔。", "keeper": "换人看店：不一定每次都是香霖堂。",
	"raid": "小插曲：有些战斗里，会有一件顺手能做的小事。", "mids": "路过的人：打到一半，可能有人闯进来。",
}
## 哪张秘符、哪件宝具靠哪样花样才有用：那样没开放时就不出现
const NEED_SYS := {"cardbook": "acard", "cardtag": "acard", "c_again": "acard", "c_combo": "acard", "compass": "ground", "g_use": "ground", "g_more": "ground"}
var fresh_rules := false   # 测试用：带着参数也按第一次玩来算
func later(k: String) -> bool:
	return (fresh_rules or OS.get_cmdline_user_args().is_empty()) and not bot and not meta.dev and int(meta.wins) == 0 and int(meta.runs) < LATER.get(k, 0)

## 花样没开放的头三局，少了能力卡、战评、刻印这些帮手，会比平时难一截，所以每进新的一章照应一下（--novice：机器人也算）
func novice() -> bool:
	return later("raid") or OS.get_cmdline_user_args().has("--novice")

var _off_arg = null
func off(k: String) -> bool:
	if _off_arg == null:
		_off_arg = []
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--off="):
				_off_arg = Array(a.trim_prefix("--off=").split(","))
	return later(k) or _off_arg.has(k) or (meta.dev and not bot and meta.get("sys_off", []).has(k))

func new_run(ch := "reimu", asc_lv := 0, kit := 0) -> void:
	_dm_f = -1
	var cd: Dictionary = Db.CHARS[ch]
	var st: String = (cd.kit3 if kit == 2 else cd.kit if kit == 1 else cd).start
	var hp: int = cd.hearts - (1 if asc_lv >= 6 else 0) + (2 if asc_lv < 0 else 0)
	run = {
		"char": ch, "kit": kit, "asc": asc_lv, "hearts": hp, "max_hearts": hp, "money": 0, "bomb": 0.0 if asc_lv >= 10 else 1.0,
		"weapons": [{"id": st, "lv": 2 if kit == 2 or st in ["knife_phantom", "pillar", "bat", "star"] else 1, "cd": 0.0}], "relics": [],   # 第三套装备（和咲夜、早苗、蕾米莉亚、魔理沙第二套）的攻符单带着偏弱，从 Lv2 开始
		"chapter": 1, "floor": 0, "pos": -1, "map": [],
		"kills": 0, "battles": 0, "revived": false, "tea_kills": 0, "onigiri": 0,
		"chapter_first": true,
		"max_weapons": 4, "dolls": 0, "shield": 1 if ch == "renko" else 0,   # 莲子：每章开始时梅莉给 1 层护身结界
		"power": 0, "shards": 0, "sh": [false, false, false],
		"rebirth": 2 if ch == "mokou" else 0, "reborn": 0,
		"grazes_ch": 0, "seen_ev": [], "skills": [], "max_skills": 6,
	}
	run.map = MapGen.generate(1)
	Aura.roll()
	Raid.roll()
	roll_alt()
	Quest.roll()
	codex(st)

# ---------- 符卡连战 ----------
## 从各条路线上抽 7 个对手，按章节由弱到强；打赢之后抽奖励、逛商店，再打下一个
func new_rush(ch: String, kit: int) -> void:
	new_run(ch, 0, kit)
	run.weapons[0].lv = 2
	run.money = 60
	var lst := []
	var used := []
	for want in [[1, 2, "boss"], [2, 2, "boss"], [3, 1, "boss"], [4, 1, "elite"], [4, 1, "boss"]]:
		var pool := rush_pool(want[0], want[2]).filter(func(x): return Db.BOSSES[x.id].tex != "c_" + ch)   # 不会遇到自己
		for i in want[1]:
			var left: Array = pool.filter(func(x): return not used.has(Db.BOSSES[x.id].tex))
			var x: Dictionary = left[rng.randi_range(0, left.size() - 1)]
			used.append(Db.BOSSES[x.id].tex)   # 咲夜这样在两条路线上都有的，只出现一次
			lst.append(x)
	run["rush"] = {"list": lst, "i": 0, "todo": ["reward", "reward", "reward", "rush"]}

## Extra 关：固定的三场，用连战的流程。开局多抽几次，直接带着像样的构筑进场。key：extra 或 extra2（地狱）
func new_extra(ch: String, kit: int, key := "extra") -> void:
	new_run(ch, 0, kit)
	run.weapons[0].lv = 2
	run.money = 150
	var lst: Array = {"extra": Db.EXTRA, "extra2": Db.EXTRA2, "extra3": Db.EXTRA3, "extra4": Db.EXTRA4, "extra5": Db.EXTRA5, "extra6": Mirage.STAGE}[key].duplicate(true)
	if ch == "mokou" and key == "extra":
		lst[2].id = "kaguya_ex"
	run["rush"] = {"ex": true, "key": key, "list": lst, "i": 0, "todo": ["reward", "reward", "reward", "reward", "reward", "shop", "rush"]}

func is_extra() -> bool:
	return run.has("rush") and run.rush.get("ex", false)

## 这一局连战的成绩记在哪一项：rush / extra / extra2
func rush_key() -> String:
	return run.rush.get("key", "extra") if is_extra() else "rush"

func extra_name() -> String:
	return {"extra2": "Extra 关·地狱", "extra3": "Extra 关·夜空", "extra4": "Extra 关·仙界", "extra5": "Extra 关·灵长园", "extra6": "Extra 关·虚构都市"}.get(rush_key(), "Extra 关")

func extra_open(key := "extra") -> bool:
	if meta.dev:
		return true
	if key == "extra2" and not (meta.ach.has("boss_sagume") or meta.ach.has("boss_junko")):
		return false
	if key == "extra3" and not (meta.ach.has("boss_shou") or meta.ach.has("boss_byakuren")):
		return false
	if key == "extra6" and not (meta.ach.has("boss_shinmyo_b") or meta.ach.has("boss_seija_b")):
		return false
	if key == "extra5" and not (meta.ach.has("boss_okina") or meta.ach.has("boss_okina_b")):
		return false
	if key == "extra4" and not (meta.ach.has("boss_yuugi") or meta.ach.has("boss_utsuho")):
		return false
	return meta.ach.get("true_end", false)

## 第 c 章在所有路线上可能遇到的 Boss 或精英：[{id, ch, kind, bg}]
func rush_pool(c: int, kind: String) -> Array:
	var out := {}
	for cid in Db.CHARS:
		for r in routes(c, cid):
			if r[0] != "" and not (meta.wins > 0 or meta.dev or bot):   # 月都那条路还没开
				continue
			var d: Dictionary = r[1]
			for id in (d.elites if kind == "elite" else ([d.boss, d.boss2] if d.has("boss2") else [d.boss])):
				if id in ["okina", "okina_b", "shinmyo_b", "seija_b"] and not meta.ach.has("true_end") and not bot:   # 和正常流程一样，先打赢过紫才会遇到
					continue
				out[id] = {"id": id, "ch": c, "kind": kind, "bg": d.bg}
	return out.values()

func clock(sec: float) -> String:
	return "%d:%02d" % [int(sec) / 60, int(sec) % 60]

## 某个角色的连战最好成绩：{i 打赢几个, time 全胜用时, hits}
func rush_text(ch: String, key := "rush") -> String:
	var r: Dictionary = meta.get(key, {}).get(ch, {})
	if r.is_empty():
		return "还没挑战"
	if key.begins_with("extra"):
		return "通关　%s　被弹 %d" % [clock(r.time), r.hits] if r.i >= 3 else ["还没过第一关", {"extra2": "倒在皮丝面前", "extra3": "倒在猯藏面前", "extra4": "倒在布都面前", "extra5": "倒在磨弓面前", "extra6": "倒在浅间面前"}.get(key, "倒在慧音面前"), "倒在最后一战"][r.i]
	return "全胜　%s　被弹 %d" % [clock(r.time), r.hits] if r.i >= 7 else "打赢 %d 个" % r.i

func rush_record(win: bool) -> void:
	var st: Dictionary = run.get("stats", {})
	var key := rush_key()
	var now := {"i": run.rush.list.size() if win else int(run.rush.i), "time": st.get("time", 0.0), "hits": st.get("hits", 0)}
	var all: Dictionary = meta.get(key, {})
	var old: Dictionary = all.get(run.char, {})
	if old.is_empty() or now.i > old.i or (now.i == old.i and win and now.time < old.time):
		all[run.char] = now
	meta[key] = all
	if win:
		ach(key)
		if is_extra() and now.hits <= 3:
			ach(key + "0")
	save_meta()

# ---------- 每日异变 ----------
func today() -> String:
	return Time.get_date_string_from_system()

## 这一天的内容：角色（从已解锁的里面选）和一好一坏两条规则
func daily_info(date: String) -> Dictionary:
	var r := RandomNumberGenerator.new()
	r.seed = hash("yakou" + date)
	var x := [r.randi(), r.randi(), r.randi()]
	var open := Db.CHARS.keys().filter(func(c): return meta.chars.get(c, false))
	return {"date": date, "char": open[x[0] % open.size()], "rules": [Db.DAILY_GOOD.keys()[x[1] % Db.DAILY_GOOD.size()], Db.DAILY_BAD.keys()[x[2] % Db.DAILY_BAD.size()]]}

## 同一天同一章的地图固定
func daily_seed() -> void:
	if run.has("daily") and not is_custom():
		rng.seed = hash("%s-%d" % [run.daily.date, run.chapter])

## 自选规则的局（借用每日异变的框架，但地图随机，也不记当天成绩）
func is_custom() -> bool:
	return run.has("daily") and run.daily.get("custom", false)

func rule_value(rules: Array, asc_lv: int) -> int:
	var v := -3 if asc_lv < 0 else asc_lv
	for r in rules:
		v += Db.RULE_PT.get(r, 0)
	return v

## 会改地图的规则：在生成一章的地图之后调用
func _rule_map() -> void:
	for n in run.map:
		if n.type == "battle" and n.f > 0 and rule("c_elite") and rng.randf() < 0.5:
			n.type = "elite"
			n.erase("wx")
		if n.type == "battle" and rule("c_sky") and n.get("wx", "") == "":
			var ids := Db.WEATHER.keys()
			n["wx"] = ids[_weighted(ids.map(func(x): return Db.WEATHER[x][2]))]

func rule(id: String) -> bool:
	return (run.has("daily") and run.daily.rules.has(id)) or run.get("night_rules", []).has(id)

func new_daily(info: Dictionary) -> void:
	new_run(info.char, info.get("asc", 0), info.get("kit", 0))
	run["daily"] = info
	daily_seed()
	run.map = MapGen.generate(1)
	_rule_map()
	Aura.roll()
	Raid.roll()
	roll_alt()
	run.erase("quest_seen")   # 同一天的委托也固定
	Quest.roll()
	if rule("d_frail"):
		run.max_hearts -= 1
		run.hearts -= 1
	if rule("d_epic"):
		var pool := Db.SKILLS.keys().filter(func(k): return Db.SKILLS[k].rar == 2 and skill_ok(k) and (not Db.SKILLS[k].has("fam") or has_fam(Db.SKILLS[k].fam)))
		add_skill(pool[rng.randi_range(0, pool.size() - 1)])
	if rule("d_relic"):
		for i in 2:
			add_relic(roll_relic())
	if rule("d_arms"):
		var ws := Db.WEAPONS.keys().filter(func(k): return not Db.WEAPONS[k].has("chars") and weapon(k) == null and not Db.WEAPONS[k].has("base"))
		run.weapons[0].lv = 2
		var wid: String = ws[rng.randi_range(0, ws.size() - 1)]
		run.weapons.append({"id": wid, "lv": 2, "cd": 0.0})
		codex(wid)
	if rule("c_hp"):
		run.max_hearts += 2
		run.hearts += 2
	if rule("c_glass"):
		run.max_hearts = 1
		run.hearts = 1
	if rule("c_duo"):
		run.max_weapons = 2
	if rule("r_solo"):
		run.max_weapons = 1
	if rule("r_few"):
		run.max_skills = 3
	if rule("r_nobomb"):
		run.bomb = 0.0
	if rule("c_shard"):
		run.shards = 3
		run.sh = [true, true, true]
	if rule("c_loot"):
		var loots := Db.LOOT.values()
		add_relic(loots[rng.randi_range(0, loots.size() - 1)])
	if rule("c_skill"):
		for i in 3:
			var sp := Db.SKILLS.keys().filter(func(k): return Db.SKILLS[k].rar <= 1 and not has(k) and skill_ok(k) and (not Db.SKILLS[k].has("fam") or has_fam(Db.SKILLS[k].fam)))
			add_skill(sp[rng.randi_range(0, sp.size() - 1)])
	rng.randomize()   # 地图固定，之后的奖励和商店仍然随机

## 自选规则通关：记这个角色的最高挑战值
func rule_note() -> int:
	var v := rule_value(run.daily.rules, asc())
	var m: Dictionary = meta.get_or_add("custom", {})
	var best: Dictionary = m.get_or_add("best", {})
	best[run.char] = maxi(int(best.get(run.char, -99)), v)
	ach("rule1")
	if v >= 8:
		ach("rule8")
	save_meta()
	return v

## 记录今天的最好成绩（章 × 100 + 层；通关 1000，真结局 2000）
func daily_score(win: bool, true_end: bool) -> int:
	return 2000 if true_end else (1000 if win else run.chapter * 100 + run.floor)

func daily_text(sc: int) -> String:
	if sc <= 0:
		return "还没挑战"
	return "真·异变解决" if sc >= 2000 else ("异变解决" if sc >= 1000 else "第 %d 章第 %d 层" % [sc / 100, sc % 100])

# ---------- 异变等级 / 成就 / 图鉴 ----------
## 异变等级：0 普通，1～10 更难，-1 是「轻松」（心 +2，敌弹慢、稀；不解锁异变等级）
func asc() -> int:
	return run.get("asc", 0)

## 这场战斗的天气（空 = 没有）；极光时会中途变化
var weather := ""
func wx(id: String) -> bool:
	return weather == id

func wx_dmg() -> float:
	match weather:
		"kirisame", "hanagumori": return 1.25
		"hyou": return 0.85
		"noumu": return 0.88
		"hizakari": return 0.9
		"hisouten": return 1.5
	return 1.0

func asc_speed() -> float:
	return {"kaisei": 1.08, "hyou": 0.85, "fuuu": 1.1, "hisouten": 1.1}.get(weather, 1.0) * (0.92 if has("l_ice") else 1.0) * (1.0 - Mids.gift("slow")) * (0.85 if asc() < 0 else 1.0) * (1.0 + ((0.05 if asc() >= 1 else 0.0) + (0.07 if asc() >= 9 else 0.0)) * asc_k()) * (1.15 if rule("d_fast") else 1.0)

func asc_name(n: int) -> String:
	return "轻松" if n < 0 else ("异变%d" % n if n > 0 else "")

## 异变等级的加成按章来：第一章牌还没成形，只给四成；越往后给得越足。不这样的话，高异变全倒在第一章，后面反而轻松
func asc_k() -> float:
	return 1.0 if run.has("rush") else [0.4, 1.0, 1.2, 1.4][clampi(run.get("chapter", 1) - 1, 0, 3)]

func asc_hp() -> float:
	return 1.0 + (0.1 * asc_k() if asc() >= 2 else 0.0)

func asc_rate() -> float:
	return (1.15 if weather in ["kirisame", "hisouten"] else 1.0) * (0.89 if has("l_watch") else 1.0) * (0.87 if asc() < 0 else 1.0) * (1.0 + (0.1 * asc_k() if asc() >= 5 else 0.0)) * (1.2 if rule("d_rate") else 1.0)

## 达成成就（已达成过的不会重复提示）
func ach(id: String) -> void:
	if meta.ach.get(id, false) or bot or not practice.is_empty():
		return
	var had: Array = ["extra2", "extra3", "extra4", "extra5", "extra6"].filter(extra_open)
	meta.ach[id] = true
	save_meta()
	for k in ["extra2", "extra3", "extra4", "extra5", "extra6"]:
		if main != null and extra_open(k) and not had.has(k):
			main.toast("开放了：Extra 关·" + {"extra2": "地狱", "extra3": "夜空", "extra4": "仙界", "extra5": "灵长园", "extra6": "虚构都市"}[k])
	if main != null:
		main.toast("成就达成：" + Db.ACH[id][0])
		Au.sfx("win", -4.0)

## 第一次玩这个游戏的第一章，头 n 层
func rookie(n: int) -> bool:
	return not bot and int(meta.wins) == 0 and int(meta.runs) <= 1 and run.get("chapter", 1) == 1 and int(run.get("floor", 0)) <= n

## 第一次碰到某件事时提示一次（文字在 Db.TIPS）
func tip(id: String) -> void:
	if bot or not practice.is_empty() or meta.tips.has("all") or meta.tips.has(id):
		return
	meta.tips[id] = true
	save_meta()
	var d = Db.TIPS[id]
	if d is String:
		if meta.settings.get("left", false):   # 左手布局，按钮左右对调
			d = d.replace("右下角", "@").replace("左下角", "右下角").replace("@", "左下角")
		main.hint(d)
	else:
		UI.tip_box(main.screen, d[0], d[1])

## 记入图鉴
func codex(id: String) -> void:
	if not meta.codex.get(id, false):
		meta.codex[id] = true
		save_meta()

## 当前角色的定义
func cdef() -> Dictionary:
	return Db.CHARS[run.get("char", "reimu")]

## 第 n 章的设定（按角色路线覆盖名字、背景、精英、Boss）
func chap(n: int) -> Dictionary:
	var d: Dictionary = Db.CHAPTERS[n].duplicate()
	d.merge(cdef().route.get(n, {}), true)
	d.merge(Db.WAYS.get(n, {}).get(run.get("way", ""), {}), true)
	if d.has("boss2") and run.get("alt_boss", false):   # 这一局这一章换成另一个 Boss
		d["boss"] = d.boss2
	if run.has("rush"):   # 连战：背景用那个 Boss 自己的地方
		d.merge(run.rush.list[mini(run.rush.i, run.rush.list.size() - 1)], true)
		if run.rush.get("ex", false):
			d["name"] = extra_name()
	elif practice.get("boss", "") in ["clownpiece_ex", "hecatia_ex"]:
		d["bg"] = "hell"
	elif practice.get("boss", "") in ["mamizou_ex", "nue_ex"]:
		d["bg"] = "heian"
	elif practice.get("boss", "") in ["yuiman_ex", "beiko_ex"]:
		d["bg"] = "mirage"
	elif practice.get("boss", "") in ["mayumi_ex", "keiki_ex"]:
		d["bg"] = "primate"
	elif practice.get("boss", "") in ["futo_ex", "miko_ex"]:
		d["bg"] = "senkai"
	elif practice.has("photo") and Photos.PAGES[practice.photo[0]].has("bg"):
		d["bg"] = Photos.PAGES[practice.photo[0]].bg
	return d

## 某个角色的第 n 章有哪几条路：[[路的 id, 数据], …]，第一条是原来的
func routes(n: int, who: String) -> Array:
	var d: Dictionary = Db.CHAPTERS[n].duplicate()
	d.merge(Db.CHARS[who].route.get(n, {}), true)
	if n == 4 and way4_open():   # 后户之国开了以后，缝隙那边等着的一定是紫
		d.erase("boss2")
	var out := [["", d]]
	for w in Db.WAYS.get(n, {}):
		out.append([w, d.merged(Db.WAYS[n][w], true)])
	return out

## 这一章的出弹快慢（连战、Extra 关、练习、文花帖不算）
func ease_ch(kind: String) -> float:
	if run.has("rush") or not practice.is_empty():
		return 1.0
	if run.get("night", 1) > 1:   # 长夜：哪一章都按同一个密度，每章再密一点点
		return EASE_NIGHT[kind] * minf(2.4, 1.0 + 0.12 * night_step())
	var k: float = EASE_CH[kind][clampi(run.get("chapter", 1) - 1, 0, 3)]
	if kind == "mob" and run.get("chapter", 1) == 2 and run.get("way", "") == "under":   # 旧地狱的小怪比原路凶一倍，出弹放慢
		k *= 0.74
	return k

## 第三章的岔路开了没有：打赢过一次第三章（每日异变所有人走同一条路，不开）
func way_open() -> bool:
	return not run.has("daily") and (meta.wins > 0 or meta.dev or bot)

## 终章的岔路「后户之国」：先正面打赢过一次紫
func way4_open() -> bool:
	return way_open() and (meta.ach.has("true_end") or meta.dev or bot)

## 这张秘符当前角色能不能用
func skill_ok(id: String) -> bool:
	var d: Dictionary = Db.SKILLS[id]
	if NEED_SYS.has(id) and off(NEED_SYS[id]):
		return false
	if id == "g_use" and run.has("rush") and not has("g_more"):   # 连战里没有普通战斗，用不到地利
		return false
	return (not d.has("chars") or d.chars.has(run.char)) and d.get("kit", run.get("kit", 0)) == run.get("kit", 0) \
		and (not d.has("kit") or borrowed() == "")   # 借了别人的符卡以后，改自己符卡的秘符不再出现

## 这一局的符卡名、初始攻符（第二套装备覆盖第一套）
## 这一局借来的符卡（Borrow.LIST 的键），没借是空的
func borrowed() -> String:
	return run.get("borrow", "")

func kit_def() -> Dictionary:
	return [cdef(), cdef().kit, cdef().kit3][run.get("kit", 0)]

## 第二套装备：用这个角色通关一次后解锁
func kit_open(ch: String) -> bool:
	return cleared(ch) or meta.dev

## 第三套装备：用这个角色的第二套装备通关一次后解锁（以前的通关从战绩里找）
func kit3_open(ch: String) -> bool:
	if meta.dev or meta.get("kit2_win", {}).get(ch, false):
		return true
	return meta.get("hist", []).any(func(h): return h.char == ch and h.get("kit", 0) == 1 and h.get("rush", -1) < 0 and int(h.get("score", 0)) >= 1000)

## 这个角色能用几套装备
func kits(ch: String) -> int:
	return 1 if not kit_open(ch) else 2 if not kit3_open(ch) else 3

## 上次选的装备：0 甲 1 乙 2 丙
func kit_pick(ch: String) -> int:
	return clampi(int(meta.get("kit_pick", {}).get(ch, 0)), 0, kits(ch) - 1)

## 装备的记号，接在角色名后面
static func kit_mark(kit: int, dot := "·") -> String:
	return "" if kit <= 0 else dot + ["", "乙", "丙"][kit]

## 测试参数：--kit 第二套，--kit3 第三套
static func kit_arg() -> int:
	return 2 if OS.get_cmdline_user_args().has("--kit3") else 1 if OS.get_cmdline_user_args().has("--kit") else 0

## 用这个角色通关过（「轻松」难度也算）
func cleared(ch: String) -> bool:
	return meta.asc.get(ch, 0) > 0 or meta.get("easy_win", {}).get(ch, false)

func cleared_n() -> int:
	return Db.CHARS.keys().filter(cleared).size()

## 妖梦的解锁条件：打赢过幽幽子，或者三个角色通关过
func youmu_ok() -> bool:
	return meta.ach.has("boss_yuyuko") or cleared_n() >= 3

## 咲夜的解锁条件：和她交手赢过 3 次（哪条路上的她都算），或者四个角色通关过
func sakuya_ok() -> bool:
	var n := 0
	for k in meta.get("again", {}):
		if str(k).get_slice(":", 1) in ["sakuya", "sakuya_e", "sakuya_r"]:
			n += int(meta.again[k][0])
	return n >= 3 or cleared_n() >= 4

## 早苗的解锁条件：打赢过她 3 次，或者五个角色通关过
func sanae_ok() -> bool:
	var n := 0
	for k in meta.get("again", {}):
		if str(k).get_slice(":", 1) == "sanae":
			n += int(meta.again[k][0])
	return n >= 3 or cleared_n() >= 5

func unlock_char(id: String) -> bool:
	if meta.chars.get(id, false):
		return false
	meta.chars[id] = true
	save_meta()
	return true

## 这一章的 Boss 要不要换成另一个：一半机会。妹红第三章总是去找辉夜；第一次玩遇到的一定是原来的；终章要先打赢过一次紫，隐岐奈才会来（--eirin：测试时必定换）
func roll_alt() -> void:
	run["alt_boss"] = false
	if not chap(run.chapter).has("boss2"):
		return
	var on := rng.randf() < 0.5
	if (run.char == "mokou" and run.chapter == 3 and run.get("way", "") == "") or (run.chapter == 1 and meta.runs <= 2 and not bot) or (run.chapter == 4 and not meta.ach.has("true_end") and not bot):
		on = false
	if run.chapter == 4 and run.get("way", "") == "" and way4_open():   # 想见隐岐奈，走后户之国
		on = false
	run.alt_boss = on or OS.get_cmdline_user_args().has("--eirin")

## 走到多深了：第一章 0、第二章 1……长夜（第二夜起）从终章接着往上，每章加 0.62（v0.112 前是 0.45）。敌人体力按 1.55 的这个次方算
func depth() -> float:
	return run.get("chapter", 1) - 1.0 if run.get("night", 1) <= 1 else 3.0 + 0.62 * night_step()

## 长夜里走过第几章了：第二夜第一章是 1（不在长夜里是 0）
func night_step() -> int:
	var n: int = run.get("night", 1)
	return 0 if n <= 1 else (n - 2) * 4 + run.chapter

## 被弹一次扣几颗心：平时 1，长夜第三夜起 2，第五夜起 3，之后每一夜再多 1；「雪上加霜」再加 1
func hit_cost() -> int:
	var n: int = run.get("night", 1)
	return (n - 2 if n >= 5 else 2 if n >= 3 else 1) + (1 if rule("c_double") else 0)

## 长夜里存不住保命的东西：护身结界最多 3 层，替身人偶最多 1 个，心最多 10 颗（不然越攒越多，永远打不死）
const NIGHT_SHIELD := 3
const NIGHT_DOLL := 1
const NIGHT_HEARTS := 10
func night_trim() -> void:
	if run.get("night", 1) > 1:
		run.shield = mini(run.shield, NIGHT_SHIELD)
		run.erase("shop_n")   # 每一夜，保命道具的价钱从头算
		run.dolls = mini(run.dolls, NIGHT_DOLL)
		run.max_hearts = mini(run.max_hearts, NIGHT_HEARTS)
		run.hearts = mini(run.hearts, run.max_hearts)

## 长夜的最好成绩：夜 × 10 + 章
func night_note() -> bool:
	var v: int = run.get("night", 1) * 10 + run.chapter
	var best: Dictionary = meta.get_or_add("night", {})
	if bot or int(best.get(run.char, 0)) >= v:
		return false
	best[run.char] = v
	save_meta()
	return true

func night_text(v: int) -> String:
	return "%s·第%d章" % [load("res://scripts/screens/night.gd").num(v / 10), v % 10] if v > 0 else "还没走过"

func next_chapter() -> void:
	run.chapter = 1 if run.chapter >= 4 else run.chapter + 1
	if run.get("way", "") != "" and not Db.WAYS.get(int(run.chapter), {}).has(run.way):   # 这一章没有岔路可选：别还记着上一章走的路
		run["way"] = ""
	if has("q_lunch"):
		heal(1)
	if has("dango"):
		heal(2)
	if run.char == "renko":
		run.shield += 1
	if run.char == "mokou" and run.get("rebirth", 0) < 2:   # 妹红：每过一章，火自己重新烧起来一点
		run["rebirth"] = run.get("rebirth", 0) + 1
	if novice() and run.chapter > 1:
		heal(1)
		run.shield += 2
		var gift := roll_relic(0, 1)
		if gift != "":
			add_relic(gift)
		if not bot:
			main.toast("头几次走夜路，神明多照应一点：回 1 心，加 2 层护身结界" + ("" if gift == "" else "，送你「%s」" % Db.RELICS[gift].name))
	run.floor = 0
	run.pos = -1
	run.chapter_first = true
	run.grazes_ch = 0
	run["elites_ch"] = 0
	if has("cardtag"):
		ACard.gain(ACard.roll())
	run["elites_seen"] = []
	daily_seed()
	run.map = MapGen.generate(run.chapter)
	_rule_map()
	Aura.roll()
	Raid.roll()
	roll_alt()
	Quest.roll()
	if run.has("daily"):
		rng.randomize()

## 拿到第 ch 章的境界碎片（每章一片）
func give_shard(ch: int) -> bool:
	if ch < 1 or ch > 3 or run.sh[ch - 1]:
		return false
	run.sh[ch - 1] = true
	run.shards += 1
	return true

## 是否持有某个宝具或秘符（效果代码统一用这个判断）
func has(id: String) -> bool:
	return not run.is_empty() and (run.relics.has(id) or run.skills.has(id))

func remove_skill(id: String) -> void:
	run.skills.erase(id)
	if id == "m_power":
		run.max_weapons += 1
	if id == "razor" or id == "k_hourai":   # 剃刀边缘、蓬莱人形被遗忘：把被压掉的心上限还回来
		if run.has("mh_lost"):
			run.max_hearts += run.mh_lost
		else:   # 旧存档没有记录，按角色重新算
			run.max_hearts = maxi(1, cdef().hearts - (1 if asc() >= 6 else 0) + (2 if asc() < 0 else 0) + (1 if has("charm") else 0) + (1 if has("q_lunch") else 0) + (2 if has("peach") else 0) - (2 if has("greed") else 0) + (2 if has("l_scale") else 0) + (1 if has("l_box") else 0) - (1 if has("l_wing") else 0))
		run["mh_lost"] = 0
		cap_hearts()

## 剃刀边缘、蓬莱人形对心上限的限制；凡是改动心上限之后都要调用
func cap_hearts() -> void:
	var lim := 1 if has("k_hourai") else (2 if has("razor") else 999)
	if run.max_hearts > lim:
		run["mh_lost"] = run.get("mh_lost", 0) + run.max_hearts - lim
		run.max_hearts = lim
	run.hearts = mini(run.hearts, run.max_hearts)

func add_skill(id: String) -> void:
	if id == "" or has(id):
		return
	run.skills.append(id)
	_dm_f = -1
	codex(id)
	if Db.SKILLS[id].rar == 2:
		ach("epic")
	if id == "m_power":
		run.max_weapons = maxi(1, run.max_weapons - 1)
	if id == "razor" or id == "k_hourai":
		cap_hearts()
	if id == "k_rebirth":
		run["rebirth"] = run.get("rebirth", 0) + 1

func weapon(id: String):
	for w in run.get("weapons", []):
		if w.id == id:
			return w
	return null

# ---------- 攻符系列 ----------
func has_fam(f: String) -> bool:
	for w in run.get("weapons", []):
		if Db.WEAPONS[w.id].get("fam", "") == f:
			return true
	return false

## 系列共鸣：同系列的攻符 + 秘符凑够张数，这个系列的攻符伤害提升
const RESO_NEED := [3, 5]
const RESO_DMG := [0.0, 0.10, 0.25]

func fam_n(f: String) -> int:
	if f == "":
		return 0
	var n := 0
	for w in run.get("weapons", []):
		if Db.WEAPONS[w.id].get("fam", "") == f:
			n += 1
	for s in run.get("skills", []):
		if Db.SKILLS[s].get("fam", "") == f:
			n += 1
	return n

func reso(f: String) -> int:
	var n := fam_n(f)
	return 2 if n >= RESO_NEED[1] else (1 if n >= RESO_NEED[0] else 0)

func reso_mult(f: String) -> float:
	return (1.0 + RESO_DMG[reso(f)]) * (1.25 if f == "slash" and has("q_saya") or f == "knife" and has("q_silver") or f == "pillar" and has("sn_snakecard") else 1.0)

## 正在共鸣的系列（强的在前）；没有攻符的系列不算
func reso_fams() -> Array:
	var out := Db.FAMS.keys().filter(func(f): return has_fam(f) and reso(f) > 0)
	out.sort_custom(func(a, b): return fam_n(a) > fam_n(b))
	return out

func reso_name(f: String, lv: int) -> String:
	return "%s共鸣%s" % [Db.FAMS[f], "·强" if lv >= 2 else ""]

## 拿到这张卡会触发或增强共鸣时的提示；不会就返回 ""
func reso_hint(f: String) -> String:
	if f == "" or not (fam_n(f) + 1) in RESO_NEED:
		return ""
	var lv := RESO_NEED.find(fam_n(f) + 1) + 1
	return "%s：伤害 +%d%%" % [reso_name(f, lv), int(RESO_DMG[lv] * 100)]

## 第 lv3 分支：没有分支的攻符返回 -1
func br(id: String) -> int:
	var w = weapon(id)
	if w == null or w.lv < 3:
		return -1
	return w.get("br", 0)

## 系列卡（攻符 + 系列秘符）占全部攻符+秘符的比例最高的那个系列；不到 60% 返回 ""
func main_family() -> String:
	var cnt := {}
	var total := 0
	for w in run.weapons:
		total += 1
		var f: String = Db.WEAPONS[w.id].get("fam", "")
		cnt[f] = cnt.get(f, 0) + 1
	for sid in run.skills:
		total += 1
		var f2: String = Db.SKILLS[sid].get("fam", "")
		if f2 != "":
			cnt[f2] = cnt.get(f2, 0) + 1
	for f in cnt:
		if f != "" and cnt[f] >= 3 and cnt[f] >= total * 0.6:
			return f
	return ""

## 还没选 Lv3 分支的攻符（地图界面会弹出选择）
func pending_branch():
	for w in run.get("weapons", []):
		if w.lv >= 3 and not w.has("br") and Db.WEAPONS[w.id].has("br"):
			return w
	return null

func tag_count(tag: String) -> int:
	var n := 0
	for w in run.weapons:
		if Db.WEAPONS[w.id].tag == tag:
			n += 1
	return n

func has_tags(a: String, b: String) -> bool:
	return tag_count(a) > 0 and tag_count(b) > 0

## 搭配有没有凑齐
func pair(id: String) -> bool:
	var d: Dictionary = Db.PAIRS[id]
	if d.has("fam"):
		return has_fam(d.fam[0]) and has_fam(d.fam[1])
	return tag_count(d.tag[0]) >= 2 if d.tag[0] == d.tag[1] else has_tags(d.tag[0], d.tag[1])

func pairs_on() -> Array:
	return Db.PAIRS.keys().filter(pair)

## 再拿这张新攻符会凑出哪个搭配；不会就返回 ""
func pair_hint(id: String) -> String:
	if run.weapons.any(func(w): return w.id == id):
		return ""
	var had := pairs_on()
	run.weapons.append({"id": id, "lv": 1})
	var now := pairs_on().filter(func(p): return not had.has(p))
	run.weapons.pop_back()
	return "" if now.is_empty() else "搭配「%s」：%s" % [Db.PAIRS[now[0]].name, Db.PAIRS[now[0]].desc]

## 新凑成的共鸣和搭配：回到地图时说一声，每样只说一次（不在战斗里说，免得挡住弹幕）
func tell_combos() -> void:
	var said: Dictionary = run.get_or_add("reso", {})
	for f in reso_fams():
		var rl := reso(f)
		if rl > said.get(f, 0):
			said[f] = rl
			main.toast("%s：伤害 +%d%%" % [reso_name(f, rl), int(RESO_DMG[rl] * 100)])
		if rl >= 2:
			ach("reso2")
	for pk in pairs_on():
		if not said.has("p_" + pk):
			said["p_" + pk] = 1
			main.toast("搭配「%s」：%s" % [Db.PAIRS[pk].name, Db.PAIRS[pk].desc])

## 战斗里用的伤害倍率：算一次要查几十样东西，一帧里会用几十次，所以每帧只算一次
var _dm := 1.0
var _dm_f := -1
func dmg_now() -> float:
	var f := Engine.get_process_frames()
	if f != _dm_f:
		_dm_f = f
		_dm = dmg_mult()
	return _dm

func dmg_mult() -> float:
	var m := 1.0
	if has("hakkero"):
		m += 0.15
	if has("laevatein") and run.hearts >= run.max_hearts:
		m += 0.5
	m += 0.1 * run.power + ground
	if rice:
		m += 0.3
	m += centi
	if card_t > 0.0:   # 卡组连击
		m += 0.35
	if rule("c_duo"):
		m += 0.7
	if rule("r_solo"):
		m += 1.5
	if rule("c_glass"):
		m += 0.8
	m += 0.05 * spirit_lv
	if has("gourd"):   # 伊吹瓢
		m += 0.05 * mini(6, int(battle_t / 10.0))
	if has("pagoda"):
		m += 0.04 * mini(6, run.money / 50)
	if has("jewel"):
		m += 0.04 * run.relics.size()
	if has("geta") and not focus_on:
		m += 0.2
	if has("l_ribbon"):
		for w in run.weapons:
			m += 0.03 * w.lv
	if has("l_hat") and focus_on:
		m += 0.15
	if has("l_flower"):
		m += 0.03 * mini(10, run.battles - run.get("bloom", run.battles))
	if has("l_sutra"):   # 魔人经卷
		m += 0.15 * mini(3, sutra)
	if has("l_hashira"):
		m += 0.03 * mini(10, int(run.get("quiet", 0)))
	if has("l_gem"):
		for w in run.weapons:
			if w.lv > 1:
				m += 0.06
	if has("l_lens"):
		m += 0.03 * mini(12, lens_n / 20)
	if has("l_book"):
		m += 0.04 * run.skills.size()
	if has("l_cape") and not focus_on:
		m += 0.15
	if has("l_fu") and run.hearts == 1:
		m += 0.6
	if has("l_seven"):
		var fs := {}
		for w in run.weapons:
			fs[Db.WEAPONS[w.id].get("fam", w.id)] = true
		m += 0.08 * fs.size()
	if has("l_lily"):
		m += maxf(0.0, 0.3 - 0.03 * run.skills.size())
	if has("l_wing"):
		m += 0.4
	if has("peach"):
		m -= 0.1
	if has("hold"):
		m += 0.12 * floorf(run.bomb)
	if has("sage"):
		var tags := {}
		for w in run.weapons:
			tags[Db.WEAPONS[w.id].tag] = true
		m += 0.08 * tags.size()
	if has("graze_dmg"):
		m += 0.04 * mini(8, combo / 5)
	if has("slow_dmg") and focus_on:
		m += 0.25
	if has("burst_after") and after_t > 0.0:
		m += 0.4
	if has("first_strike") and battle_t < 6.0:
		m += 0.5
	if has("k_rage"):   # 烈火之怨
		m += 0.15 * run.get("reborn", 0)
	if has("n_push"):
		m += 0.4 * push_k
	if has("n_clean"):
		m += 0.06 * mini(6, int(clean_t / 10.0))
	if place_on:   # 看月知位
		m += 0.3
	if torch_on:
		m += 0.3
	m += way_k + youmu_k + own_k
	if has("b_hunt"):
		m += 0.04 * mini(12, run.get("hunt_n", 0))
	if has("m_book"):
		var bk := {}
		for w in run.weapons:
			bk[Db.WEAPONS[w.id].get("fam", w.id)] = true
		m += 0.07 * bk.size()
	if has("r_calm") and run.hearts >= run.max_hearts:
		m += 0.2
	if has("q_box") and run.money < 80:
		m += 0.25
	if has("l_spur") and battle_t < 15.0:
		m *= 1.45
	if has("q_late") and battle_t > 10.0:
		m += 0.2
	if has("leaf_mark"):
		m += 0.04 * mini(6, run.get("seen_ev", []).size())
	if has("sprout"):
		m += 0.05 * mini(8, run.get("sprout_n", 0))
	if has("mokugyo"):
		m += 0.04 * mini(8, run.get("mokugyo_n", 0))
	if has("spork"):
		m += 0.08 * mini(5, run.get("spork_n", 0))
	if has("rainbow_band"):
		m += 0.05 * mini(6, run.get("band_n", 0))
	if has("plates") and plate_t > 0.0:
		m += 0.5
	if has("crown12"):
		m += 0.09 * run.weapons.filter(func(w): return w.lv >= 3).size()
	if has("hairpin"):
		m += 0.03 * mini(8, dense)
	if turf_on:
		m += 0.2
	if moon_on:   # 满月之夜
		m += 0.25
	if has("berserk"):
		m += 0.12 * (run.max_hearts - run.hearts)
	if has("m_speed") and not focus_on:
		m += 0.2
	if has("m_blaze") and combo >= 10:
		m += 0.2
	if mush == 0:
		m += 0.3
	m += Twins.total("dmg")
	m *= cdef().dmg * wx_dmg()
	if has("m_power"):
		m *= 1.5
	if has("sniper"):
		m *= 2.4
	if has("puppeteer"):
		m *= 0.6
	return m

## 魔人经卷：这场战斗里放过几次符卡
var sutra := 0
var lens_n := 0   # 这一场擦了多少次（大天狗的镜头）

## 制御棒：存着的整格符卡越多，攻符打得越快；后户的门把手：放完符卡一阵子更快
func nuke_cd() -> float:
	return (1.0 - 0.07 * minf(3.0, floorf(run.bomb)) if has("l_nuke") else 1.0) * (0.7 if knob_t > 0.0 else 1.0) * (0.8 if eng_haste > 0.0 else 1.0) * (0.82 if focus_on and has("q_disc") else 1.0) * (1.0 - 0.05 * clampi(run.max_hearts - run.hearts, 0, 6) if has("k_ash") else 1.0) * (1.0 - Twins.total("cd"))

## 对某个敌人的伤害倍率（银制小刀、绯想之剑）
func target_mult(e) -> float:
	var m := 1.0
	if e.is_boss and has("dagger"):
		m += 0.15
	if e.hp < e.max_hp * 0.4 and has("hisou"):
		m += 0.5
	if e.hp > e.max_hp * 0.5 and has("l_sake"):
		m += 0.3
	if e.is_boss:
		m += Mids.gift("boss")
	if e.is_boss and has("q_cap"):
		m += 0.2
	if e.is_boss and has("l_rod"):
		m += 0.25
	if has("l_fan"):
		m += 0.4 * clampf(1.0 - e.hp / maxf(1.0, e.max_hp), 0.0, 1.0)
	if has("mimi") and e.is_boss and e.phases.size() > 0 and e.phases[e.phase_i].name != "":
		m += 0.22
	if has("cleaver_k") and me_pos != Vector2.ZERO:   # 山姥的菜刀：40 以内满加成，220 以外没有
		m += 0.5 * clampf((220.0 - e.pos.distance_to(me_pos)) / 180.0, 0.0, 1.0)
	return m

## 移动速度倍率（键盘是速度，触屏是手指位移的放大倍数）
func speed_mult() -> float:
	var m: float = cdef().speed
	if has("fan"):
		m *= 1.15
	if has("l_spur"):
		m *= 1.08
	if has("l_cape"):
		m *= 1.1
	if has("l_egret"):
		m *= 1.12
	if has("m_blaze") and combo >= 10:
		m *= 1.2
	if mush == 1:
		m *= 1.25
	return m

## 使魔：数量与单发伤害（不受自机伤害加成中的「人形师」惩罚）
func familiar_count() -> int:
	var n := (1 if has("shanghai") else 0) + (1 if has("hourai") else 0) + (1 if has("puppeteer") else 0)
	var fw = weapon("familiar")
	if fw != null:
		n += [0, 2, 3, 3][fw.lv] + (2 if fw.lv >= 3 and fw.get("br", -1) == 0 else 0)
	return n * (2 if has("puppeteer") else 1)

func familiar_dmg() -> float:
	var fw = weapon("familiar")
	return (1.3 if fw != null and fw.lv >= 2 else 1.0) * 5.0 * (1.5 if has("hourai") else 1.0) * (1.35 if has("doll_box") else 1.0) / (0.6 if has("puppeteer") else 1.0)   # 其余加成由 dmg_mult() 统一乘；人形师的 -40% 只针对自机，这里抵消

## 符卡槽：以「格」为单位，默认最多存 2 格
func bomb_max() -> int:
	return 2 + (1 if has("stock3") else 0) + (1 if has("q_hat") else 0) + (2 if has("overload") else 0)

## 记下弹幕试炼的最好成绩：键是题目，加难的后面带 +，值 1 铜 2 银 3 金
func trial_note(id: String, hard: bool, rank: int) -> void:
	if bot:
		return
	var best: Dictionary = meta.get_or_add("trials", {})
	var k := id + ("+" if hard else "")
	best[k] = maxi(best.get(k, 0), rank + 1)
	if rank == 2:
		ach("trial")
		if hard:
			ach("trial_hard")
	if Db.TRIALS.keys().filter(func(x): return maxi(best.get(x, 0), best.get(x + "+", 0)) >= 3).size() >= Db.TRIALS.size():
		ach("trial_all")
	save_meta()

## 符卡伤害的宝具加成
func bomb_dmg() -> float:
	return (1.0 + 0.3 * mini(4, chain_n) if has("n_chain") else 1.0) * (1.4 if has("bomb_big") else 1.0) * (1.5 if has("l_scroll") else 1.0) * (1.4 if has("q_grim") else 1.0) * (1.15 if has("q_tea") else 1.0) * (1.0 + Twins.total("spell"))

func fill_bomb() -> void:
	run.bomb = float(bomb_max())

func heal(n: int) -> void:
	if run.hearts >= run.max_hearts and n > 0 and has("r_over") and run.shield < 2:   # 千年吸血鬼
		run.shield += 1
	if n > 0 and has("l_masu"):   # 茨木的百药枡
		if run.hearts >= run.max_hearts:
			run.shield = maxi(run.shield, mini(2, run.shield + 1))
		n += 1
	if n > 0 and rule("r_noheal"):
		return
	run.hearts = mini(run.max_hearts, run.hearts + n)

func add_relic(id: String) -> void:
	if id == "" or has(id):
		return
	run.relics.append(id)
	_dm_f = -1
	codex(id)
	if Db.RELICS.has(id) and Db.RELICS[id].rar == 2:
		ach("epic")
	if Db.RELICS.has(id) and Db.RELICS[id].rar == 3:
		ach("loot1")
		if Db.RELICS.keys().filter(func(x): return Db.RELICS[x].rar == 3 and meta.codex.get(x, false)).size() >= 10:
			ach("loot10")
	if id == "charm" or id == "q_lunch":
		run.max_hearts += 1
		run.hearts += 1
		cap_hearts()
	elif id == "stock3":
		run.bomb = minf(bomb_max(), run.get("bomb", 0.0) + 1.0)
	elif id == "cardbook" or id == "cardtag":
		ACard.gain(ACard.roll())
	elif id == "peach":
		run.max_hearts += 2
		run.hearts += 2
		cap_hearts()
	elif id == "l_scale" or id == "l_box":
		var up := 2 if id == "l_scale" else 1
		run.max_hearts += up
		run.hearts += up
		cap_hearts()
	elif id == "l_wing":
		run.max_hearts = maxi(1, run.max_hearts - 1)
		run.hearts = mini(run.hearts, run.max_hearts)
	elif id == "l_flower":
		run["bloom"] = run.battles
	elif id == "greed":
		run.max_hearts = maxi(1, run.max_hearts - 2)
		run.hearts = mini(run.hearts, run.max_hearts)
	Twins.got(id)

## 随机一个未拥有的宝具；稀有度 0普通 1稀有 2传说。没有可选时返回 ""
func roll_relic(min_rar := 0, max_rar := 2, exclude := []) -> String:
	var pool := []
	var weights := []
	for id in Db.RELICS:
		var r: int = Db.RELICS[id].rar
		if has(id) or exclude.has(id) or r < min_rar or r > max_rar:
			continue
		if not Db.RELICS[id].get("chars", [run.char]).has(run.char):
			continue
		if Db.RELICS[id].get("need", "") == "familiar" and familiar_count() == 0:   # 没有使魔时不出使魔宝具
			continue
		if NEED_SYS.has(id) and off(NEED_SYS[id]):
			continue
		if id == "compass" and run.has("rush") and not has("g_more"):
			continue
		pool.append(id)
		weights.append([6.0, 3.0, 1.0][r] * (2.0 if Twins.mate(id) != "" and has(Twins.mate(id)) else 1.0))   # 能凑成一对的更容易出现
	if pool.is_empty():
		return ""
	return pool[_weighted(weights)]

func _weighted(weights: Array) -> int:
	var total := 0.0
	for w in weights:
		total += w
	var x := rng.randf() * total
	for i in weights.size():
		x -= weights[i]
		if x <= 0.0:
			return i
	return weights.size() - 1

## 当前所有可能出现的卡：{"kind": "new"/"up"/"mod"/"skill", "id": ...}
func card_pool() -> Array:
	var cands := []
	for w in run.weapons:
		if w.lv < 3:
			cands.append({"kind": "up", "id": w.id})
	if run.weapons.size() < run.max_weapons:
		for id in Db.WEAPONS:
			if weapon(id) == null and Db.WEAPONS[id].get("chars", [run.char]).has(run.char):
				cands.append({"kind": "new", "id": id})
	if run.skills.size() < run.max_skills:
		for id in Db.SKILLS:
			if not has(id) and skill_ok(id) and (not Db.SKILLS[id].has("fam") or has_fam(Db.SKILLS[id].fam)):
				cands.append({"kind": "skill", "id": id})
	# 符札改造：每张攻符最多 2 个
	for w in run.weapons:
		var have: Array = w.get("mods", [])
		if have.size() >= 2:
			continue
		var ok := []
		for mid in Db.MODS:
			if have.has(mid) or (Db.MODS[mid].shot and not Db.SHOT_WEAPONS.has(w.id)):
				continue
			if (mid == "rapid" and have.has("heavy")) or (mid == "heavy" and have.has("rapid")):
				continue
			if Db.MOD_SKIP.get(mid, []).has(w.id):
				continue
			if mid == "homing" and Db.WEAPONS[w.id].tag == "追踪":
				continue
			ok.append(mid)
		if not ok.is_empty():
			cands.append({"kind": "mod", "id": w.id, "mod": ok[rng.randi_range(0, ok.size() - 1)]})
	return cands

## 抽 n 张奖励卡：先按权重抽种类，再在种类里抽（秘符按稀有度加权）
## prize：打赢以后的奖励（不是商店）。秘符栏满了会出现「交换」，实在没牌可抽时用各种小礼物补，不会端出两张一样的赛钱袋
func roll_cards(n: int, prize := false) -> Array:
	var by := {}
	for c in card_pool():
		if not by.has(c.kind):
			by[c.kind] = []
		by[c.kind].append(c)
	if prize:
		var tr := trades()
		if not tr.is_empty():
			by["trade"] = [tr[rng.randi_range(0, tr.size() - 1)]]
		var tw := trade_arms()
		if not tw.is_empty():
			by["arm"] = [tw[rng.randi_range(0, tw.size() - 1)]]
	var kw := {"new": 3.0, "up": 2.5, "mod": 2.0, "skill": 4.0, "trade": 2.5, "arm": 1.0}
	var out := []
	while out.size() < n and not by.is_empty():
		var kinds := by.keys()
		var k: String = kinds[_weighted(kinds.map(func(x): return kw[x]))]
		var arr: Array = by[k]
		var i := rng.randi_range(0, arr.size() - 1)
		if k == "skill":   # 稀有度加权；已有系列的系列秘符更常出现
			i = _weighted(arr.map(func(c): return [6.0, 3.0, 1.2][Db.SKILLS[c.id].rar] * (2.5 if Db.SKILLS[c.id].has("fam") else 1.0)))
		elif k == "new":   # 已有系列的其他变体更常出现
			i = _weighted(arr.map(func(c): return 3.0 if has_fam(Db.WEAPONS[c.id].fam) else 1.0))
		out.append(arr[i])
		arr.remove_at(i)
		if arr.is_empty():
			by.erase(k)
	# 攻符还不到两张时，至少给一张新攻符：不然开局几场只能靠一把武器硬撑
	if run.weapons.size() < 2 and by.has("new") and not out.any(func(c): return c.kind == "new"):
		out[-1] = by["new"][_weighted(by["new"].map(func(c): return 3.0 if has_fam(Db.WEAPONS[c.id].fam) else 1.0))]
	var gifts := gift_pool() if prize else []
	while out.size() < n:
		out.append({"kind": "money", "id": ""} if gifts.is_empty() else gifts.pop_at(rng.randi_range(0, gifts.size() - 1)))
	return out

## 秘符栏满了以后，奖励里能拿来交换的：只出稀有和史诗，用不上的系列不出
func trades() -> Array:
	if run.skills.size() < run.max_skills or run.skills.is_empty():
		return []
	var out := []
	for id in Db.SKILLS:
		var d: Dictionary = Db.SKILLS[id]
		if d.rar >= 1 and not has(id) and skill_ok(id) and (not d.has("fam") or has_fam(d.fam)):
			out.append({"kind": "trade", "id": id})
	return out

## 攻符栏满了以后，拿来换的新攻符：只出和手上的牌同系列、有搭配的，不然换了也是白换
func trade_arms() -> Array:
	if run.weapons.size() < run.max_weapons:
		return []
	var out := []
	for id in Db.WEAPONS:
		if weapon(id) == null and Db.WEAPONS[id].get("chars", [run.char]).has(run.char) and synergy({"kind": "arm", "id": id}) != "":
			out.append({"kind": "arm", "id": id})
	return out

## 换来的攻符从 Lv2 起步（旧的只有 Lv1 就还是 Lv1），旧攻符的改造和觉醒不留
func trade_lv(old: Dictionary) -> int:
	return mini(2, old.lv)

## 没牌可抽时的小礼物：只放现在用得上的
const GIFTS := {
	"money": ["赛钱袋", "获得 25 钱", "钱"],
	"tea": ["热茶", "回复 1 心", "心"],
	"ward": ["护身符", "抵挡接下来 1 次被弹", "盾"],
	"spell": ["灵符", "符卡充能 +1 格", "符"],
	"acard": ["压在石头下的卡片", "随机得到 1 张能力卡", "卡"],
}
func gift_pool() -> Array:
	var ks := ["money"]
	if run.hearts < run.max_hearts and not rule("r_noheal"):
		ks.append("tea")
	if run.shield < 2:
		ks.append("ward")
	if run.bomb <= bomb_max() - 1.0 and not rule("r_nobomb"):
		ks.append("spell")
	if not off("acard") and ACard.held().size() < ACard.cap():
		ks.append("acard")
	return ks.map(func(k): return {"kind": k, "id": ""})

func apply_card(c: Dictionary) -> void:
	match c.kind:
		"new":
			run.weapons.append({"id": c.id, "lv": 1, "cd": 0.0})
			codex(c.id)
		"up":
			weapon(c.id).lv += 1
		"skill":
			add_skill(c.id)
		"mod":
			var w: Dictionary = weapon(c.id)
			if not w.has("mods"):
				w["mods"] = []
			w.mods.append(c.mod)
		"trade":   # 换掉哪一张由奖励界面问；机器人换掉最普通的
			var old: String = c.get("old", "")
			if old == "":
				var l: Array = run.skills.duplicate()
				l.sort_custom(func(a, b): return Db.SKILLS[a].rar < Db.SKILLS[b].rar)
				old = l[0]
			remove_skill(old)
			add_skill(c.id)
		"arm":
			var i := -1
			for k in run.weapons.size():
				var w2: Dictionary = run.weapons[k]
				if w2.id == c.get("old", "") or (not c.has("old") and w2.lv < 3 and i < 0):   # 机器人只换还没升满的
					i = k
			if i >= 0:
				run.weapons[i] = {"id": c.id, "lv": trade_lv(run.weapons[i]), "cd": 0.0}
				codex(c.id)
		"money":
			run.money += 25
		"tea":
			heal(1)
		"ward":
			run.shield += 1
		"spell":
			run.bomb = minf(bomb_max(), run.bomb + 1.0)
		"acard":
			ACard.gain(ACard.roll())

func card_text(c: Dictionary) -> String:
	if GIFTS.has(c.kind):
		return "%s\n%s" % [GIFTS[c.kind][0], GIFTS[c.kind][1]]
	if c.kind == "trade":
		var td: Dictionary = Db.SKILLS[c.id]
		return "交换·%s〔%s·%s〕\n%s" % [td.name, td.get("arch", "通用"), Db.RAR[td.rar], td.desc]
	if c.kind == "skill":
		var sd: Dictionary = Db.SKILLS[c.id]
		return "秘符·%s〔%s·%s〕\n%s" % [sd.name, sd.get("arch", "通用"), Db.RAR[sd.rar], sd.desc]
	var d: Dictionary = Db.WEAPONS[c.id]
	if c.kind == "arm":
		return "换攻符·%s〔%s〕\n%s" % [d.name, d.tag, d.desc[0]]
	if c.kind == "mod":
		return "改造·%s〔%s〕\n%s" % [d.name, Db.MODS[c.mod].name, Db.MODS[c.mod].desc]
	if c.kind == "new":
		return "新·%s〔%s〕\n%s" % [d.name, d.tag, d.desc[0]]
	var lv: int = weapon(c.id).lv + 1
	if lv >= 3 and d.has("br"):
		return "强化·%s Lv3\n二选一：%s / %s" % [d.name, d.br[0][0], d.br[1][0]]
	return "强化·%s Lv%d\n%s" % [d.name, lv, d.desc[lv - 1]]

## 这张卡和现有构筑怎么配合（奖励界面的金色小字）；没有就返回 ""
func synergy(c: Dictionary) -> String:
	if c.kind in ["skill", "trade"]:
		var sd: Dictionary = Db.SKILLS[c.id]
		if sd.has("fam"):
			var ns: Array = run.weapons.filter(func(w): return Db.WEAPONS[w.id].get("fam", "") == sd.fam).map(func(w): return Db.WEAPONS[w.id].name)
			if not ns.is_empty() and reso_hint(sd.fam) != "":
				return reso_hint(sd.fam)
			return "" if ns.is_empty() else "配合「%s」" % "」「".join(ns.slice(0, 2))
		var ar: String = sd.get("arch", "")
		if ar == "" or ar == "通用":
			return ""
		var n := 0
		for id in run.skills + run.relics:
			var d: Dictionary = Db.SKILLS.get(id, Db.RELICS.get(id, {}))
			if d.get("arch", "") == ar:
				n += 1
		return "" if n == 0 else "已有 %d 张%s牌" % [n, ar]
	if c.kind in ["new", "arm"]:
		var ph := pair_hint(c.id)
		if ph != "":
			return ph
		var f: String = Db.WEAPONS[c.id].get("fam", "")
		for w in run.weapons:
			if Db.WEAPONS[w.id].get("fam", "") == f:
				return reso_hint(f) if reso_hint(f) != "" else "和「%s」同系列" % Db.WEAPONS[w.id].name
	return ""

func relic_text(id: String) -> String:
	var d: Dictionary = Db.RELICS[id]
	return "宝具·%s〔%s〕\n%s" % [d.name, Db.RAR[d.rar], d.desc]

func card_icon(c: Dictionary) -> Dictionary:
	if GIFTS.has(c.kind):
		return {"tile": "tile_0", "tex": "coin"}
	if c.kind in ["skill", "trade"]:
		return {"tile": "tile_%d" % Db.SKILLS[c.id].rar, "glyph": Db.SKILLS[c.id].g}
	return {"tile": "tile_1" if c.kind == "mod" else "tile_w", "tex": Db.WEAPON_ICON.get(c.id, c.id)}

func relic_icon(id: String) -> Dictionary:
	return {"tile": "tile_%d" % mini(2, Db.RELICS[id].rar), "tex": "relic_" + id, "full": true}

## 给随机一张符札装上随机改造；返回说明文字（没有可装的返回 ""）
func random_mod() -> String:
	var c := card_pool().filter(func(x): return x.kind == "mod")
	if c.is_empty():
		return ""
	var pick: Dictionary = c[rng.randi_range(0, c.size() - 1)]
	apply_card(pick)
	return "%s 获得改造〔%s〕：%s" % [Db.WEAPONS[pick.id].name, Db.MODS[pick.mod].name, Db.MODS[pick.mod].desc]

## 符札的显示名：封魔针3〔贯通·连射〕
func weapon_label(w: Dictionary) -> String:
	var s := "%s%d" % [Db.WEAPONS[w.id].name, w.lv]
	if w.lv >= 3 and w.get("br", -1) >= 0 and Db.WEAPONS[w.id].has("br"):
		s += "·" + Db.WEAPONS[w.id].br[w.br][0]
	var ms: Array = w.get("mods", [])
	if not ms.is_empty():
		s += "〔" + "·".join(ms.map(func(m): return Db.MODS[m].name)) + "〕"
	return s

func upgradable() -> Array:
	return run.weapons.filter(func(w): return w.lv < 3)
