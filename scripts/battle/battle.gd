extends Node2D
## 战斗场景：组装各层，处理输入、时间流速、波次推进与胜负。

const EX_HP := [1.0, 0.8, 0.7]   # Extra 关三场的体力
const SLOW_MAX := 2.0
const SLOW_SCALE := 0.3

var field_h := 356.0
var kind := "battle"
var boss_override := ""
var _paused_ov: CanvasLayer
var bg: Background
var enemies: EnemyLayer
var shots: ShotLayer
var bullets: BulletLayer
var items: ItemLayer
var fx: FxLayer
var player: Player
var fams: FamSys
var hud: Hud
var ally: AllyLayer = null   # 同行者

var state := "play"   # play / won / lost
var waves := []
var wave_i := -1
var wave_t := 0.0
var _late_t := 0.0       # 这一波全出场以后过了多久
const LATE := 60.0
var pending := []
var feat := {}         # 战评要用的几个数（core/feats.gd）
var met := false        # 这一场已经介绍过一种没见过的机制小怪
var boss = null
var end_t := 0.0
var earned := 0
var hits := 0
var kills := 0
var bullet_slow_t := 0.0
var shake := 0.0
var banner := ""
var banner_t := 0.0
var move_finger := -1
var btn_finger := -1     # 按在符卡 / 使魔按钮上的手指，拖动时不当成移动
var slow_budget := SLOW_MAX
var slowmo_active := false
var graze_combo := 0
var combo_t := 0.0
var grazes := 0
var wall_layer: Node2D   # 御柱、注连绳
var bombs := 0         # 这一场放了几次符卡、收取了几张、最高连击、一次符卡最多抹掉几发（委托用）
var caps := 0
var top_combo := 0
var top_sweep := 0
var spirit := 0
var afterglow_t := 0.0
var counter_cd := 0.0
var phase_clean := true
var defeat_line := ""
var saku: SakuyaFx     # 咲夜的怀表与时停、符卡、专属秘符（sakuya_fx.gd）
var sana: SanaeFx     # 早苗的信仰与请神、符卡、专属秘符（sanae_fx.gd）
var youmu: YoumuFx   # 妖梦的半灵、符卡、专属秘符（youmu_fx.gd）
var own: OwnFx          # 各角色的第二张专属攻符
var cards: ACardFx    # 能力卡（acardfx.gd）
var card_finger := -1    # 按在能力卡上的手指：轻点一下松开才用，拖开就当成移动
var _card_i := -1
var _card_t := 0.0
var _card_at := Vector2.ZERO
var engr: Engrave   # 刻印：Boss 在你的符卡上添的一笔
var wayfx: WayFx     # 岔路上学来的秘符（way_fx.gd）
var raid_say := ""
var raid: Raid         # 普通战斗的小插曲（raid.gd）
var aura: Aura         # 精英的妖气（aura.gd）
var sealfx: SealFx   # 机制秘符（seal_fx.gd）
var mid := ""        # 道中乱入的人（没有就是空的）
var mid_say := 0.0   # 乱入时的台词还显示多久
var weather: WeatherLayer
var ground: Ground
var duo: Duo           # Boss 叫来助阵的人（duo.gd）
var _duo_boss := ""
var aurora := false     # 天气是极光（每 9 秒换一种）
var bomb_b: BombB        # 第二套装备的符卡
var bomb_c: BombC        # 第三套装备的符卡
var encore := -1         # 「再来一张」：打赢章末 Boss 之后加演的是她的第几张符卡（-1 不是加演）
var encore_ok := false
var encore_back := {}    # 演完带着什么回到奖励画面
var borrow: Borrow       # 从 Boss 那里借来的符卡
var spark_t := 0.0      # 极限火花剩余秒数
var spark_w := 0.0
var spark_dps := 0.0
var missile_cd := 2.0
var spell_bg: SpellBg
var timestop := 0.0      # 时间停止剩余秒数（咲夜）：期间除 Boss 外一切静止，自机不能动
var ts_real := 0.0
var _ts: ColorRect
var _dim: ColorRect
var _dbf: ColorRect      # 决死窗口的白闪
var rewind := Rewind.new()   # 最近 4 秒，倒下以后回看
var db_t := 0.0          # 决死窗口剩余时间（真实秒）
var db_power := 1.0      # 这次符卡是决死放出的：威力倍率
var _bt := 0.0
var _peak := 0   # 同屏敌弹最多时几发
var dmg_src := ""        # 当前这次伤害来自哪里（自动测试统计用）
var _dmg := {}
var birds := []         # 妹红的符卡火鸟：[位置, 速度, 延迟, 伤害, 已命中, 年龄]
var t_now := 0.0
var trial: Trial = null  # 弹幕试炼（只躲不打）
var merry := Vector2(100, 200)   # 梅莉的位置（莲子）
const GAP_CD := 7.0       # 梅莉的隙间：隔多久能开一次
const GAP_R := 40.0       # 身边多大一圈里数弹
var gap_cd := 3.0
var gap := [Vector2.ZERO, 0.0]   # 正开着的隙间：位置、还剩多久（只用来画）
var trains := []        # 列车：[x, 车头 y, 延迟, 每秒伤害, 速度, 已掉钱的敌人]
var rails := []         # 星之轨道：[x, 剩余秒数]
var photo := Rect2()
var photo_t := 0.0
var swap_cd := 0.0
var sight_cd := 2.0
var copy_cd := 0.0
var clock_cd := 15.0
var dream_snap := {}    # 梦醒时分：开战时的整局状态
var ring_cd := 0.0      # 背水火环
var rose := false       # 「蓬莱人形」本场的免费重生是否用过
var wing_cd := 0.0
var kick_cd := 3.0      # 阴阳飞鸟井
var balls := []         # 踢出去的大阴阳玉：[位置, 已命中, 年龄]
var ward_t := 0.0       # 八方鬼缚阵剩余秒数
var ward_cd := 0.0
var ward_pos := Vector2.ZERO
var sense_cd := 0.0     # 巫女的直觉
var cross_t := 0.0      # 蕾米莉亚的符卡：十字光柱剩余时间
var cross_w := 0.0
var cross_dps := 0.0
var fate_used := false  # 「命运操纵」本场是否用过
var walk_cd := 0.0
var cradle_cd := 0.0
var pact_cd := 0.0
var david_cd := 3.0
var david := []         # 大卫之星：[中心, 起始角, 剩余次数, 间隔]
var _bot_v := Vector2.ZERO
var _bot_cd := 0.0
var _phase_log := []
var _rec := []          # 试玩记录：每张符卡 [名字, 秒数, 被弹]
var _rec_t := 0.0
var _rec_h := 0
var _prac_clean := false  # 练习的这张符卡是不是无伤、没放符卡、没超时

func setup(arg: Dictionary) -> void:
	kind = arg.get("kind", "battle")
	boss_override = arg.get("boss", "")
	_duo_boss = boss_override if arg.get("duo", false) and Duo.PAIRS.has(boss_override) else ""
	encore = int(arg.get("encore", -1))
	encore_back = arg.get("back", {})
	if arg.has("photo"):
		var ps := PhotoShoot.new()
		ps.setup_photo(self, arg.photo[0], arg.photo[1])
		trial = ps
		boss_override = ps.id
	elif arg.has("forge"):   # 符卡工房
		var ft := ForgeTrial.new()
		ft.setup_card(self, arg.forge, arg.get("hard", false))
		trial = ft
		boss_override = "forge"
	elif kind == "trial":
		trial = Trial.new()
		trial.setup(self, arg.trial, arg.get("hard", false))
		boss_override = arg.trial

func _ready() -> void:
	Rewind.clip = {}
	G.night_trim()
	field_h = G.field_h()
	bg = Background.new(); add_child(bg); bg.setup(field_h)
	G.spirit_lv = 0
	G.combo = 0
	G.after_t = 0.0
	G.battle_t = 0.0
	G.sutra = 0
	G.lens_n = 0
	G.moon_on = false
	G.torch_on = false
	G.turf_on = false
	G.ground = 0.0
	G.place_on = false
	G.weather = ""
	if kind == "battle" and G.practice.is_empty() and G.run.pos >= 0 and G.run.pos < G.run.map.size():
		G.weather = G.run.map[G.run.pos].get("wx", "")
	for a in OS.get_cmdline_user_args():   # 测试：--wx=taifuu
		if a.begins_with("--wx=") and kind == "battle":
			G.weather = a.trim_prefix("--wx=")
	aurora = G.weather == "kyokkou"
	if G.has("h_dream") and not G.run.get("dreamed", false):
		dream_snap = G.run.duplicate(true)
	slow_budget = slow_max()
	if G.run.char == "marisa" and not G.rule("r_nobomb"):   # 八卦炉：每场战斗开始时，符卡 +1 格
		G.run.bomb = minf(G.run.bomb + 1.0, G.bomb_max())
	if G.has("bomb_start"):
		add_bomb(0.5)
	if G.has("q_tea") and not G.rule("r_nobomb"):
		G.run.bomb = minf(G.run.bomb + 0.5, G.bomb_max())
	if G.has("l_esp"):
		add_bomb(1.0)
	if Twins.total("bomb") > 0.0:
		add_bomb(Twins.total("bomb"))
	G.mush = -1
	if G.has("m_mushroom"):
		G.mush = randi() % 3
		if G.mush == 2:
			add_bomb(1.0)
		banner = ["蘑菇：伤害提升", "蘑菇：速度提升", "蘑菇：符卡 +1"][G.mush]
		banner_t = 1.6
	if kind in ["elite", "boss"] and G.has("l_shell"):
		G.run.shield += 1
	if kind in ["elite", "boss"] and G.has("keystone") and G.run.shield <= 0:
		G.run.shield = 1
	if kind == "boss" and G.has("phoenix"):
		G.heal(1)
	spell_bg = SpellBg.new(); spell_bg.battle = self; add_child(spell_bg)
	bg.mode = G.chap(G.run.chapter).bg
	weather = WeatherLayer.new(); add_child(weather); weather.setup(self)
	wall_layer = Node2D.new(); add_child(wall_layer)
	wall_layer.draw.connect(func(): fams.draw_walls(wall_layer))
	enemies = EnemyLayer.new(); add_child(enemies)
	items = ItemLayer.new(); add_child(items)
	shots = ShotLayer.new(); add_child(shots)
	bomb_b = BombB.new(); add_child(bomb_b); bomb_b.setup(self)
	bomb_c = BombC.new(); add_child(bomb_c); bomb_c.setup(self)
	borrow = Borrow.new(); add_child(borrow); borrow.setup(self)
	player = Player.new(); add_child(player)
	fams = FamSys.new(); add_child(fams); fams.setup(self)
	sealfx = SealFx.new(); add_child(sealfx); sealfx.setup(self)
	raid = Raid.new(); add_child(raid); raid.setup(self, Raid.here() if kind == "battle" and boss_override == "" else "")
	for ar in OS.get_cmdline_user_args():   # 测试：--raid=lamp
		if ar.begins_with("--raid=") and kind == "battle" and boss_override == "":
			raid.id = ar.trim_prefix("--raid=")
	ground = Ground.new(); add_child(ground); ground.setup(self)
	duo = Duo.new(); add_child(duo); duo.setup(self, _duo_boss)
	aura = Aura.new(); add_child(aura); aura.setup(self, Aura.here() if kind == "elite" else "")
	for ar in OS.get_cmdline_user_args():   # 测试：--aura=tide
		if ar.begins_with("--aura=") and kind == "elite":
			aura.id = ar.trim_prefix("--aura=")
	wayfx = WayFx.new(); add_child(wayfx); wayfx.setup(self)
	youmu = YoumuFx.new(); add_child(youmu)
	saku = SakuyaFx.new(); add_child(saku)
	sana = SanaeFx.new(); add_child(sana)
	own = OwnFx.new(); add_child(own)
	engr = Engrave.new(); add_child(engr); engr.setup(self)
	cards = ACardFx.new(); add_child(cards); cards.setup(self)
	player.position = Vector2(G.FIELD_W / 2, field_h - 70)
	_ally_in()
	merry = player.position + Vector2(18, 0)
	youmu.setup(self)
	saku.setup(self)
	sana.setup(self)
	own.setup(self)
	bullets = BulletLayer.new(); add_child(bullets)
	if G.rule("c_dark") and trial == null:
		var night := NightLayer.new()
		add_child(night)
		night.setup(self)
	if trial != null:
		add_child(trial)
	fx = FxLayer.new(); add_child(fx)
	_dim = ColorRect.new()
	_dim.color = Color(0.3, 0.5, 1.0, 0.0)
	_dim.size = Vector2(G.FIELD_W, field_h)
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dim)
	_ts = ColorRect.new()
	_ts.color = Color(0.55, 0.5, 0.75, 0.0)
	_ts.size = Vector2(G.FIELD_W, field_h)
	_ts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ts)
	_dbf = ColorRect.new()
	_dbf.color = Color(1, 1, 1, 0.0)
	_dbf.size = Vector2(G.FIELD_W, field_h)
	_dbf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dbf)
	hud = Hud.new(); add_child(hud); hud.setup(self)
	var hp_mult: float = (1.0 + (G.run.floor - 1) * 0.07) * pow(1.55, G.depth())
	if G.run.has("rush"):   # 连战里拿到的奖励比走地图少，对手的体力也相应降低
		hp_mult *= [0.85, 0.78, 0.72, 0.65][G.run.chapter - 1]
		if G.is_extra():   # Extra 关：Boss 的符卡多，每张短一些
			hp_mult *= EX_HP[G.run.rush.i]
	waves = [[{"t": 0.0, "boss": boss_override}]] if boss_override != "" else Waves.build(G.run.chapter, G.run.floor, kind)
	waves = raid.shape(waves)
	if raid.id != "":
		banner = raid.LIST[raid.id].say
		banner_t = 2.6
	elif kind == "battle" and boss_override == "":   # 有小插曲的这一场不会再有人乱入
		mid = Mids.roll()
		if mid != "":
			waves.append([{"t": 0.6, "boss": mid}])
	set_meta("hp_mult", hp_mult * G.tune("hp"))
	if G.weather != "":
		banner = "天气「%s」" % Db.WEATHER[G.weather][0]
		banner_t = 2.4
	G.tip("move")
	_next_wave()

