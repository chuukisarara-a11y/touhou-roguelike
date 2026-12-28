extends Node
## 开发用：性能测试（--headless --fixed-fps 60 -- --perftest）。
## 在弹幕最多的场面里量每帧的脚本耗时（毫秒），并逐层关掉绘制看各占多少。
const BUILDS := {
	"reimu": ["yinyang:3", "needle_wide:3", "amulet_fan:3", "star:3", "familiar:3"],
	"marisa": ["laser:3", "star:3", "star_tail:3", "familiar:3", "fire:3"],
	"remilia": ["gungnir:3", "bat_swarm:3", "bat:3", "knife:3", "ice:3"],
	"mokou": ["flame_claw:3", "fire_bird:3", "fire:3", "needle:3", "pillar:3"],
	"renko": ["twin_star:3", "star:3", "moon_wave:3", "rift:3", "amulet:3"],
	"youmu": ["kekka:3", "slash:3", "slash_iai:3", "slash_ghost:3", "knife:3"],
	"sanae": ["kuji:3", "pillar:3", "shimenawa:3", "own_rite:3", "star:3"],
	"sakuya": ["misdir:3", "knife:3", "knife_phantom:3", "own_square:3", "star:3"],
}
const OWN := {
	"reimu": ["own_ward:3", "flower:3", "flower_petal:3", "bolt:3", "amulet_fan:3"],
	"marisa": ["own_potion:3", "bolt_drum:3", "star_tail:3", "familiar:3", "flower_bell:3"],
	"remilia": ["own_scarlet:3", "gungnir:3", "bat_swarm:3", "bolt_arrow:3", "ice:3"],
	"mokou": ["own_ring:3", "flame_claw:3", "fire_bird:3", "fire:3", "flower:3"],
	"renko": ["own_scope:3", "twin_star:3", "star:3", "moon_wave:3", "rift:3"],
	"youmu": ["own_parry:3", "kekka:3", "slash_ghost:3", "slash:3", "flower_petal:3"],
	"sanae": ["own_rite:3", "kuji:3", "pillar_side:3", "amulet:3", "bolt_arrow:3"],
	"sakuya": ["own_square:3", "misdir:3", "knife_phantom:3", "knife:3", "bolt_arrow:3"],
}
const DUR := 14.0
var jobs := []
var ji := -1
var t := 0.0
var last := 0
var fr := []
var nb := 0
var ns := 0
var ne := 0
var cards := false
var to := 9999
var last_ok := false

func _ready() -> void:
	G.dev_god = true
	process_priority = -100
	for c in BUILDS:
		jobs.append([c, "battle", ""])
	for c in OWN:   # 专属攻符和花、雷系
		jobs.append([c, "battle", "", 0, OWN[c]])
	for b in ["yukari", "okina", "yuyuko", "kaguya", "sanae", "flandre", "keine", "mokou_ex", "kaguya_ex", "cirno"]:
		jobs.append(["reimu", "boss", b])
	if "--cards" in OS.get_cmdline_user_args():   # 逐张量全部符卡（每张 9 秒），找最费的
		cards = true
		jobs = []
		for id in Db.BOSSES:
			for i in Db.BOSSES[id].phases.size():
				jobs.append(["reimu", "boss", id, i])
		for a in OS.get_cmdline_user_args():   # --from=0 --to=100：分段跑
			if a.begins_with("--from="): ji = int(a.substr(7)) - 1
			if a.begins_with("--to="): to = int(a.substr(5))
	if not cards:
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--from="): ji = int(a.substr(7)) - 1
			if a.begins_with("--to="): to = int(a.substr(5))
	_next()

func _next() -> void:
	if last_ok:
		fr.sort()
		var sum := 0.0
		for x in fr: sum += x
		print("PERF %-8s %-7s %-8s 平均 %.2f  p95 %.2f  最长 %.2f ms  敌弹最多 %d 自机弹 %d 敌人 %d %s" % [jobs[ji][0], jobs[ji][1], jobs[ji][2], sum / fr.size(), fr[int(fr.size() * 0.95)], fr[-1], nb, ns, ne, _card()])
	last_ok = true
	ji += 1
	if ji >= jobs.size() or ji >= to:
		get_tree().quit()
		return
	var j: Array = jobs[ji]
	seed(5)
	t = 0.0; fr = []; nb = 0; ns = 0; ne = 0
	G.new_run(j[0])
	while G.run.chapter < 4:
		G.next_chapter()
	G.run.weapons = []
	for x in (j[4] if j.size() > 4 else BUILDS[j[0]]):
		var p: PackedStringArray = x.split(":")
		G.run.weapons.append({"id": p[0], "lv": int(p[1]), "cd": 0.0, "br": 0})
	var arg := {"kind": j[1]}
	G.main.goto("battle", arg)
	var b = G.main.screen
	if j[2] != "":
		b.enemies.list.clear()
		b.pending = []
		b.boss = b.enemies.spawn_boss(j[2], 60.0)
		if cards:
			b.boss.phases = [Db.BOSSES[j[2]].phases[j[3]].duplicate(true)]
		b.boss.phase_i = b.boss.phases.size() - 1
		b.boss.load_phase()

func _card() -> String:
	return str(Db.BOSSES[jobs[ji][2]].phases[jobs[ji][3]].get("name", "非符 %d" % jobs[ji][3])) if cards else ""

func _process(dt: float) -> void:
	var now := Time.get_ticks_usec()
	t += dt
	var b = G.main.screen
	if t > 2.0 and last > 0:
		fr.append((now - last) / 1000.0)
	last = now
	if "bullets" in b:
		nb = maxi(nb, b.bullets.list.size())
		ns = maxi(ns, b.shots.list.size())
		ne = maxi(ne, b.enemies.list.size())
		if b.boss == null:   # 小怪不死，越积越多，量最坏情况
			for e in b.enemies.list:
				e.hp = maxf(e.hp, e.max_hp * 0.5)
	if t > (9.0 if cards else DUR):
		last = 0
		_next()
