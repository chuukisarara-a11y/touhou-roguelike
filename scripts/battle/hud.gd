class_name Hud
extends Node2D
## 战斗界面：心、钱、波次、Boss 血条与符卡名、符卡按钮、慢动作条。

var battle
var bomb_rect := Rect2()
var fam_rect := Rect2()   # 使魔跟随/原地切换按钮（有使魔时才显示）
var card_rects := []      # 能力卡：在符卡按钮的另一边，一张一格
var cutin_t := 0.0
var _tick_s := -1
var _card_a := 1.0
var _btn_a := 1.0   # 人物走到按钮底下时，按钮变淡
var cutin_tex: Texture2D

func cutin(tex_name: String) -> void:
	cutin_tex = Mood.whole(tex_name, Mood.fight(tex_name))
	cutin_t = 1.8

func setup(b) -> void:
	battle = b
	layout()

## 按钮位置：设置里可以换到左边
func layout() -> void:
	var left: bool = G.meta.settings.get("left", false)
	bomb_rect = Rect2(6.0 if left else G.FIELD_W - 42.0, battle.field_h - 42, 36, 36)
	fam_rect = Rect2(48.0 if left else G.FIELD_W - 76.0, battle.field_h - 34, 28, 28)
	card_rects.clear()
	if battle.cards != null and battle.cards.open():
		for i in ACard.held().size():
			card_rects.append(Rect2(G.FIELD_W - 26.0 - i * 25.0 if left else 4.0 + i * 25.0, battle.field_h - 33, 22, 28))

## 手指按在第几张能力卡上（没有就是 -1）
func card_at(p: Vector2) -> int:
	for i in card_rects.size():
		if card_rects[i].grow_individual(1.5, 5, 1.5, 5).has_point(p):
			return i
	return -1

func tick() -> void:
	layout()
	cutin_t -= get_process_delta_time()
	queue_redraw()

var _beat_on := false   # 心跳声：一下红光响一声

