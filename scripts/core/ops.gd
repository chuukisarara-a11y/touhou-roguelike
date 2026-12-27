class_name Ops
## 事件和委托的结果：执行一串 [操作, 数值]，返回给玩家看的说明

static func apply(ops: Array) -> Array:
	var lines := []
	for op in ops:
		match op[0]:
			"money":
				G.run.money = maxi(0, G.run.money + op[1])
				lines.append("%s %d 钱" % ["获得" if op[1] > 0 else "失去", absi(op[1])])
			"later":   # 有后续的事件：下一章开始会找上门来
				Follow.plant(op[1])
				lines.append("（这件事，也许还有后续。）")
			"heal":
				G.heal(op[1])
				lines.append("回复了 %d 心" % op[1] if op[1] < 9 else "心回满了")
			"hurt":
				G.run.hearts = maxi(1, G.run.hearts - op[1])
				lines.append("失去了 %d 心" % op[1])
			"bomb":
				G.fill_bomb()
				lines.append("符卡槽充满了")
			"maxhp":
				G.run.max_hearts = maxi(1, G.run.max_hearts + op[1])
				G.cap_hearts()
				lines.append("心的上限 %+d" % op[1])
			"relic":
				var rid := G.roll_relic(op[1], 2)
				if rid == "":
					G.run.money += 40
					lines.append("没有合适的东西，换成了 40 钱")
				else:
					G.add_relic(rid)
					lines.append("获得" + G.relic_text(rid))
			"mod":
				var mt := G.random_mod()
				if mt == "":
					G.run.money += 30
					lines.append("没有可以改造的符札，换成了 30 钱")
				else:
					lines.append(mt)
			"weapon":   # 带 id：指定的那一张（已经有了就升一级）
				if op.size() > 1:
					var hw = G.weapon(op[1])
					if hw != null and hw.lv < 3:
						hw.lv += 1
						lines.append("%s 强化到了 Lv%d" % [Db.WEAPONS[op[1]].name, hw.lv])
					elif hw == null and G.run.weapons.size() < G.run.max_weapons:
						G.apply_card({"kind": "new", "id": op[1]})
						lines.append("获得新符札：" + Db.WEAPONS[op[1]].name)
					else:
						G.run.money += 40
						lines.append("符札栏已满，换成了 40 钱")
					continue
				var cs := G.card_pool().filter(func(x): return x.kind == "new")
				if cs.is_empty():
					G.run.money += 40
					lines.append("符札栏已满，换成了 40 钱")
				else:
					var cw: Dictionary = cs[G.rng.randi_range(0, cs.size() - 1)]
					G.apply_card(cw)
					lines.append("获得新符札：" + Db.WEAPONS[cw.id].name)
			"power":
				G.run.power += 1
				lines.append("伤害永久 +10%")
			"shield":
				G.run.shield += op[1]
				lines.append("获得 %d 层护身结界" % op[1])
			"rebirth":
				G.run["rebirth"] = G.run.get("rebirth", 0) + 1
				lines.append("多了 1 次浴火重生")
			"skill":   # 随机一张角色专属秘符（不出史诗）
				var sp: Array = Db.SKILLS.keys().filter(func(k): return Db.SKILLS[k].get("chars", []).has(G.run.char) and Db.SKILLS[k].rar < 2 and not G.has(k))
				if sp.is_empty() or G.run.skills.size() >= G.run.max_skills:
					G.run.money += 40
					lines.append("秘符栏已满，换成了 40 钱")
				else:
					var sk: String = sp[G.rng.randi_range(0, sp.size() - 1)]
					G.add_skill(sk)
					lines.append("获得秘符：%s（%s）" % [Db.SKILLS[sk].name, Db.SKILLS[sk].desc])
			"rebranch":   # 去掉分支，回到地图时会重新弹出二选一
				var rb: Array = G.run.weapons.filter(func(x): return x.lv >= 3 and x.has("br"))
				if rb.is_empty():
					G.run.money += 30
					lines.append("还没有 Lv3 的符札可以重写，换成了 30 钱")
				else:
					var rw: Dictionary = rb[G.rng.randi_range(0, rb.size() - 1)]
					rw.erase("br")
					rw.erase("copy")
					lines.append("%s 可以重新选择分支了" % Db.WEAPONS[rw.id].name)
			"slot":
				if G.run.max_skills < 8:
					G.run.max_skills += 1
					lines.append("秘符栏位 +1")
				else:
					G.run.money += 60
					lines.append("秘符栏位已经最多，换成了 60 钱")
			"engrave":   # 符卡刻印：随机一种
				var er := Engrave.roll(1)
				if er.is_empty():
					G.run.money += 60
					lines.append("符卡上已经刻满了，换成了 60 钱")
				else:
					Engrave.add(er[0])
					lines.append("刻印「%s」：%s" % [Engrave.LIST[er[0]][0], Engrave.LIST[er[0]][1]])
			"acard":   # 能力卡：随机 n 张（带不下的，回地图时再挑）
				for i in op[1]:
					var ac := ACard.roll()
					ACard.gain(ac)
					lines.append("获得能力卡「%s」：%s" % [ACard.LIST[ac].name, ACard.LIST[ac].desc])
			"acsell":   # 把手里的能力卡全部卖掉
				var cn := ACard.held().size()
				G.run["cards"] = []
				G.run.money += op[1] * cn
				lines.append("卖掉 %d 张能力卡，获得 %d 钱" % [cn, op[1] * cn] if cn > 0 else "你身上一张能力卡也没有")
			"doll":
				G.run.dolls += 1
				lines.append("获得 1 个替身人偶")
			"shard":
				if G.give_shard(G.run.chapter):
					lines.append("获得境界碎片（%d/3）" % G.run.shards)
			"awake":   # 小伞：随机觉醒一张 Lv3 攻符
				var aw: Array = G.run.weapons.filter(func(x): return x.lv >= 3 and not x.get("awake", false))
				if aw.is_empty():
					G.run.money += 120
					lines.append("没有可以觉醒的 Lv3 攻符，钱退回来了")
				else:
					var a1: Dictionary = aw[G.rng.randi_range(0, aw.size() - 1)]
					a1["awake"] = true
					lines.append("%s 觉醒了，伤害 +60%%" % Db.WEAPONS[a1.id].name)
			"reforge":   # 小伞：一张攻符换成别的，等级保留，改造和分支清掉
				var pool := Db.WEAPONS.keys().filter(func(k): return G.weapon(k) == null and Db.WEAPONS[k].get("chars", [G.run.char]).has(G.run.char))
				var rf: Array = G.run.weapons.filter(func(x): return not x.get("awake", false) and not Db.WEAPONS[x.id].has("chars"))
				if pool.is_empty() or rf.is_empty():
					G.run.money += 30
					lines.append("没有可以重造的攻符，换成了 30 钱")
				else:
					var r1: Dictionary = rf[G.rng.randi_range(0, rf.size() - 1)]
					var old: String = Db.WEAPONS[r1.id].name
					var nid: String = pool[G.rng.randi_range(0, pool.size() - 1)]
					var nlv: int = r1.lv
					r1.clear()
					r1.merge({"id": nid, "lv": nlv, "cd": 0.0})
					G.codex(nid)
					lines.append("%s 变成了 %s（Lv%d）" % [old, Db.WEAPONS[nid].name, nlv])
			"trade":   # 正邪：一张秘符换成稀有度高一级的
				var ts: Array = G.run.skills.filter(func(x): return Db.SKILLS[x].rar < 2)
				var got := ""
				if not ts.is_empty():
					var give: String = ts[G.rng.randi_range(0, ts.size() - 1)]
					var up := Db.SKILLS.keys().filter(func(k): return Db.SKILLS[k].rar == Db.SKILLS[give].rar + 1 and not G.has(k) and G.skill_ok(k) and (not Db.SKILLS[k].has("fam") or G.has_fam(Db.SKILLS[k].fam)))
					if not up.is_empty():
						got = up[G.rng.randi_range(0, up.size() - 1)]
						G.remove_skill(give)
						G.add_skill(got)
						lines.append("失去秘符：%s" % Db.SKILLS[give].name)
						lines.append("获得秘符：%s（%s）" % [Db.SKILLS[got].name, Db.SKILLS[got].desc])
				if got == "":
					G.run.money += 40
					lines.append("没有可以交换的秘符，换成了 40 钱")
			"bet":
				G.run["bet"] = true
				lines.append("下一场战斗被弹不超过 1 次，就能获得稀有宝具")
			"upgrade":
				var ups := G.upgradable()
				if ups.is_empty():
					G.run.money += 30
					lines.append("符札已全部满级，换成了 30 钱")
				else:
					var w: Dictionary = ups[G.rng.randi_range(0, ups.size() - 1)]
					w.lv += 1
					lines.append("%s 强化到了 Lv%d" % [Db.WEAPONS[w.id].name, w.lv])
	return lines
