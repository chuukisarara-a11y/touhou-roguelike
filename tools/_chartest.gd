extends Node
## 开发用：某个角色线的界面与符卡截图（--chartest --char=remilia），存到 /tmp/ch_*.png
var t := 0.0
var step := 0
var steps := []
var ch := "marisa"
func snap(n: String) -> void:
	get_viewport().get_texture().get_image().save_png("/tmp/ch_%s_%s.png" % [ch, n])
func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--char="):
			ch = a.trim_prefix("--char=")
	G.dev_god = true
	for k in Db.CHARS:
		G.meta.chars[k] = true
	G.meta["dev_char"] = ch
	G.meta.asc[ch] = 1   # 看第二套装备
	G.meta["kit_pick"] = {ch: 1}
	steps.append([0.5, func(): G.main.goto("chars"); G.main.screen._swap_kit(ch); G.main.screen._swap_kit(ch)])
	steps.append([0.9, func():
		var sc = G.main.screen.get_children().filter(func(c): return c is UI.Scroll)[0]
		sc.content.position.y = -maxf(0.0, sc.content_h - sc.size.y)])
	steps.append([0.3, func(): snap("0chars"); G.main.dev_start_chapter(1)])
	var rt: Dictionary = Db.CHARS[ch].route
	for c in [1, 2]:
		var boss: String = rt[c].boss if rt.has(c) else Db.CHAPTERS[c].boss
		steps.append([0.9, func(): snap("%dmap" % c); G.main.goto("talk", {"boss": boss, "kind": "boss"})])
		steps.append([0.9, func(): snap("%dtalk" % c); G.main.goto("battle", {"kind": "boss", "boss": boss})])
		steps.append([5.0, func(): snap("%dboss" % c); G.run.bomb = 2.0; G.main.screen.use_bomb()])
		steps.append([1.0, func(): snap("%dbomb" % c)])
		steps.append([0.1, func(): G.main.dev_start_chapter(c + 1)])
	steps.append([0.5, func(): G.main.goto("event")])
	steps.append([1.0, func(): snap("event"); get_tree().quit()])
func _process(dt: float) -> void:
	t += dt
	if step < steps.size() and t >= steps[step][0]:
		t = 0.0
		step += 1
		steps[step - 1][1].call()
