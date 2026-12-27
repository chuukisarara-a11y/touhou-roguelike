extends Node
## 开发用：回看倒下的瞬间（--rewtest）：真的在几位 Boss 面前倒下，再打开回看 → /tmp/rew/*.png
var bad := 0
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("REWTEST 失败 ", s)
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func snap(n: String) -> void:
	RenderingServer.render_loop_enabled = true
	for i in 4:
		await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/rew/%s.png" % n)
	RenderingServer.render_loop_enabled = false
func _ready() -> void:
	RenderingServer.render_loop_enabled = false
	run.call_deferred()

func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/rew")
	var i := 0
	for f in [["boss", "cirno", 1], ["boss", "sakuya", 2], ["boss", "yuyuko", 2], ["elite", "daiyousei", 1], ["battle", "", 1]]:
		G.new_run(Db.CHARS.keys()[i])
		while G.run.chapter < f[2]:
			G.next_chapter()
		G.run.hearts = 1
		G.run["rebirth"] = 0
		G.run.shield = 0
		G.main.goto("battle", {"kind": f[0], "boss": f[1]})
		var b = G.main.screen
		ok(Rewind.clip.is_empty(), "上一场的录像没清掉")
		b.player.invuln = 6.0
		var tm := 0.0
		while is_instance_valid(b) and G.main.screen_name == "battle" and tm < 90.0:
			b.player.position = Vector2(100.0 + 50.0 * sin(tm * 1.3), 250.0)
			await get_tree().process_frame
			tm += 1.0 / 60.0
		ok(G.main.screen_name == "result", "%s 没有倒下（%s）" % [f[1], G.main.screen_name])
		if G.main.screen_name != "result":
			i += 1
			continue
		ok(not Rewind.clip.is_empty() and Rewind.clip.frames.size() > 20 and Rewind.clip.hit.size() >= 4, "%s 没有录像" % f[1])
		print("REWTEST %s：%s（%d 格，最后 %d 颗）" % [f[1], Rewind.words(), Rewind.clip.frames.size(), Rewind.clip.frames[-1].b.size() / Rewind.N])
		await wait(0.8)
		await snap("%d_result" % i)
		Rewind.open(G.main.screen)
		await wait(3.0); await snap("%d_play" % i)
		await wait(5.8); await snap("%d_end" % i)
		i += 1
	# 练习里倒下也能看
	G.main.start_practice("cirno", 0, "reimu")
	var pb = G.main.screen
	G.run.hearts = 1
	G.run.shield = 0
	var t2 := 0.0
	while G.main.screen_name == "battle" and t2 < 60.0:
		await get_tree().process_frame
		t2 += 1.0 / 60.0
	await wait(0.8)
	await snap("practice")
	ok(G.main.screen_name == "codex" and not Rewind.clip.is_empty(), "练习倒下没有录像 %s" % G.main.screen_name)
	# 每格要花多久
	G.new_run("reimu"); G.main.goto("battle", {"kind": "battle"})
	pb = G.main.screen
	for k in 600:
		pb.bullets.raw(Vector2(100, 10), Vector2(0, 1), k % 7, k % 8)
	pb.bullets.list.append_array(pb.bullets._new)
	var u := Time.get_ticks_usec()
	for k in 100:
		pb.rewind.snap(pb)
	print("REWTEST 600 颗弹记一格 %.2f 毫秒" % ((Time.get_ticks_usec() - u) / 100000.0))
	print("REWTEST 完成，失败 %d" % bad)
	get_tree().quit()