## 有人同行就带上；对手正好是她自己的话，这一场她在旁边看着（不算场数）
func _ally_in() -> void:
	var a := Allies.cur()
	if a.is_empty() or trial != null or not G.practice.is_empty():
		return
	a.erase("rest")
	if boss_override != "" and Db.BOSSES.has(boss_override) and Db.BOSSES[boss_override].tex == Allies.LIST[a.id].tex.trim_suffix("_0"):
		a["rest"] = true
		G.main.toast("%s：「……这场我不插手。」" % Allies.LIST[a.id].name)
		return
	ally = AllyLayer.new()
	add_child(ally)
	move_child(ally, player.get_index())
	ally.setup(self, a.id)

func _next_wave() -> void:
	wave_i += 1
	wave_t = 0.0
	pending = waves[wave_i].duplicate()
	wayfx.on_wave()
	youmu.on_wave()
	saku.on_wave()
	sana.on_wave()
	own.on_wave()

func _input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and ev.keycode in [KEY_ESCAPE, KEY_P]:
		pause()
		return
	if ev is InputEventScreenTouch:
		if ev.pressed:
			if Rect2(G.FIELD_W - 26, 0, 26, 24).has_point(ev.position):
				pause()
				return
			if hud.bomb_rect.grow(6).has_point(ev.position):
				btn_finger = ev.index
				use_bomb()
			elif G.familiar_count() > 0 and hud.fam_rect.grow(4).has_point(ev.position):
				btn_finger = ev.index
				fams.toggle_familiars()
			elif hud.card_at(ev.position) >= 0 and card_finger == -1:
				card_finger = ev.index
				_card_i = hud.card_at(ev.position)
				_card_t = Time.get_ticks_msec() / 1000.0
				_card_at = ev.position
			elif move_finger == -1:
				move_finger = ev.index
			elif G.meta.settings.get("tap2", false):   # 设置里的「双指放符」：一根手指在移动，另一根点哪里都放符卡
				btn_finger = ev.index
				use_bomb()
		elif ev.index == move_finger:
			move_finger = -1
		elif ev.index == btn_finger:
			btn_finger = -1
		elif ev.index == card_finger:
			card_finger = -1
			if Time.get_ticks_msec() / 1000.0 - _card_t < 0.5:
				cards.use(_card_i)
	elif ev is InputEventScreenDrag and ev.index == card_finger:   # 只是从这里开始划：当成移动，不用卡
		if ev.position.distance_to(_card_at) > 9.0:
			card_finger = -1
			if move_finger == -1:
				move_finger = ev.index
	elif ev is InputEventScreenDrag and move_finger == -1 and ev.index != btn_finger:   # 换手指、暂停回来时手指没离开屏幕：接着用这根手指移动
		move_finger = ev.index
		player.touch_delta += ev.relative * touch_k()
	elif ev is InputEventScreenDrag and ev.index == move_finger:
		player.touch_delta += ev.relative * touch_k()
	elif ev.is_action_pressed("bomb"):
		use_bomb()
	elif ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode in [KEY_1, KEY_2, KEY_3]:   # 键盘：数字键用能力卡
		cards.use(ev.keycode - KEY_1)
	elif ev is InputEventKey and ev.pressed and ev.keycode == KEY_C and G.familiar_count() > 0:
		fams.toggle_familiars()

var _fs := [0, 0.0, 0, 0.0]   # 流畅度：帧数、总秒数、卡顿的帧数（一帧超过 1/40 秒）、最长的一帧。写进战斗记录，方便看手机跑不跑得动

func _count_frame(d: float) -> void:
	if G.battle_t < 1.0 or d > 1.0:   # 刚进场在读图、从后台切回来，都不算
		return
	_fs[0] += 1
	_fs[1] += d
	if d > 0.025:
		_fs[2] += 1
	_fs[3] = maxf(_fs[3], d)
	_peak = maxi(_peak, bullets.list.size())
	_ease_load(d)

var _slow := [0, 0.0]   # 这两秒里：帧数、秒数

## 连着两秒平均不到 48 帧，就减一档特效（判定和弹幕都不变）；只在手机上，电脑上用 --lite 试
func _ease_load(d: float) -> void:
	_slow[0] += 1
	_slow[1] += d
	if _slow[1] < 2.0:
		return
	var fps: float = _slow[0] / _slow[1]
	_slow = [0, 0.0]
	if fps >= 48.0 or G.lite >= 2 or G.bot or not (OS.has_feature("mobile") or "--lite" in OS.get_cmdline_user_args()):
		return
	G.lite += 1
	if G.lite == 1:
		G.main.toast("手机有点吃力，自动减少了特效")

func _process(real_dt: float) -> void:
	_count_frame(real_dt)
	real_dt = minf(real_dt, 0.05)
	slowmo_active = false
	ts_real = real_dt
	_ts.color.a = move_toward(_ts.color.a, 0.32 if timestop > 0.0 else (0.2 if saku.stopped() else 0.0), real_dt * 2.5)
	if timestop > 0.0:
		_tick_timestop(real_dt)
		return
	if G.touch_mode and state == "play" and G.meta.settings.slowmo:
		if move_finger == -1 and slow_budget > 0.0:
			slowmo_active = true
			slow_budget -= real_dt
		elif move_finger != -1:
			slow_budget = minf(slow_max(), slow_budget + real_dt * 1.5)
	var dt := real_dt * (SLOW_SCALE if slowmo_active else 1.0)
	# 决死窗口：时间放慢到 30%，画面闪白；窗口内按符卡就抵消这次被弹
	_dbf.color.a = move_toward(_dbf.color.a, 0.0, real_dt * 2.4)
	if db_t > 0.0:
		db_t -= real_dt
		dt = real_dt * 0.3
		_dbf.color.a = maxf(_dbf.color.a, 0.18 + 0.12 * absf(sin(db_t * 40.0)))
		if db_t <= 0.0:
			_apply_hit(true)
	_dim.color.a = move_toward(_dim.color.a, 0.12 if slowmo_active else 0.0, real_dt * 0.8)
	if G.bot:
		_bt += dt
		_bot_move(dt)
		if G.run.bomb >= 2.0 and bullets.list.size() > 120:
			use_bomb()

	bg.tick(dt)
	combo_t -= dt
	if combo_t <= 0.0:
		graze_combo = 0
	afterglow_t -= dt
	G.after_t -= dt
	G.battle_t += dt
	G.combo = graze_combo
	counter_cd -= dt
	spell_bg.tick(dt)
	weather.tick(dt)
	player.tick(dt, real_dt, self)
	if trial != null:
		trial.tick(dt)
		shots.list.clear()
	else:
		fams.tick(dt)
		sealfx.tick(dt)
		wayfx.tick(dt)
		youmu.tick(dt)
		saku.tick(dt)
		sana.tick(dt)
		own.tick(dt)
		engr.tick(dt)
		cards.tick(dt)
		if state == "play" and items.poc_on:
			feat["high"] = feat.get("high", 0.0) + dt
		aura.tick(dt)
		raid.tick(dt * saku.world())
		ground.tick(dt * saku.world())
		duo.tick(dt * saku.world())
	if ally != null:
		ally.tick(dt)
	if spark_t > 0.0:
		_tick_spark(dt)
	bomb_b.tick(dt)
	bomb_c.tick(dt)
	borrow.tick(dt)
	if cross_t > 0.0:
		_tick_cross(dt)
	if G.run.char == "reimu" and trial == null:
		_tick_reimu(dt)
	if G.run.char == "remilia" and trial == null:
		_tick_remilia(dt)
	t_now += dt
	if G.run.char == "renko" and trial == null:
		_tick_renko(dt)
	if not birds.is_empty():
		_tick_birds(dt)
	if G.run.char == "mokou" and state == "play" and trial == null:
		_tick_mokou(dt)
	if G.has("m_missile") and state == "play" and trial == null:
		missile_cd -= dt
		if missile_cd <= 0.0 and enemies.alive() > 0:
			missile_cd = 2.2
			shots.spawn("orb", player.position, Vector2(0, -320.0), 39.0 * G.dmg_now(), {"homing": 16.0, "radius": 6.0, "life": 3.0})
	if state == "play":
		_tick_waves(dt * saku.world())
		_tick_tips()
	var pace: float = trial.pace if trial is PhotoShoot else 1.0
	pace *= saku.world()   # 咲夜停住时间
	enemies.tick(dt * pace, self)
	shots.tick(dt, self)
	bullet_slow_t -= dt
	bullets.tick(dt * (0.35 if bullet_slow_t > 0.0 else 1.0) * G.tune("spd") * pace, self)
	if state == "play" and not G.bot:
		rewind.tick(dt, self)
	items.tick(dt, self)
	fx.tick(dt)
	banner_t -= real_dt
	mid_say -= real_dt
	if shake > 0.0:
		shake -= real_dt
		position = Vector2(randf_range(-2, 2), randf_range(-2, 2)) if (shake > 0.0 and G.meta.settings.shake) else Vector2.ZERO
	hud.tick()
	if state != "play":
		end_t -= real_dt
		if end_t <= 0.0:
			set_process(false)
			if G.practice.has("photo"):   # 从「文花帖」来的
				G.main.goto("photos", trial.result())
				return
			if G.practice.has("forge"):   # 从「符卡工房」来的
				G.main.goto("forge", {"card": G.practice.forge, "from": G.practice.from, "hits": hits, "grazes": grazes})
				return
			if trial != null and G.practice.has("trial"):   # 从「试炼场」来的
				G.main.goto("chars", {"trial": trial.id, "hard": trial.hard, "rank": trial.rank(), "text": trial.hud_text()})
				return
			if not G.practice.is_empty():
				G.main.goto("codex", {"practice": G.practice, "won": state == "won", "clean": _prac_clean})
				return
			if trial != null:
				if G.bot:
					G.main.get_children().filter(func(c): return c.has_method("note"))[0].note("trial:%s%s rank=%d hits=%d g=%d got=%d" % [trial.id, "+" if trial.hard else "", trial.rank(), hits, grazes, trial.got])
				if trial is ForgeTrial:   # 地图上的试炼，考的是自己写的符卡
					G.main.goto("trial", {"id": "forge", "forge": trial.card, "hard": trial.hard, "rank": trial.rank(), "text": trial.hud_text()})
					return
				G.main.goto("trial", {"id": trial.id, "hard": trial.hard, "rank": trial.rank(), "text": trial.hud_text() + ("　被弹 %d" % hits if trial.def.goal != "dodge" else "")})
				return
			_merge_stats()
			if encore >= 0:
				encore_back["encore"] = "win" if encore_ok else "fail"
				if encore_ok:
					G.ach("encore1")
				G.main.goto("reward", encore_back)
				return
			if not G.bot:
				_play_log()
				G.meta.kills += kills
				if G.meta.kills >= 1000:
					G.ach("kills1000")
				G.save_meta()
			if G.bot:
				var at = G.main.get_children().filter(func(c): return c.has_method("note"))
				at[0].note("%s%s hits=%d kills=%d t=%.0fs%s g=%d c=%d s=%d b=%d p=%d%s" % [kind, "" if boss == null else ":" + boss.kind, hits, kills, _bt, "" if _phase_log.is_empty() else " " + "/".join(_phase_log), grazes, top_combo, top_sweep, bombs, _peak, "" if _hit_by.is_empty() else " by=" + ",".join(_hit_by.keys().map(func(k): return "%s*%d" % [k, _hit_by[k]]))])
				if state == "won":
					print("FEATS ch%d %s %s" % [G.run.chapter, kind, ",".join(Feats.LIST.keys().filter(func(k): return Feats.check(k, self)))])
				at[0].add_dmg(_dmg)
				if raid.id != "":
					raid_say = raid.result()
					print("RAID ch%d %s %s t=%.0f" % [G.run.chapter, raid.id, "成" if raid.good else "败", _bt])
			if state == "won":
				if raid_say == "":
					raid_say = raid.result()
				if raid_say == "":
					raid_say = duo.result()
				Quest.on_battle(self)
				G.main.battle_done({"kind": kind, "no_hit": hits == 0, "hits": hits, "earned": earned, "raid": raid_say, "gift": duo.gift, "foe": boss_override, "feats": Feats.of(self) if not G.run.has("rush") else []})
			else:
				G.main.game_over()

