extends Node
## 开发用：奖励界面截图和重抽检查（--rewardtest）。输出 /tmp/rw_*.png
## 1 普通三选一；2 幸运兔脚四选一；3 重抽一次之后；4 四叶草第一次免费；5 精英奖励（四选一，要能拖动）；6 Boss 宝具
func _ready() -> void:
	await get_tree().create_timer(0.6).timeout
	for i in 6:
		seed(11 + i)
		G.new_run("reimu")
		G.next_chapter()
		G.run.pos = 0
		G.run.money = 120
		G.run.weapons = [{"id": "amulet", "lv": 2, "cd": 0.0}, {"id": "needle", "lv": 1, "cd": 0.0}, {"id": "yinyang", "lv": 1, "cd": 0.0}]
		G.add_skill("reflect")
		G.add_relic("tea")
		if i in [1, 3, 4]: G.add_relic("lucky")
		if i == 3: G.add_relic("clover")
		G.main.goto("reward", {"kind": ["battle", "battle", "battle", "battle", "elite", "boss"][i], "no_hit": true, "earned": 14, "shard": i == 4, "loot": "l_watch" if i == 5 else ""})
		await get_tree().create_timer(0.5).timeout
		var s = G.main.screen
		if i in [2, 3]:
			var m: int = G.run.money
			var c: int = s.reroll_price()
			s._reroll(80.0)
			print("REWARDTEST 重抽 花 %d（标价 %d），下一次 %d" % [m - G.run.money, c, s.reroll_price()])
		await get_tree().create_timer(1.0).timeout
		get_viewport().get_texture().get_image().save_png("/tmp/rw_%d.png" % (i + 1))
	G.new_run("reimu")   # 上面的话特别多：先看完，点「继续」再选
	G.run.pos = 0
	var long := "这一场打得很好，对手把压箱底的东西都拿出来给你了，还多说了两句话。"
	G.main.goto("reward", {"kind": "elite", "no_hit": true, "earned": 14, "shard": true, "shard_say": long, "aura": long, "raid": long, "bet": long, "vamp": true})
	await get_tree().create_timer(1.0).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/rw_9.png")
	var rs = G.main.screen
	if rs._choices.size() != 1:
		print("REWARDTEST 失败：话多的时候没有「继续」")
	rs._choices[0].call()
	await get_tree().create_timer(0.5).timeout
	if rs._choices.size() < 3:
		print("REWARDTEST 失败：继续之后没有牌可选")
	get_viewport().get_texture().get_image().save_png("/tmp/rw_10.png")
	for n in 2:   # 系列共鸣：行囊里的说明、开战时的提示
		G.new_run("reimu")
		G.run.pos = 0
		G.run.weapons = [{"id": "amulet", "lv": 2, "cd": 0.0}, {"id": "amulet_fan", "lv": 1, "cd": 0.0}, {"id": "needle", "lv": 1, "cd": 0.0}, {"id": "needle_wide", "lv": 1, "cd": 0.0}]
		for k in Db.SKILLS:
			if Db.SKILLS[k].get("fam", "") == "amulet" and G.fam_n("amulet") < 3 + n * 2 and G.skill_ok(k):
				G.add_skill(k)
		G.main.goto("map" if n == 0 else "battle", {} if n == 0 else {"kind": "battle"})
		if n == 0:
			Bag.open(G.main.screen)
			for sc in G.main.screen.find_children("*", "Control", true, false):
				if sc is UI.Scroll:
					sc.scroll_by(-999.0)
		await get_tree().create_timer(1.2).timeout
		get_viewport().get_texture().get_image().save_png("/tmp/rw_%d.png" % (7 + n))
		print("REWARDTEST 共鸣 ", G.reso_fams(), " 倍率 ", G.reso_mult("amulet"), " 提示 ", G.synergy({"kind": "new", "id": "needle_side"}))
	print("REWARDTEST 完成")
	get_tree().quit()
