extends Node
## 开发用：标题 / 图鉴 / 角色选择 / 说明 / 行囊详情 / 神社 截图（--metatest）
var t := 0.0
var step := 0
func shot(n: String) -> void:
	get_viewport().get_texture().get_image().save_png("/tmp/meta/%s.png" % n)
func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/meta")
	G.meta.asc = {"reimu": 4}
	G.meta.chars["marisa"] = true
	G.meta.tut = true
	for id in ["amulet", "needle"] + Db.RELICS.keys():
		G.meta.codex[id] = true
	G.meta.ach = {"first_win": true, "combo50": true}
	G.meta.spells = {}
	for i in 3:
		var bk: String = ["rumia", "cirno", "wakasagi"][i]
		for ph in Db.BOSSES[bk].phases:
			if ph.name != "" and (i != 1 or randf() < 0.5):
				G.meta.spells[bk + ":" + ph.name] = {"try": 3, "cap": 1 if i == 0 else randi() % 2, "p": 4, "pc": 1}
	G.main.goto("title")
func _process(dt: float) -> void:
	t += dt
	var ns := int(t / 0.7)
	if ns == step:
		return
	step += 1
	t = step * 0.7
	match step:
		1: shot("title"); G.main.goto("codex")
		2: shot("codex0"); G.main.screen.tab = 1; G.main.goto("codex")
		3: shot("codex1"); Bag.detail(G.main.screen, "weapon", "amulet")
		4: shot("codex1d"); G.main.screen.tab = 3; G.main.goto("codex")
		5: shot("codex3"); G.main.goto("chars")
		6: shot("chars"); G.main.screen._pick_asc("reimu")
		7: shot("asc"); G.main.goto("title"); UI.tutorial(G.main.screen)
		8:
			shot("tut")
			G.new_run("reimu", 4); G.main.goto("map"); Bag.open(G.main.screen)
		9:
			var ov = get_tree().get_nodes_in_group("overlay")[0]
			Bag.detail(ov, "weapon", "amulet")
		10: shot("bagdetail"); print("LAYERS ", get_tree().get_nodes_in_group("overlay").map(func(o): return o.layer)); G.main.toast("成就达成：测试"); G.run.hearts = 1; G.main.goto("rest")
		11: shot("rest"); G.heal(2); G.run["rest_used"] = G.main.screen._key(); G.main.goto("rest")
		12:
			shot("rest2")
			G.run.chapter = 2; G.run["elites_ch"] = 1; G.run.sh = [true, false, false]; G.run.shards = 1
			G.main.goto("map")
		13: shot("map_hint"); G.main.screen._shard_info()
		14: shot("shard_info"); G.main.goto("map"); G.main.chapter_card(2)
		15: pass
		16: shot("chapter_card"); UI.open_settings(G.main.screen)
		17: shot("settings"); G.main.goto("title"); G.main.screen._moon_reply()
		18: pass
		19: shot("moon"); G.main.goto("codex"); G.main.screen.tab = 2; G.main.goto("codex")
		20: shot("codex_relic"); Bag.detail(G.main.screen, "relic", "bullet_time")
		21: shot("relic_detail"); get_tree().quit()