func _rec_phase(nm: String) -> void:
	_rec.append([nm if nm != "" else "通常", G.battle_t - _rec_t, hits - _rec_h])
	_rec_t = G.battle_t
	_rec_h = hits

## 试玩记录：每场战斗一行，留最近 80 场（图鉴的战绩页可以整个复制出来）
func _play_log() -> void:
	var run: Dictionary = G.run
	if boss != null and state == "lost":
		_rec_phase("倒在 " + boss.phase_name())
	var s := "%s %s%s%s %s 第%d层 %s %s %d秒 被弹%d 擦弹%d 符卡%d 剩%d心" % [
		G.today().substr(5), G.cdef().short, G.kit_mark(run.get("kit", 0), ""), (" " + G.asc_name(G.asc())) if G.asc() != 0 else "",
		"Extra" if G.is_extra() else "连战" if run.has("rush") else "第%d章" % run.chapter, run.floor, "战斗" if boss == null else boss.def.name,
		"胜" if state == "won" else "败", int(G.battle_t), hits, grazes, bombs, maxi(0, run.hearts)]
	if G.weather != "":
		s += " 天气" + Db.WEATHER[G.weather][0]
	if G.tune("spd") != 1.0 or G.tune("hp") != 1.0:
		s += " 弹速%d%% 体力%d%%" % [roundi(G.tune("spd") * 100), roundi(G.tune("hp") * 100)]
	if not _rec.is_empty():
		s += "\n  " + "，".join(_rec.map(func(r): return "%s %d秒 中%d" % [r[0], int(r[1]), r[2]]))
	if _fs[1] > 0.0:
		s += "\n  平均%d帧 卡顿%d帧 最长%d毫秒 最多敌弹%d%s" % [roundi(_fs[0] / _fs[1]), _fs[2], roundi(_fs[3] * 1000.0), _peak, ["", " 减特效1", " 减特效2"][G.lite]]
	s += "\n  " + "、".join(run.weapons.map(func(w): return "%s%d" % [Db.WEAPONS[w.id].name, w.lv]))
	var lg: Array = G.meta.get("log", [])
	lg.push_front(s)
	G.meta["log"] = lg.slice(0, 80)

var _by := ""       # 这一下是谁打的
var _hit_by := {}   # 这一场里谁打中了几次

## 把这一场的伤害来源、被弹、擦弹记进整局统计（结算页用）
func _merge_stats() -> void:
	var st: Dictionary = G.run.get("stats", {"dmg": {}, "hits": 0, "graze": 0, "time": 0.0})
	for k in _dmg:
		st.dmg[k] = st.dmg.get(k, 0.0) + _dmg[k]
	st.hits += hits
	var hb: Dictionary = st.get_or_add("by", {})
	for k in _hit_by:
		hb[k] = hb.get(k, 0) + _hit_by[k]
	st.graze += grazes
	st.time += G.battle_t
	G.run["stats"] = st

## 时间停止：只有 Boss 在动（布置飞刀），其余全部冻结；自机不能移动也不能射击
## 暂停：冻结整棵场景树，只有暂停菜单在动
func pause() -> void:
	if get_tree().paused or state != "play" or G.bot:
		return
	get_tree().paused = true
	move_finger = -1   # 暂停时收不到松手，三根手指都当作已经松开
	btn_finger = -1
	card_finger = -1
	if G.practice.has("check"):
		var cv := UI.Overlay.new("手机体检", 96.0)
		add_child(cv)
		_paused_ov = cv
		cv.add_button("继续", ready_up, 28.0)
		cv.add_button("不做了", func():
			get_tree().paused = false
			G.main.goto("title"), 28.0)
		return
	if not G.practice.is_empty():
		var pv := UI.Overlay.new("练习暂停", 166.0 + (28.0 if G.meta.dev else 0.0))
		add_child(pv)
		_paused_ov = pv
		pv.add_button("继续", ready_up, 28.0)
		pv.add_button("重新开始", func():
			get_tree().paused = false
			if G.practice.has("photo"):
				G.main.start_photo(G.practice.photo[0], G.practice.photo[1])
				return
			if G.practice.has("forge"):
				G.main.start_forge(G.practice.forge, G.practice.char, G.practice.from)
				return
			if trial != null:
				G.main.start_trial(trial.id, trial.hard, G.practice.char)
				return
			G.main.start_practice(G.practice.boss, G.practice.phase, G.practice.char))
		pv.add_button("设置", func(): UI.open_settings(pv))
		if G.meta.dev:
			pv.add_button("试玩调参", func(): Dev.tune(pv))
		pv.add_button("结束练习", func():
			get_tree().paused = false
			if G.practice.has("forge"):
				G.main.goto("forge", {"card": G.practice.forge, "from": G.practice.from})
				return
			G.main.goto("photos" if G.practice.has("photo") else "codex" if trial == null else "chars"))
		return
	var wid := "kyokkou" if aurora else G.weather
	var wt: String = "" if wid == "" else "天气「%s」：%s" % [Db.WEATHER[wid][0], Db.WEATHER[wid][1]]
	var q: Dictionary = G.run.get("quest", {})
	var qt := "" if q.is_empty() else "委托：%s（%s）" % [Quest.cond(q.id, q.need), Quest.progress()]
	var ov := UI.Overlay.new("暂停", 178.0 + (28.0 if G.meta.dev else 0.0) + (UI.text_h(qt, G.FIELD_W - 24.0) + 6.0 if qt != "" else 0.0) + (UI.text_h(wt, G.FIELD_W - 24.0) + 6.0 if wid != "" else 0.0))
	add_child(ov)
	_paused_ov = ov
	ov.add_button("继续", ready_up, 28.0)
	ov.add_button("查看行囊", func(): Bag.open(ov))
	ov.add_button("设置", func(): UI.open_settings(ov))
	if G.meta.dev:
		ov.add_button("试玩调参", func(): Dev.tune(ov))
	ov.add_button("保存并退出", func():
		get_tree().paused = false
		G.main.goto("title"))
	if wid != "":
		ov.add_label(wt, Color(0.7, 0.95, 1.0))
	if qt != "":
		ov.add_label(qt, Quest.COL)
	ov.add_label("※ 下次从这场战斗的开头继续", Color(0.65, 0.65, 0.8))

## 点了「继续」：画面先停着，等手指按下来再动（不然弹已经在飞，手还没放好）
var _ready_up: Control
func ready_up() -> void:
	if _paused_ov != null:
		_paused_ov.queue_free()
		_paused_ov = null
	_ready_up = ReadyUp.new()
	_ready_up.battle = self
	hud.add_child(_ready_up)

class ReadyUp extends Control:
	var battle
	var _t := 0.0
	func _init() -> void:
		process_mode = Node.PROCESS_MODE_ALWAYS
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 60
	func _ready() -> void:
		var at: float = clampf(battle.player.position.y - 52.0, 70.0, G.field_h() - 90.0)
		var bg := ColorRect.new()
		bg.color = Color(0.08, 0.06, 0.2, 0.74)
		bg.position = Vector2(G.FIELD_W / 2.0 - 54, at - 5)
		bg.size = Vector2(108, 23)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bg)
		UI.label(self, "按住屏幕，接着打", at, 12, Color(1, 0.95, 0.75))
	func _process(dt: float) -> void:
		_t += dt
		modulate.a = 0.88 + 0.12 * sin(_t * 5.0)
		queue_redraw()
	func _draw() -> void:   # 圈出自机在哪
		draw_arc(battle.player.position, 17.0 + 2.0 * sin(_t * 5.0), 0.0, TAU, 28, Color(1, 0.95, 0.6, 0.9), 1.0)
	func _input(ev: InputEvent) -> void:
		if _t < 0.12 or not ((ev is InputEventScreenTouch and ev.pressed) or ev is InputEventScreenDrag or (ev is InputEventKey and ev.pressed and not ev.echo)):
			return
		battle.unpause()
		if not ev is InputEventKey:   # 这一下照样算数：拖动、放符卡都行
			battle._input(ev)
		get_viewport().set_input_as_handled()

func unpause() -> void:
	if is_instance_valid(_ready_up):
		_ready_up.queue_free()
	_ready_up = null
	if _paused_ov != null:
		_paused_ov.queue_free()
		_paused_ov = null
	get_tree().paused = false

func on_back() -> void:
	if get_tree().paused:
		if _paused_ov != null:
			ready_up()
		else:
			unpause()
	else:
		pause()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		pause()

func _tick_timestop(real_dt: float) -> void:
	timestop -= real_dt
	if timestop <= 0.0:
		Au.sfx("resume", -2.0)
	player.touch_delta = Vector2.ZERO
	enemies.tick(0.0, self)
	bullets.queue_redraw()
	fx.tick(real_dt * 0.3)
	banner_t -= real_dt
	mid_say -= real_dt
	hud.tick()

func _tick_tips() -> void:
	if trial != null:
		return
	if G.battle_t > 9.0 and slowmo_active:
		G.tip("slow")
	if G.battle_t > 14.0 and G.run.bomb >= 1.0:
		G.tip("bomb")
	if G.battle_t > 24.0 and items.list.size() >= 4:
		G.tip("line")
	if G.battle_t > 6.0 and G.familiar_count() > 0:
		G.tip("fam")

func _tick_waves(dt: float) -> void:
	wave_t += dt
	var hp_mult: float = get_meta("hp_mult")
	while not pending.is_empty() and pending[0].t <= wave_t:
		var s: Dictionary = pending.pop_front()
		if s.has("boss"):
			boss = enemies.spawn_boss(s.boss, 1.0, trial.boss_def()) if trial != null else enemies.spawn_boss(s.boss, hp_mult * G.HP_FIX.get(s.boss, 1.0) * (G.BOSS_HP_CH[clampi(G.run.chapter - 1, 0, 3)] if kind == "boss" else G.ELITE_HP[clampi(G.run.chapter - 1, 0, 3)]) * (1.35 if aura.id == "stone" else 1.0))
			if aura.id != "" and trial == null and mid == "":
				aura.on_boss(boss)
				banner = "%s「妖气·%s」" % [Aura.LIST[aura.id].say, Aura.LIST[aura.id].name]
				banner_t = 2.6
			if mid != "":
				boss.hp_mult *= Mids.HP
				boss.ease_ch = G.ease_ch("elite")
				boss.load_phase()
				boss.pause = 2.4
				mid_say = 3.0
				defeat_line = Mids.say(mid, "in")
				banner = "道中乱入！"
				banner_t = 1.8
				_clear_to_points()
			if not G.practice.is_empty() and trial == null:
				boss.phases = [Db.BOSSES[s.boss].phases[G.practice.phase]]
				boss.load_phase()
				boss.pause = 1.8
			if encore >= 0:
				boss.phases = [Db.BOSSES[s.boss].phases[encore]]
				boss.load_phase()
				boss.ease_k *= ENCORE_EASE
				boss.pause = 1.8
				banner = "再来一张！"
				banner_t = 1.8
			if boss.phase_name() != "":
				spell_bg.declare()
			var pid: String = boss.def.tex.trim_prefix("c_")
			if ResourceLoader.exists("res://assets/sprites/p_%s.png" % pid):
				G.see(pid)
				hud.cutin("p_" + pid)
			Au.sfx("warn")
		else:
			var en = enemies.spawn(s.kind, s.move, hp_mult, s.get("opts", {}))
			if not met and s.kind.begins_with("m_"):   # 一场最多提示一种
				met = MobDex.meet(s.kind)
			if en.mech == "shield":
				for i in 3:
					enemies.spawn("familiar", {"type": "orbit", "owner": en, "ang": TAU * i / 3.0, "r": 20.0}, hp_mult)
	if not pending.is_empty() or (boss != null and not boss.dead):
		_late_t = 0.0
	else:   # 保险：这一波全出场以后拖了太久，剩下的小怪自己走，免得哪只打不到就永远打不完
		_late_t += dt
		if _late_t > LATE:
			_late_t = 0.0
			for e in enemies.list + enemies.diving:
				e.gone = true
				fx.burst(e.pos, Color(0.7, 0.7, 0.85), 10, 22.0)
			enemies.diving.clear()
	if pending.is_empty() and enemies.alive() == 0:
		if wave_i + 1 < waves.size():
			_next_wave()
		else:
			_win()

