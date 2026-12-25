extends Node
## 开发用：每个角色专属事件走一遍并截图（--evtest），每个选项都执行一次，检查有没有脚本错误
var t := 0.0
var step := 0
var steps := []
func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/ev")
	var from := 999   # --from=n：改测第 n 个以后的公共事件，角色轮流换
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--from="):
			from = int(a.substr(7))
	for ei in Db.EVENTS.size():
		var e: Dictionary = Db.EVENTS[ei]
		if e.has("who") != (from == 999) or (from != 999 and ei < from):
			continue
		var who: String = e.get("who", Db.CHARS.keys()[ei % Db.CHARS.size()])
		for i in e.choices.size():
			steps.append(func():
				G.new_run(who)
				G.run.weapons[0].merge({"lv": 3, "br": 1}, true)
				G.run.money = 200
				G.main.goto("event", {"id": e.title})
				while G.main.screen._next_btn != null:
					G.main.screen._next_line())
			if i == 0:
				steps.append(func(): get_viewport().get_texture().get_image().save_png("/tmp/ev/%s_%d_a.png" % [who, step]))
			steps.append(func(): G.main.screen._choose(e.choices[i]))
			if i == 0:
				steps.append(func(): get_viewport().get_texture().get_image().save_png("/tmp/ev/%s_%d_b.png" % [who, step]))
func _process(dt: float) -> void:
	t += dt
	if t < 0.35:
		return
	t = 0.0
	if step >= steps.size():
		print("EVTEST 完成 ", steps.size())
		get_tree().quit()
		return
	step += 1
	steps[step - 1].call()
