extends Node
## 开发用：假装顶上有刘海（--notchtest --notch=24），用真的点击和拖动检查画面和手指有没有一起挪。截图 /tmp/notch/
var bad := 0
func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/notch")
	G.dev_god = true
	await _w(0.8)
	_ok("让出来的高度", G.notch > 0.0 and is_equal_approx(G.field_h() + G.notch, get_viewport().get_visible_rect().size.y))
	await _snap("title")
	var b := _btn(G.main.screen, "设置")
	await _tap(b.global_position + b.size / 2.0)
	_ok("点得到设置", get_tree().get_nodes_in_group("overlay").size() == 1)
	await _snap("settings")
	var off := _btn(get_tree().get_nodes_in_group("overlay")[0].panel, "避开刘海")
	await _tap(off.global_position + off.size / 2.0)
	await _w(0.6)
	_ok("关得掉", G.notch == 0.0 and get_tree().get_nodes_in_group("overlay").is_empty())
	await _snap("title_off")
	G.meta.settings["notch"] = true
	G.main.apply_notch()
	await _w(0.4)
	G.new_run()
	G.main.goto("map")
	await _w(0.8)
	await _snap("map")
	G.main.goto("battle", {"kind": "boss"})
	await _w(3.0)
	var bt = G.main.screen
	_ok("场地高度", is_equal_approx(bt.field_h, G.field_h()))
	var p0: Vector2 = bt.player.position
	_touch(Vector2(100, 250), true)
	var d := InputEventScreenDrag.new()
	d.position = _win(Vector2(120, 230))
	d.relative = Vector2(20, -20) * _k()
	Input.parse_input_event(d)
	await _w(0.3)
	_touch(Vector2(120, 230), false)
	var mv: Vector2 = bt.player.position - p0
	_ok("拖动 %s" % mv, mv.x > 8.0 and mv.y < -8.0)
	await _snap("boss")
	_touch(Vector2(G.FIELD_W - 12.0, 12.0), true)
	await _w(0.4)
	_ok("点得到暂停", get_tree().paused)
	await _snap("pause")
	print("NOTCHTEST 失败 %d 条" % bad)
	get_tree().quit()

func _k() -> float:
	return get_tree().root.size.x / G.FIELD_W
func _win(p: Vector2) -> Vector2:
	return (p + Vector2(0, G.notch)) * _k()
func _touch(p: Vector2, on: bool) -> void:
	var a := InputEventScreenTouch.new()
	a.position = _win(p)
	a.pressed = on
	Input.parse_input_event(a)
func _tap(p: Vector2) -> void:
	for pr in [true, false]:
		var a := InputEventMouseButton.new()
		a.position = _win(p)
		a.global_position = a.position
		a.button_index = MOUSE_BUTTON_LEFT
		a.pressed = pr
		Input.parse_input_event(a)
	await _w(0.6)
func _btn(n: Node, text: String) -> Button:
	for c in n.find_children("*", "Button", true, false):
		if c.text.begins_with(text):
			return c
		for l in c.find_children("*", "Label", true, false):
			if l.text.begins_with(text):
				return c
	return null
func _ok(what: String, ok: bool) -> void:
	if not ok:
		bad += 1
		print("NOTCHTEST 失败 ", what)
func _w(s: float) -> void:
	await get_tree().create_timer(s).timeout
func _snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/notch/%s.png" % n)
