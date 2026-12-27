extends Node
## 开发用：十九个地方的地利各触发一遍（--groundtest [--only=lake]）→ /tmp/ground/*.png
var bad := 0
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("GROUNDTEST 失败 ", s)
func snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/ground/%s.png" % n)
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func _ready() -> void:
	run.call_deferred()

## 哪个角色、哪一章、哪条路能走到这个背景
func find(bg: String) -> Array:
	for c in Db.CHARS:
		for ch in [1, 2, 3, 4]:
			for r in G.routes(ch, c):
				if r[1].bg == bg:
					return [c, ch, r[0]]
	return []

func run() -> void:
	G.dev_god = true
	DirAccess.make_dir_recursive_absolute("/tmp/ground")
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.trim_prefix("--only=")
	for id in Ground.LIST:
		if only != "" and id != only:
			continue
		var f := find(id)
		ok(not f.is_empty(), id + " 走不到")
		if f.is_empty():
			continue
		G.new_run(f[0])
		G.run["way"] = f[2]
		for i in f[1] - 1:
			G.next_chapter()
		G.run["way"] = f[2]
		G.run.weapons = [{"id": "amulet", "lv": 2, "br": -1, "cd": 0.0}]
		for n in G.run.map:
			n.erase("rd"); n.erase("wx")
		G.run.pos = G.run.map.find(G.run.map.filter(func(n): return n.type == "battle")[0])
		G.run.bomb = 0.0
		G.main.goto("battle", {"kind": "battle"})
		var b = G.main.screen
		await wait(0.3)
		var g: Ground = b.ground
		ok(g.id == id, "%s 变成了 %s" % [id, g.id])
		g.cd = 0.0
		await wait(1.0)
		ok(not g.os.is_empty(), id + " 没有出现")
		if g.os.is_empty():
			continue
		await snap(id + "_bg")
		for i in 40:   # 撒一些敌弹，看挡弹、变慢、清弹
			b.bullets.add(Vector2(randf() * G.FIELD_W, randf_range(90, 260)), Vector2(0, 14), i % 3, i % 8)
		await wait(0.3)
		await snap(id + "_0")
		var o: Dictionary = g.os[0]
		match g.d.kind:
			"floe":
				o.p.x = G.FIELD_W / 2.0
				for i in Ground.FLOE_HP + 4:
					b.bullets.add(o.p + Vector2(randf_range(-15, 15), 0), Vector2.ZERO, 0, 1)
			"shoot":
				o.k = Ground.NEED
			"neon":
				b.player.position = Vector2(G.FIELD_W * (0.25 + 0.5 * o.p.x), b.field_h * 0.75)
			"vent":
				b.enemies.spawn("fairy", {"type": "drift", "pos": Vector2(o.p.x, 90), "vel": Vector2.ZERO}, 50.0)
			"draft":
				b.player.position = Vector2(o.p.x, b.field_h * 0.75)
			_:
				if id == "moon":
					b.bullets.add(o.p + Vector2(10, -10), Vector2(0, 5), 1, 1)
				b.player.position = o.p
		await wait(0.35)
		await snap(id + "_1")
		await wait(1.6)
		ok(g.used > 0, id + " 触发不了")
		if g.d.kind == "neon" or id == "garden" or g.d.kind == "draft":
			ok(G.ground > 0.2, id + " 没有加伤害")
		if id == "castle":
			ok(b.player.small, "没有变小")
		if id == "rendaino":
			ok(g.wisps > 0 or g.used > 0, "鬼火没有跟上")
		for i in 300:   # 放着不管，也要自己消失、自己再来
			g.tick(0.1)
		G.run.skills.append("g_use")
		b.add_bomb(-9.0)
		var bm: float = G.run.bomb
		g._use({"p": b.player.position})
		g.tick(0.01)
		ok(G.run.bomb > bm + 0.05 and g.wind_t > 6.0 and G.ground >= 0.25, "借地生风没有生效")
		b.kind = "boss"
		var g2 := Ground.new()
		g2.setup(b)
		ok(g2.id == "", "Boss 战也有地利")
		G.run.skills.append("g_more")
		G.run.relics.append("compass")
		g2.setup(b)
		ok(g2.id == id and g2.gap < Ground.GAP, "地脉涌动或罗盘没有生效")
		g2.free()
	print("GROUNDTEST 完成，失败 %d" % bad)
	get_tree().quit()
