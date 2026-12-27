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
	await _full()
	print("REWARDTEST 完成")
	get_tree().quit()

## 牌都满了：不能端出两张一样的；「交换」真的换掉挑中的那张
func _full() -> void:
	G.new_run("sakuya")
	G.run.pos = 0
	for id in ["misdir", "knife", "needle", "yinyang"]:
		if G.weapon(id) == null:
			G.run.weapons.append({"id": id, "lv": 3, "br": 0, "cd": 0.0})
	for w in G.run.weapons:
		w["lv"] = 3
		w["br"] = 0
		w["mods"] = ["heavy", "pierce"]
	for k in Db.SKILLS:
		if G.run.skills.size() < G.run.max_skills and G.skill_ok(k) and not Db.SKILLS[k].has("fam"):
			G.add_skill(k)
	var seen := {}
	for i in 400:
		G.run.hearts = 2 if i % 2 else G.run.max_hearts
		var l: Array = G.roll_cards(3 + i % 2, true)
		var ks := {}
		for c in l:
			ks[c.kind + c.id] = 1
			seen[c.kind] = seen.get(c.kind, 0) + 1
			if G.card_text(c) == "" or (c.kind == "tea" and i % 2 == 0):
				print("REWARDTEST 失败 不该出现 %s" % c)
		if ks.size() != l.size() and i % 2 == 1:
			print("REWARDTEST 失败 有重复 %s" % [l])
	print("REWARDTEST 满了以后 %s" % seen)
	G.run.hearts = 2
	G.main.goto("reward", {"kind": "battle", "no_hit": false, "earned": 9})
	await get_tree().create_timer(1.0).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/rw_11.png")
	var s = G.main.screen
	var tr: Dictionary = G.trades()[0]
	s._pick_old(tr)
	await get_tree().create_timer(0.6).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/rw_12.png")
	var n: int = G.run.skills.size()
	var old: String = G.run.skills[2]
	tr["old"] = old
	G.apply_card(tr)
	if G.run.skills.size() != n or G.has(old) or not G.has(tr.id):
		print("REWARDTEST 失败 交换不对")
	var ta := G.trade_arms()
	print("REWARDTEST 可换的攻符 %d 张" % ta.size())
	s._pick_old(ta[0])
	await get_tree().create_timer(0.6).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/rw_13.png")
	ta[0]["old"] = G.run.weapons[1].id
	G.apply_card(ta[0])
	if G.run.weapons[1].id != ta[0].id or G.run.weapons[1].lv != 2 or G.run.weapons.size() != 4 or G.run.weapons[1].has("mods"):
		print("REWARDTEST 失败 换攻符不对 %s" % [G.run.weapons])
	for k in ["tea", "ward", "spell", "acard"]:
		if k == "spell":
			G.run.bomb = 0.0
		var b := [G.run.hearts, G.run.shield, G.run.bomb, ACard.held().size()]
		G.apply_card({"kind": k, "id": ""})
		if b == [G.run.hearts, G.run.shield, G.run.bomb, ACard.held().size()]:
			print("REWARDTEST 失败 %s 没有效果" % k)