func _win() -> void:
	state = "won"
	db_t = 0.0   # 决死窗口里打赢了：这次被弹不算
	end_t = 1.6 if defeat_line == "" else 3.2
	_clear_to_points()
	items.magnet_all = true
	player.invuln = 0.0
	Au.sfx("win")
	banner = "胜利"
	banner_t = 1.6

## 「再来一张」结束：没被打中地打完她的体力，或者撑到时间到，都算成功
const ENCORE_EASE := 1.12
func _encore_end(good: bool) -> void:
	encore_ok = good
	if boss != null and not boss.dead:
		boss.dead = true
		fx.burst(boss.pos, Color(0.9, 0.85, 1.0), 24, 44.0)
	defeat_line = ""
	_win()
	banner = "加演成功！" if good else "加演到此为止"
	if not good:
		Au.sfx("deny")

## 极限火花：自机正前方的光炮，持续伤害并抹掉光束里的敌弹
func _tick_spark(dt: float) -> void:
	spark_t -= dt
	var px: float = player.position.x
	var py: float = player.position.y
	dmg_src = "bomb"
	for en: EnemyLayer.Enemy in enemies.list:
		if en.dead:
			continue
		if en.pos.y < py and absf(en.pos.x - px) < spark_w / 2.0 + en.radius:
			en.hurt(spark_dps * dt, self)
		elif G.has("m_comet") and en.pos.distance_to(player.position) < 20.0:
			en.hurt(260.0 * G.dmg_now() * dt, self)
	var k := 0
	for bl: BulletLayer.Bullet in bullets.list:
		if not bl.dead and bl.pos.y < py and absf(bl.pos.x - px) < spark_w / 2.0:
			bl.dead = true
			k += 1
			if k % 3 == 0:
				items.drop_points([bl.pos])
	player.invuln = maxf(player.invuln, 0.3)
	shake = maxf(shake, 0.06)

## 莲子：梅莉的镜像位置、列车、轨道与专属秘符
func _tick_renko(dt: float) -> void:
	var pp := player.position
	var mx := G.FIELD_W - pp.x
	if absf(mx - pp.x) < 28.0:   # 靠近中线时并肩站，不重叠
		mx = pp.x + (14.0 if merry.x >= pp.x else -14.0)
	merry = merry.lerp(Vector2(clampf(mx, 7.0, G.FIELD_W - 7.0), pp.y), minf(1.0, dt * 12.0))
	swap_cd -= dt
	photo_t -= dt
	G.place_on = G.has("h_place") and player.focus_t >= 1.0
	var cars_len := 205.0
	for tr in trains:
		if tr[2] > 0.0:
			tr[2] -= dt
			if tr[2] <= 0.0:
				Au.sfx("train", -4.0)
				shake = maxf(shake, 0.25)
			continue
		tr[1] += tr[4] * dt
		var y0: float = tr[1] if tr[4] < 0.0 else tr[1] - cars_len
		var body := Rect2(tr[0] - 15.0, y0, 30.0, cars_len)
		for bl: BulletLayer.Bullet in bullets.list:
			if not bl.dead and body.has_point(bl.pos):
				bl.dead = true
				bullets._van(bl)
		dmg_src = "bomb"
		for en: EnemyLayer.Enemy in enemies.list:
			if not en.dead and body.grow(en.radius).has_point(en.pos):
				en.hurt(tr[3] * dt, self)
				if G.has("h_ticket") and not tr[5].has(en.id):
					tr[5][en.id] = true
					items.drop_coins(en.pos, 3 if en.is_boss else 1)
		if G.has("h_sky") and not tr[5].has("rail") and (y0 + cars_len < 0.0 if tr[4] < 0.0 else y0 > field_h):
			tr[5]["rail"] = true
			rails.append([tr[0], 5.0])
	trains = trains.filter(func(x): return x[2] > 0.0 or (x[1] > -cars_len - 20.0 if x[4] < 0.0 else x[1] < field_h + cars_len + 20.0))
	if not trains.is_empty():
		player.invuln = maxf(player.invuln, 0.3)
	for rl in rails:
		rl[1] -= dt
		for bl: BulletLayer.Bullet in bullets.list:
			if not bl.dead and absf(bl.pos.x - rl[0]) < 11.0:
				bl.dead = true
				bullets._van(bl)
	rails = rails.filter(func(x): return x[1] > 0.0)
	gap[1] = maxf(0.0, gap[1] - dt)
	if state != "play":
		return
	_merry_gap(dt)
	if G.has("h_eye"):
		for bl: BulletLayer.Bullet in bullets.list:
			if bl.dead:
				continue
			var dd: float = bl.pos.distance_squared_to(merry)
			if dd < 9.0 * 9.0:
				bl.dead = true
				bullets._van(bl)
			elif dd < 38.0 * 38.0:
				bl.pos -= bl.vel * dt * 0.45
	if G.has("h_copy"):   # 共有的梦：梅莉也用你等级最高的另一张攻符
		copy_cd -= dt
		if copy_cd <= 0.0 and enemies.alive() > 0:
			var best = null
			for w in G.run.weapons:
				if w.id != "twin_star" and w.id in Db.COPYABLE and (best == null or w.lv > best.lv):
					best = w
			copy_cd = 0.5 if best == null else maxf(0.1, Weapons.fire_at(best.duplicate(), player, self, merry, 0.6))
	if G.has("h_cross"):
		sight_cd -= dt
		var tg = shots.nearest(pp, enemies.list)
		if sight_cd <= 0.0 and tg != null:
			sight_cd = 4.0
			shots.src = "h_cross"
			for o in [pp, merry]:
				fams.beam(o, (tg.pos - o).angle(), 4.0, 14.0 * G.dmg_now(), Color(0.85, 0.75, 1.0), false, false, o.distance_to(tg.pos) + 8.0)
			shots.src = ""
			dmg_src = "h_cross"
			var at: Vector2 = tg.pos
			for en: EnemyLayer.Enemy in enemies.list:
				if not en.dead and en.pos.distance_to(at) < 34.0 + en.radius:
					en.hurt(45.0 * G.dmg_now(), self)
			bullets.clear_near(at, 40.0, fx)
			fx.burst(at, Color(0.85, 0.7, 1.0), 20, 40.0)
			Au.sfx("ice", -10.0, 0.0, 0.7)
	if G.has("h_time"):
		clock_cd -= dt
		if clock_cd <= 0.0:
			clock_cd = 15.0
			bullet_slow_t = maxf(bullet_slow_t, 1.5)
			fams.meteor(5)
			fx.text(pp + Vector2(0, -22), "2 点 30 分", Color(1, 1, 0.7))

## 梅莉看得见境界：弹密的时候，在你身边开一道隙间，吞掉离你最近的几颗
func _merry_gap(dt: float) -> void:
	gap_cd -= dt
	if gap_cd > 0.0:
		return
	var pp := player.position
	var near: Array = bullets.list.filter(func(b): return not b.dead and b.pos.distance_squared_to(pp) < GAP_R * GAP_R)
	if near.size() < 4:
		gap_cd = 0.1   # 还不用开，过一会儿再看
		return
	near.sort_custom(func(a, b): return a.pos.distance_squared_to(pp) < b.pos.distance_squared_to(pp))
	var mid := Vector2.ZERO
	var n := mini(8, near.size())
	for i in n:
		mid += near[i].pos / n
		near[i].dead = true
		bullets._van(near[i])
	gap_cd = GAP_CD
	gap = [mid, 0.5]
	Au.sfx("smoke", -14.0, 0.0, 1.5)

## 梦违：和梅莉交换位置，抵消一次被弹
func _renko_dodge() -> bool:
	if not G.has("h_swap") or swap_cd > 0.0:
		return false
	swap_cd = 30.0
	var old := player.position
	player.position = merry
	merry = old
	player.invuln = 1.4
	bullets.clear_near(old, 40.0, fx)
	bullets.clear_near(player.position, 40.0, fx)
	fx.burst(old, Color(0.8, 0.6, 1.0), 20, 30.0)
	fx.burst(player.position, Color(0.8, 0.6, 1.0), 20, 30.0)
	fx.text(player.position + Vector2(0, -16), "梦违", Color(0.9, 0.75, 1.0))
	Au.sfx("smoke", -2.0)
	return true

## 灵异照片：消除前方一块敌弹，伤害照片里的敌人
func _take_photo() -> void:
	photo = Rect2(player.position + Vector2(-42, -118), Vector2(84, 104))
	photo_t = 0.5
	Au.sfx("camera")
	for bl: BulletLayer.Bullet in bullets.list:
		if not bl.dead and photo.has_point(bl.pos):
			bl.dead = true
			bullets._van(bl)
	dmg_src = "h_photo"
	for en: EnemyLayer.Enemy in enemies.list:
		if not en.dead and photo.grow(en.radius).has_point(en.pos):
			en.hurt(60.0 * G.dmg_now(), self)

## 梦醒时分：回到开战时的状态，重新打这一场
func _wake_up() -> void:
	set_process(false)
	G.run = dream_snap
	G.run["dreamed"] = true
	G.run.hearts = maxi(mini(2, G.run.max_hearts), G.run.hearts)
	G.main.toast("从梦中醒来：这场战斗重新开始")
	G.main.goto.call_deferred("battle", {"kind": kind, "boss": boss_override, "duo": _duo_boss != ""})

## 凤翼天翔：一只只火鸟从自机身边飞起，扑向敌人，烧掉沿途的敌弹
func _tick_birds(dt: float) -> void:
	for bd in birds:
		if bd[2] > 0.0:
			bd[2] -= dt
			if bd[2] <= 0.0:
				bd[0] = player.position + Vector2(randf_range(-26, 26), 6)
				Au.sfx("fire", -8.0, 0.05, 1.4)
			continue
		bd[5] += dt
		var tg = null
		var best := 1e12
		for en: EnemyLayer.Enemy in enemies.list:
			if not en.dead and not bd[4].has(en.id) and en.pos.distance_squared_to(bd[0]) < best:
				best = en.pos.distance_squared_to(bd[0])
				tg = en
		if tg != null:
			var diff := wrapf((tg.pos - bd[0]).angle() - bd[1].angle(), -PI, PI)
			bd[1] = bd[1].rotated(clampf(diff, -5.0 * dt, 5.0 * dt))
		bd[0] += bd[1] * dt
		fams.add_patch(bd[0]) if int(bd[5] * 60.0) % 5 == 0 else null
		bullets.clear_near(bd[0], 24.0, fx)
		for en: EnemyLayer.Enemy in enemies.list:
			if not en.dead and not bd[4].has(en.id) and en.pos.distance_to(bd[0]) < 22.0 + en.radius:
				bd[4][en.id] = true
				dmg_src = "bomb"
				if G.has("k_burnout") and en.burn_t > 0.0:
					en.hurt(en.burn_dps * 8.0, self)
					fx.burst(en.pos, Color(1, 0.8, 0.3), 26, 44.0)
				en.burn_t = 3.0
				en.burn_dps = maxf(en.burn_dps, 14.0 * G.dmg_now())
				en.hurt(bd[3], self)
				fx.burst(en.pos, Color(1, 0.5, 0.2), 16, 32.0)
	birds = birds.filter(func(x): return x[2] > 0.0 or (x[5] < 2.4 and x[0].y > -30.0 and x[0].x > -40.0 and x[0].x < G.FIELD_W + 40.0))
	if not birds.is_empty():
		player.invuln = maxf(player.invuln, 0.3)

