extends Node
## 开发用：每个角色专属事件走一遍并截图（--evtest），每个选项都执行一次，检查有没有脚本错误
var t := 0.0
var step := 0
var steps := []
func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/ev")
	for e in Db.EVENTS:
		if not e.has("who"):
			continue
		for i in e.choices.size():
			steps.append(func():
				G.new_run(e.who)
				G.run.money = 200
				G.main.goto("event", {"id": e.title})
				while G.main.screen._next_btn != null:
					G.main.screen._next_line())
			if i == 0:
				steps.append(func(): get_viewport().get_texture().get_image().save_png("/tmp/ev/%s_%d_a.png" % [e.who, step]))
			steps.append(func(): G.main.screen._choose(e.choices[i]))
			if i == 0:
				steps.append(func(): get_viewport().get_texture().get_image().save_png("/tmp/ev/%s_%d_b.png" % [e.who, step]))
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
