extends Node
## 开发用：跟着机器人走一整局，每换一个画面拍一张（--autotest --fast --runs=1 --seed= --char= --ch4 --human --tourtest [--menus [--snap]] [--dir=]）→ /tmp/tour/编号_画面.png
var n := 0
var last = null
var t := 0.0
var dir := "/tmp/tour"
var shot := false
var seen := 0
var labels := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 100
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--dir="):
			dir = a.trim_prefix("--dir=")
	DirAccess.make_dir_recursive_absolute(dir)
	RenderingServer.render_loop_enabled = false
	if "--menus" in OS.get_cmdline_user_args():
		menus = true
		_menus.call_deferred()

## 找叠在一起的字：两个标签的字的范围相交就报出来（弹出层单独算一组）
func overlap() -> void:
	var groups := {}
	_collect(G.main.screen, "", groups)
	seen += 1
	_check(groups, G.main.screen_name)

func _check(groups: Dictionary, tag: String) -> void:
	labels += groups.values().reduce(func(a, x): return a + x.size(), 0)
	for g in groups:
		var l: Array = groups[g]
		for i in l.size():
			if l[i][0].end.x > G.FIELD_W + 1.0 or l[i][0].position.x < -1.0:
				print("TOURTEST 出界 %s：「%s」 %s" % [tag, l[i][1].left(24), l[i][0]])
			if g == "" and DisplayServer.get_name() != "headless" and l[i][0].end.y > G.field_h() + 4.0:
				print("TOURTEST 出底 %.0f %s：「%s」 %s" % [G.field_h(), tag, l[i][1].left(24), l[i][0]])
			for j in range(i + 1, l.size()):
				var r: Rect2 = l[i][0].intersection(l[j][0])
				if r.size.x > 3.0 and r.size.y > 1.0:
					print("TOURTEST 叠字 %s：「%s」和「%s」 %s" % [tag, l[i][1].left(24).replace("\n", "/"), l[j][1].left(24).replace("\n", "/"), r])

func _collect(n: Node, g: String, out: Dictionary) -> void:
	if n is CanvasItem and not n.visible:
		return
	if n is CanvasLayer or n is UI.Scroll:
		g += "/" + str(n.get_instance_id())
	var txt: String = n.text if n is Label or n is Button else ""
	if txt.strip_edges() != "":
		var sz: int = n.get_theme_font_size("font_size")
		var f: Font = n.get_theme_font("font")
		var w := 0.0
		var ls := txt.split("\n")
		for s in ls:
			w = maxf(w, f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x)
		var lh: float = f.get_height(sz) + (n.get_theme_constant("line_spacing") if n is Label else 0)
		var h: float = ls.size() * lh
		var p: Vector2 = n.global_position
		var al: int = n.horizontal_alignment if n is Label else n.alignment
		p.x += 0.0 if al == HORIZONTAL_ALIGNMENT_LEFT else (n.size.x - w) * (0.5 if al == HORIZONTAL_ALIGNMENT_CENTER else 1.0)
		if n is Button or (n is Label and n.vertical_alignment == VERTICAL_ALIGNMENT_CENTER):
			p.y += (n.size.y - h) / 2.0
		out.get_or_add(g, []).append([Rect2(p.x, p.y + f.get_ascent(sz) - sz * 0.88, w, h - lh + sz), txt])
	for c in n.get_children():
		_collect(c, g, out)

## --menus：把标题那边的每个画面打开，再把上面的按钮逐个点一遍（全解锁和新存档各一遍）
const MENUS := ["title", "chars", "codex", "gallery", "photos", "rules", "forge"]
const SKIP := ["清空", "删", "退出", "复制", "粘贴", "导"]
var menus := false

func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout

func _btns(n: Node) -> Array:
	var out := []
	for c in n.get_children():
		if c is Button and c.visible and not c.disabled:
			out.append(c)
		elif c is Control or c is Node2D or c is CanvasLayer:
			out += _btns(c)
	return out

