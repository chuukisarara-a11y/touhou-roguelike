class_name Weapons
## 符札（攻符）的发射逻辑。fire() 发射一次并返回冷却时间（秒）。
## fire_at() 可以指定发射位置和伤害倍率（使魔·复制用）。
## 阴阳玉系、星屑系的彗星尾、御柱系的横扫/注连绳由 FamSys 每帧处理，这里只返回一个冷却。

static func fire(w: Dictionary, p: Player, b) -> float:
	return fire_at(w, p, b, p.position, 1.0)

static func fire_at(w: Dictionary, p: Player, b, pos: Vector2, mk: float) -> float:
	var mods: Array = w.get("mods", [])
	b.shots.ctx = mods
	b.shots.src = w.id
	var cd := _fire(w, p, b, pos, mk)
	b.shots.ctx = []
	b.shots.src = ""
	if mods.has("rapid"):
		cd /= 1.35
	if mods.has("heavy"):
		cd *= 1.25
	if G.has("sniper"):
		cd *= 2.0
	if G.has("gear"):
		cd *= 0.88
	if G.has("l_ring"):
		cd *= 0.85
	cd *= G.nuke_cd()   # 制御棒、后户的门把手
	if G.wx("souten"):
		cd *= 1.12
	if b.own.swift_t > 0.0 and Db.WEAPONS[w.id].get("fam", "") == "slash":   # 余势
		cd *= 0.6
	if Db.WEAPONS[w.id].get("fam", "") == "knife":   # 假想时轴
		cd /= b.saku.rate()
	cd /= b.sana.rate()   # 乘风者
	if G.beat_on:
		cd *= 0.5
	return cd

