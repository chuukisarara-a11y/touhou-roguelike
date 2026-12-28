extends Node
## 开发用：打开开发者菜单截图，再跑一次「手机体检」（--checkup）→ /tmp/checkup_*.png
func _ready() -> void:
	await get_tree().create_timer(0.8).timeout
	Dev.open(G.main.screen)
	await get_tree().create_timer(0.6).timeout
	_shot("menu")
	Checkup.start()
	for i in 4:
		await get_tree().create_timer(5.0).timeout
		_shot("run%d" % i)
		await get_tree().create_timer(3.4).timeout
	await get_tree().create_timer(2.0).timeout
	_shot("done")
	print("CHECKUP 无敌还原 ", not G.dev_god, " 练习已清 ", G.practice.is_empty(), " 有没有动到存档 ", G.has_save())
	Checkup.start()   # 做到一半按返回键，选「不做了」
	await get_tree().create_timer(2.5).timeout
	G.main.screen.on_back()
	_shot("pause")
	var bt: Array = G.main.screen._paused_ov.find_children("*", "Button", true, false)
	bt[-1].pressed.emit()
	await get_tree().create_timer(0.5).timeout
	print("CHECKUP 半路退出 ", G.main.screen_name, " 无敌还原 ", not G.dev_god, " 练习已清 ", G.practice.is_empty(), " 节点还在 ", G.main.has_node("Checkup"))
	get_tree().quit()

func _shot(n: String) -> void:
	if DisplayServer.get_name() != "headless":
		get_viewport().get_texture().get_image().save_png("/tmp/checkup_%s.png" % n)