## 妹红的专属秘符：火环、燃烧轨迹
func _tick_mokou(dt: float) -> void:
	ring_cd -= dt
	wing_cd -= dt
	if G.has("k_wing") and player.speed_s > 60.0 and wing_cd <= 0.0:
		wing_cd = 0.08
		fams.add_patch(player.position + Vector2(0, 6))
	if G.has("k_ring") and G.run.hearts <= 1 and ring_cd <= 0.0:
		ring_cd = 0.5
		var pp := player.position
		dmg_src = "k_ring"
		for en: EnemyLayer.Enemy in enemies.list:
			if not en.dead and en.pos.distance_to(pp) < 62.0 + en.radius:
				en.burn_t = 3.0
				en.burn_dps = maxf(en.burn_dps, 14.0 * G.dmg_now())
				en.hurt(16.0 * G.dmg_now(), self)
		var near = null
		var bd := 40.0 * 40.0
		for bl: BulletLayer.Bullet in bullets.list:
			if not bl.dead and bl.pos.distance_squared_to(pp) < bd:
				bd = bl.pos.distance_squared_to(pp)
				near = bl
		if near != null:
			near.dead = true
			fx.burst(near.pos, Color(1, 0.6, 0.2), 6, 10.0)

## 岩笠的诅咒：四散的火刃
func _curse() -> void:
	if G.has("k_curse"):
		for i in 24:
			shots.spawn("fire", player.position, Vector2.from_angle(TAU * i / 24.0) * 190.0, 14.0 * G.dmg_now(), {"burn": 10.0 * G.dmg_now(), "rot": true, "pierce": 1, "src": "k_curse"})

## 浴火重生（妹红）：清空敌弹、点燃所有敌人；返回是否成功
func _rebirth() -> bool:
	if G.run.char != "mokou":
		return false
	if G.has("k_hourai") and not rose:
		rose = true
	elif G.run.get("rebirth", 0) > 0:
		G.run["rebirth"] -= 1
	else:
		return false
	G.run["reborn"] = G.run.get("reborn", 0) + 1
	if G.run.reborn >= 3:
		G.ach("rebirth3")
	G.run.hearts = G.run.max_hearts if G.has("k_rebirth") else mini(2, G.run.max_hearts)
	player.invuln = maxf(player.invuln, 3.0)
	_clear_to_points()
	for en: EnemyLayer.Enemy in enemies.list:
		if not en.dead:
			en.burn_t = 3.0
			en.burn_dps = maxf(en.burn_dps, 25.0 * G.dmg_now())
	for i in 3:
		birds.append([player.position, Vector2.from_angle(-PI / 2.0 + (i - 1) * 0.6) * 250.0, 0.05 + i * 0.12, 90.0 * G.dmg_now(), {}, 0.0])
	fx.burst(player.position, Color(1, 0.5, 0.2), 50, 110.0)
	banner = "浴火重生"
	banner_t = 1.4
	shake = 0.3
	Au.sfx("fire", 2.0, 0.0, 0.8)
	return true

## 不夜城红：以自机为中心的十字光柱，随自机移动；光柱外的敌人也会受到较轻的灼烧
func _tick_cross(dt: float) -> void:
	cross_t -= dt
	var pc: Vector2 = player.position
	var hw := cross_w / 2.0
	dmg_src = "bomb"
	for en: EnemyLayer.Enemy in enemies.list:
		if not en.dead:
			var inside: bool = absf(en.pos.x - pc.x) < hw + en.radius or absf(en.pos.y - pc.y) < hw + en.radius
			en.hurt(cross_dps * (1.0 if inside else 0.35) * dt, self)
	var k := 0
	var brood := G.has("r_scarlet")
	for bl: BulletLayer.Bullet in bullets.list:
		if not bl.dead and (absf(bl.pos.x - pc.x) < hw or absf(bl.pos.y - pc.y) < hw):
			bl.dead = true
			k += 1
			if brood and k <= 3 and shots.list.size() < 160:
				shots.spawn("bat", bl.pos, Vector2.from_angle(randf() * TAU) * 130.0, 9.0 * G.dmg_now(), {"homing": 8.0, "src": "r_scarlet"})
			elif k % 3 == 0:
				items.drop_points([bl.pos])
	player.invuln = maxf(player.invuln, 0.3)
	shake = maxf(shake, 0.05)

## 灵梦的专属秘符：踢阴阳玉、鬼缚阵、直觉
const WARD_R := 46.0
func _tick_reimu(dt: float) -> void:
	var pp := player.position
	for bl in balls:
		bl[2] += dt
		bl[0] += Vector2(0, -150.0) * dt
		dmg_src = "b_kick"
		for en: EnemyLayer.Enemy in enemies.list:
			if not en.dead and not bl[1].has(en.id) and en.pos.distance_to(bl[0]) < 17.0 + en.radius:
				bl[1][en.id] = true
				en.hurt(110.0 * G.dmg_now(), self)
				fx.burst(en.pos, Color(1, 0.6, 0.6), 16, 30.0)
				shake = maxf(shake, 0.08)
		for k: BulletLayer.Bullet in bullets.list:
			if not k.dead and k.pos.distance_squared_to(bl[0]) < 19.0 * 19.0:
				k.dead = true
				bullets._van(k)
	balls = balls.filter(func(x): return x[0].y > -24.0)
	if ward_t > 0.0:
		ward_t -= dt
		dmg_src = "b_ward"
		for en: EnemyLayer.Enemy in enemies.list:
			if not en.dead and en.pos.distance_to(ward_pos) < WARD_R + en.radius:
				en.hurt(130.0 * G.dmg_now() * dt, self)
		bullets.clear_near(ward_pos, WARD_R, fx)
	if state != "play":
		return
	if G.has("b_kick"):
		kick_cd -= dt
		if kick_cd <= 0.0 and enemies.alive() > 0:
			kick_cd = 6.0
			balls.append([pp + Vector2(0, -14), {}, 0.0])
			Au.sfx("drum", -8.0, 0.0, 1.4)
			fx.burst(pp + Vector2(0, -10), Color(1, 0.7, 0.7), 10, 20.0)
	ward_cd -= dt
	if G.has("b_ward") and ward_cd <= 0.0 and player.focus_t >= 3.0:
		ward_cd = 12.0
		ward_t = 2.0
		ward_pos = pp
		fx.burst(pp, Color(1, 0.5, 0.5), 24, WARD_R)
		Au.sfx("shield", -6.0, 0.0, 0.8)
	sense_cd -= dt
	if G.has("b_sense") and sense_cd <= 0.0 and player.invuln <= 0.0:
		for k: BulletLayer.Bullet in bullets.list:
			if not k.dead and k.pos.distance_squared_to(pp) < 12.0 * 12.0 and (pp - k.pos).dot(k.vel) > 0.0:
				sense_cd = 9.0
				bullet_slow_t = maxf(bullet_slow_t, 1.2)
				fx.text(pp + Vector2(0, -18), "！", Color(1, 0.9, 0.5))
				Au.sfx("stop", -10.0, 0.0, 1.4)
				break

## 捡到钱
func on_coin() -> void:
	sana.on_item("coin")
	if G.has("b_coin") and state == "play":
		var tg = shots.nearest(player.position, enemies.list)
		var dir: Vector2 = Vector2.UP if tg == null else (tg.pos - player.position).normalized()
		shots.spawn("coin", player.position, dir * 280.0, 24.0 * G.dmg_now(), {"pierce": 99, "radius": 5.0, "src": "b_coin"})

## 蕾米莉亚的专属秘符：冷却、满月、大卫之星
func _tick_remilia(dt: float) -> void:
	walk_cd -= dt
	cradle_cd -= dt
	pact_cd -= dt
	G.moon_on = G.has("r_moon") and state == "play" and ((boss != null and not boss.dead and boss.hp < boss.max_hp * 0.5) if boss != null else wave_i == waves.size() - 1)
	if not G.has("r_david") or state != "play":
		return
	david_cd -= dt
	var tg = shots.nearest(player.position, enemies.list)
	if david_cd <= 0.0 and tg != null:
		david_cd = 5.0
		david = [tg.pos, randf() * PI, 5, 0.0]
		bullets.clear_near(tg.pos, 46.0, fx)
		fx.burst(tg.pos, Color(1, 0.3, 0.4), 18, 46.0)
		Au.sfx("thunder", -10.0, 0.0, 0.9)
	if not david.is_empty():
		david[3] -= dt
		if david[3] <= 0.0:
			david[3] = 0.1
			david[2] -= 1
			shots.src = "r_david"
			for i in 3:
				var a: float = david[1] + PI / 3.0 * i
				var off := Vector2.from_angle(a + PI / 2.0) * 7.0
				fams.beam(david[0] + off - Vector2.from_angle(a) * 260.0, a, 4.0, 7.0 * G.dmg_now(), Color(1.0, 0.35, 0.45), false, false, 520.0)
			shots.src = ""
			if david[2] <= 0:
				david = []

## 蕾米莉亚的防御类秘符；返回 true 表示这次被弹被化解
func _remilia_dodge() -> bool:
	if G.has("r_walk") and walk_cd <= 0.0 and player.speed_s > 60.0:
		walk_cd = 10.0
		player.invuln = 0.9
		fx.burst(player.position, Color(0.7, 0.1, 0.25), 22, 30.0)
		fx.text(player.position + Vector2(0, -16), "化作蝙蝠", Color(1, 0.5, 0.6))
		for i in 4:
			shots.spawn("bat", player.position, Vector2.from_angle(TAU * i / 4.0) * 140.0, 6.0 * G.dmg_now(), {"homing": 7.0, "src": "r_walk"})
		return true
	if G.has("r_fate") and not fate_used:
		fate_used = true
		player.invuln = 1.2
		_clear_to_points()
		bullet_slow_t = maxf(bullet_slow_t, 1.5)
		_dbf.color.a = 0.4
		Au.sfx("stop", 0.0, 0.0, 0.8)
		fx.text(player.position + Vector2(0, -16), "命运改写", Color(1, 0.4, 0.5))
		return true
	return false

## 恶魔摇篮：撞到敌人时由 EnemyLayer 调用；返回 true 表示不算被弹
func ram(e) -> bool:
	if not G.has("r_cradle") or cradle_cd > 0.0 or player.invuln > 0.0:
		return false
	cradle_cd = 2.0
	player.invuln = 0.7
	dmg_src = "r_cradle"
	e.hurt(120.0 * G.dmg_now(), self)
	fx.burst(e.pos, Color(1, 0.2, 0.3), 24, 36.0)
	Au.sfx("drum", -2.0)
	return true

## 符卡限时到了：直接进入下一阶段（不算收取）；最后一张则算击破
func on_spell_timeout(e) -> void:
	if trial is PhotoShoot:
		trial.lose("截稿时间到")
		return
	if trial != null:   # 试炼：时间到就结束
		e.dead = true
		boss = null
		_win()
		banner = "时间到"
		return
	if encore >= 0:   # 加演：撑到时间结束也算
		_encore_end(true)
		return
	phase_clean = false
	if mid != "":   # 乱入的人：时间到就自己走，不算打倒
		_spell_result(e.phases[e.phase_i])
		_rec_phase(e.phases[e.phase_i].name)
		defeat_line = Mids.say(mid, "bye")
		e.dead = true
		fx.burst(e.pos, Color(0.8, 0.8, 1.0), 20, 40.0)
		_win()
		banner = "时间到"
		return
	banner = "时间到"
	banner_t = 1.2
	e.hp = 0.001
	e.hurt(1.0, self)

func slow_max() -> float:
	return SLOW_MAX * (2.0 if G.has("bullet_time") else 1.0)

func add_bomb(v: float) -> void:
	if G.rule("r_nobomb"):
		return
	if G.wx("hanagumori") and v > 0.0 and v < 1.0:
		return
	if G.wx("souten") and v > 0.0 and v < 1.0:
		v *= 1.6
	if G.asc() >= 10 and v > 0.0 and v < 1.0:
		v *= 1.0 - 0.2 * G.asc_k()
	if G.rule("d_charge") and v > 0.0 and v < 1.0:
		v *= 1.6
	if G.rule("c_bomb") and v > 0.0 and v < 1.0:
		v *= 0.5
	var had := int(G.run.bomb)
	G.run.bomb = minf(float(G.bomb_max()), G.run.bomb + v)
	if int(G.run.bomb) > had and state == "play":   # 攒满一格
		Au.sfx("full", -7.0, 0.0, 1.0 + 0.12 * (int(G.run.bomb) - 1))

func graze_radius() -> float:
	return player.graze_radius() * (1.0 + 0.08 * G.spirit_lv) * (1.5 if afterglow_t > 0.0 else 1.0) * (1.5 if (G.nd_full and G.has("nd_mirror")) else 1.0) * (1.4 if G.rule("d_graze") else 1.0) * (1.4 if G.wx("kaisei") else 1.0)

