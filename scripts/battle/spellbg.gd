class_name SpellBg
extends Node2D
## 符卡演出：符卡期间背景压暗并铺上 Boss 主题色的旋转光芒，Boss 身边转着魔法阵；宣言时有一圈冲击波。

const THEME := {
	"rumia": Color(0.5, 0.3, 0.9), "daiyousei": Color(0.35, 0.9, 0.5), "cirno": Color(0.45, 0.85, 1.0),
	"meiling": Color(1.0, 0.55, 0.35), "patchouli": Color(0.75, 0.45, 1.0), "sakuya": Color(0.55, 0.65, 1.0),
	"tewi": Color(1.0, 0.6, 0.8), "reisen": Color(1.0, 0.3, 0.4), "kaguya": Color(0.9, 0.5, 1.0), "eirin": Color(0.55, 0.6, 1.0),
	"sakuya_r": Color(0.55, 0.65, 1.0), "sakuya_e": Color(0.55, 0.65, 1.0), "koakuma": Color(0.9, 0.3, 0.5), "flandre": Color(1.0, 0.25, 0.3), "remilia": Color(1.0, 0.2, 0.3), "alice": Color(0.5, 0.7, 1.0), "patchouli_b": Color(0.75, 0.45, 1.0),
	"keine": Color(0.45, 0.9, 0.6), "mystia": Color(0.95, 0.6, 0.7), "chen": Color(1.0, 0.5, 0.35), "youmu": Color(0.55, 0.9, 0.75), "yuyuko": Color(1.0, 0.6, 0.85),
	"yuiman_ex": Color(0.35, 0.6, 0.85), "beiko_ex": Color(0.75, 0.6, 1.0), "mayumi_ex": Color(1.0, 0.75, 0.4), "keiki_ex": Color(0.95, 0.65, 0.45), "futo_ex": Color(1.0, 0.8, 0.45), "miko_ex": Color(0.8, 0.6, 1.0), "yuuma": Color(0.9, 0.3, 0.4), "chimata": Color(0.6, 0.85, 1.0), "sumireko": Color(0.8, 0.5, 1.0), "sanae": Color(0.45, 0.95, 0.65), "letty": Color(0.65, 0.8, 1.0), "wriggle": Color(0.6, 1.0, 0.4), "hina": Color(0.6, 0.85, 0.5), "medicine": Color(0.75, 0.45, 0.9), "tsukumo": Color(0.85, 0.6, 0.95), "sange": Color(1.0, 0.9, 0.55), "prismriver": Color(0.75, 0.7, 1.0), "yorigami": Color(0.8, 0.6, 0.35), "kagerou": Color(1.0, 0.45, 0.4), "seiran": Color(0.45, 0.65, 1.0), "iku": Color(0.7, 0.6, 1.0), "koishi": Color(0.45, 0.9, 0.65), "wakasagi": Color(0.35, 0.75, 1.0), "narumi": Color(0.85, 0.65, 0.45), "yuuka": Color(1.0, 0.7, 0.3), "sekibanki": Color(1.0, 0.3, 0.3), "yoshika": Color(0.65, 0.5, 1.0), "eiki": Color(0.45, 0.6, 1.0), "satori": Color(1.0, 0.45, 0.75), "suwako": Color(0.55, 0.9, 0.45), "kogasa": Color(0.45, 0.75, 1.0), "komachi": Color(1.0, 0.45, 0.4), "aya": Color(1.0, 0.65, 0.35), "nitori": Color(0.4, 0.8, 1.0),
	"eternity": Color(0.45, 0.85, 0.9), "nemuno": Color(1.0, 0.65, 0.35), "aunn": Color(0.5, 0.9, 0.55), "maisatono": Color(0.95, 0.6, 0.75), "okina_b": Color(0.95, 0.7, 0.45),
	"nazrin": Color(0.6, 0.7, 0.95), "ichirin": Color(1.0, 0.65, 0.8), "murasa": Color(0.35, 0.75, 1.0), "shou": Color(1.0, 0.8, 0.35), "byakuren": Color(0.8, 0.5, 1.0),
	"kisume": Color(0.5, 0.95, 0.8), "kutaka": Color(1.0, 0.85, 0.5), "orin": Color(1.0, 0.45, 0.6), "yuugi": Color(1.0, 0.5, 0.4), "utsuho": Color(1.0, 0.65, 0.35),
	"kokoro_b": Color(0.7, 0.75, 1.0), "tsukumo_b": Color(0.85, 0.6, 1.0), "raiko_b": Color(1.0, 0.5, 0.45), "tenshi_b": Color(1.0, 0.6, 0.55), "shinmyo_b": Color(1.0, 0.75, 0.45), "seija_b": Color(1.0, 0.4, 0.5),
	"aki": Color(1.0, 0.62, 0.35), "mike_b": Color(1.0, 0.85, 0.5), "momiji_b": Color(1.0, 0.45, 0.4), "hatate": Color(0.8, 0.55, 1.0), "kanako": Color(0.6, 0.6, 1.0), "kasen": Color(1.0, 0.6, 0.75),
	"takane": Color(0.5, 0.85, 0.5), "sannyo": Color(0.8, 0.6, 0.95), "misumaru": Color(1.0, 0.8, 0.5), "tsukasa": Color(0.95, 0.85, 0.5), "momoyo": Color(1.0, 0.65, 0.3), "megumu_b": Color(0.5, 0.65, 1.0),
	"eika": Color(1.0, 0.7, 0.85), "urumi": Color(0.95, 0.5, 0.45), "enoko": Color(0.75, 0.55, 0.95), "mayumi": Color(1.0, 0.75, 0.4), "yachie": Color(0.45, 0.9, 0.65), "saki_b": Color(0.95, 0.45, 0.4),
	"doremy": Color(0.6, 0.5, 1.0), "ringo": Color(1.0, 0.8, 0.45), "clownpiece": Color(1.0, 0.45, 0.5), "yorihime": Color(0.8, 0.7, 1.0), "sagume": Color(0.8, 0.75, 0.95), "junko": Color(1.0, 0.45, 0.75), "hecatia": Color(1.0, 0.45, 0.5),
	"mamizou": Color(0.75, 0.9, 0.45), "nue": Color(0.75, 0.35, 0.65), "lily": Color(1.0, 0.65, 0.8), "shizuha": Color(1.0, 0.5, 0.3), "minoriko": Color(1.0, 0.75, 0.3), "kyouko": Color(0.45, 0.95, 0.75), "yamame": Color(0.85, 0.6, 0.4), "parsee": Color(0.4, 0.95, 0.4),
	"kokoro": Color(1.0, 0.6, 0.85), "seiga": Color(0.45, 0.7, 1.0), "raiko": Color(1.0, 0.4, 0.45), "tenshi": Color(1.0, 0.45, 0.35),
	"seija": Color(0.95, 0.35, 0.45), "shinmyo": Color(0.95, 0.6, 0.75), "mike": Color(1.0, 0.8, 0.4), "saki": Color(0.6, 0.5, 0.9), "megumu": Color(0.45, 0.6, 1.0),
	"ran": Color(1.0, 0.8, 0.35), "suika": Color(1.0, 0.55, 0.35), "yukari": Color(0.7, 0.35, 0.95), "okina": Color(1.0, 0.75, 0.3),
}
var battle
var t := 0.0
var k := 0.0        # 演出强度 0..1
var wave := -1.0    # 宣言冲击波

