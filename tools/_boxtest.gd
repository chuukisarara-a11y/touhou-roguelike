extends Node
## 开发用：出错记录和自动减特效（--boxtest）
var bad := 0

func _ready() -> void:
	run.call_deferred()

func check(ok: bool, what: String) -> void:
	if not ok:
		bad += 1
	print("BOX ", "通过 " if ok else "失败 ", what)

func run() -> void:
	var keep := Blackbox.report()
	Blackbox.clear()
	Blackbox._seen.clear()
	var text := "普通的一行\nSCRIPT ERROR: Invalid access to property 'x'\n          at: foo (res://a.gd:12)\nERROR: 2 resources still in use at exit\n   at: clear\nSCRIPT ERROR: Invalid access to property 'x'\n          at: foo (res://a.gd:12)\n"
	var es := Blackbox.errors_in(text)
	check(es.size() == 1 and es[0].ends_with("res://a.gd:12)"), "从日志里挑出报错，重复的只留一次")
	Blackbox._add(es)
	Blackbox._add(es)
	check(Blackbox._read(Blackbox.PATH).split("\n", false).size() == 1, "同一条不重复写")
	for i in 60:
		Blackbox._add(["ERROR: 第 %d 条" % i])
	check(Blackbox._read(Blackbox.PATH).split("\n", false).size() == Blackbox.KEEP, "最多留 %d 条" % Blackbox.KEEP)
	Blackbox.clear()
	push_error("BOX 故意报的错")   # 真的报一次错，看日志里收不收得到
	await get_tree().create_timer(0.3).timeout
	check(Blackbox.report().contains("故意报的错"), "真的报错能收进记录")
	G.new_run("reimu")
	G.run.pos = 0
	G.main.goto("battle", {"kind": "boss", "boss": "cirno"})
	check(Blackbox._read(Blackbox.ALIVE).contains("cirno"), "记着现在在哪：" + Blackbox._read(Blackbox.ALIVE))
	Blackbox.boot(G.VER)   # 没有正常退出就又启动了
	check(Blackbox.crashed.contains("cirno") and Blackbox.report().contains("没有正常退出"), "认得出上次意外退出")
	G.main._notification(NOTIFICATION_APPLICATION_PAUSED)
	Blackbox.boot(G.VER)
	check(Blackbox.crashed == "", "切到后台再被清掉，不算意外")
	G.main._notification(NOTIFICATION_APPLICATION_RESUMED)
	check(Blackbox._read(Blackbox.ALIVE).begins_with("battle"), "切回来接着记")
	check(load("res://scripts/screens/codex.gd").play_report().contains("【出错】"), "复制出来的文字里有出错记录")
	var b = G.main.screen
	OS.delay_msec(1)
	G.lite = 0
	G.bot = false
	for i in 60:
		b._ease_load(1.0 / 60.0)
	check(G.lite == 0, "跑得动就不减特效")
	if "--lite" in OS.get_cmdline_user_args():
		for i in 200:
			b._ease_load(1.0 / 30.0)
		check(G.lite == 2, "一直跑不动，减到第二档为止：%d" % G.lite)
		await get_tree().create_timer(0.5).timeout
	G.lite = 0
	Blackbox.clear()
	Blackbox.at("")
	if keep != "":
		Blackbox._add([keep])
	print("BOXTEST 结束，失败 ", bad)
	get_tree().quit()