## 一次擦弹的符卡充能（随连击倍率，最多 ×3；吃剃刀边缘、红茶、余韵等加成）
func graze_charge() -> float:
	var mult := 1.0 + 0.08 * mini(graze_combo, 25)
	return 0.02 * mult * (2.0 if G.wx("tenkiame") else 1.0) * (1.15 if (G.run.char == "reimu" and G.has_fam("amulet")) else 1.0) * (2.0 if G.has("razor") else 1.0) * (1.4 if G.has("tea") else 1.0) * (1.3 if G.has("l_eye") else 1.0) * (1.0 + 0.2 * clampi(G.run.max_hearts - G.run.hearts, 0, 5) if G.has("q_smoke") else 1.0) * (2.0 if (G.has("l_fu") and G.run.hearts == 1) else 1.0) * (2.0 if afterglow_t > 0.0 else 1.0) * G.way_graze * engr.charge() * (1.0 + Twins.total("charge"))

## 敌人受到的伤害（星图按伤害计数）
func on_dealt(d: float) -> void:
	_dmg[dmg_src] = _dmg.get(dmg_src, 0.0) + d
	fams.on_dealt(d)
	wayfx.on_dealt()

## 吃到 P 点：等于 3 次擦弹的充能
func on_power() -> void:
	sana.on_item("power")
	wayfx.on_power()
	add_bomb(graze_charge() * 3.0 * (1.8 if G.has("ladle") else 1.0))
	if G.has("ufo"):
		G.run["ufo_n"] = G.run.get("ufo_n", 0) + 1
		if G.run.ufo_n >= 12:
			G.run.ufo_n = 0
			G.heal(1)
			fx.text(player.position + Vector2(0, -14), "+1 心", Color(1, 0.5, 0.6))
	Au.sfx("power", -2.0)

## 掉钱：整体掉率只有原来的 30%（按概率取整）
func drop_coins_scaled(pos: Vector2, n: int) -> void:
	var f := n * 0.3 * (1.5 if G.has("l_moriya") else 1.0)
	var k := int(f) + (1 if randf() < f - int(f) else 0)
	if k > 0:
		items.drop_coins(pos, k)

## 擦弹：连击越高充能越快；「灵札回敬」会顺手反击
## real = false：只涨连击（博丽结界），不充能、不算擦弹次数
## 让敌弹几乎停住一会儿
func freeze_bullets(sec: float) -> void:
	bullet_slow_t = maxf(bullet_slow_t, sec)

func on_graze(pos: Vector2, real := true) -> void:
	graze_combo += 1
	if graze_combo == 3:
		G.tip("graze")
	top_combo = maxi(top_combo, graze_combo)
	wayfx.on_combo(graze_combo)
	fams.slash.on_graze()
	youmu.on_graze()
	saku.on_graze()
	sana.on_graze()
	cards.on_graze()
	fams.bolt.on_graze()
	fams.flower.on_graze()
	if graze_combo == 50:
		G.ach("combo50")
	elif graze_combo == 100:
		G.ach("combo100")
	combo_t = 0.8 * (2.0 if G.has("focus") else 1.0)
	if trial != null:
		if real:
			grazes += 1
			G.lens_n = grazes
		Au.sfx("graze", -8.0)
		return
	if real:
		grazes += 1
		G.lens_n = grazes
		G.run.grazes_ch += 1
	if G.has("r_lance") and graze_combo % 20 == 0:
		shots.spawn("gungnir", player.position, Vector2(0, -300.0), 40.0 * G.dmg_now(), {"homing": 6.0, "pierce": 99, "rot": true, "radius": 6.0, "src": "r_lance"})
	if G.has("h_photo") and graze_combo % 15 == 0:
		_take_photo()
	if G.has("k_feather") and graze_combo % 10 == 0:
		for i in 2:
			shots.spawn("fire", player.position, Vector2((i * 2 - 1) * 120.0, -150.0), 13.0 * G.dmg_now(), {"burn": 10.0 * G.dmg_now(), "homing": 9.0, "rot": true, "src": "k_feather"})
	if G.has("b_burst") and graze_combo % 15 == 0:
		for i in 8:
			shots.spawn("amulet", player.position, Vector2.from_angle(TAU * i / 8.0) * 190.0, 9.0 * G.dmg_now(), {"homing": 8.0, "rot": true, "src": "b_burst"})
	if G.has("graze_shield") and graze_combo % 30 == 0:
		bullets.clear_near(player.position, 55.0, fx)
		fx.burst(player.position, Color(0.8, 1.0, 1.0), 16, 55.0)
	if G.has("am_orbit") and G.has_fam("amulet") and graze_combo % 20 == 0:
		fams.am_ring = mini(8, fams.am_ring + 2)
	if not real:
		return
	if G.has("graze_coin") and grazes % 15 == 0:
		items.drop_coins(pos, 1)
	if G.has("reflect"):
		var tg = shots.nearest(pos, enemies.list)
		var dir: Vector2 = Vector2.UP if tg == null else (tg.pos - pos).normalized()
		shots.spawn("amulet", pos, dir * 260.0, 16.0 * G.dmg_now(), {"homing": 10.0, "rot": true})
	add_bomb(graze_charge() * (2.0 if G.card_t > 0.0 else 1.0))
	Au.sfx("graze", -4.0, 0.0, 1.0 + 0.02 * mini(graze_combo, 30))
	fx.spark(pos, Color(1, 1, 1))
	if G.has("counter") and counter_cd <= 0.0:
		counter_cd = 0.06
		shots.spawn("amulet", player.position, Vector2.UP.rotated(randf_range(-0.6, 0.6)) * 220.0, 8.0 * G.dmg_now(), {"homing": 12.0, "rot": true})

## 灵点：提升本场战斗的灵压等级
func on_point() -> void:
	sana.on_item("point")
	spirit += 1
	sealfx.on_point()
	var lv := mini(5, spirit / 40)
	if lv > G.spirit_lv:
		G.spirit_lv = lv
		fx.text(player.position + Vector2(0, -18), "灵压 Lv%d" % lv, Color(0.6, 0.95, 1.0))
	if G.has("cycle"):
		add_bomb(0.006)
	if G.has("m_collect"):
		add_bomb(0.003)

## 把消掉的敌弹变成灵点
func _clear_to_points() -> int:
	var pts := bullets.clear_all(fx)
	items.drop_points(pts)
	return pts.size()

func on_enemy_killed(e) -> void:
	kills += 1
	G.run.kills += 1
	wayfx.on_kill(e.pos)
	Au.sfx("bosskill" if e.is_boss else "kill", 0.0 if e.is_boss else -5.0)
	fx.burst(e.pos, Color(0.6, 0.9, 1.0), 8 if not e.is_boss else 40, 18.0 if not e.is_boss else 50.0)
	drop_coins_scaled(e.pos, e.coins)
	if not e.is_boss:
		MobDex.note(e.kind)
		if ally != null and ally.id == "tewi" and randf() < 0.5:
			items.drop_coins(e.pos, 1)
	if e.is_boss:
		items.drop_power(e.pos, 3)
	elif randf() < (0.16 if G.has("snake") else 0.08):
		items.drop_power(e.pos, 1)
	if not G.wx("tenkiame"):
		add_bomb(0.015 * (2.0 if G.has("burst_cd") else 1.0))
	weather.on_kill()
	sana.on_kill()
	if e.mech == "split" and e.split_lv > 0:
		for sg in [-1.0, 1.0]:
			enemies.spawn("m_split", {"type": "drift", "pos": e.pos + Vector2(sg * 6.0, 0), "vel": Vector2(sg * 45.0, -30.0)}, get_meta("hp_mult"), {"split_lv": e.split_lv - 1, "scale": e.scale * 0.68, "hp_k": 0.45 if e.split_lv == 2 else 0.2})
	if e.kind.begins_with("m_") and (e.mech != "split" or e.split_lv == 2):
		feat["mech"] = feat.get("mech", 0) + 1
	if MobMech.MARK.has(e.mech):
		MobMech.on_kill(e, self)
	elif e.mech == "bomber":
		Pat.ring(self, e.pos, 12, 62.0, randf() * TAU, 0, 0)
		fx.burst(e.pos, Color(1, 0.5, 0.4), 16, 34.0)
	Weapons.on_kill(self)
	if G.has("r_brood"):
		for i in 2:
			shots.spawn("bat", e.pos, Vector2.from_angle(randf() * TAU) * 140.0, 8.0 * G.dmg_now(), {"homing": 7.0, "src": "r_brood"})
	if G.has("m_borrow") and randf() < 0.25:
		items.drop_coins(e.pos, 1)
	if e.ice_mark or e.frozen_t > 0.0:   # 冻住的敌人碎裂，消除附近敌弹
		bullets.clear_near(e.pos, 45.0 * (1.5 if G.has("ic_fairy") else 1.0), fx)
		fx.burst(e.pos, Color(0.7, 0.95, 1.0), 14, 30.0)
	if e.burn_t > 0.0 and G.has("fr_ember"):
		sealfx.ember(e.pos)
	if e.burn_t > 0.0 and G.has("k_ember"):
		add_bomb(0.05)
	if e.burn_t > 0.0 and G.has_fam("fire") and (not e.fire_chain or G.has("fr_phoenix")):
		fams.fire_burst(e.pos)
	if e.is_boss and encore >= 0:
		encore_ok = true
		_clear_to_points()
		shake = 0.4
	elif e.is_boss:
		if G.has("b_hunt"):
			G.run["hunt_n"] = G.run.get("hunt_n", 0) + 1
		_rec_phase(e.phases[e.phase_i].name)
		_spell_result(e.phases[e.phase_i])
		var aid: String = "boss_" + e.def.get("ach", e.kind.trim_suffix("_b"))
		if kind == "boss":
			if Db.ACH.has(aid):
				G.ach(aid)
			if hits == 0:
				G.ach("nohit_boss")
		if mid != "":
			defeat_line = Mids.say(mid, "win")
			var mb: int = Mids.COINS * G.run.chapter
			G.run.money += mb
			earned += mb
			G.main.toast("赶走了%s　+%d 钱" % [e.def.name, mb])
			G.main.toast(Mids.give(mid))
			if not G.bot:
				G.ach("mid1")
				G.meta.get_or_add("mids", {})[mid] = true
				if G.meta.mids.size() >= Mids.LINES.size():
					G.ach("midall")
		if Db.DEFEAT.has(e.kind):
			defeat_line = "%s：「%s」" % [e.def.name, Db.DEFEAT_BY.get(G.run.char, {}).get(e.kind, Db.DEFEAT_ANY.get(e.kind, Db.DEFEAT[e.kind]) if G.run.has("rush") else Db.DEFEAT[e.kind])]
		_clear_to_points()
		shake = 0.4
		G.buzz(45)
	if G.has("redtea"):
		G.run.tea_kills += 1
		if G.run.tea_kills >= 40:
			G.run.tea_kills = 0
			G.heal(1)
			fx.text(player.position + Vector2(0, -14), "+1 心", Color(1, 0.5, 0.6))
	if G.has("l_cup"):
		G.run["cup"] = G.run.get("cup", 0) + 1
		if G.run.cup >= 30:
			G.run.cup = 0
			G.heal(1)
			fx.text(player.position + Vector2(0, -14), "+1 心", Color(1, 0.5, 0.6))

func on_boss_phase(e) -> void:
	if G.bot:
		_phase_log.append("%.0f" % (_bt - (_phase_log.reduce(func(a, x): return a + float(x), 0.0) if not _phase_log.is_empty() else 0.0)))
	_rec_phase(e.phases[e.phase_i - 1].name)
	wayfx.on_wave()
	youmu.on_wave()
	saku.on_wave()
	sana.on_wave()
	own.on_wave()
	_spell_result(e.phases[e.phase_i - 1])
	hud.cutin("p_" + e.phases[e.phase_i].get("tex", e.def.tex).trim_prefix("c_"))
	Au.sfx("phase")
	for en: EnemyLayer.Enemy in enemies.list:   # Boss 召唤的人偶随符卡一起退场
		if en.owner == e:
			en.gone = true
	_clear_to_points()
	fx.burst(e.pos, Color(1, 0.8, 0.9), 24, 40.0)
	drop_coins_scaled(e.pos, 8)
	items.drop_power(e.pos, 3)
	shake = 0.25
	if e.phase_name() != "":
		G.tip("spell")
		spell_bg.declare()