func _draw() -> void:
	var f := G.font
	var run: Dictionary = G.run
	if run.hearts == 1 and run.max_hearts > 1 and run.shield <= 0 and battle.state == "play":   # 只剩 1 心：屏幕边缘的红光像心跳一样闪
		var beat := pow(maxf(0.0, sin(Time.get_ticks_msec() / 1000.0 * 5.0)), 4.0)
		if beat > 0.5 and not _beat_on and G.meta.settings.get("beat", true):
			Au.sfx("beat", -9.0, 0.0)
		_beat_on = beat > 0.5
		for i in 6:
			var ec := Color(1, 0.12, 0.2, (0.10 + 0.16 * beat) * (1.0 - i / 6.0))
			var ew := 3.0
			draw_rect(Rect2(i * ew, 0, ew, battle.field_h), ec)
			draw_rect(Rect2(G.FIELD_W - (i + 1) * ew, 0, ew, battle.field_h), ec)
			draw_rect(Rect2(0, battle.field_h - (i + 1) * ew, G.FIELD_W, ew), ec)
	if cutin_t > 0.0 and cutin_tex != null:
		var k := clampf(cutin_t / 1.8, 0, 1)
		var a := minf(1.0, minf(k * 5.0, (1.0 - k) * 7.0)) * 0.92
		var sz := cutin_tex.get_size() * 1.25
		var slide := pow(k, 3.0) * 60.0 - pow(1.0 - k, 6.0) * 40.0
		draw_rect(Rect2(0, 78, G.FIELD_W, sz.y - 36), Color(0.1, 0.06, 0.2, 0.45 * a))
		draw_texture_rect(cutin_tex, Rect2(G.FIELD_W - sz.x - 4 + slide, 50, sz.x, sz.y), false, Color(1, 1, 1, a))
	UI.draw_life(self)
	draw_texture(G.tex("coin"), Vector2(G.FIELD_W - 62, 6))
	draw_string(f, Vector2(G.FIELD_W - 54, 15), str(run.money), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1, 0.9, 0.5))
	# 暂停键
	draw_rect(Rect2(G.FIELD_W - 19, 3, 16, 14), Color(0, 0, 0, 0.35))
	draw_rect(Rect2(G.FIELD_W - 15, 6, 3, 8), Color(1, 1, 1, 0.85))
	draw_rect(Rect2(G.FIELD_W - 10, 6, 3, 8), Color(1, 1, 1, 0.85))
	var boss = battle.boss
	if boss != null and not boss.dead:
		var w := G.FIELD_W - 16.0
		draw_rect(Rect2(8, 20, w, 4), Color(0, 0, 0, 0.6))
		if battle.trial != null:   # 试炼：这一条是剩下的时间
			draw_rect(Rect2(8, 20, w * clampf(1.0 - boss.spell_t / boss.time_limit(), 0, 1), 4), Color(0.45, 0.85, 1.0))
		else:
			draw_rect(Rect2(8, 20, w * clampf(boss.hp / boss.max_hp, 0, 1), 4), Color(1, 0.4, 0.5))
		var lim: float = boss.time_limit()
		if lim > 0.0 and boss.pause <= 0.0:
			var left := maxf(0.0, lim - boss.spell_t)
			var sec := int(ceilf(left))
			if sec <= 5 and sec > 0 and sec != _tick_s and battle.state == "play":   # 最后五秒：一秒响一声，数字放大跳一下
				Au.sfx("tick", -3.0, 0.0, 1.0 if sec > 1 else 1.4)
			_tick_s = sec
			var fz := 12
			if left < 5.0 and left - floorf(left) > 0.7:
				fz = 18
			draw_string(f, Vector2(G.FIELD_W - 36, 54), "%02d" % sec, HORIZONTAL_ALIGNMENT_RIGHT, 30, fz, Color(1, 0.4, 0.4) if left < 10.0 else Color(1, 1, 1, 0.85))
		for i in boss.phases.size() - boss.phase_i - 1:
			draw_rect(Rect2(8 + i * 6, 26, 4, 3), Color(1, 0.8, 0.85))
		var ttl: String = boss.def.name + ("  " + boss.phase_name() if boss.phase_name() != "" else "")
		if f.get_string_size(ttl, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x > G.FIELD_W - 4.0:   # 太长时只写符卡名
			ttl = boss.phase_name()
		for i in 5:   # 名字后面压暗一条，免得被弹幕盖住看不清
			draw_rect(Rect2(0, 27 + i, G.FIELD_W, 18 - i * 2), Color(0.04, 0.02, 0.1, 0.16))
		draw_string(f, Vector2(1, 41), ttl, HORIZONTAL_ALIGNMENT_CENTER, G.FIELD_W, 12, Color(0, 0, 0, 0.8))
		draw_string(f, Vector2(0, 40), ttl, HORIZONTAL_ALIGNMENT_CENTER, G.FIELD_W, 12, Color(1, 0.95, 1, 0.9))
	if boss != null and not boss.dead:
		# 屏幕底部的敌机位置标记
		var bx: float = clampf(boss.pos.x, 12, G.FIELD_W - 12)
		var by: float = battle.field_h
		draw_rect(Rect2(bx - 13, by - 3, 26, 3), Color(1, 0.25, 0.35, 0.9))
		draw_colored_polygon(PackedVector2Array([Vector2(bx - 5, by - 3), Vector2(bx + 5, by - 3), Vector2(bx, by - 9)]), Color(1, 0.25, 0.35, 0.9))
		var tag := Rect2(bx - 8, by - 23, 16, 14)
		if not (bomb_rect.intersects(tag) or (G.familiar_count() > 0 and fam_rect.intersects(tag)) or card_rects.any(func(x): return x.intersects(tag))):   # 和按钮叠在一起时只画箭头
			draw_string(f, Vector2(bx - 13, by - 11), "敌", HORIZONTAL_ALIGNMENT_CENTER, 26, 12, Color(1, 0.6, 0.65, 0.9))
	elif battle.kind == "battle":
		var wt := "第 %d/%d 波" % [battle.wave_i + 1, battle.waves.size()]
		var ww := f.get_string_size(wt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 4.0
		var wx := G.FIELD_W / 2.0 - ww / 2.0
		var lw := UI.life_w() + 2.0
		if wx < lw:   # 心和护盾太多，正中间放不下：往右挪；挪了还碰到钱就只写数字
			wx = lw
			if wx + ww > G.FIELD_W - 64.0:
				wt = "%d/%d" % [battle.wave_i + 1, battle.waves.size()]
				ww = f.get_string_size(wt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 4.0
				wx = maxf(lw, G.FIELD_W / 2.0 - ww / 2.0)
		draw_rect(Rect2(wx, 4, ww, 14), Color(0.04, 0.02, 0.1, 0.45))   # 敌人从上面进场时也看得清
		draw_string(f, Vector2(wx + 3, 16), wt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0, 0, 0, 0.7))
		draw_string(f, Vector2(wx + 2, 15), wt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1, 1, 1, 0.85))
	if battle.raid.id != "" and battle.raid.hud_text() != "":
		draw_string(f, Vector2(4, 30), battle.raid.hud_text(), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, battle.raid.LIST[battle.raid.id].col)
	if battle.trial != null:   # 试炼：没有符卡按钮，写着现在的成绩
		var tc: Color = [Color(0.95, 0.75, 0.6), Color(0.85, 0.9, 1.0), Color(1, 0.85, 0.4)][battle.trial.rank()]
		draw_string(f, Vector2(4, 54), battle.trial.hud_text(), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, tc)
		if battle.trial is PhotoShoot:   # 快门：外圈是胶卷
			var sc := bomb_rect.get_center()
			var fl: float = battle.trial.film
			draw_circle(sc, 18, Color(0, 0, 0, 0.35))
			draw_arc(sc, 16, -PI / 2, -PI / 2 + TAU * fl, 32, Color(1, 0.85, 0.35, 0.95) if fl >= 1.0 else Color(0.5, 0.7, 0.85, 0.8), 2.0)
			draw_string(f, sc + Vector2(-6, 5), "拍", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE if fl >= 1.0 else Color(0.6, 0.6, 0.7))
		_late(f)
		return
	# 符卡按钮：外圈是下一格的充能进度，上方的小点是已存满的格数
	var mx := G.bomb_max()
	var full := int(floorf(run.bomb))
	var frac: float = run.bomb - full if full < mx else 1.0
	var ready: bool = full >= 1 and battle.encore < 0   # 加演里不能放符卡
	var ctr := bomb_rect.get_center()
	_btn_a = move_toward(_btn_a, 0.35 if battle.player.position.distance_to(ctr) < 30.0 else 1.0, get_process_delta_time() * 4.0)
	var ka := _btn_a
	draw_circle(ctr, 18, Color(0, 0, 0, 0.35 * ka))
	draw_arc(ctr, 16, -PI / 2, -PI / 2 + TAU * frac, 32, Color(0.95, 0.35, 0.45, 0.9 * ka) if ready else Color(0.45, 0.45, 0.65, 0.7 * ka), 2.0)
	if ready:
		draw_arc(ctr, 12, 0, TAU, 24, Color(1, 0.9, 0.9, (0.5 + 0.4 * sin(Time.get_ticks_msec() / 120.0)) * ka), 1.0)
	for i in mx:
		var pp := ctr + Vector2(-(mx - 1) * 4.0 + i * 8.0, -23)
		draw_circle(pp, 2.5, Color(1, 0.4, 0.5) if i < full else Color(0.25, 0.25, 0.35, 0.8))
	var duel: bool = ready and battle.duel_open()
	if duel:   # 她刚宣言完：按下去就是对决，金圈收拢就过时了
		G.tip("duel")
		draw_arc(ctr, 17.0 + 15.0 * (1.0 - battle.boss.spell_t / battle.DUEL_T), 0, TAU, 32, Color(1, 0.85, 0.4, 0.95), 2.0)
		draw_circle(ctr, 15.0, Color(1, 0.7, 0.2, 0.3))
	draw_string(f, ctr + Vector2(-12, 4), "对决" if duel else "符卡", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1, 0.9, 0.55) if duel else Color(1, 1, 1, ka) if ready else Color(0.6, 0.6, 0.7, ka))
	if not card_rects.is_empty():
		G.tip("card")
		_card_a = move_toward(_card_a, 0.3 if card_rects.any(func(x): return x.grow(12.0).has_point(battle.player.position)) else 1.0, get_process_delta_time() * 4.0)
		var held := ACard.held()
		for i in mini(held.size(), card_rects.size()):
			var cr: Rect2 = card_rects[i]
			var can: bool = battle.cards.why_not(held[i]) == ""
			if battle.card_finger != -1 and battle._card_i == i:
				cr = cr.grow(2.0)
			var ca := _card_a * (1.0 if can else 0.45)
			draw_rect(cr, Color(0.1, 0.06, 0.2, 0.75 * ca))
			draw_rect(cr, Color(UI.RAR_COL[ACard.LIST[held[i]].rar], ca), false, 1.0)
			draw_texture(G.tex(held[i]), (cr.get_center() - Vector2(8, 8)).round(), Color(1, 1, 1, ca))
	# 使魔切换按钮
	if G.familiar_count() > 0:
		var fc := fam_rect.get_center()
		var stay: bool = battle.fams.fam_stay
		draw_circle(fc, 14, Color(0, 0, 0, 0.35))
		draw_arc(fc, 13, 0, TAU, 24, Color(1, 0.7, 1.0, 0.8) if stay else Color(0.75, 0.7, 0.95, 0.7), 1.5)
		draw_string(f, fc + Vector2(-12, 4), "原地" if stay else "跟随", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1, 0.85, 1.0) if stay else Color(0.9, 0.9, 1.0))
	# 擦弹连击
	if battle.graze_combo >= 5:
		var pc: Vector2 = battle.player.position + Vector2(10, -16)
		var a := clampf(battle.combo_t * 2.0, 0.0, 1.0)
		if pc.x > G.FIELD_W - 44.0:   # 靠右边时写到左上方，免得出屏幕
			pc.x -= 60.0
		draw_string(f, pc, "擦×%d" % battle.graze_combo, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1, 1, 0.75, a))
	# 灵压
	if battle.spirit > 0:
		var lv: int = G.spirit_lv
		var sy := 54.0 if (boss != null and not boss.dead) else 30.0   # Boss 战时让开名字和血条
		draw_string(f, Vector2(4, sy), "灵压Lv%d" % lv, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.6, 0.95, 1.0, 0.85))
		if lv < 5:
			draw_rect(Rect2(4, sy + 3, 40, 2), Color(0, 0, 0, 0.5))
			draw_rect(Rect2(4, sy + 3, 40.0 * (battle.spirit % 40) / 40.0, 2), Color(0.6, 0.95, 1.0))
	_late(f)

