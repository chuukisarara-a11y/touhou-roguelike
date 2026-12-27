class_name Endings
## 结局收集（v0.95）：哪一局算哪个结局、插图和正文。看过的记在 meta["ends"]，键是「角色:结局」。

## [编号, 名字, 没看过时的提示]
const LIST := [
	["bamboo", "竹林里的公主", "第三章走迷途竹林，打赢辉夜，碎片没凑齐"],
	["eirin", "月之头脑", "第三章走迷途竹林，打赢永琳，碎片没凑齐"],
	["moon", "静海的归途", "第三章走寂静月都，碎片没凑齐"],
	["beast", "畜生界的出口", "第三章走畜生界，碎片没凑齐"],
	["gap", "境界拨回原位", "凑齐碎片，终章走境界的缝隙"],
	["back", "门关上以后", "凑齐碎片，终章走后户之国"],
	["castle", "翻回正面的城", "凑齐碎片，终章走辉针城"],
	["extra", "Extra 关·竹林深处", "打通 Extra 关「竹林深处」"],
	["extra2", "Extra 关·地狱", "打通 Extra 关「地狱」"],
	["extra3", "Extra 关·夜空", "打通 Extra 关「夜空」"],
	["extra4", "Extra 关·仙界", "打通 Extra 关「仙界」"],
	["extra5", "Extra 关·灵长园", "打通 Extra 关「灵长园」"],
	["extra6", "Extra 关·虚构都市", "打通 Extra 关「虚构都市」"],
]
const MAIN := 7   # 前七个是一般流程的，后面是 Extra 关
const EXTRA_PIC := {"extra": "end_normal", "extra2": "end_hell", "extra3": "end_heian", "extra4": "end_senkai", "extra5": "end_primate", "extra6": "end_mirage"}

## 这一局打赢了，看到的是哪个结局；没有结局的（普通连战）返回空
static func of_run(true_end: bool) -> String:
	var run: Dictionary = G.run
	if run.has("rush"):
		return G.rush_key() if G.is_extra() else ""
	var way: String = run.get("way", "")
	if true_end:
		return "castle" if way == "castle" else "back" if way == "back" or run.get("alt_boss", false) else "gap"
	return way if way in ["moon", "beast"] else "eirin" if run.get("alt_boss", false) else "bamboo"

static func text(c: String, id: String) -> String:
	match id:
		"eirin": return Db.END_EIRIN[c]
		"moon": return Moon.END[c]
		"beast": return Beast.END[c]
		"gap": return Db.CHARS[c].end
		"back": return Db.END_OKINA[c]
		"castle": return Castle.END[c]
		"extra": return Db.EXTRA_END[c]
		"extra2": return Db.EXTRA2_END[c]
		"extra3": return Db.EXTRA3_END[c]
		"extra4": return Db.EXTRA4_END[c]
		"extra5": return Db.EXTRA5_END[c]
		"extra6": return Mirage.END[c]
	return Db.CHARS[c].end_normal

static func pic(c: String, id: String) -> String:
	if EXTRA_PIC.has(id):
		return EXTRA_PIC[id]
	match id:
		"gap": return "end_" + c
		"back", "castle": return "end_%s_%s" % [id, c]
		"moon", "beast": return "end_" + id
	return "end_normal"

static func seen(c: String, id: String) -> bool:
	return G.meta.get("ends", {}).get(c + ":" + id, false)

## 一个角色看过几个；all = 连 Extra 关一起算
static func count(c: String, all := true) -> int:
	return LIST.slice(0, LIST.size() if all else MAIN).filter(func(e): return seen(c, e[0])).size()

static func total() -> int:
	return G.meta.get("ends", {}).size()

## 记下这次的结局。返回是不是第一次看到
static func note(true_end: bool) -> bool:
	var id := of_run(true_end)
	if id == "" or seen(G.run.char, id):
		return false
	G.meta.get_or_add("ends", {})[G.run.char + ":" + id] = true
	G.save_meta()
	if total() >= 10:
		G.ach("ends10")
	if count(G.run.char, false) >= MAIN:
		G.ach("ends7")
	return true