## 倒下了：记下倒在谁的哪张符卡（结算页用），这张也算挑战过一次
func _fell() -> void:
	rewind.seal(self)
	if G.bot:   # 测试：记下机器人倒在第几章的谁手里
		for c in G.main.get_children().filter(func(c): return c.has_method("note")):
			c.note("fell@%d.%d %s hits=%d sum=%d by=%s" % [G.run.chapter, G.run.floor, boss.kind if boss != null else kind, hits, G.run.get("stats", {}).get("hits", 0), ",".join(_hit_by.keys().map(func(k): return "%s*%d" % [k, _hit_by[k]]))])
	if boss == null or boss.dead or G.bot or not G.practice.is_empty():
		return
	var nm: String = boss.phase_name()
	G.run["fell"] = {"boss": boss.kind, "name": nm}
	if kind in ["boss", "elite"] and not G.run.has("rush"):
		Again.note(boss_override if boss_override != "" else boss.kind, false)
	if nm != "":
		var key: String = boss.kind + ":" + nm
		var rec: Dictionary = G.meta.spells.get(key, {"try": 0, "cap": 0})
		rec.try += 1
		G.meta.spells[key] = rec

## 对决：Boss 或精英宣言符卡之后的 DUEL_T 秒里按符卡，威力更大，她这张符卡的出弹也会变慢。代价是这张收取不了
const DUEL_T := 1.8
const DUEL_POWER := 1.4
const DUEL_EASE := 0.78
func duel_open() -> bool:
	return boss != null and not boss.dead and state == "play" and trial == null and encore < 0 and boss.pause <= 0.0 and boss.spell_t < DUEL_T and boss.phase_name() != "" and not boss.tm.has("duel")

## 符卡收取：本阶段没被弹、没放符卡 → 额外奖励
func _spell_result(ph: Dictionary) -> void:
	if not G.practice.is_empty():   # 练习：只记练习次数，不算正式收取
		_prac_clean = phase_clean
		return
	if ph.name != "" and boss != null and not G.bot:   # 图鉴：这张符卡的挑战 / 收取次数
		var key: String = boss.kind + ":" + ph.name
		var rec: Dictionary = G.meta.spells.get(key, {"try": 0, "cap": 0})
		rec.try += 1
		if phase_clean:
			rec.cap += 1
			G.meta.caps += 1
			G.ach("capture1")
			if G.meta.caps >= 20:
				G.ach("capture20")
			if G.meta.caps >= 50:
				G.ach("capture50")
			if ph.has("lw"):
				G.ach("lastword")
			if ph.name.contains("The World"):
				G.ach("timestop")
		G.meta.spells[key] = rec
	if ph.name != "" and phase_clean:
		caps += 1
		own.on_capture()
		if G.has("mokugyo"):
			G.run["mokugyo_n"] = G.run.get("mokugyo_n", 0) + 1
		var bonus: int = 12 * G.run.chapter
		if G.has("news"):
			bonus += 15
			add_bomb(0.5)
		G.run.money += bonus
		earned += bonus
		banner = "收取符卡　+%d钱" % bonus
		banner_t = 1.6
		Au.sfx("capture")
	phase_clean = true

func player_hit(by := "") -> void:
	if player.invuln > 0.0 or state != "play" or G.dev_god:
		return
	_by = by if by != "" or boss == null else boss.kind   # 晚一拍才放出来的弹，算在场上的对手头上
	if encore >= 0:   # 加演：碰到一下就结束，不扣心
		Au.sfx("phit")
		G.buzz(40)
		_encore_end(false)
		return
	if trial != null:   # 试炼：只记次数
		hits += 1
		graze_combo = 0
		player.invuln = 1.5
		shake = 0.2
		Au.sfx("phit")
		G.buzz(40)
		bullets.clear_near(player.position, 48.0, fx)
		fx.burst(player.position, Color(1, 0.5, 0.5), 14, 28.0)
		if trial is PhotoShoot:
			trial.on_hit()
		return
	if G.bot and boss != null and not boss.dead and boss.pause <= 0.0:
		G.bot_pat.get_or_add(boss.phases[boss.phase_i].pat, [0.0, 0])[1] += 1
	if player.guard or player.guard_bat:
		var by_bat: bool = player.guard_bat
		if by_bat:
			player.guard_bat = false
		else:
			player.guard = false
			player.guard_cd = 12.0
		Au.sfx("shield_break")
		player.invuln = 1.0
		bullets.clear_near(player.position, 45.0, fx)
		fx.text(player.position + Vector2(0, -16), "不夜城！" if by_bat else "不动明王！", Color(0.6, 0.95, 1.0))
		return
	if cards.guard() or sealfx.pay() or wayfx.leaf():
		return
	if G.run.char == "remilia" and _remilia_dodge():
		return
	if G.run.char == "renko" and _renko_dodge():
		return
	if saku.guard():
		return
	if youmu.guard():
		return
	if G.has("fr_fujiwara"):
		fams.fujiwara()
	if G.bot and G.bot_mortal and G.run.bomb >= 1.0 and randf() < 0.5:   # 模拟玩家一半的时候能决死
		use_bomb()
		return
	if _can_deathbomb():
		db_t = deathbomb_window()
		player.invuln = db_t + 0.1
		_dbf.color.a = 0.45
		Au.sfx("phit", -3.0, 0.0, 1.4)
		fx.burst(player.position, Color(1, 1, 1), 12, 24.0)
		return
	_apply_hit()

## 决死：被弹后的短窗口（手机上比原作宽一些）
func deathbomb_window() -> float:
	return 0.25 * (2.0 if G.has("db_epic") else 1.0)

func _can_deathbomb() -> bool:
	if G.bot or G.dev_god or G.run.bomb < 1.0:
		return false
	return not (G.has("m_final") and G.borrowed() == "" and G.run.bomb < G.bomb_max())

## 真正结算一次被弹
func _apply_hit(after_window := false) -> void:
	db_t = 0.0
	hits += 1
	if _by != "":
		_hit_by[_by] = _hit_by.get(_by, 0) + 1
	G.clean_t = 0.0
	G.plate_t = 8.0
	if boss != null and not boss.dead and boss.phases[0].pat == "yrg0" and G.practice.is_empty() and G.run.money > 0:   # 疫病神：打中了就摸走钱
		var lost := mini(12, G.run.money)
		G.run.money -= lost
		fx.text(player.position + Vector2(0, -24), "被摸走 %d 钱" % lost, Color(1, 0.85, 0.35))
	phase_clean = false
	graze_combo = 0
	if not after_window:   # 决死窗口结束时不再响第二次（被弹瞬间已经响过）
		Au.sfx("phit")
	bullets.clear_near(player.position, 128.0 if G.has("karakasa") else 64.0, fx)   # 只消掉身边的子弹
	fx.burst(player.position, Color(1, 0.3, 0.4), 24, 36.0)
	own.on_hit()
	cards.on_hit()
	shake = 0.3
	G.buzz(70)
	player.invuln = 2.0 + (1.0 if G.has("camo") else 0.0) + (1.0 if G.has("l_egret") else 0.0) + (1.5 if G.has("q_umb") else 0.0)
	if G.has("overload"):
		G.run.bomb = 0.0
	if G.has("lantern"):
		add_bomb(1.0)
	if G.has("karakasa"):
		add_bomb(0.5)
	_curse()
	G.tip("hit")
	if G.has("thorn"):
		dmg_src = "thorn"
		for en: EnemyLayer.Enemy in enemies.list:
			if not en.dead:
				en.hurt(130.0 * pow(1.55, G.depth()), self)   # 敌人体力每章 ×1.55，跟着涨
	if G.dev_god or (G.bot and (not G.bot_mortal or (G.run.get("night", 1) == 1 and OS.get_cmdline_user_args().has("--night")))):
		return
	if G.run.shield > 0:
		G.run.shield -= 1
		Au.sfx("shield_break")
		fx.text(player.position + Vector2(0, -16), "护身结界！", Color(0.6, 0.9, 1.0))
		return
	G.run.hearts -= G.hit_cost()
	if G.run.hearts <= 0:
		if _rebirth():
			pass
		elif G.has("fr_epic") and G.run.get("phx_ch", 0) != G.run.chapter:   # 浴火重生：每章一次
			G.run["phx_ch"] = G.run.chapter
			G.run.hearts = 1
			player.invuln = maxf(player.invuln, 2.5)
			bullets.clear_all(fx)
			for en: EnemyLayer.Enemy in enemies.list:
				if not en.dead:
					en.burn_t = 3.0
					en.burn_dps = maxf(en.burn_dps, 20.0 * G.dmg_now())
			fx.burst(player.position, Color(1, 0.5, 0.2), 40, 90.0)
			fx.text(player.position + Vector2(0, -16), "浴火重生！", Color(1, 0.7, 0.3))
		elif G.has("elixir") and not G.run.revived:
			G.run.revived = true
			G.run.hearts = 2
			fx.text(player.position + Vector2(0, -16), "蓬莱之药！", Color(1, 0.9, 0.5))
		elif G.run.dolls > 0:
			G.run.dolls -= 1
			G.run.hearts = 2
			fx.text(player.position + Vector2(0, -16), "替身人偶！", Color(1, 0.9, 0.5))
		elif not dream_snap.is_empty():
			_wake_up()
		else:
			state = "lost"
			_fell()
			end_t = 1.8
			banner = "满身疮痍"
			banner_t = 1.8