static func _fire(w: Dictionary, p: Player, b, pos: Vector2, mk: float) -> float:
	var s: ShotLayer = b.shots
	var mods: Array = w.get("mods", [])
	var m: float = mk * G.dmg_now() * (1.6 if w.get("awake", false) else 1.0) * (0.85 if mods.has("rapid") else 1.0) * (1.45 if mods.has("heavy") else 1.0)
	var lv: int = w.lv
	var br: int = w.get("br", -1) if lv >= 3 else -1
	var fam: String = Db.WEAPONS[w.id].get("fam", "")
	m *= G.reso_mult(fam)
	if b.saku.by_bomb and G.has("sa_hold"):   # 停住的世界
		m *= 1.6
	if fam == "needle":   # 集中：每层 +12%
		m *= 1.0 + 0.12 * b.fams.nd_stack
	elif fam == "laser":   # 过热
		m *= b.fams.heat_mult()
	elif fam == "pillar" and G.has("pl_yasaka"):
		m *= 1.4
	if Db.WEAPONS[w.id].tag == "追踪" and G.tag_count("追踪") >= 2:
		m *= 1.3
	var ooz := 2 if G.has("oozora") else 1   # 大空魔术：追踪类弹数翻倍
	var line := 1.25 if G.has_tags("直线", "穿透") else 1.0
	# 符札系：擦弹连击越高，每轮多射出符札（每 20 连击 +1，最多 +3；连击护符再 +3）
	var am_extra := mini(G.combo / 20, 6 if G.has("am_combo") else 3) if fam == "amulet" else 0
	match w.id:
		"amulet":
			var n := ((2 if lv < 2 else 4) + am_extra) * ooz
			var d := (3.5 if lv < 2 else 2.9) * m * (1.35 if br == 0 else 1.0)
			for i in n:
				var side := (i % 2) * 2 - 1
				var k := i / 2
				s.spawn("amulet", pos + Vector2(side * (6 + 4 * k), -3), Vector2(side * (30.0 + 14.0 * k), -190.0), d, {"homing": 13.0 if br == 0 else 9.0, "rot": true, "chain": 1 if br == 1 else 0})
			return 0.22
		"amulet_fan":
			var n1 := (5 if lv < 2 else 7) + am_extra
			var spread := 0.6 + 0.08 * am_extra
			for i in n1:
				var a := -PI / 2.0 - spread / 2.0 + spread * i / (n1 - 1)
				s.spawn("amulet", pos + Vector2(0, -4), Vector2.from_angle(a) * 240.0, 10.0 * m, {"rot": true, "near_bonus": true, "pierce": 1 if br == 1 else 0, "life": 1.4})
			return 0.34
		"amulet_seal":
			var d0 := 25.0 * m * (1.4 if lv >= 2 else 1.0) * (1.25 if br >= 0 else 1.0)
			s.spawn("amulet", pos + Vector2(0, -6), Vector2(0, -130.0), d0, {"rot": true, "big": true, "homing": 1.2, "radius": 7.0, "stun": 0.8 + (0.5 if lv >= 2 else 0.0), "seal": br == 0, "clear_r": 32.0 if br == 1 else 0.0})
			return 0.9
		"needle":
			var n2 := 1 if lv < 2 else 2
			for i in n2:
				var off := 0.0 if n2 == 1 else (i * 2 - 1) * 3.0
				var sh := s.spawn("needle", pos + Vector2(off, -10), Vector2(0, -360.0), 5.4 * m * line, {"pierce": 3 if br == 0 else 0})
				if br == 1:
					sh.split_mod = true
			return 0.12
		"needle_wide":
			var n2b := 2 if br == 0 else 1
			for i in n2b:
				var off2 := 0.0 if n2b == 1 else (i * 2 - 1) * 5.0
				s.spawn("needle", pos + Vector2(off2, -10), Vector2(0, -300.0), 18.6 * m * line * (1.5 if lv >= 2 else 1.0) * (1.45 if br == 1 else 1.0), {"pierce": 99, "radius": 5.0, "big": true, "pen": br == 1})
			return 0.45
		"needle_side":
			var angs := [0.5] if lv < 2 else [0.4, 0.7]
			for a0 in angs:
				for side in [-1.0, 1.0]:
					s.spawn("needle", pos + Vector2(side * 4, -6), Vector2.from_angle(-PI / 2.0 + side * a0) * 330.0, 2.1 * m * (1.2 if br == 0 else 1.0), {"rot": true, "homing": 0.7, "pierce": 2 if br == 0 else 0})
			return 0.16 / (1.35 if br == 1 else 1.0)
		"star":
			var n3 := 3 if lv < 2 else 5
			var spread3 := 0.5 if lv < 2 else 0.8
			for i in n3:
				var a3 := -PI / 2.0 - spread3 / 2.0 + spread3 * i / (n3 - 1)
				s.spawn("star", pos + Vector2(0, -6), Vector2.from_angle(a3) * 230.0, (11.7 if lv < 2 else 14.5) * m * (1.4 if br == 1 else 1.0), {"big": br == 1})
			return 0.21 if br == 0 else 0.3
		"starmap", "star_tail", "yinyang", "yinyang_big", "yinyang_meteor", "pillar_side", "shimenawa":
			return 0.5   # 由 FamSys 处理
		"laser":
			var lw := 4.0 if lv < 2 else 8.0
			var d2 := 4.0 * m * line * (1.4 if lv >= 2 else 1.0) * (1.6 if br == 0 else 1.0)
			var offs := [-7.0, 7.0] if G.run.char == "marisa" else [0.0]   # 魔理沙是两道
			if offs.size() == 2 and lv >= 2:
				d2 *= 0.8
			for o in offs:
				b.fams.beam(pos + Vector2(o, -10), -PI / 2.0, lw, d2)
			if br == 1:   # 棱镜：两侧细激光
				for o2 in [-16.0, 16.0]:
					b.fams.beam(pos + Vector2(o2, -6), -PI / 2.0, 3.0, d2, Color(1, 0.85, 1.0))
			return 0.1
		"laser_diag":
			var dd := 3.45 * m * (1.4 if lv >= 2 else 1.0) * (1.5 if br == 1 else 1.0)
			var wd := 5.0 if br == 1 else 3.0
			for side2 in [-1.0, 1.0]:
				b.fams.beam_bounce(pos + Vector2(side2 * 5, -8), -PI / 2.0 + side2 * deg_to_rad(38.0), wd, dd * 2.4)
			if br == 0:
				b.fams.beam(pos + Vector2(0, -10), -PI / 2.0, wd, dd)
			return 0.1
		"laser_sweep":
			var spd := 3.2 if lv >= 2 else 2.2
			var aim := 0.0   # 扫动的中心会偏向最近的敌人（最多偏 35°）
			var tg0 = s.nearest(pos, b.enemies.list)
			if tg0 != null:
				aim = clampf(wrapf((tg0.pos - pos).angle() + PI / 2.0, -PI, PI), -deg_to_rad(35.0), deg_to_rad(35.0))
			var sw := sin(b.fams.t * spd) * deg_to_rad(18.0)
			var ds := 14.0 * m * (1.4 if lv >= 2 else 1.0) * (1.5 if br == 1 else 1.0)
			var ws := 7.0 if br == 1 else 4.0
			b.fams.beam(pos + Vector2(0, -10), -PI / 2.0 + aim + sw, ws, ds)
			if br == 0:
				b.fams.beam(pos + Vector2(0, -10), -PI / 2.0 + aim - sw, ws, ds)
			return 0.1
		"knife":
			var n4 := 2 if lv < 2 else 4
			for i in n4:
				var side3 := (i % 2) * 2 - 1
				var a4 := -PI / 2.0 + side3 * (0.42 + 0.4 * (i / 2))
				var ks := s.spawn("knife", pos + Vector2(side3 * 4, -4), Vector2.from_angle(a4) * 250.0, 10.0 * m * (1.3 if br == 0 else 1.35 if br == 1 else 1.0), {"bounce": 4 if br == 0 else 2, "rot": true, "life": 4.0, "pierce": 2 if br == 1 else 0})
				b.fams.knife_crit(ks)
			return 0.32
		"knife_phantom":   # 停在自机前方的半圆上，攒够一轮由 FamSys 一起射出
			var k0: int = b.fams.phantom.size()
			var ang := -PI / 2.0 + (k0 % 9 - 4) * 0.28
			var ps := s.spawn("knife", pos + Vector2.from_angle(ang) * (26.0 + (k0 / 9) * 8.0), Vector2.ZERO, 5.0 * m * (1.4 if br == 1 else 1.0), {"rot": true, "life": 9.0})
			ps.vel = Vector2.from_angle(ang) * 0.001
			b.fams.knife_crit(ps)
			b.fams.phantom.append(ps)
			return (0.15 if lv < 2 else 0.12) * (0.7 if G.has("kn_watch") else 1.0)
		"twin_star":   # 莲子：两人一起射击，梅莉那边的星弹朝最近的敌人收拢
			var ns := 2 if lv < 2 else 3
			w["n"] = w.get("n", 0) + 1
			var opt := {"twin": 1, "rot": false}
			var tk: float = [1.0, 1.0, 1.08, 1.2][clampi(lv, 1, 3)]   # 高等级补一点伤害，不然清小怪比别的角色慢
			if br == 0:
				opt["wave"] = 5.0
				opt["pierce"] = 1
			for i in ns:
				var o1 := (i - (ns - 1) / 2.0)
				s.spawn("star", pos + Vector2(o1 * 8.0, -8), Vector2(o1 * 14.0, -260.0), 5.5 * m * tk, opt)
			var tg = s.nearest(b.merry, b.enemies.list)
			var dm: Vector2 = Vector2.UP if tg == null else (tg.pos - b.merry).normalized()
			opt["twin"] = 2
			opt["pierce"] = opt.get("pierce", 0) + 1   # 梅莉的星弹穿过第一个敌人
			for i in ns:
				var o2 := (i - (ns - 1) / 2.0)
				s.spawn("star", b.merry + Vector2(o2 * 8.0, -8), dm.rotated(o2 * 0.05) * 240.0, 4.9 * m * tk, opt)
			if br == 1 and w["n"] % 10 == 0:
				b.fams.meteor(3)
			return 0.3
		"flame_claw":   # 妹红：短射程的火焰扇 + 每 3 次一只追踪火鸟
			var nf := 5 if lv < 2 else 7
			for i in nf:
				var af := -PI / 2.0 + (i - (nf - 1) / 2.0) * 0.15
				s.spawn("fire", pos + Vector2(0, -6), Vector2.from_angle(af) * 250.0, (5.5 if lv < 2 else 6.6) * m, {"burn": 7.0 * m, "rot": true, "life": 0.86 * (1.6 if br == 0 else 1.0)})
			w["n"] = w.get("n", 0) + 1
			if w["n"] % 3 == 0:
				for i in (2 if br == 1 else 1):
					s.spawn("fire", pos + Vector2(0, -8), Vector2(0.0 if br != 1 else (i * 2 - 1) * 90.0, -190.0), (26.0 if lv < 2 else 34.0) * m, {"burn": 12.0 * m, "homing": 6.0, "pierce": 1, "big": true, "radius": 6.0, "rot": true})
			return 0.42
		"gungnir":   # 蕾米莉亚：贯穿的红枪 + 小蝙蝠
			var tgt = s.nearest(pos, b.enemies.list)
			var ang := -PI / 2.0
			if tgt != null:
				ang = (tgt.pos - pos).angle()
			for i in (1 if lv < 2 else 2):
				var side_g := 0.0 if lv < 2 else (i * 2 - 1) * 8.0
				s.spawn("gungnir", pos + Vector2(side_g, -6), Vector2.from_angle(ang) * 330.0, (27.0 if lv < 2 else 21.0) * m * line * (1.35 if br == 1 else 1.0),
					{"pierce": 99, "rot": true, "radius": 6.0, "back": br == 0, "charge": 0.012 if br == 1 else 0.0})
			for i in (2 if lv < 2 else 3) * (2 if b.fams.bat_frenzy > 0.0 else 1):
				s.spawn("bat", pos + Vector2(randf_range(-8, 8), -2), Vector2.from_angle(-PI / 2.0 + randf_range(-1.2, 1.2)) * 140.0, 2.6 * m, {"homing": 7.0, "radius": 3.0})
			return 0.8
		"bat":
			var n5 := (1 if lv < 2 else 2) * ooz * (2 if b.fams.bat_frenzy > 0.0 else 1)
			for i in n5:
				var a5 := -PI / 2.0 + randf_range(-0.9, 0.9)
				s.spawn("bat", pos + Vector2(0, -4), Vector2.from_angle(a5) * 150.0, (6.0 if lv < 2 else 4.6) * m * (1.5 if br == 1 else (1.2 if br == 0 else 1.0)), {"homing": 7.0, "charge": 0.008 if br == 0 else 0.004, "big": br == 1})
			return 0.3
		"bat_vamp":
			for i in (2 if b.fams.bat_frenzy > 0.0 else 1) * ooz:
				s.spawn("bat", pos + Vector2(i * 8 - 4, -4), Vector2.from_angle(-PI / 2.0 + randf_range(-0.6, 0.6)) * 110.0, 15.0 * m * (1.5 if lv >= 2 else 1.0) * (1.25 if br >= 0 else 1.0), {"homing": 4.0, "big": true, "radius": 6.0, "vamp": true, "burn": 6.0 * m if br == 1 else 0.0})
			return 0.8
		"bat_swarm":
			var n9 := int(5 * (1.5 if lv >= 2 else 1.0) * (1.5 if br == 0 else 1.0)) * (2 if b.fams.bat_frenzy > 0.0 else 1) * ooz
			for i in n9:
				s.spawn("bat", pos + Vector2(randf_range(-8, 8), -2), Vector2.from_angle(-PI / 2.0 + randf_range(-1.2, 1.2)) * 140.0, 2.2 * m * (1.3 if br == 1 else 1.0), {"homing": 11.0 if br == 1 else 7.0, "radius": 3.0})
			return 0.5
		"fire":
			var n6: int = [0, 1, 2, 2][lv] + (2 if br == 1 else 0)
			for i in n6:
				var a6: float = -PI / 2.0 + randf_range(-0.12, 0.12) + (0.0 if n6 == 1 else (i - (n6 - 1) / 2.0) * 0.13)
				s.spawn("fire", pos + Vector2(0, -6), Vector2.from_angle(a6) * 210.0, 9.8 * m, {"burn": (34.0 if br == 0 else 17.0) * m})
			return 0.35
		"fire_bird":
			var tb = s.nearest(pos, b.enemies.list)   # 出手时朝最近的敌人偏一点（最多 20 度）
			var ab := -PI / 2.0
			if tb != null and tb.pos.y < pos.y - 20.0:
				ab += clampf((tb.pos - pos).angle() + PI / 2.0, -0.35, 0.35)
			for i in (2 if br == 1 else 1):
				var off5 := 0.0 if br != 1 else (i * 2 - 1) * 14.0
				s.spawn("fire", pos + Vector2(off5, -8), Vector2.from_angle(ab) * 170.0, 23.0 * m * (1.5 if lv >= 2 else 1.0), {"burn": 18.0 * m, "pierce": 99, "big": true, "radius": 6.0, "trail": true, "life": 3.0})
			return 1.1
		"ice":
			var n7: int = [0, 1, 2, 2][lv] + (1 if br == 1 else 0)
			for i in n7:
				var off3: float = 0.0 if n7 == 1 else (i - (n7 - 1) / 2.0) * 10.0
				s.spawn("ice", pos + Vector2(off3, -6), Vector2(0, -220.0), 8.0 * m * (1.5 if br == 0 else 1.0), {"slow": 2.0, "frost": 1})
			return 0.3
		"ice_lance":
			s.spawn("ice", pos + Vector2(0, -8), Vector2(0, -300.0), 11.0 * m * (1.5 if lv >= 2 else 1.0) * (1.7 if br == 0 else (1.25 if br == 1 else 1.0)), {"slow": 1.5, "frost": 4 if br == 1 else 2, "pierce": 99 if br == 0 else 3, "rot": true, "big": true})
			return 0.4
		"ice_mist":
			return 0.5   # 由 FamSys 处理
		"familiar":
			return 0.5   # 使魔由 FamSys 处理
		"doll":
			for dp in p.dolls:
				var target = s.nearest(dp, b.enemies.list)
				var dir := Vector2.UP
				if target != null:
					dir = (target.pos - dp).normalized()
				s.spawn("needle", dp, dir * 280.0, 7.0 * m, {"pierce": 2 if br == 1 else 0, "rot": true})
			if br == 0:   # 冲锋：每 4 秒一次大伤害
				w["dash"] = w.get("dash", 0) + 1
				if w.dash >= int(4.0 / (0.45 if lv < 2 else 0.3)):
					w.dash = 0
					var tg = s.nearest(pos, b.enemies.list)
					if tg != null:
						b.dmg_src = w.id
						tg.hurt(50.0 * m, b)
						b.fx.burst(tg.pos, Color(1, 0.8, 0.9), 14, 26.0)
						for dp2 in p.dolls:
							b.player.beams.append([dp2, (tg.pos - dp2).angle(), 2.0, 0.15, Color(1, 0.8, 0.9), false, 420.0])
			var cd := 0.45 if lv < 2 else 0.3
			return cd / (1.3 if G.has_tags("召唤", "环绕") else 1.0)
		"pillar":
			var alive: Array = b.enemies.list.filter(func(e): return not e.dead and e.pos.y > 0)
			if alive.is_empty():
				return 0.5
			var e2 = alive[randi() % alive.size()]
			var hw := 11.0 if br == 0 else 7.0
			var d4 := 67.0 * m * (1.8 if br == 0 else 1.0)
			s.add_zone(e2.pos.x, hw, 0.5, d4, e2.pos.y)
			if br == 1:   # 分柱
				for sx in [-24.0, 24.0]:
					s.add_zone(clampf(e2.pos.x + sx, 6, G.FIELD_W - 6), 5.0, 0.65, d4 * 0.5, e2.pos.y + 10.0)
			return 3.0 if lv < 2 else 2.0
		"moon":
			var n8: int = [0, 1, 2, 2][lv] + (1 if br == 1 else 0)
			for i in n8:
				var mult: float = randf_range(0.5, 2.5) + b.fams.luck * 0.25   # 月运越高越容易暴击
				if br == 0 and randf() < 0.15:
					mult = 8.0 if G.has("mn_epic") else 5.0
				var crit: bool = mult >= 2.0
				b.fams.on_moon(crit)
				var a7 := -PI / 2.0 + randf_range(-0.3, 0.3)
				s.spawn("moon", pos + Vector2(0, -6), Vector2.from_angle(a7) * 200.0, 3.8 * m * mult, {"curve": randf_range(-0.7, 0.7), "homing": 0.8, "radius": 8.0 if mult >= 5.0 else 5.0, "crit": crit})
			return 0.28
		"moon_wave":
			var crit2: bool = randf() < 0.1 + 0.08 * b.fams.luck
			b.fams.on_moon(crit2)
			var ws2 := s.spawn("moon", pos + Vector2(0, -6), Vector2(0, -200.0), 10.6 * m * (1.4 if lv >= 2 else 1.0) * (1.7 if br == 0 else (1.25 if br == 1 else 1.0)) * (3.0 if crit2 else 1.0), {"wave": 2.6 if br == 0 else 1.8, "crit": crit2, "radius": 6.0 if crit2 else 4.0})
			if crit2 and br == 1:
				ws2.split_mod = true
			return 0.24
		"rift":
			var alive2: Array = b.enemies.list.filter(func(e): return not e.dead and e.pos.y > 4)
			if alive2.is_empty():
				return 0.3
			var d3 := 4.5 * m * (1.5 if br == 0 else 1.0)
			for i in (1 if lv < 2 else 2):
				var e3 = alive2[randi() % alive2.size()]
				if i == 0:   # 第一道先补刀体力最低的，免得火力分散谁也打不死
					for o3 in alive2:
						if o3.hp < e3.hp:
							e3 = o3
				var side4 := -1.0 if randf() < 0.5 else 1.0
				var gp: Vector2 = e3.pos + Vector2(side4 * (e3.radius + 14.0), randf_range(-6, 6))
				gp.x = clampf(gp.x, 8.0, G.FIELD_W - 8.0)
				s.gaps.append([gp, 0.45])
				var dir3: Vector2 = (e3.pos - gp).normalized()
				for k in (5 if br == 1 else 3):
					s.spawn("gapshot", gp - dir3 * (k * 5.0), dir3 * 190.0, d3, {"rot": true, "life": 1.2, "rift": true})
			return 0.55
		"rift_gate":
			var alive3: Array = b.enemies.list.filter(func(e): return not e.dead and e.pos.y > 4)
			if alive3.is_empty():
				return 0.3
			var d5 := 3.5 * m * (1.5 if lv >= 2 else 1.0)
			for i in (2 if br == 0 else 1):
				var e4 = alive3[randi() % alive3.size()]
				var gp2: Vector2 = Vector2(e4.pos.x, maxf(6.0, e4.pos.y - 42.0))
				s.gaps.append([gp2, 0.5])
				for k in (8 if br == 1 else 4):
					s.spawn("gapshot", gp2 + Vector2(0, -k * 7.0), Vector2(0, 260.0), d5, {"rot": true, "life": 1.0, "pierce": 99, "rift": true})
			return 0.6
		"slash":   # 楼观剑：身前一刀 + 飞出去的剑气
			var r1 := 58.0 * (1.3 if br == 1 else 1.0)
			b.fams.slash.swing(pos, -PI / 2.0, r1, 1.25, (28.0 if lv < 2 else 40.0) * m, (2 if lv < 2 else 3) * (2 if br == 1 else 1), "slash", true)
			s.spawn("swave", pos + Vector2(0, -14), Vector2(0, -250.0), (13.0 if lv < 2 else 20.0) * m * (1.7 if br == 0 else 1.0), {"pierce": 99, "rot": true, "radius": 15.0 if br == 0 else 9.0, "big": br == 0})
			return 0.5
		"kekka":   # 妖梦：十字形的斩击慢慢往前飞，一路切碎敌弹
			var kd := (11.0 if lv < 2 else 14.5) * m * (0.62 if br == 0 else (0.62 if br == 1 else 1.0))
			for i in (2 if br == 1 else 1):
				var kx := 0.0 if br != 1 else (i * 2 - 1) * 1.0
				b.youmu.cross(pos + Vector2(kx * 8.0, -12), Vector2(kx * 26.0, -135.0), 18.0 if lv < 2 else 21.0, kd, 2 if lv < 2 else 3, 1.3 if br == 0 else 0.0, 1 if br == 1 else 2)
			b.youmu.echo(kd * 3.0)
			Au.sfx("eknife", -8.0, 0.1, 1.2)
			return 1.12
		"misdir":   # 咲夜：刀先往两边飞，消失，再从敌人四周扎过来
			b.saku.feint(pos, 6.7 * m, (4 if lv < 2 else 6) + (1 if br == 1 else 0), br)
			return 0.62
		"slash_iai":   # 白楼剑：斩过最近敌人的一条直线
			var t1 = s.nearest(pos, b.enemies.list)
			if t1 == null or t1.pos.y < 0.0:
				return 0.2
			var a1: float = (t1.pos - pos).angle()
			var di: float = 52.0 * m * (2.0 if br == 1 and t1.hp < t1.max_hp * 0.35 else 1.0)
			b.fams.slash.iai(pos, a1, 12.0, di, "slash_iai")
			if br == 0:   # 十字：以敌人为中心再横着斩一刀
				b.fams.slash.iai(t1.pos, a1 + PI / 2.0, 12.0, di * 0.6, "slash_iai", 0.0, false)
			return 2.0 if lv < 2 else 1.35
		"slash_ghost":   # 半灵：飞到敌人身边转圈斩
			var gs: SlashSys = b.fams.slash
			for i in gs.ghosts.size():
				var tg1 = gs.ghost_target(i)
				if tg1 != null and gs.ghosts[i].distance_to(tg1.pos) < tg1.radius + 34.0:
					gs.swing(gs.ghosts[i], 0.0, 26.0 * (1.6 if br == 1 else 1.0), PI, (14.0 if lv < 2 else 19.0) * m * (0.75 if br == 0 else 1.0), (2 if lv < 2 else 3) + (2 if br == 1 else 0), "slash_ghost")
			return 0.55
		"bolt":   # 入鹿之雷
			var d11 := 13.0 * m * (1.3 if lv >= 2 else 1.0) * (1.5 if br == 1 else 1.0)
			var ju: int = 0 if br == 1 else ((2 if lv < 2 else 4) + (4 if br == 0 else 0))
			return 0.45 if b.fams.bolt.chain(pos, d11, ju, 1.0 if br == 0 else 0.75, 2 if br == 1 else 1) else 0.15
		"bolt_drum":   # 雷鼓弹
			var d12 := 9.0 * m * (1.45 if lv >= 2 else 1.0) * (0.65 if br == 0 else (1.15 if br == 1 else 1.0))
			if br == 0:
				b.fams.bolt.drum(pos + Vector2(-8, -8), d12, false, -9.0)
				b.fams.bolt.drum(pos + Vector2(8, -8), d12, false, 9.0)
			else:
				b.fams.bolt.drum(pos + Vector2(0, -10), d12, br == 1)
			return 1.5
		"bolt_arrow":   # 雷矢
			var al4: Array = b.fams.bolt.alive()
			if al4.is_empty():
				return 0.2
			al4.sort_custom(func(x, y): return x.pos.distance_squared_to(pos) < y.pos.distance_squared_to(pos))
			var d13 := 36.0 * m * (1.45 if lv >= 2 else 1.0) * (0.65 if br == 1 else 1.0)
			for i in (2 if br == 1 else 1):
				b.fams.bolt.arrow(al4[i % al4.size()], d13, 26.0 * (1.6 if br == 0 else 1.0), 10 if br == 0 else 4)
			return 1.2
		"own_ward":   # 灵梦：警醒阵
			b.own.ward(pos, 9.5 * m * (1.4 if lv >= 2 else 1.0), lv, br)
			return 2.2
		"own_potion":   # 魔理沙：魔法瓶
			var tp = s.nearest(pos, b.enemies.list)
			if tp == null or tp.pos.y < 0.0:
				return 0.2
			w["n"] = w.get("n", 0) + 1
			for i in (2 if br == 0 else 1):
				b.own.bottle(pos, tp.pos + Vector2((i * 2 - 1) * 16.0 if br == 0 else 0.0, 0), 38.0 * m * (1.4 if lv >= 2 else 1.0) * (0.68 if br == 0 else 1.0), (w["n"] + i) % 3, 30.0 * (1.5 if br == 1 else 1.0))
			return 1.05
		"own_scarlet":   # 蕾米莉亚：一颗大红弹带着一串小的，像她自己当对手时那样
			var ts = s.nearest(pos, b.enemies.list)
			var as0: float = -PI / 2.0 if ts == null else (ts.pos - pos).angle()
			var kk: float = 1.4 if lv >= 2 else 1.0
			for i in (3 if br == 0 else 1):
				var a10: float = as0 + (i - (1 if br == 0 else 0)) * 0.5
				var kb := kk * (0.75 if br == 0 else 1.0)
				s.spawn("scarlet", pos + Vector2(0, -8), Vector2.from_angle(a10) * 230.0, 30.0 * m * kb, {"big": true, "radius": 8.0, "pierce": 1, "split_mod": br == 1})
				for j in 6:
					s.spawn("scarlet", pos + Vector2(0, -6), Vector2.from_angle(a10 + randf_range(-0.22, 0.22)) * randf_range(130.0, 215.0), 7.6 * m * kb, {"radius": 4.0})
			return 1.1
		"own_ring":   # 妹红：焰环
			b.own.ring(pos, 38.0 * m * (1.4 if lv >= 2 else 1.0), (3 if lv < 2 else 5) + (5 if br == 1 else 0), br)
			w["n"] = w.get("n", 0) + 1
			if br == 0:   # 二重：隔一会儿再跟一圈
				return 0.35 if w["n"] % 2 == 1 else 1.65
			return 1.35
		"own_scope":   # 莲子：天体望远镜，由 own.gd 每帧处理
			return 1.0
		"kuji":   # 早苗：九字切
			var tk = s.nearest(pos, b.enemies.list)
			if tk == null or tk.pos.y < 0.0:
				return 0.2
			b.sana.kuji(tk.pos, 6.4 * m * (1.4 if lv >= 2 else 1.0), lv, br)
			return 0.95
		"own_rite":   # 早苗：忘却之祭仪
			b.sana.rite(13.0 * m * (1.4 if lv >= 2 else 1.0) * (1.3 if br == 1 else 1.0), lv, br)
			return 3.0
		"own_square":   # 咲夜：个人空间
			var tq = s.nearest(pos, b.enemies.list)
			if tq == null or tq.pos.y < 0.0:
				return 0.2
			b.saku.square(tq, 62.0 * m * (1.4 if lv >= 2 else 1.0), lv, br)
			return 2.6
		"own_parry":   # 妖梦：炯眼剑
			return b.own.parry(w, pos, 60.0 * m * (1.4 if lv >= 2 else 1.0), lv, br)
		"clay", "clay_bow":   # 剑士、弓兵埴轮，由 clay.gd 每帧处理
			return 1.0
		"clay_horse":   # 骑马埴轮：从自己脚下往前冲
			b.fams.clay.charge(m * (1.45 if lv >= 2 else 1.0), br)
			return 3.4
		"flower":   # 向日葵：种在自己脚下
			var two := br == 1
			var d14 := m * (1.45 if lv >= 2 else 1.0) * (0.65 if two else 1.0)
			b.fams.flower.plant("sun", pos + Vector2(-16 if two else 0, 6), d14, lv, br)
			if two:
				b.fams.flower.plant("sun", pos + Vector2(16, 6), d14, lv, br)
			return 3.0
		"flower_bell":   # 铃兰：扔到敌人脚下
			var t4 = s.nearest(pos, b.enemies.list)
			if t4 == null or t4.pos.y < 0.0:
				return 0.2
			b.fams.flower.toss(pos, t4, m * (1.45 if lv >= 2 else 1.0), lv, br)
			return 2.5
		"flower_petal":   # 樱吹雪
			var n9 := 3 if lv < 2 else 4
			for i in n9:
				var a9 := -PI / 2.0 + (i - (n9 - 1) / 2.0) * 0.2 + randf_range(-0.08, 0.08)
				s.spawn("petalshot", pos + Vector2(0, -6), Vector2.from_angle(a9) * 170.0, 4.6 * m, {"rot": true, "wave": 1.8, "homing": 0.7, "pierce": 1 if br == 0 else 0, "cut": 1 if br == 1 else 0})
			return 0.36 if br != 0 else 0.32
	return 1.0

## 星图改为按造成的伤害计数（见 FamSys.on_dealt），这里保留接口
static func on_kill(_b) -> void:
	pass
