class_name ForgeTrial
extends Trial
## 试着躲一张自己拼的（或者朋友发来的、今天的）符卡：和弹幕试炼一样只躲不打，撑 24 秒。

var card := {}

## h：地图上的试炼里选了「加难」
func setup_card(b, c: Dictionary, h := false) -> void:
	battle = b
	hard = h
	card = c
	id = "forge"
	def = {"who": Forge.who_name(c.who), "short": "", "tex": Forge.tex(c.who), "name": c.name, "goal": "dodge"}

func boss_def() -> Dictionary:
	return {"name": def.who, "tex": def.tex, "r": 9.0, "coins": 0, "ease": HARD if hard else 1.0, "phases": [{"name": card.name, "hp": 1.0, "pat": "forge", "time": TIME}]}