## 符卡：一次用掉所有存满的格数，格数越多越强（憋大放小）
const BOMB_NAMES := ["", "灵符「梦想封印」", "神灵「梦想封印·瞬」", "「梦想天生」"]
func use_bomb() -> void:
	if trial is PhotoShoot:
		trial.shutter()
		return
	if trial != null:
		return
	if encore >= 0 or G.rule("r_nobomb"):   # 加演、「不许放符卡」
		Au.sfx("deny", -8.0)
		return
	var k := int(floorf(G.run.bomb))
	var pact: bool = k < 1 and G.has("r_pact") and G.run.hearts > 1 and pact_cd <= 0.0
	if (k < 1 and not pact) or state != "play":
		if state == "play" and not G.bot:   # 还没攒满：按了有个回应
			Au.sfx("deny", -8.0)
		return
	if pact:   # 血之契约：用 1 心换两格符卡
		pact_cd = 4.0
		G.run.hearts -= 1
		G.run.bomb += 2.0
		k = 2
		fx.text(player.position + Vector2(0, -30), "血之契约 -1 心", Color(1, 0.35, 0.45))
	if G.has("m_final") and G.borrowed() == "" and G.run.bomb < G.bomb_max():
		fx.text(player.position + Vector2(0, -18), "还没存满", Color(1, 0.8, 0.5))
		return
	wayfx.on_bomb()
	own.on_bomb()
	fams.clay.on_bomb()
	k = engr.cut_k(mini(k, 3))
	if k >= 3:
		G.ach("bomb3")
	db_power = 1.0
	if db_t > 0.0:   # 决死成功：抵消这次被弹
		db_t = 0.0
		phase_clean = false
		db_power = 1.5 if G.has("db_epic") else 1.0
		fx.text(player.position + Vector2(0, -26), "决死！", Color(1, 1, 0.7))
		G.ach("deathbomb")
		if G.has("db_refund"):
			G.run.bomb += k * 0.5   # 返还一半进度（在下面扣除之前先加上）
			afterglow_t = maxf(afterglow_t, 6.0)
			fx.text(player.position + Vector2(0, -38), "决死结界", Color(1, 0.8, 0.95))
	if duel_open():   # 对决：她刚宣言完，你也亮出符卡
		boss.tm["duel"] = true
		boss.ease_k *= DUEL_EASE
		db_power *= DUEL_POWER
		fx.text(boss.pos + Vector2(0, 30), "符卡对决！", Color(1, 0.85, 0.4))
		fx.burst((boss.pos + player.position) / 2.0, Color(1, 0.85, 0.5), 30, 70.0)
		G.run["duels"] = int(G.run.get("duels", 0)) + 1
		G.ach("duel1")
		feat["duel"] = 1
		if int(G.run.duels) >= 5:
			G.ach("duel5")
	db_power *= engr.power(k)
	G.run.bomb -= k
	G.sutra += 1
	phase_clean = false
	Au.sfx("bomb")
	player.invuln = maxf(player.invuln, 2.0 + 0.8 * k)
	var spots := bullets.list.filter(func(x): return not x.dead).map(func(x): return x.pos) if G.borrowed() == "freeze" or G.run.has("engr") else []
	var n := _clear_to_points()
	bombs += 1
	top_sweep = maxi(top_sweep, n)
	if G.has("camera"):
		items.drop_coins(player.position + Vector2(0, -30), mini(n / 3, 25))
	if G.has("watch"):
		bullet_slow_t = maxf(bullet_slow_t, 4.0)
	if G.has("afterglow"):
		afterglow_t = maxf(afterglow_t, 4.0)
	var kb: bool = G.run.get("kit", 0) >= 1
	if G.borrowed() != "":   # 借来的符卡
		borrow.start(k, G.dmg_now() * G.bomb_dmg() * db_power, spots)
		G.ach("borrow1")
	elif kb:   # 第二、三套装备的符卡
		(bomb_b if G.run.kit == 1 else bomb_c).start(k, G.dmg_now() * G.bomb_dmg() * db_power)
	elif G.run.char == "marisa":
		var fin := 1.5 if G.has("m_final") else 1.0
		var plus := G.has("m_spark_plus")
		spark_t = [0.0, 2.0, 3.0, 4.2][k] * (1.6 if plus else 1.0) * fin
		spark_w = [0.0, 30.0, 42.0, 58.0][k] * (1.3 if plus else 1.0) * fin
		spark_dps = [0.0, 150.0, 190.0, 240.0][k] * G.dmg_now() * G.bomb_dmg() * (3.0 if G.has("m_final") else 1.0) * db_power
		player.invuln = maxf(player.invuln, spark_t + 0.5)
	elif G.run.char == "remilia":
		var rc := G.has("r_cross")
		cross_t = [0.0, 1.8, 2.6, 3.6][k] * (1.6 if rc else 1.0)
		cross_w = [0.0, 26.0, 34.0, 46.0][k] * (1.3 if rc else 1.0)
		cross_dps = [0.0, 140.0, 180.0, 225.0][k] * G.dmg_now() * G.bomb_dmg() * db_power
		player.invuln = maxf(player.invuln, cross_t + 0.5)
	elif G.run.char == "mokou":
		var nb: int = int([0, 4, 8, 13][k] * (1.5 if G.has("k_flock") else 1.0))
		for i in nb:
			birds.append([player.position, Vector2.from_angle(-PI / 2.0 + randf_range(-0.9, 0.9)) * randf_range(230.0, 290.0), 0.02 + i * 0.16, 85.0 * G.dmg_now() * G.bomb_dmg() * db_power, {}, 0.0])
	elif G.run.char == "sanae":
		sana.bomb_gale(k, G.dmg_now() * G.bomb_dmg() * db_power)
	elif G.run.char == "sakuya":
		saku.bomb_world(k, G.dmg_now() * G.bomb_dmg() * db_power)
	elif G.run.char == "youmu":
		youmu.bomb_cuts(k, G.dmg_now() * G.bomb_dmg() * db_power)
	elif G.run.char == "renko":
		var nt: int = [0, 2, 4, 7][k] + (2 if G.has("h_train") else 0)
		for i in nt:
			var up := i % 2 == 0
			var tx: float = player.position.x if i == 0 else randf_range(20.0, G.FIELD_W - 20.0)
			var alive: Array = enemies.list.filter(func(x): return not x.dead)
			if not alive.is_empty() and i % 3 != 2:
				tx = clampf(alive[randi() % alive.size()].pos.x + randf_range(-8, 8), 15.0, G.FIELD_W - 15.0)
			trains.append([tx, field_h + 10.0 if up else -10.0, 0.05 + i * 0.35, 400.0 * G.dmg_now() * G.bomb_dmg() * db_power, -430.0 if up else 430.0, {}])
	if G.run.has("engr"):
		engr.fire(k, G.dmg_now() * G.bomb_dmg() * db_power, spots)
	fams.on_bomb(k)
	var orbs: int = [0, 8, 14, 22][k] if G.run.char == "reimu" and not kb and G.borrowed() == "" else 0
	G.after_t = 5.0
	var dmg: float = [0.0, 60.0, 75.0, 90.0][k] * G.dmg_now() * G.bomb_dmg() * db_power
	if G.has("bomb_shock"):
		dmg_src = "bomb_shock"
		for en: EnemyLayer.Enemy in enemies.list:
			if not en.dead:
				en.hurt(82.0 * k * G.dmg_now(), self)
	if G.has("bomb_heal") and k >= 3:
		G.heal(1)
		fx.text(player.position + Vector2(0, -26), "+1 心", Color(1, 0.5, 0.6))
	if G.has("burst_free") and randf() < 0.25:
		add_bomb(1.0)
		fx.text(player.position + Vector2(0, -36), "二重结界！", Color(1, 0.8, 0.9))
	var top = null
	if G.has("b_gather"):   # 梦想封印·集：盯住体力最高的敌人
		dmg *= 1.4
		for en: EnemyLayer.Enemy in enemies.list:
			if not en.dead and (top == null or en.hp > top.hp):
				top = en
	for i in orbs:
		shots.spawn("orb", player.position, Vector2.from_angle(TAU * i / orbs) * (150.0 + 20.0 * k), dmg, {"homing": 7.0, "pierce": 2 + k, "radius": 6.0 + k, "life": 3.5 + k * 0.5, "aim": top, "clear_r": 34.0 if G.has("b_scatter") else 0.0, "src": "bomb"})
	if k >= 3:
		bullet_slow_t = maxf(bullet_slow_t, 2.5)
	fx.burst(player.position, Color(1, 0.5, 0.6), 20 + 15 * k, 40.0 + 25.0 * k)
	shake = 0.15 + 0.1 * k
	G.buzz(25 + 15 * k)
	banner = G.kit_def().bombs[k] if G.borrowed() == "" else Borrow.LIST[G.borrowed()][0]
	banner_t = 1.0 + 0.3 * k
	if ally != null:
		ally.assist(k)
	G.chain_n += 1   # 渐入佳境：从下一次开始更强

func bot_step() -> void:
	pass

## 手指灵敏度（设置里 5～20，10 = 手指移动多少角色就移动多少）
func touch_k() -> float:
	return G.meta.settings.get("touch", 10) / 10.0

## 有旋转激光时，离 tx 最近、从现在到激光消失都不会被扫到的横坐标；没有旋转激光返回 -1
func _bot_sweep_x(tx: float, y: float) -> float:
	var rots := bullets.lasers.filter(func(l): return absf(l.rot) > 0.15)
	if rots.is_empty():
		return -1.0
	var best := -1.0
	var bd := 1e9
	for i in 16:
		var x := 10.0 + i * (G.FIELD_W - 20.0) / 15.0
		var pen := absf(x - tx) * 0.3 + absf(x - player.position.x) * 0.2
		for l in rots:
			var end: float = l.a + l.rot * maxf(0.0, l.warn + l.life - l.t)
			if l.has_stop:
				end = l.stop_a
			var qa := (Vector2(x, y) - l.o as Vector2).angle()
			var lo := minf(l.a, end) - 0.1
			var hi := maxf(l.a, end) + 0.1
			for w in [-2, -1, 0, 1, 2]:
				if qa + w * TAU > lo and qa + w * TAU < hi:
					pen += 200.0
					break
		if pen < bd:
			bd = pen
			best = x
	return best

var _human: bool = OS.get_cmdline_user_args().has("--human")
var _weak: bool = OS.get_cmdline_user_args().has("--weak")   # 手生的人：反应慢、看得少、划不准（配 --human）
var _seen := []   # 前几次看到的子弹：[[时刻, near], …]

## --human：像真人一样看弹。0.2 秒前看到的才来得及反应（中间的按直线估），一次只顾得上最近的十来颗，位置看得也不太准
func _human_eyes(near: Array, pp: Vector2) -> Array:
	_seen.append([_bt, near])
	while _seen.size() > 1 and _seen[1][0] <= _bt - (0.35 if _weak else 0.2):
		_seen.pop_front()
	var lag: float = _bt - _seen[0][0]
	var out: Array = _seen[0][1].map(func(x): return [x[0] + x[1] * lag + Vector2(randf_range(-1.5, 1.5), randf_range(-1.5, 1.5)) * (2.0 if _weak else 1.0), x[1], x[2]])
	out.sort_custom(func(a, c): return a[0].distance_squared_to(pp) < c[0].distance_squared_to(pp))
	return out.slice(0, 7 if _weak else 12)

## 机器人走位：每 0.1 秒从 9 个方向里挑一个最不容易撞弹的，同时尽量待在敌人正下方（模拟普通玩家，会失误）
func _bot_move(dt: float) -> void:
	if OS.get_cmdline_user_args().has("--dumb"):   # 旧的来回晃动
		player.touch_delta += Vector2(cos(_bt * 1.3) * 1.2, sin(_bt * 2.1) * 0.5)
		return
	_bot_cd -= dt
	if _bot_cd <= 0.0:
		_bot_cd = 0.26 if _weak else 0.17 if _human else 0.1
		var pp := player.position
		var near := []   # [位置, 速度, 半径]
		for bl: BulletLayer.Bullet in bullets.list:
			if not bl.dead and bl.pos.distance_squared_to(pp) < 4200.0:
				near.append([bl.pos, bl.vel, bl.r])
		if _human:
			near = _human_eyes(near, pp)
		var tx := pp.x
		var tg = shots.nearest(pp, enemies.list)
		if boss != null and not boss.dead:
			tg = boss
		if tg != null:
			tx = clampf(tg.pos.x, 24.0, G.FIELD_W - 24.0)
		var tw := 0.12
		var ty := field_h - 85.0
		var want_graze: bool = trial != null and trial.def.goal == "graze"
		if trial is PhotoShoot and boss != null and trial.film > 0.8:   # 胶卷快好了：凑上去把对手装进框里
			ty = clampf(boss.pos.y + PhotoShoot.AHEAD + 14.0, 90.0, field_h - 20.0)
			tw = 0.4
		if trial != null and trial.def.get("goal", "") == "zone" and trial.zone != Vector2.ZERO:   # 跟着光圈走
			tx = trial.zone.x
			ty = trial.zone.y
			tw = 0.5
		var drops: Array = trial.drops if trial != null else raid.pages if raid.id == "pages" and not raid.done else []
		if not drops.is_empty():   # 接东西：去追离自己最近、还没落过头的那个
			var bd := 1e9
			for dr in drops:
				if dr[0].y < 60.0 or dr[0].y > field_h - 14.0:
					continue
				var dd: float = absf(dr[0].x - pp.x) + absf(dr[0].y - pp.y) * 0.5
				if dd < bd:
					bd = dd
					tx = dr[0].x
					ty = clampf(dr[0].y + 14.0, 90.0, field_h - 20.0)
					tw = 0.6
		if raid.id == "buds" and not raid.done:   # 去最近的、还没开的花苞
			var nb: Array = raid.buds.filter(func(x): return x[2] < 0.0)
			nb.sort_custom(func(x, y): return x[0].distance_squared_to(pp) < y[0].distance_squared_to(pp))
			if not nb.is_empty():
				tx = nb[0][0].x
				ty = nb[0][0].y
				tw = 0.45
		elif raid.id == "photo" and not raid.done and raid._scd < 2.2:   # 快门快响了：赶到框里
			tx = raid.frame.x
			ty = raid.frame.y
			tw = 0.5
		var safe := _bot_sweep_x(tx, pp.y)   # 旋转激光：像人一样提前站到扫不到的一侧
		if safe >= 0.0:
			tx = safe
			tw = 0.5
		var best := 1e12
		for i in 9:
			var v := Vector2.ZERO if i == 8 else Vector2.from_angle(TAU * i / 8.0) * 100.0
			var c := 0.0
			for k in [0.08, 0.2, 0.34]:
				var q: Vector2 = pp + v * k
				q.x = clampf(q.x, 7.0, G.FIELD_W - 7.0)
				q.y = clampf(q.y, 12.0, field_h - 12.0)
				for bl in near:
					var d: float = (bl[0] + bl[1] * k).distance_to(q) - bl[2] - 1.8
					if want_graze and d > 3.5 and d < 10.0:   # 擦弹题：主动贴上去
						c -= 12.0
					elif d < 14.0:
						c += 400.0 if d < 1.5 else (14.0 - d) * (1.0 if d > 6.0 else 3.0)
				for l in bullets.lasers:
					var dir := Vector2.from_angle(l.a + l.rot * k)
					var rel: Vector2 = q - l.o
					if rel.dot(dir) > 0.0 and absf(rel.cross(dir)) < l.width * 0.5 + 8.0:
						c += 60.0 if l.active() else 20.0
				for en: EnemyLayer.Enemy in enemies.list:
					if en.pos.distance_to(q) < en.radius + 14.0:
						c += 60.0
			var fin := pp + v * 0.3
			c += absf(fin.x - tx) * tw + absf(fin.y - ty) * (0.1 if ty == field_h - 85.0 else tw) + randf() * 2.0
			if c < best:
				best = c
				_bot_v = v
		if _human:   # 手指划得不准：方向偏一点，快慢也不匀
			_bot_v = _bot_v.rotated(randf_range(-0.3, 0.3) * (1.6 if _weak else 1.0)) * randf_range(0.7, 1.25)
	player.touch_delta += _bot_v * dt / maxf(G.speed_mult(), 0.1)
