extends Node
## 开发用：全新存档第一次打开会看到什么（--firsttest）→ /tmp/first/*.png。教学提示照常弹
var n := 0
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func snap(t: String) -> void:
	RenderingServer.render_loop_enabled = true
	for i in 4:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/first/%02d_%s.png" % [n, t])
	n += 1
	RenderingServer.render_loop_enabled = false
func _ready() -> void:
	run.call_deferred()
func close() -> void:
	for o in get_tree().get_nodes_in_group("overlay"):
		o.close()
	await wait(0.5)

func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/first")
	RenderingServer.render_loop_enabled = false
	for k in G.meta.keys():
		if k != "settings":
			G.meta.erase(k)
	G.meta.settings["left"] = false
	G.meta.merge({"seen": {"reimu": true}, "chars": {"reimu": true}, "dev_char": "reimu", "asc": {}, "ach": {}, "codex": {}, "spells": {}, "kills": 0, "caps": 0, "tut": false, "tips": {}, "dev": false, "runs": 0, "wins": 0})
	G.main.goto("title")
	await wait(1.0)
	await snap("title")
	G.main.goto("chars")
	await wait(1.0)
	await snap("chars")
	await close()
	await snap("chars2")
	G.new_run("reimu", 0, 0)
	G.main.goto("map")
	for i in 3:
		await wait(1.5)
		await snap("map")
		await close()
	G.dev_god = true
	G.main.goto("battle", {"kind": "battle"})
	for i in 6:
		await wait(4.0)
		await snap("battle")
	G.main.goto("reward", {"kind": "battle", "no_hit": true, "earned": 14, "shard": false, "loot": "", "feats": ["butterfly"]})
	for i in 2:
		await wait(1.0)
		await snap("reward")
		await close()
	G.main.goto("title")
	await wait(1.0)
	await snap("title2")
	print("FIRSTTEST 完成")
	get_tree().quit()
