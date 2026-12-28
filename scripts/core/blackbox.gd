class_name Blackbox
extends RefCounted
## 出错记录：真机上看不到控制台，把脚本报错和「上次不正常退出」留在文件里，
## 图鉴 → 战绩里和战斗记录一起复制出来。单独存一个文件，不碰存档。

const PATH := "user://errors.txt"
const ALIVE := "user://alive.txt"
const LOG := "user://logs/godot.log"
const KEEP := 40

static var _seen := {}      # 这一次运行里已经记过的
static var crashed := ""    # 上次停在哪（正常切后台、退出时是空的）

## 刚启动时：看看上次是不是停在半路，再把上次日志里的报错收进来
static func boot(ver: String) -> void:
	crashed = _read(ALIVE).strip_edges()
	if crashed != "":
		_add(["%s 上次没有正常退出，停在「%s」" % [_stamp(ver), crashed]])
	var dir := DirAccess.open("user://logs")
	if dir != null:   # 引擎启动时把上次的日志改名成带日期的，最新的一份就是上次的
		var olds: Array = Array(dir.get_files()).filter(func(f): return f != "godot.log" and f.ends_with(".log"))
		olds.sort()
		if not olds.is_empty():
			_add(errors_in(_read("user://logs/" + olds[-1])))

## 记下现在在哪个界面；切后台或退出时传空字串
static func at(where: String) -> void:
	if where == "":
		if FileAccess.file_exists(ALIVE):
			DirAccess.remove_absolute(ALIVE)
		return
	var f := FileAccess.open(ALIVE, FileAccess.WRITE)
	if f != null:
		f.store_string(where)

## 日志里的报错：一条报错一行，后面跟出错的地方；一样的只留一次
static func errors_in(text: String) -> Array:
	var out := []
	var lines := text.split("\n")
	for i in lines.size():
		var l := lines[i].strip_edges()
		if not (l.begins_with("SCRIPT ERROR") or l.begins_with("ERROR") or l.begins_with("USER ERROR")):
			continue
		if l.contains("still in use at exit") or l.contains("leaked at exit"):   # 退出时的收尾提示，不是毛病
			continue
		var s := l
		if i + 1 < lines.size() and lines[i + 1].strip_edges().begins_with("at:"):
			s += "  " + lines[i + 1].strip_edges()
		if s not in out:
			out.append(s)
	return out

## 复制给开发者的部分；没有出过错就是空的
static func report() -> String:
	_add(errors_in(_read(LOG)))
	return _read(PATH).strip_edges()

static func clear() -> void:
	if FileAccess.file_exists(PATH):
		DirAccess.remove_absolute(PATH)

static func _add(lines: Array) -> void:
	var old := Array(_read(PATH).split("\n", false))
	var n := old.size()
	for l in lines:
		if not _seen.has(l) and l not in old:
			old.append(l)
		_seen[l] = true
	if old.size() == n:
		return
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f != null:
		f.store_string("\n".join(old.slice(-KEEP)))

static func _read(path: String) -> String:
	if not FileAccess.file_exists(path):
		return ""
	var f := FileAccess.open(path, FileAccess.READ)
	return "" if f == null else f.get_as_text()

static func _stamp(ver: String) -> String:
	return "%s %s" % [Time.get_datetime_string_from_system(false, true).substr(5, 11), ver]
