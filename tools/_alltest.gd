extends Node
## 开发用：全部解锁时的图鉴 / 立绘 / 选人 / 开发者菜单截图（--alltest），存到 /tmp/all/
var t := 0.0
var step := 0
var steps := []
func shot(n: String) -> void:
	get_viewport().get_texture().get_image().save_png("/tmp/all/%s.png" % n)
func bottom() -> void:
	for sc in G.main.screen.get_children():
		if sc is UI.Scroll:
			sc.content.position.y = -maxf(0.0, sc.content_h - sc.size.y)
func scroll(d: float) -> void:
	for sc in G.main.screen.get_children():
		if sc is UI.Scroll:
			sc.content.position.y = -d
func close_all() -> void:
	for o in get_tree().get_nodes_in_group("overlay"):
		o.queue_free()
func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/all")
	for id in Db.WEAPONS.keys() + Db.SKILLS.keys() + Db.RELICS.keys():
		G.meta.codex[id] = true
	for id in Db.ACH: G.meta.ach[id] = true
	for id in Db.CHARS: G.meta.chars[id] = true
	for id in UI.GALLERY: G.meta.seen[id] = true
	for k in Db.BOSSES:
		for ph in Db.BOSSES[k].phases:
			G.meta.spells[k + ":" + ph.name] = {"try": 3, "cap": 1}
	G.meta["last_char"] = "renko"
	G.meta.dev = true
	var add := func(n: String, f: Callable):
		steps.append(f)
		steps.append(func(): shot(n))
	add.call("title", func(): G.main.goto("title"))
	add.call("gallery", func(): G.main.goto("gallery"))
	add.call("gallery_b", bottom)
	for i in 6:
		add.call("codex%d" % i, func(): G.main.goto("codex"); if i < 5: G.main.screen.tab = i; G.main.goto("codex"))
		add.call("codex%d_b" % i, bottom)
	for k in 5:   # 攻符整页
		add.call("weapon%d" % k, func(): G.main.goto("codex"); G.main.screen.tab = 1; G.main.goto("codex"); scroll(k * 260.0))
	for who in Db.CHARS:
		add.call("dev_" + who, func(): close_all(); G.main.goto("title"); Dev._pick_route_boss(G.main.screen, who))
	add.call("dev_pick", func(): close_all(); Dev._pick_boss(G.main.screen))
	add.call("rest", func(): close_all(); G.new_run("mokou"); G.main.goto("rest"))
func _process(dt: float) -> void:
	t += dt
	if t < 0.5:
		return
	t = 0.0
	if step >= steps.size():
		get_tree().quit()
		return
	steps[step].call()
	step += 1
