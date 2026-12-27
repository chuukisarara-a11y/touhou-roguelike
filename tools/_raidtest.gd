extends Node
## 开发用：普通战斗的各种小插曲，成功和失手各走一遍（--raidtest）→ /tmp/raid/*.png
var bad := 0
func ok(c: bool, s: String) -> void:
	if not c:
		bad += 1
		print("RAIDTEST 失败 ", s)
func snap(n: String) -> void:
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("/tmp/raid/%s.png" % n)
func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
func _ready() -> void:
	run.call_deferred()

func start(id: String, ch: int):
	G.new_run("reimu")
	for i in ch:
		G.next_chapter()
	G.run.weapons = [{"id": "amulet", "lv": 3, "br": 0, "cd": 0.0}, {"id": "yinyang", "lv": 2, "br": -1, "cd": 0.0}]
	for n in G.run.map:
		n.erase("rd"); n.erase("wx")
	var i: int = G.run.map.find(G.run.map.filter(func(n): return n.type == "battle")[0])
	G.run.map[i]["rd"] = id
	G.run.pos = i
	G.run.hearts = 3
	G.run.bomb = 0.0
	G.main.goto("battle", {"kind": "battle"})
	return G.main.screen

func run() -> void:
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.trim_prefix("--only=")
	DirAccess.make_dir_recursive_absolute("/tmp/raid")
	for id in ([only] if only != "" else Raid.LIST.keys()):
		for good in [true, false]:
			var b = await start(id, 2)
			ok(b.raid.id == id and b.mid == "", id + " 没有开始")
			await wait(1.0)
			if good:
				await snap(id + "_0")
				await wait(5.0)
				await snap(id + "_1")
			var r: Raid = b.raid
			match id:
				"thief":
					if good:
						r.thief.hurt(99999.0, b)
					else:
						r.t = 99.0
				"lamp":
					if not good:
						for k in 20:
							b.bullets.add(r.lamp, Vector2(0, 1), 0, 0)
				"swift":
					if not good:
						r.t = 99.0
				"pages":
					if good:
						r.got = 99
				"buds":
					if good:
						for q in r.buds:
							b.player.position = q[0]
							r.tick(3.1)
						ok(r.got == 3 and r.done, "花苞没开")
						await snap("buds_2")
				"photo":
					if good:
						for k in 5:
							r._scd = 0.001
							r.t = 0.0
							b.player.position = Vector2(G.FIELD_W * 0.5, b.field_h * 0.66)
							r.tick(0.01)
						ok(r.got == 5 and r.done, "没拍满 %d" % r.got)
				"parade":
					b.kills = 999 if good else 0
			await wait(0.3)
			b.pending.clear()
			b.waves = [b.waves[0]]
			b.wave_i = 0
			for e in b.enemies.list:
				e.gone = true
			if id == "parade":
				b.kills = 999 if good else 0
			for k in 60:
				await wait(0.2)
				if G.main.screen != b:
					break
			ok(G.main.screen_name == "reward", id + " 没有到奖励画面")
			if G.main.screen_name == "reward":
				var s: String = G.main.screen.info.raid
				ok(s.contains(Raid.LIST[id].ok if good else Raid.LIST[id].no), "%s %s：%s" % [id, good, s])
				await wait(0.6)
				await snap(id + ("_win" if good else "_lose"))
	G.next_chapter()
	var ids := Raid.LIST.keys()
	var k := 0
	for n in G.run.map:
		if n.type == "battle":
			n.erase("wx")
			n["rd"] = ids[k % ids.size()]
			k += 1
	G.main.goto("map")
	await wait(1.0)
	await snap("map")
	G.main.screen._shard_info()
	await wait(0.6)
	await snap("info")
	print("RAIDTEST 完成，失败 %d 条" % bad)
	get_tree().quit()