## 说话的人站在台词框上面：打赢以后，或者乱入的人登场时
var _sp_line := ""
var _sp_tex: Texture2D
var _sp_t := 0.0
func _speaker(y: float) -> void:
	if _sp_line != battle.defeat_line:
		_sp_line = battle.defeat_line
		_sp_t = 0.0
		_sp_tex = null
		var id: String = "" if battle.boss == null else battle.boss.def.tex.trim_prefix("c_")
		if ResourceLoader.exists("res://assets/sprites/p_%s.png" % id):
			var said: String = _sp_line.get_slice("：「", 1).trim_suffix("」")
			var m := Mood.of(said, "" if battle.state == "won" else id)   # 输了的人不会因为喊得大声就笑
			_sp_tex = Mood.whole("p_" + id, "trouble" if m == "" and battle.state == "won" and not id.get_slice("_", 0) in Mood.STILL else m)
	if _sp_tex == null:
		return
	cutin_t = 0.0
	_sp_t += get_process_delta_time()
	var k := clampf(_sp_t / 0.18, 0.0, 1.0)
	var a := k if battle.state == "won" else k * clampf(battle.mid_say / 0.5, 0.0, 1.0)
	var sz := _sp_tex.get_size() * 0.8
	draw_texture_rect(_sp_tex, Rect2(G.FIELD_W - sz.x - 4.0 + 20.0 * (1.0 - k), y - sz.y, sz.x, sz.y), false, Color(1, 1, 1, a))