func _taps(n: Node) -> Array:
	var out := []
	for c in n.get_children():
		if c is UI.Scroll:
			out += c.taps
	return out

func _overs() -> Array:
	return get_tree().get_nodes_in_group("overlay")

func _reset() -> void:
	G.practice = {}
	get_tree().paused = false
	for o in _overs():
		o.queue_free()

func _full() -> void:
	for k in Db.ACH: G.meta.ach[k] = true
	for k in Db.CHARS: G.meta.chars[k] = true
	for d in [Db.WEAPONS, Db.SKILLS, Db.RELICS]:
		for k in d: G.codex(k)
	for k in Db.BOSSES:
		G.see(k)
		for ph in Db.BOSSES[k].phases:
			if ph.name != "":
				G.meta.spells[ph.name] = {"t": 12, "g": 3}

func _menus() -> void:
	await _wait(0.5)
	for full in [false, true]:
		if full:
			_full()
		for m in MENUS:
			if not G.main.SCREENS.has(m):
				continue
			_reset()
			G.main.goto(m)
			await _wait(1.0)
			last = G.main.screen
			look(m)
			await _snap(m)
			var n := _btns(last).size()
			for i in mini(n, 26):
				_reset()
				G.main.goto(m)
				await _wait(0.45)
				var bs := _btns(G.main.screen)
				if i >= bs.size():
					break
				var txt: String = bs[i].text.replace("\n", "/")
				if SKIP.any(func(s): return txt.contains(s)):
					continue
				bs[i].pressed.emit()
				await _wait(0.7)
				look(m + " → " + txt.left(10))
				await _snap(m)
				if _overs().is_empty() and G.main.screen_name == m:   # 翻到别的页了：再挑几格点开看详情
					var k := i
					var tn := _taps(G.main.screen).size()
					for q in (mini(tn, 14) if full else mini(tn, 3)):
						_reset()
						G.main.goto(m)
						await _wait(0.4)
						bs = _btns(G.main.screen)
						if k >= bs.size():
							break
						bs[k].pressed.emit()
						await _wait(0.3)
						var tp := _taps(G.main.screen)
						if tp.is_empty():
							break
						tp[(q * 37 + k * 5) % tp.size()][1].call()
						await _wait(0.6)
						look("%s → %s → 第 %d 格" % [m, txt.left(10), (q * 37 + k * 5) % tp.size()])
	print("TOURTEST 菜单完成")
	get_tree().quit()

## --menus --snap：标题那边的每个画面也拍下来
func _snap(tag: String) -> void:
	if not "--snap" in OS.get_cmdline_user_args():
		return
	RenderingServer.render_loop_enabled = true
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/m%03d_%s.png" % [dir, n, tag])
	n += 1
	RenderingServer.render_loop_enabled = false

func look(tag: String) -> void:
	var g := {}
	_collect(G.main.screen, "", g)
	for o in _overs():
		_collect(o, "ov", g)
	seen += 1
	_check(g, tag)

func _process(dt: float) -> void:
	if shot or menus:
		return
	if G.main.screen != last:
		last = G.main.screen
		t = 0.0
		for c in G.main.get_children():   # 让机器人等画面淡入完再点
			if c.has_method("note"):
				c.step_t = -0.9
	if t < 0.0 or last == null:
		return
	t += dt
	if t > (6.0 if G.main.screen_name == "battle" else 0.8):
		t = -1.0
		last.show()
		overlap()
		if DisplayServer.get_name() == "headless":
			return
		shot = true
		last.show()
		RenderingServer.render_loop_enabled = true
		RenderingServer.frame_post_draw.connect(func():
			get_viewport().get_texture().get_image().save_png("%s/%03d_%s.png" % [dir, n, G.main.screen_name])
			n += 1
			RenderingServer.render_loop_enabled = false
			shot = false, CONNECT_ONE_SHOT)

func _exit_tree() -> void:
	print("TOURTEST 看了 %d 个画面、%d 段字" % [seen, labels])