func declare() -> void:
	wave = 0.0
	Au.sfx("spell", -2.0, 0.0)

func tick(dt: float) -> void:
	t += dt
	var on := false
	var b = battle.boss
	if b != null and not b.dead and b.phase_name() != "":
		on = true
	k = move_toward(k, 1.0 if on else 0.0, dt * 2.0)
	if wave >= 0.0:
		wave += dt
		if wave > 0.8:
			wave = -1.0
	queue_redraw()

func _draw() -> void:
	if k <= 0.0 and wave < 0.0:
		return
	var b = battle.boss
	var h: float = battle.field_h
	var c: Color = THEME.get(b.kind if b != null else "", Color(0.7, 0.5, 1.0)) if b != null else Color(0.7, 0.5, 1.0)
	var ctr: Vector2 = b.pos if b != null else Vector2(G.FIELD_W / 2, 60)
	if k > 0.0:
		draw_rect(Rect2(0, 0, G.FIELD_W, h), Color(0.02, 0.0, 0.06, 0.45 * k))
		# 旋转光芒
		var rays := 12
		for i in rays:
			var a0 := t * 0.25 + TAU * i / rays
			var a1 := a0 + TAU / rays * 0.45
			var pts := PackedVector2Array([ctr, ctr + Vector2.from_angle(a0) * 600.0, ctr + Vector2.from_angle(a1) * 600.0])
			draw_colored_polygon(pts, Color(c.r, c.g, c.b, 0.07 * k))
		# 魔法阵：两个反向旋转的六芒星 + 圆环
		for j in 2:
			var rr := 26.0 + j * 10.0
			var rot := t * (0.8 if j == 0 else -0.6)
			var col := Color(c.r, c.g, c.b, (0.55 - j * 0.2) * k)
			draw_arc(ctr, rr, 0, TAU, 48, col, 1.0)
			for tri in 2:
				var p := PackedVector2Array()
				for v in 4:
					p.append(ctr + Vector2.from_angle(rot + tri * PI / 3.0 + v * TAU / 3.0) * rr)
				draw_polyline(p, col, 1.0)
	if wave >= 0.0:
		var r := wave * 360.0
		draw_arc(ctr, r, 0, TAU, 64, Color(1, 1, 1, 0.7 * (1.0 - wave / 0.8)), 3.0)
		draw_arc(ctr, r * 0.8, 0, TAU, 64, Color(c.r, c.g, c.b, 0.6 * (1.0 - wave / 0.8)), 2.0)
