extends Node
## 开发用：性能测试（--headless --fixed-fps 60 -- --perftest）。
## 在弹幕最多的场面里量每帧的脚本耗时（毫秒），并逐层关掉绘制看各占多少。
const BUILDS := {
	"reimu": ["yinyang:3", "needle_wide:3", "amulet_fan:3", "star:3", "familiar:3"],
	"marisa": ["laser:3", "star:3", "star_tail:3", "familiar:3", "fire:3"],
	"remilia": ["gungnir:3", "bat_swarm:3", "bat:3", "knife:3", "ice:3"],
	"mokou": ["flame_claw:3", "fire_bird:3", "fire:3", "needle:3", "pillar:3"],
	"renko": ["twin_star:3", "star:3", "moon_wave:3", "rift:3", "amulet:3"],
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

func _ready() -> void:
	G.dev_god = true
	process_priority = -100
	for c in BUILDS:
		jobs.append([c, "battle", ""])
	for b in ["yukari", "okina", "yuyuko", "kaguya", "sanae", "flandre", "keine", "mokou_ex", "kaguya_ex", "cirno"]:
		jobs.append(["reimu", "boss", b])
	_next()

func _next() -> void:
	if ji >= 0:
		fr.sort()
		var sum := 0.0
		for x in fr: sum += x
		print("PERF %-8s %-7s %-8s 平均 %.2f  p95 %.2f  最长 %.2f ms  敌弹最多 %d 自机弹 %d 敌人 %d" % [jobs[ji][0], jobs[ji][1], jobs[ji][2], sum / fr.size(), fr[int(fr.size() * 0.95)], fr[-1], nb, ns, ne])
	ji += 1
	if ji >= jobs.size():
		get_tree().quit()
		return
	var j: Array = jobs[ji]
	seed(5)
	t = 0.0; fr = []; nb = 0; ns = 0; ne = 0
	G.new_run(j[0])
	while G.run.chapter < 4:
		G.next_chapter()
	G.run.weapons = []
	for x in BUILDS[j[0]]:
		var p: PackedStringArray = x.split(":")
		G.run.weapons.append({"id": p[0], "lv": int(p[1]), "cd": 0.0, "br": 0})
	var arg := {"kind": j[1]}
	G.main.goto("battle", arg)
	var b = G.main.screen
	if j[2] != "":
		b.enemies.list.clear()
		b.pending = []
		b.boss = b.enemies.spawn_boss(j[2], 60.0)
		b.boss.phase_i = b.boss.phases.size() - 1
		b.boss.load_phase()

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
	if t > DUR:
		last = 0
		_next()
