extends Node
## 开发用：长短屏幕上，各个界面的按钮会不会掉出屏幕底、是不是挤在上半截（--talltest，要画面）。图在 /tmp/tall_*.png
## 长屏：xvfb-run -s "-screen 0 500x1111x24" godot … --resolution 500x1111 -- --talltest --lowdraw
var bad := 0
var n := 0

func _ready() -> void:
	await _wait(0.6)
	var long := "这一场打得很好，对手把压箱底的东西都拿出来给你了，还多说了两句话。"
	var list := [
		["reward", {"kind": "battle", "no_hit": true, "earned": 14}],
		["reward", {"kind": "elite", "no_hit": true, "earned": 14, "shard": true}],
		["reward", {"kind": "elite", "no_hit": true, "earned": 14, "shard": true, "shard_say": long, "aura": long, "raid": long, "bet": long, "vamp": true}],
		["reward", {"kind": "boss", "boss_id": "sakuya", "no_hit": true, "earned": 40, "loot": "l_watch"}],
		["rest", {}], ["chest", {}], ["trial", {}],
		["trial", {"id": Db.TRIALS.keys()[0], "rank": 2, "hard": true, "text": "被弹 0 次"}],
		["event", {}], ["event", {"id": "gap"}], ["shop", {}], ["ally", {}], ["fair", {}], ["fork", {}], ["night", {}],
	]
	for it in list:
		_new()
		G.main.goto(it[0], it[1])
		await _wait(0.8)
		await _look(it[0])
		var s = G.main.screen
		if it[0] == "event":
			while is_instance_valid(s) and s._next_btn != null:
				s._next_line()
			await _wait(0.5)
			await _look("event选项")
		if it[0] == "chest":
			for id in s.BOXES:
				_new()
				G.run.money = 500
				G.add_relic("tea")
				G.main.goto("chest")
				await _wait(0.1)
				G.main.screen.take(id)
				await _wait(0.6)
				await _look("chest_" + id)
	for e in Db.EVENTS:   # 每个事件：说完话、每个选项选完
		_new()
		G.run.money = 500
		G.main.goto("event", {"id": e.title})
		await get_tree().process_frame
		var s = G.main.screen
		while s._next_btn != null:
			s._next_line()
			if s._next_btn != null:
				_bounds(e.title)
		await get_tree().process_frame
		_bounds(e.title)
		s._choose(s.choices()[0])
		await get_tree().process_frame
		_bounds(e.title + "（选完）")
	print("TALLTEST 完成，屏幕高 %.0f，%d 处有问题" % [G.field_h(), bad])
	get_tree().quit()

func _new() -> void:
	G.new_run("reimu")
	G.next_chapter()
	G.run.pos = 0
	G.run.money = 120
	G.run.hearts = 2
	G.run.weapons = [{"id": "amulet", "lv": 2, "cd": 0.0}, {"id": "needle", "lv": 1, "cd": 0.0}]

func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout

func _look(tag: String) -> void:
	n += 1
	_bounds(tag)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/tall_%02d_%s.png" % [n, tag])

## 按钮（和列表框）最下面一条边要在屏幕里
func _bounds(tag: String) -> void:
	var low := 0.0
	for c in G.main.screen.find_children("*", "Control", true, false):
		if c.is_queued_for_deletion() or not c.is_visible_in_tree() or not (c is Button or c is UI.Scroll):
			continue
		var p: Node = c.get_parent()
		while p != null and not p is UI.Scroll:
			p = p.get_parent()
		if p == null:   # 列表里面的可以拖，不算
			low = maxf(low, c.global_position.y + c.size.y)
	if low > G.field_h() + 0.5:
		bad += 1
		print("TALLTEST 失败 %s：最下面到 %.0f，屏幕高 %.0f" % [tag, low, G.field_h()])