## 慢动作条、击破台词、横幅
func _late(f: Font) -> void:
	if battle.slowmo_active:
		var sw: float = 60.0 * battle.slow_budget / battle.slow_max()
		draw_rect(Rect2(G.FIELD_W / 2 - 30, battle.field_h - 10, 60, 2), Color(0, 0, 0, 0.5))
		draw_rect(Rect2(G.FIELD_W / 2 - 30, battle.field_h - 10, sw, 2), Color(0.6, 0.9, 1.0))
	if battle.defeat_line != "" and (battle.state == "won" or battle.mid_say > 0.0):
		var bh := maxf(44.0, f.get_multiline_string_size(battle.defeat_line, HORIZONTAL_ALIGNMENT_LEFT, G.FIELD_W - 20, 12, -1, TextServer.BREAK_GRAPHEME_BOUND).y + 8.0)   # 话长时框往上长
		var by2: float = battle.field_h - 52.0 - bh
		_speaker(by2)
		draw_rect(Rect2(4, by2, G.FIELD_W - 8, bh), Color(0.07, 0.05, 0.16, 0.9))
		draw_rect(Rect2(4, by2, G.FIELD_W - 8, 1), Color(0.62, 0.55, 0.85))
		draw_multiline_string(f, Vector2(10, by2 + 14), battle.defeat_line, HORIZONTAL_ALIGNMENT_LEFT, G.FIELD_W - 20, 12, -1, Color(0.95, 0.95, 1.0), TextServer.BREAK_GRAPHEME_BOUND)
	if battle.banner_t > 0.0:
		var c := Color(1, 1, 1, minf(1.0, battle.banner_t))
		var bt: String = battle.banner
		var by: float = battle.field_h * 0.4
		var cut := bt.find("「")
		if f.get_string_size(bt, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x > G.FIELD_W - 4.0 and cut > 0:   # 一行放不下：种类写在上面一行
			draw_string(f, Vector2(0, by - 26.0), bt.substr(0, cut), HORIZONTAL_ALIGNMENT_CENTER, G.FIELD_W, 12, c)
			bt = bt.substr(cut)
		var fs := 24 if f.get_string_size(bt, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x <= G.FIELD_W else 18
		draw_string(f, Vector2(0, by), bt, HORIZONTAL_ALIGNMENT_CENTER, G.FIELD_W, fs, c)
		if bt.begins_with("天气") and (battle.aurora or G.weather != ""):   # 开场说明天气的效果
			var wd: String = Db.WEATHER["kyokkou" if battle.aurora else G.weather][1]
			draw_multiline_string(G.font10, Vector2(12, by + 18), wd.replace("；", "\n"), HORIZONTAL_ALIGNMENT_CENTER, G.FIELD_W - 24, 10, 3, Color(0.85, 0.95, 1.0, c.a))
