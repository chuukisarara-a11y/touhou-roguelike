class_name Db
## 静态数据表：符札、宝具、敌人、Boss、事件。

## 攻符。fam = 所属系列（针对系列的秘符对同系列所有变体生效）；desc = [Lv1, Lv2]；br = Lv3 时二选一的分支 [名字, 说明]
const WEAPONS := {
	# —— 符札系（擦弹流）：擦弹连击越高，每轮多射出符札
	"amulet": {"name": "博丽符札", "fam": "amulet", "tag": "追踪", "desc": ["发射2张自动追踪的符札", "符札增加到4张"], "br": [["追魂", "符札伤害+35%，转向更快"], ["连锁", "符札命中后弹向下一个敌人"]]},
	"amulet_fan": {"name": "散札", "fam": "amulet", "tag": "扩散", "desc": ["扇形射出5张不追踪的符札，离敌人越近伤害越高", "增加到7张"], "br": [["近身", "贴近敌人时伤害×2"], ["穿札", "散札可穿透1个敌人"]]},
	"amulet_seal": {"name": "封印札", "fam": "amulet", "tag": "定身", "desc": ["射出缓缓追踪的大符，命中后定住敌人1秒", "定身+0.6秒、伤害+40%"], "br": [["封印", "被定住的敌人受到的伤害+30%"], ["结界", "命中时消除敌人周围的敌弹"]]},
	# —— 阴阳玉系（消弹流）：球消掉子弹累计，满了放三段子技能
	"yinyang": {"name": "阴阳玉", "fam": "yinyang", "tag": "环绕", "desc": ["1颗阴阳玉绕身旋转，撞击敌人；消掉的敌弹化成小弹飞向敌人", "增加到2颗"], "br": [["三玉", "增加到3颗"], ["巨玉", "阴阳玉变大50%"]]},
	"yinyang_big": {"name": "大阴阳玉", "fam": "yinyang", "tag": "环绕", "desc": ["1颗大阴阳玉绕身慢转，消弹范围大；消掉的敌弹化成小弹反击", "伤害+60%"], "br": [["重压", "撞击伤害×2"], ["吸弹", "消弹范围再+40%"]]},
	"yinyang_meteor": {"name": "阴阳玉·流星", "fam": "yinyang", "tag": "环绕", "desc": ["1颗阴阳玉，每3秒脱离轨道砸向敌人再飞回", "间隔缩短到2秒"], "br": [["双星", "增加到2颗"], ["爆裂", "砸中时爆炸，范围伤害"]]},
	# —— 封魔针系（低速流）：保持专注叠「集中」，每层伤害+12%
	"needle": {"name": "封魔针", "fam": "needle", "tag": "直线", "desc": ["正前方高速飞针，单体伤害高", "同时发射2根"], "br": [["贯穿", "飞针穿透3个敌人"], ["分裂", "命中后分裂出2根小针"]]},
	"needle_wide": {"name": "贯魔针", "fam": "needle", "tag": "穿透", "desc": ["粗大的针，穿透所有敌人，射速较慢", "伤害+50%"], "br": [["双针", "同时发射2根"], ["破甲", "伤害+45%，对护盾/护卫中的敌人再×2"]]},
	"needle_side": {"name": "退魔针", "fam": "needle", "tag": "侧向", "desc": ["向左右斜前方各射出1根针，会微微弯向敌人", "每侧2根"], "br": [["穿缝", "针可穿透2个敌人，伤害+20%"], ["速射", "射速+35%"]]},
	# —— 镭射系：持续照射叠「过热」，伤害逐渐提高
	"laser": {"name": "魔法镭射", "fam": "laser", "tag": "穿透", "desc": ["持续激光，贯穿一整列敌人（魔理沙为双道）", "激光变宽，伤害+40%"], "br": [["极光", "伤害再+60%"], ["棱镜", "两侧各多一道细激光"]]},
	"laser_diag": {"name": "斜射镭射", "fam": "laser", "tag": "穿透", "desc": ["向左右斜前方各射出一道细激光，碰到屏幕边缘会折回一次", "伤害+40%"], "br": [["三向", "正前方再加一道"], ["粗光", "激光更宽、伤害+50%"]]},
	"laser_sweep": {"name": "扫射镭射", "fam": "laser", "tag": "穿透", "desc": ["一道激光来回扫动，中心会偏向最近的敌人", "扫得更快、伤害+40%"], "br": [["双扫", "两道反向扫动"], ["粗扫", "激光更宽、伤害+50%"]]},
	# —— 星屑系（高速流）：移动距离累积「流星」，满了降流星雨
	"star": {"name": "星屑弹", "fam": "star", "tag": "扩散", "desc": ["扇形发射3颗星弹", "增加到5颗"], "br": [["速射", "射速+40%"], ["大星", "星弹变大、伤害+40%"]]},
	"starmap": {"name": "星图", "fam": "star", "tag": "特殊", "desc": ["造成的伤害累计到一定量，降下一次流星雨（打Boss也能用）", "流星数量翻倍"], "br": [["频繁", "所需伤害-35%"], ["星屑雨", "流星命中后分裂出星弹"]]},
	"star_tail": {"name": "彗星尾", "fam": "star", "tag": "移动", "desc": ["移动时洒下一路星屑，星屑缓缓向上飘，碰到的敌人受到伤害", "星屑更大、伤害+50%"], "br": [["长尾", "星屑停留时间×2，可穿透所有敌人"], ["引星", "星屑会弯向敌人"]]},
	# —— 使魔系：使魔打自机初始攻击的削弱版，可切换跟随 / 原地
	"familiar": {"name": "使魔", "fam": "familiar", "tag": "召唤", "desc": ["2个使魔，射出自机初始攻击的削弱版；放符卡时使魔也放削弱版", "使魔+1、伤害+30%"], "br": [["弹海", "使魔再+2"], ["复制", "使魔改为复制你的一张攻符（之后选择）"]]},
	"doll": {"name": "人偶", "fam": "familiar", "tag": "召唤", "desc": ["2个人偶跟随并自动瞄准射击", "人偶射速提升50%"], "br": [["冲锋", "人偶每4秒冲向敌人，造成大伤害"], ["穿透", "人偶的子弹可穿透敌人"]]},
	# —— 御柱系（筑墙流）：御柱落地后留在原地挡住敌弹，挡下的子弹给符卡充能
	"pillar": {"name": "御柱", "fam": "pillar", "tag": "蓄力", "desc": ["每3秒在敌人头上砸下御柱，之后留在原地3秒挡住敌弹", "间隔缩短到2秒"], "br": [["巨柱", "更粗，伤害+80%"], ["分柱", "落地时两侧再砸下小御柱"]]},
	"pillar_side": {"name": "横扫御柱", "fam": "pillar", "tag": "蓄力", "desc": ["每3.5秒在敌人所在高度横推一根御柱，之后横在那里3秒挡弹", "伤害+60%"], "br": [["双推", "同时推出2根"], ["长柱", "长度×1.5"]]},
	"shimenawa": {"name": "注连绳", "fam": "pillar", "tag": "结界", "desc": ["在敌人两侧立起小柱，中间拉起注连绳：持续伤害并挡住敌弹", "伤害+60%"], "br": [["粗绳", "伤害×2"], ["神域", "绳子挡下子弹时充能×3"]]},
	# —— 境界裂隙系：裂隙命中累计，满了打开「黑洞」吸走敌弹再射回去
	"rift": {"name": "境界裂隙", "fam": "rift", "tag": "特殊", "desc": ["在敌人身旁打开隙间，贴脸射出3发光弹，必定命中", "同时打开2道隙间"], "br": [["深隙", "隙间伤害+50%"], ["连隙", "每道隙间射出5发"]]},
	"rift_gate": {"name": "隙间门", "fam": "rift", "tag": "特殊", "desc": ["在敌人正上方打开隙间，向下射出一串穿透光弹", "伤害+50%"], "br": [["双门", "同时打开2道"], ["长廊", "光弹数量×2"]]},
	# —— 飞刀系（时停流）：幻象飞刀先停在空中，停得越多齐射越痛
	"knife": {"name": "银制飞刀", "fam": "knife", "tag": "反弹", "desc": ["斜向飞刀，碰到边缘反弹2次", "同时发射4把"], "br": [["回旋", "反弹次数+2，伤害+30%"], ["银刃", "飞刀可穿透2个敌人"]]},
	"knife_phantom": {"name": "幻象飞刀", "fam": "knife", "tag": "时停", "desc": ["飞刀射出后停在空中，攒够一轮后一起射向敌人；停住的刀越多伤害越高", "每轮刀数+3"], "br": [["千刀", "每轮刀数再+50%"], ["时滞", "伤害+40%"]]},
	# —— 蝙蝠系（增殖流）：蝙蝠造成的伤害累计 → 短时间内数量翻倍
	"gungnir": {"chars": ["remilia"], "name": "神枪", "fam": "bat", "tag": "穿透", "desc": ["向最近的敌人投出贯穿一切的红枪，并放出2只小蝙蝠", "一次投出2杆枪，小蝙蝠增加到3只"], "br": [["必中", "枪飞到尽头后折返，再贯穿一次（60% 伤害）"], ["血枪", "伤害+35%；每贯穿一个敌人，符卡充能"]]},
	"bat": {"name": "绯红蝙蝠", "fam": "bat", "tag": "追踪", "desc": ["追踪蝙蝠，命中时为符卡槽充能", "增加到2只"], "br": [["血契", "充能效果翻倍，伤害+20%"], ["巨蝠", "蝙蝠变大，伤害+50%"]]},
	"bat_vamp": {"name": "吸血蝙蝠", "fam": "bat", "tag": "追踪", "desc": ["慢速追踪的大蝙蝠；造成的伤害累计到一定量回复1心（每场1次）", "伤害+50%"], "br": [["渴血", "回心所需伤害-40%，伤害+25%"], ["血雾", "命中时点燃敌人，伤害+25%"]]},
	"bat_swarm": {"name": "蝙蝠群", "fam": "bat", "tag": "追踪", "desc": ["一次放出一群小蝙蝠，数量多、伤害低", "数量+50%"], "br": [["群舞", "数量再+50%"], ["追猎", "转向更快、伤害+30%"]]},
	# —— 冰系（冻结流）：冰冻叠层 → 冻住 → 击破时碎裂消弹
	"ice": {"name": "冰晶", "fam": "ice", "tag": "冰", "desc": ["冰晶命中后减速并叠加冰冻；叠满5层冻住敌人", "同时发射2枚"], "br": [["冰棱", "伤害+50%"], ["三晶", "增加到3枚"]]},
	"ice_lance": {"name": "冰锥", "fam": "ice", "tag": "冰", "desc": ["正前方射出穿透的冰锥，每次命中叠2层冰冻", "伤害+50%"], "br": [["长锥", "穿透所有敌人，伤害+70%"], ["寒气", "每次命中叠4层冰冻，伤害+25%"]]},
	"ice_mist": {"name": "冰雾", "fam": "ice", "tag": "冰", "desc": ["身边一圈寒雾：雾里的敌弹变慢，并不断凝出冰晶飞向敌人", "范围+30%，冰晶伤害+50%"], "br": [["扩散", "范围再+50%，冰晶伤害+50%"], ["冰封", "冰晶数量×2，叠冰冻的速度×2"]]},
	# —— 火系（燃烧流）：燃烧中的敌人被击破时爆炸，把火传给附近的敌人
	"flame_claw": {"chars": ["mokou"], "name": "凤翼爪", "fam": "fire", "tag": "火", "desc": ["向前挥出5道短射程的火焰，越近命中越多；每挥3次放出一只追踪火鸟", "火焰增加到7道，伤害+20%"], "br": [["长焰", "火焰的射程+60%"], ["双翼", "每次放出2只追踪火鸟"]]},
	"twin_star": {"chars": ["renko"], "name": "秘封双星", "fam": "star", "tag": "扩散", "desc": ["你和镜像位置的梅莉一起发射星弹；梅莉的能穿透1个敌人；两人先后打中同一个敌人时，伤害+50%", "两人各多发射1颗，伤害略微提高"], "br": [["弦振动", "星弹左右摇摆着前进，可以多穿透1个敌人"], ["引星", "每第10轮发射，降下3颗流星"]]},
	"fire": {"name": "凤凰火羽", "fam": "fire", "tag": "火", "desc": ["火羽命中后点燃敌人，持续伤害", "同时发射2片"], "br": [["猛火", "点燃伤害翻倍"], ["火羽", "同时发射4片"]]},
	"fire_bird": {"name": "火鸟", "fam": "fire", "tag": "火", "desc": ["直线飞出的火鸟，飞过的路线燃烧1.5秒，点燃碰到的敌人", "伤害+50%"], "br": [["火海", "燃烧路线持续时间×2"], ["双鸟", "同时放出2只"]]},
	# —— 月系（赌运流）：打出暴击后「月运」+1，下一发更容易暴击；没暴击就清零
	"moon": {"name": "月之弹", "fam": "moon", "tag": "随机", "desc": ["弹道弯曲，伤害在0.5~2.5倍间浮动（2倍以上算暴击）", "同时发射2颗"], "br": [["满月", "15%概率造成5倍伤害"], ["双月", "增加到3颗"]]},
	"moon_wave": {"name": "波长弹", "fam": "moon", "tag": "随机", "desc": ["左右摇摆前进的波长弹，覆盖面大；有概率暴击（3倍）", "伤害+40%"], "br": [["大波", "摆动幅度更大、伤害再+70%"], ["共振", "暴击时分裂出2颗，伤害+25%"]]},
	# —— 斩系（近身流）：砍掉敌弹、砍中敌人都攒「剑意」，满了自动放出六根清净斩
	"slash": {"name": "楼观剑", "fam": "slash", "tag": "斩击", "desc": ["向身前挥刀，砍掉刀下的敌弹（一刀最多3发），并飞出一道贯穿的剑气；贴近敌人时刀和剑气一起命中", "伤害+40%，一刀最多砍掉5发"], "br": [["大剑气", "剑气变大，伤害+70%"], ["长刀", "刀的范围+30%，砍掉的敌弹数量×2"]]},
	"slash_iai": {"name": "白楼剑", "fam": "slash", "tag": "斩击", "desc": ["每2秒拔刀一次：斩过最近敌人所在的整条直线，线上的敌人和敌弹一起斩断", "间隔缩短到1.35秒"], "br": [["十字", "再以那个敌人为中心横斩一刀（60%伤害）"], ["断念", "目标体力低于35%时，伤害×2"]]},
	"slash_ghost": {"name": "半灵", "fam": "slash", "tag": "斩击", "desc": ["半灵飞到最近的敌人身边转圈挥刀，每刀最多砍掉2发敌弹", "伤害+50%，每刀最多砍掉3发"], "br": [["双灵", "变成2个半灵，各找一个敌人（每个75%伤害）"], ["幽明", "刀的范围+60%，每刀多砍掉2发敌弹"]]},
	# —— 雷系（连锁流）：打中敌人留下「静电」，叠满 6 层就在它身上放电，炸到旁边的敌人
	"bolt": {"name": "入鹿之雷", "fam": "bolt", "tag": "雷", "desc": ["雷电打中最近的敌人，再跳向旁边2个敌人，每跳一次威力-25%", "伤害+30%，多跳2次"], "br": [["连环雷", "多跳4次，跳跃时威力不减"], ["集束雷", "不再跳跃，伤害×1.5，每次留下2层静电"]]},
	"bolt_drum": {"name": "雷鼓弹", "fam": "bolt", "tag": "雷", "desc": ["慢慢上升的雷球，不断电击身边最多5个敌人", "伤害+45%"], "br": [["双鼓", "一次放出2颗（每颗65%伤害）"], ["停雷", "碰到敌人后停在那里电2.4秒，伤害+15%"]]},
	"bolt_arrow": {"name": "雷矢", "fam": "bolt", "tag": "雷", "desc": ["雷从天上劈向最近的敌人，炸伤一片，留下2层静电，并打掉落点附近最多4发敌弹", "伤害+45%"], "br": [["元兴寺的旋风", "落雷范围+60%，最多打掉10发敌弹"], ["连珠雷", "同时劈向2个敌人；只有1个时劈它两次（每次65%伤害）"]]},
}

## 系列的显示名
const FAMS := {"amulet": "符札", "yinyang": "阴阳玉", "needle": "封魔针", "laser": "镭射", "star": "星屑", "familiar": "使魔", "pillar": "御柱", "rift": "境界裂隙", "knife": "飞刀", "bat": "蝙蝠", "fire": "火", "ice": "冰", "moon": "月", "slash": "斩", "bolt": "雷"}

const WEAPON_ICON := {"twin_star": "star", "flame_claw": "fire", "laser": "ic_laser", "pillar": "ic_pillar", "starmap": "ic_starmap", "rift": "gap", "amulet_fan": "amulet", "amulet_seal": "amulet", "yinyang_big": "yinyang", "yinyang_meteor": "yinyang", "needle_wide": "needle", "needle_side": "needle", "laser_diag": "ic_laser", "laser_sweep": "ic_laser", "star_tail": "star", "familiar": "doll", "pillar_side": "ic_pillar", "shimenawa": "ic_pillar", "rift_gate": "gap", "knife_phantom": "knife", "bat_vamp": "bat", "bat_swarm": "bat", "ice_lance": "ice", "ice_mist": "ice", "fire_bird": "fire", "moon_wave": "moon", "slash": "ic_katana", "slash_iai": "ic_katana", "slash_ghost": "halfghost", "bolt": "ic_bolt", "bolt_drum": "ic_drum", "bolt_arrow": "ic_arrow"}

## 符札改造：装在某一张符札上，每张最多 2 个。shot=true 表示只能装在发射子弹的符札上
const MODS := {
	"rapid": {"name": "连射", "desc": "射速 +35%，单发伤害 -15%", "shot": false},
	"heavy": {"name": "重弹", "desc": "伤害 +45%，射速 -20%", "shot": false},
	"pierce": {"name": "贯通", "desc": "子弹可多穿透 2 个敌人", "shot": true},
	"bounce": {"name": "跳弹", "desc": "子弹碰到屏幕边缘反弹 2 次", "shot": true},
	"split": {"name": "分裂", "desc": "命中时分裂出 2 发小弹（40% 伤害）", "shot": true},
	"burn": {"name": "火符", "desc": "命中后点燃敌人", "shot": true},
	"frost": {"name": "冰符", "desc": "命中后使敌人减速", "shot": true},
	"big": {"name": "巨大化", "desc": "弹体变大，更容易命中；弹速 -25%", "shot": true},
	"leech": {"name": "吸灵", "desc": "命中时为符卡槽充能", "shot": true},
	"homing": {"name": "追尾", "desc": "子弹会缓缓转向敌人", "shot": true},
}
const SHOT_WEAPONS := ["twin_star", "gungnir", "flame_claw", "amulet", "amulet_fan", "amulet_seal", "needle", "needle_wide", "needle_side", "star", "knife", "bat", "fire", "ice", "doll", "moon", "rift", "rift_gate", "bat_vamp", "bat_swarm", "ice_lance", "fire_bird", "moon_wave", "slash"]
## 装了也没有效果的搭配，不会出现在奖励和商店里（本来就穿透一切、本来就点火、飞不到边缘等等）
const MOD_SKIP := {
	"pierce": ["needle_wide", "gungnir", "rift_gate", "fire_bird", "slash"],
	"burn": ["fire", "fire_bird", "flame_claw"],
	"frost": ["ice", "ice_lance"],
	"bounce": ["amulet", "amulet_seal", "bat", "bat_vamp", "bat_swarm", "rift", "rift_gate", "flame_claw"],
}
## 「使魔·复制」可以复制的攻符（会射出子弹的那些）
const COPYABLE := ["amulet", "amulet_fan", "amulet_seal", "needle", "needle_wide", "needle_side", "star", "knife", "bat", "bat_swarm", "fire", "ice", "ice_lance", "moon", "moon_wave"]

## 搭配：两种攻符一起带时的额外效果。fam = 两个系列；tag = 两种类型（写同一个就是要两张）
const PAIRS := {
	"steam": {"tag": ["火", "冰"], "name": "蒸汽爆炸", "need": "火 + 冰", "desc": "又烧又冻的敌人会炸开，伤到旁边的敌人"},
	"twohome": {"tag": ["追踪", "追踪"], "name": "双重追踪", "need": "两张「追踪」攻符", "desc": "追踪类攻符伤害 +30%"},
	"linepierce": {"tag": ["直线", "穿透"], "name": "一针见血", "need": "封魔针 + 「穿透」攻符", "desc": "封魔针和魔法镭射的伤害 +25%"},
	"dollorb": {"tag": ["召唤", "环绕"], "name": "人偶与玉", "need": "使魔 + 环绕的阴阳玉", "desc": "人偶射速 +30%"},
	"rod": {"fam": ["pillar", "bolt"], "name": "引雷", "need": "御柱 + 雷", "desc": "每次放电，场上每根御柱也朝最近的敌人放一道雷"},
	"super": {"fam": ["ice", "bolt"], "name": "超导", "need": "冰 + 雷", "desc": "变慢或冻住的敌人，身上的静电多留 1 层"},
	"starlight": {"fam": ["star", "laser"], "name": "星光聚焦", "need": "星屑 + 镭射", "desc": "每次降下流星雨，镭射立刻过热到满"},
	"bloodmoon": {"fam": ["moon", "bat"], "name": "血月", "need": "月 + 蝙蝠", "desc": "月系攻符打出暴击时，「增殖」前进 4%"},
	"gapjade": {"fam": ["rift", "yinyang"], "name": "双玉出隙", "need": "境界裂隙 + 阴阳玉", "desc": "黑洞每吸进 3 发敌弹，阴阳玉的计数 +1"},
	"swordknife": {"fam": ["slash", "knife"], "name": "刀剑乱舞", "need": "斩 + 飞刀", "desc": "六根清净斩出手时，再撒出 12 把追踪飞刀"},
	"paperdoll": {"fam": ["familiar", "amulet"], "name": "式神符札", "need": "使魔 + 符札", "desc": "每个使魔每 0.8 秒多射一张追踪符札"},
}

const RELICS := {
	"hakkero": {"g": "炉", "name": "迷你八卦炉", "rar": 0, "desc": "伤害+15%"},
	"fan": {"g": "扇", "name": "天狗的团扇", "rar": 0, "desc": "移动速度+15%"},
	"onigiri": {"g": "饭", "name": "幽灵饭团", "rar": 0, "desc": "每完成2场战斗回1心"},
	"camo": {"g": "彩", "name": "河童的光学迷彩", "rar": 0, "desc": "被弹后的无敌时间+1秒"},
	"saisen": {"g": "钱", "name": "赛钱箱", "rar": 0, "desc": "拾取的钱有25%概率翻倍"},
	"charm": {"g": "符", "name": "博丽护身符", "rar": 0, "desc": "心的上限+1"},
	"tea": {"arch": "擦弹", "g": "茶", "name": "上等茶叶", "rar": 0, "desc": "擦弹充能+40%"},
	"gohei": {"arch": "擦弹", "g": "币", "name": "灵梦的御币", "rar": 1, "desc": "擦弹范围×1.5"},
	"elixir": {"g": "药", "name": "蓬莱之药", "rar": 1, "desc": "每局一次，心归零时复活并回2心"},
	"redtea": {"g": "红", "name": "吸血鬼的红茶", "rar": 1, "desc": "每击破40个敌人回1心"},
	"member": {"g": "卡", "name": "香霖堂会员卡", "rar": 1, "desc": "商店一律7折"},
	"hold": {"arch": "符卡", "g": "蓄", "name": "蓄势", "rar": 0, "desc": "每存着一格满的符卡，伤害 +12%"},
	# ---- 擦弹流
	"graze_dmg": {"g": "险", "name": "险中求胜", "rar": 0, "arch": "擦弹", "desc": "擦弹连击每 5 层伤害 +4%（最多 +32%）"},
	# ---- 符卡（BOMB）流
	"bomb_start": {"g": "运", "name": "开运御守", "rar": 0, "arch": "符卡", "desc": "每场战斗开始时符卡槽 +0.5 格"},
	"bomb_big": {"g": "玉", "name": "鸣动阴阳玉", "rar": 0, "arch": "符卡", "desc": "符卡的伤害 +40%"},
	# ---- 爆发流
	"burst_cd": {"g": "增", "name": "灵力增幅", "rar": 0, "arch": "爆发", "desc": "击破敌人获得的符卡充能翻倍"},
	"first_strike": {"g": "先", "name": "先手必胜", "rar": 0, "arch": "爆发", "desc": "每场战斗的前 6 秒伤害 +50%"},
	# ---- 使魔流
	# ---- 低速精密流
	"slow_dmg": {"g": "止", "name": "明镜止水", "rar": 0, "arch": "低速", "desc": "专注状态（缓慢移动或静止）下伤害 +25%"},
	"slow_graze": {"g": "眼", "name": "心眼", "rar": 0, "arch": "低速", "desc": "专注状态下擦弹范围 +50%"},
	# ---- 通用
	"interest": {"g": "账", "name": "香霖的账本", "rar": 0, "desc": "每进入一个节点，每持有 50 钱获得 3 钱（最多 15）"},
	"heart_coin": {"g": "槌", "name": "万宝槌", "rar": 0, "desc": "无伤完成战斗额外获得 15 钱"},
	"magnet": {"g": "磁", "name": "磁石", "rar": 0, "desc": "钱和心的吸附范围 ×2.5"},
	"elite_hunter": {"g": "讨", "name": "讨伐证", "rar": 0, "desc": "击破精英额外获得 40 钱"},
	"berserk": {"g": "狂", "name": "狂气之瞳", "rar": 1, "desc": "每缺少 1 心，伤害 +12%"},
	"phoenix": {"g": "凤", "name": "凤凰之尾", "rar": 1, "desc": "Boss 战开始时回 1 心"},
	"lucky": {"g": "兔", "name": "幸运兔脚", "rar": 1, "desc": "战斗奖励从三选一变成四选一"},
	"bullet_time": {"g": "时", "name": "怀中时计", "rar": 1, "desc": "松手慢动作的时间上限翻倍"},
	"greed": {"g": "壶", "name": "强欲之壶", "rar": 2, "desc": "拾取的钱翻倍；但心的上限 -2"},
	"laevatein": {"g": "剑", "name": "莱瓦汀", "rar": 2, "desc": "满心时伤害+50%"},
	"oozora": {"g": "空", "name": "大空魔术", "rar": 2, "desc": "追踪类符札的弹数翻倍"},
	"bouyu": {"g": "道", "name": "卯酉东海道", "rar": 2, "desc": "每章第一场普通战斗直接胜利"},
	"sage": {"g": "石", "name": "贤者之石", "rar": 2, "desc": "每拥有一种类型的符札，伤害+8%"},
	# ---- v0.30
	"dagger": {"g": "银", "name": "银制小刀", "rar": 0, "desc": "对精英和 Boss 的伤害 +15%"},
	"geta": {"g": "屐", "name": "天狗的高齿木屐", "rar": 0, "arch": "高速", "desc": "移动中伤害 +20%"},
	"doll_box": {"g": "箱", "name": "人偶师的木箱", "rar": 0, "arch": "使魔", "need": "familiar", "desc": "使魔的伤害 +35%"},
	"karakasa": {"g": "伞", "name": "茄子色的伞", "rar": 0, "desc": "被弹时的消弹范围翻倍，并获得 0.5 格符卡"},
	"rod": {"g": "棒", "name": "寻宝棒", "rar": 0, "desc": "香霖堂多摆出一件宝具和两张符札"},
	"news": {"g": "报", "name": "文文。新闻", "rar": 0, "arch": "符卡", "desc": "收取符卡时额外获得 15 钱和 0.5 格符卡"},
	"snake": {"g": "蛇", "name": "白蛇与青蛙的发饰", "rar": 0, "desc": "小怪掉落 P 点的概率翻倍"},
	"gourd": {"g": "瓢", "name": "伊吹瓢", "rar": 1, "desc": "战斗每持续 10 秒，伤害 +5%（最多 +30%）"},
	"peach": {"g": "桃", "name": "天界的桃子", "rar": 1, "desc": "心的上限 +2；伤害 -10%"},
	"keystone": {"g": "岩", "name": "要石", "rar": 1, "desc": "精英战和 Boss 战开始时，如果没有护身结界，获得 1 层"},
	"pagoda": {"g": "塔", "name": "毗沙门天的宝塔", "rar": 1, "desc": "每持有 50 钱，伤害 +4%（最多 +24%）"},
	"gear": {"g": "械", "name": "河童的齿轮箱", "rar": 1, "desc": "所有攻符的发射间隔 -12%"},
	"clover": {"g": "幸", "name": "四叶草", "rar": 1, "desc": "每次战斗奖励的第一次重抽免费"},
	"ufo": {"g": "碟", "name": "飞碟碎片", "rar": 1, "desc": "每吃到 12 个 P 点回 1 心"},
	"hisou": {"g": "绯", "name": "绯想之剑", "rar": 2, "desc": "敌人体力低于 40% 时，对它的伤害 +50%"},
	"jewel": {"g": "珠", "name": "五色的弹枝", "rar": 2, "desc": "每拥有一件宝具，伤害 +4%"},
	# ---- 战利品：章末 Boss 自己的东西，只从 Boss 那里拿得到（rar 3）
	"l_ice": {"g": "冰", "name": "冰之翼", "rar": 3, "desc": "敌弹速度 -8%"},
	"l_scale": {"g": "珠", "name": "湖底的宝珠", "rar": 3, "desc": "心的上限 +2"},
	"l_ribbon": {"g": "结", "name": "人偶师的缎带", "rar": 3, "desc": "攻符的等级加起来，每一级伤害 +3%"},
	"l_hat": {"g": "笠", "name": "笠地藏的斗笠", "rar": 3, "desc": "专注状态下，伤害 +15%，擦弹范围 +30%"},
	"l_watch": {"g": "表", "name": "女仆长的银表", "rar": 3, "desc": "敌人出弹变慢 12%"},
	"l_flower": {"g": "葵", "name": "不谢的向日葵", "rar": 3, "desc": "之后每打完一场战斗，伤害 +3%（最多 +30%）"},
	"l_book": {"g": "课", "name": "寺子屋的课本", "rar": 3, "desc": "每带着一张秘符，伤害 +4%"},
	"l_cape": {"g": "披", "name": "红色的披风", "rar": 3, "desc": "移动速度 +10%；移动中伤害 +15%"},
	"l_esp": {"g": "卡", "name": "ESP 卡片", "rar": 3, "desc": "每场战斗开始时符卡槽 +1 格"},
	"l_fu": {"g": "贴", "name": "额头上的符", "rar": 3, "desc": "只剩 1 心时，伤害 +60%，擦弹充能翻倍"},
	"l_cup": {"g": "杯", "name": "绯红之杯", "rar": 3, "desc": "每击破 30 个敌人回 1 心"},
	"l_seven": {"g": "曜", "name": "七曜魔导书", "rar": 3, "desc": "攻符每有一个不同的系列，伤害 +8%"},
	"l_wing": {"g": "翼", "name": "七色的羽翼", "rar": 3, "desc": "伤害 +40%；但心的上限 -1"},
	"l_eye": {"g": "眼", "name": "第三只眼", "rar": 3, "desc": "擦弹范围 +30%，擦弹充能 +30%"},
	"l_fan": {"g": "蝶", "name": "反魂蝶的扇子", "rar": 3, "desc": "敌人体力越低，对它的伤害越高（最多 +40%）"},
	"l_rod": {"g": "笏", "name": "悔悟棒", "rar": 3, "desc": "对精英和 Boss 的伤害 +25%"},
	"l_moriya": {"g": "巫", "name": "守矢的御币", "rar": 3, "desc": "战斗里掉的钱 +50%；香霖堂再打 9 折"},
	"l_ring": {"g": "轮", "name": "洩矢的铁轮", "rar": 3, "desc": "所有攻符的发射间隔 -15%"},
	"l_scroll": {"g": "题", "name": "难题的卷轴", "rar": 3, "desc": "符卡的伤害 +50%"},
	"l_egret": {"g": "羽", "name": "孤翼的白羽", "rar": 3, "desc": "移动速度 +12%；被弹后的无敌时间 +1 秒"},
	"l_lily": {"g": "纯", "name": "纯化的百合", "rar": 3, "desc": "伤害 +30%，每带一张秘符少 3%"},
	"l_box": {"g": "药", "name": "八意的药箱", "rar": 3, "desc": "心的上限 +1；打完一场战斗回 1 心"},
	"l_lotus": {"g": "莲", "name": "聚宝的莲灯", "rar": 3, "desc": "每打赢一场战斗，额外得到 20 钱"},
	"l_sutra": {"g": "经", "name": "魔人经卷", "rar": 3, "desc": "一场战斗里每放过一次符卡，伤害 +15%（最多 +45%）"},
	"l_sake": {"g": "盃", "name": "星熊盃", "rar": 3, "desc": "敌人体力高于一半时，对它的伤害 +30%"},
	"l_nuke": {"g": "核", "name": "制御棒", "rar": 3, "desc": "每存着一格满的符卡，攻符的发射间隔 -7%（最多 -21%）"},
}

## 哪位 Boss 给哪件战利品
const LOOT := {"cirno": "l_ice", "wakasagi": "l_scale", "alice": "l_ribbon", "narumi": "l_hat", "sakuya": "l_watch", "yuuka": "l_flower", "keine": "l_book", "sekibanki": "l_cape", "sumireko": "l_esp", "yoshika": "l_fu", "remilia": "l_cup", "patchouli_b": "l_seven", "flandre": "l_wing", "satori": "l_eye", "yuyuko": "l_fan", "eiki": "l_rod", "sanae": "l_moriya", "suwako": "l_ring", "kaguya": "l_scroll", "eirin": "l_box", "sagume": "l_egret", "junko": "l_lily", "sakuya_r": "l_watch", "shou": "l_lotus", "byakuren": "l_sutra", "yuugi": "l_sake", "utsuho": "l_nuke"}
const RAR := ["普通", "稀有", "史诗", "战利品"]

## 秘符：不攻击、但会改变打法的符札。和攻符一样从战斗奖励里抓取，最多带 6 张（可在商店扩充）
const SKILLS := {
	# ---- 魔理沙专属
	"m_spark_plus": {"kit": 0, "chars": ["marisa"], "g": "炉", "name": "八卦炉·改", "rar": 1, "arch": "符卡", "desc": "极限火花的持续时间 +60%，光束更宽"},
	"m_comet": {"kit": 0, "chars": ["marisa"], "g": "彗", "name": "彗星", "rar": 1, "arch": "符卡", "desc": "极限火花期间移动不再变慢；自机撞到的敌人受到大量伤害"},
	"m_final": {"kit": 0, "chars": ["marisa"], "g": "终", "name": "终极火花", "rar": 2, "arch": "符卡", "desc": "符卡必须存满所有格才能发动；发动时威力 ×3，光束宽度与时间 ×1.5"},
	"m_star_trail": {"chars": ["marisa"], "g": "屑", "name": "星屑轨迹", "rar": 0, "arch": "高速", "desc": "快速移动时身后留下星屑，碰到的敌人受到伤害"},
	"m_speed": {"chars": ["marisa"], "g": "速", "name": "光速魔法使", "rar": 0, "arch": "高速", "desc": "不处于专注状态（保持快速移动）时伤害 +20%"},
	"m_blaze": {"chars": ["marisa"], "g": "燃", "name": "燃烧之星", "rar": 1, "arch": "擦弹", "desc": "擦弹连击达到 10 以上时，移动速度 +20%、伤害 +20%"},
	"m_missile": {"chars": ["marisa"], "g": "弹", "name": "魔法飞弹", "rar": 0, "arch": "爆发", "desc": "每 3 秒自动射出一颗高速追踪的魔法飞弹"},
	"m_orbit": {"chars": ["marisa"], "g": "卫", "name": "卫星幻觉", "rar": 1, "arch": "使魔", "desc": "4 颗小星绕身旋转，不断向前发射星弹"},
	"m_mushroom": {"chars": ["marisa"], "g": "菇", "name": "魔法蘑菇", "rar": 0, "desc": "每场战斗开始时随机获得一种增益：伤害 +30% / 移速 +25% / 符卡 +1 格"},
	"m_collect": {"chars": ["marisa"], "g": "收", "name": "道具回收", "rar": 0, "desc": "收取线下移到屏幕中间；吸收灵点额外充能"},
	"m_borrow": {"chars": ["marisa"], "g": "借", "name": "借走不还", "rar": 0, "desc": "击破敌人时有 25% 概率多掉 1 钱"},
	"m_power": {"chars": ["marisa"], "g": "火", "name": "火力至上", "rar": 2, "arch": "爆发", "desc": "攻符栏位 -1；所有攻符伤害 +50%"},
	# ---- 蕾米莉亚专属
	"r_walk": {"chars": ["remilia"], "g": "翼", "name": "恶魔领主行走", "rar": 1, "arch": "高速", "desc": "快速移动中被弹时，化作蝙蝠穿过去，不会受伤（10 秒冷却）"},
	"r_cradle": {"chars": ["remilia"], "g": "撞", "name": "恶魔摇篮", "rar": 0, "arch": "爆发", "desc": "撞到敌人时不会被弹，反而对它造成大量伤害（2 秒冷却）"},
	"r_fate": {"chars": ["remilia"], "g": "命", "name": "命运操纵", "rar": 2, "desc": "每场战斗第一次被弹视为没有发生：敌弹全部消失，随后 1.5 秒敌弹变慢"},
	"r_lance": {"chars": ["remilia"], "g": "枪", "name": "心碎之枪", "rar": 1, "arch": "擦弹", "desc": "擦弹连击每达到 20，投出一杆会追踪的神枪"},
	"r_over": {"chars": ["remilia"], "g": "寿", "name": "千年吸血鬼", "rar": 1, "desc": "满心时再回心，会变成能抵挡 1 次被弹的护身结界（最多存 2 层）"},
	"r_brood": {"chars": ["remilia"], "g": "眷", "name": "眷属诞生", "rar": 0, "arch": "爆发", "desc": "每击破一个敌人，化出 2 只蝙蝠扑向下一个目标"},
	"r_moon": {"chars": ["remilia"], "g": "满", "name": "满月之夜", "rar": 0, "arch": "爆发", "desc": "精英、Boss 每张符卡的体力低于一半时，或普通战斗的最后一波，伤害 +25%"},
	"r_cross": {"kit": 0, "chars": ["remilia"], "g": "红", "name": "不夜城·延", "rar": 1, "arch": "符卡", "desc": "符卡的十字光柱更宽，持续时间 +60%"},
	"r_scarlet": {"kit": 0, "chars": ["remilia"], "g": "绯", "name": "红色幻想乡", "rar": 2, "arch": "符卡", "desc": "被十字光柱抹掉的敌弹化作蝙蝠，飞向敌人"},
	"r_pact": {"chars": ["remilia"], "g": "契", "name": "血之契约", "rar": 2, "arch": "符卡", "desc": "符卡槽不足一格时也能按符卡：付出 1 心，放出两格威力的符卡（剩 1 心时不能用）"},
	"r_david": {"chars": ["remilia"], "g": "罚", "name": "大卫之星", "rar": 1, "arch": "使魔", "desc": "每 5 秒，三道红光在最近的敌人身上交汇成六芒星，并消除它附近的敌弹"},
	"r_tea": {"chars": ["remilia"], "g": "茶", "name": "红魔馆下午茶", "rar": 0, "desc": "无伤打赢精英或 Boss 时回 1 心"},
	# ---- 妹红专属
	"k_rage": {"chars": ["mokou"], "g": "怨", "name": "烈火之怨", "rar": 1, "arch": "爆发", "desc": "每次浴火重生后，这一局的伤害 +15%（可以叠加）"},
	"k_ring": {"chars": ["mokou"], "g": "环", "name": "背水火环", "rar": 1, "arch": "擦弹", "desc": "只剩 1 心时，身边燃起火环：灼烧靠近的敌人，并每 0.5 秒烧掉一发贴近的敌弹"},
	"k_wing": {"chars": ["mokou"], "g": "翼", "name": "凤凰之翼", "rar": 0, "arch": "高速", "desc": "快速移动时身后留下燃烧的轨迹，经过的敌人会被点燃"},
	"k_curse": {"chars": ["mokou"], "g": "岩", "name": "岩笠的诅咒", "rar": 0, "desc": "被弹或重生时，向四周射出 24 片火刃"},
	"k_feather": {"chars": ["mokou"], "g": "羽", "name": "火羽不尽", "rar": 1, "arch": "擦弹", "desc": "擦弹连击每达到 10，射出 2 片追踪火羽"},
	"k_ember": {"chars": ["mokou"], "g": "烬", "name": "余烬", "rar": 0, "arch": "符卡", "desc": "击破燃烧中的敌人时，符卡充能 +0.05 格"},
	"k_volcano": {"chars": ["mokou"], "g": "岳", "name": "富士火山", "rar": 1, "arch": "爆发", "desc": "燃烧的敌人爆炸时，喷出 4 颗熔岩弹，飞向周围的敌人"},
	"k_rebirth": {"chars": ["mokou"], "g": "诞", "name": "不死鸟再诞", "rar": 2, "desc": "立刻获得 1 次重生；以后每次重生都回满心"},
	"k_hourai": {"chars": ["mokou"], "g": "蓬", "name": "蓬莱人形", "rar": 2, "desc": "心的上限变为 1，但每场战斗都能免费重生一次"},
	"k_flock": {"kit": 0, "chars": ["mokou"], "g": "群", "name": "凤翼连翔", "rar": 1, "arch": "符卡", "desc": "符卡放出的火鸟数量 +50%"},
	"k_burnout": {"kit": 0, "chars": ["mokou"], "g": "尽", "name": "燃尽", "rar": 2, "arch": "符卡", "desc": "符卡的火鸟命中燃烧中的敌人时，立刻引爆它 8 秒份的燃烧伤害"},
	"k_potato": {"chars": ["mokou"], "g": "薯", "name": "烤红薯", "rar": 0, "desc": "在神社休息时多回 1 心，并补充 1 次重生（最多 2 次）"},
	# ---- 莲子专属
	"h_swap": {"chars": ["renko"], "g": "违", "name": "梦违", "rar": 1, "desc": "被弹时和梅莉交换位置，抵消这次伤害（每 30 秒一次）"},
	"h_eye": {"chars": ["renko"], "g": "眼", "name": "境界之眼", "rar": 0, "desc": "梅莉身边的敌弹慢 45%，靠她最近的会被她收进境界里消失"},
	"h_cross": {"chars": ["renko"], "g": "测", "name": "三角测量", "rar": 1, "desc": "每 4 秒，你和梅莉各射出一道视线，在最近的敌人处交汇爆炸，并消除那里的敌弹"},
	"h_time": {"chars": ["renko"], "g": "时", "name": "看星知时", "rar": 1, "arch": "星屑", "desc": "每 15 秒整点报时：敌弹减速 1.5 秒，并降下 5 颗流星"},
	"h_place": {"chars": ["renko"], "g": "位", "name": "看月知位", "rar": 0, "arch": "专注", "desc": "停留或慢速移动满 1 秒后，伤害 +30%，直到快速移动"},
	"h_train": {"kit": 0, "chars": ["renko"], "g": "列", "name": "临时加开", "rar": 1, "arch": "符卡", "desc": "使用符卡时，多开 2 趟列车"},
	"h_ticket": {"kit": 0, "chars": ["renko"], "g": "票", "name": "车票钱", "rar": 0, "arch": "符卡", "desc": "被列车撞到的敌人掉落 1 枚钱币（Boss 掉 3 枚）"},
	"h_photo": {"chars": ["renko"], "g": "照", "name": "灵异照片", "rar": 1, "arch": "擦弹", "desc": "擦弹连击每达到 15，拍下一张照片：消除前方一大块敌弹，并伤害照片里的敌人"},
	"h_string": {"chars": ["renko"], "g": "弦", "name": "超弦理论", "rar": 1, "arch": "星屑", "desc": "「秘封双星」两人打中同一个敌人的加成变成 +100%，并弹向附近的敌人"},
	"h_sky": {"kit": 0, "chars": ["renko"], "g": "轨", "name": "星之轨道", "rar": 1, "arch": "符卡", "desc": "列车经过后留下 5 秒的星之轨道，碰到轨道的敌弹会消失"},
	"h_copy": {"chars": ["renko"], "g": "共", "name": "共有的梦", "rar": 2, "desc": "梅莉也会使用你的另一张攻符（取等级最高的一张，威力 60%）"},
	"h_dream": {"chars": ["renko"], "g": "醒", "name": "梦醒时分", "rar": 2, "desc": "每局一次：满身疮痍时从梦中醒来，这场战斗重新开始，心恢复到开战时（至少 2 心）"},
	"watch": {"arch": "符卡", "g": "表", "name": "咲夜的怀表", "rar": 1, "desc": "发动符卡后敌弹减速3秒"},
	"db_refund": {"arch": "符卡", "g": "决", "name": "决死结界", "rar": 1, "desc": "决死成功时返还用掉格数的一半，并在 6 秒内擦弹充能翻倍"},
	"db_epic": {"arch": "符卡", "g": "死", "name": "背水之阵", "rar": 2, "desc": "决死窗口延长一倍；决死放出的符卡威力 ×1.5"},
	"lantern": {"arch": "符卡", "g": "灯", "name": "人魂灯", "rar": 1, "desc": "被弹时获得一格符卡"},
	"camera": {"arch": "符卡", "g": "机", "name": "天狗的相机", "rar": 1, "desc": "符卡消除的敌弹会变成钱"},
	"counter": {"chars": ["reimu"], "arch": "擦弹", "g": "返", "name": "灵札回敬", "rar": 1, "desc": "擦弹时朝最近的敌人射出一张追踪符札"},
	"afterglow": {"arch": "擦弹", "g": "韵", "name": "余韵", "rar": 1, "desc": "发动符卡后 4 秒内，擦弹充能翻倍、擦弹范围 ×1.5"},
	"stock3": {"arch": "符卡", "g": "叁", "name": "第三张符卡", "rar": 1, "desc": "符卡槽上限 +1 格"},
	"cycle": {"arch": "擦弹", "g": "环", "name": "灵魂循环", "rar": 0, "desc": "每吸收一个灵点，符卡充能 +0.6%"},
	"focus": {"arch": "擦弹", "g": "专", "name": "专注", "rar": 0, "desc": "擦弹连击断开前的间隔延长一倍"},
	"graze_coin": {"g": "赏", "name": "擦弹赏", "rar": 0, "arch": "擦弹", "desc": "每擦弹 15 次掉落 1 钱"},
	"graze_shield": {"chars": ["reimu"], "g": "击", "name": "灵击", "rar": 1, "arch": "擦弹", "desc": "擦弹连击每达到 30，消除身边的敌弹"},
	"razor": {"g": "刃", "name": "剃刀边缘", "rar": 2, "arch": "擦弹", "desc": "心的上限变为 2；擦弹范围与擦弹充能翻倍"},
	"reflect": {"chars": ["reimu"], "g": "镜", "name": "反转结界", "rar": 2, "arch": "擦弹", "desc": "符札不再发射；被擦到的敌弹会反转成追踪弹射向敌人"},
	"bomb_shock": {"g": "雷", "name": "雷鼓", "rar": 1, "arch": "符卡", "desc": "发动符卡时，对全屏敌人造成伤害（格数越多越高）"},
	"bomb_heal": {"g": "酒", "name": "神酒", "rar": 1, "arch": "符卡", "desc": "一次用掉 3 格符卡时回 1 心"},
	"overload": {"g": "溢", "name": "过载", "rar": 2, "arch": "符卡", "desc": "符卡槽上限 +2 格；但被弹时符卡槽清空"},
	"burst_after": {"g": "残", "name": "残心", "rar": 1, "arch": "爆发", "desc": "发动符卡后 5 秒内伤害 +40%"},
	"burst_free": {"chars": ["reimu"], "g": "重", "name": "二重结界", "rar": 1, "arch": "爆发", "desc": "发动符卡时有 25% 概率返还 1 格"},
	# —— 第二套装备专属（kit 1）：只和各自的第二张符卡配合
	"bb_wide": {"kit": 1, "chars": ["reimu"], "g": "阵", "name": "常置阵", "rar": 1, "arch": "符卡", "desc": "封魔阵的范围 +30%，持续时间 +40%"},
	"bb_rain": {"kit": 1, "chars": ["reimu"], "g": "龙", "name": "八方龙杀", "rar": 2, "arch": "符卡", "desc": "封魔阵每抹掉 12 发敌弹，就放出一颗追踪的灵力光球"},
	"mb_more": {"kit": 1, "chars": ["marisa"], "g": "尘", "name": "满天星尘", "rar": 1, "arch": "符卡", "desc": "符卡放出的大星星数量 +50%"},
	"mb_ring": {"kit": 1, "chars": ["marisa"], "g": "河", "name": "绕身银河", "rar": 1, "arch": "符卡", "desc": "使用符卡后，4 颗星星在身边环绕 8 秒，撞掉敌弹、撞伤敌人"},
	"rb_more": {"kit": 1, "chars": ["remilia"], "g": "倾", "name": "倾巢而出", "rar": 1, "arch": "符卡", "desc": "符卡放出的蝙蝠数量 +50%"},
	"rb_drink": {"kit": 1, "chars": ["remilia"], "g": "饮", "name": "饮血之夜", "rar": 2, "arch": "符卡", "desc": "符卡放出的蝙蝠会吸血，累计伤害够多时回 1 心"},
	"kb_big": {"kit": 1, "chars": ["mokou"], "g": "旋", "name": "烈焰龙卷", "rar": 1, "arch": "符卡", "desc": "火焰大旋风的范围 +35%，持续时间 +30%"},
	"kb_feather": {"kit": 1, "chars": ["mokou"], "g": "散", "name": "火羽纷飞", "rar": 1, "arch": "符卡", "desc": "火焰大旋风每吸进 6 发敌弹，就甩出一根追踪的火羽"},
	"hb_more": {"kit": 1, "chars": ["renko"], "g": "线", "name": "境界的重叠", "rar": 1, "arch": "符卡", "desc": "使用符卡时，多出现 2 条境界线"},
	"hb_back": {"kit": 1, "chars": ["renko"], "g": "归", "name": "星之归还", "rar": 1, "arch": "符卡", "desc": "境界线每抹掉 4 发敌弹，就有一颗星星飞向敌人"},
	# —— 灵梦专属（v0.26 补到 12 张）
	"b_fly": {"chars": ["reimu"], "g": "飞", "name": "飞行的程度", "rar": 1, "arch": "高速", "desc": "快速移动时，自机的判定点缩小一半"},
	"b_scatter": {"kit": 0, "chars": ["reimu"], "g": "散", "name": "梦想封印·散", "rar": 0, "arch": "符卡", "desc": "符卡的灵力光球命中时，消除那个敌人身边的敌弹"},
	"b_gather": {"kit": 0, "chars": ["reimu"], "g": "集", "name": "梦想封印·集", "rar": 1, "arch": "符卡", "desc": "符卡的灵力光球一起飞向体力最高的敌人，伤害 +40%"},
	"b_kick": {"chars": ["reimu"], "g": "井", "name": "阴阳飞鸟井", "rar": 2, "arch": "阴阳玉", "desc": "每 6 秒，向前踢出一颗大阴阳玉：碾过敌人，吞掉沿途的敌弹"},
	"b_ward": {"chars": ["reimu"], "g": "缚", "name": "八方鬼缚阵", "rar": 2, "arch": "低速", "desc": "停留或慢速移动满 3 秒时，脚下展开结界 2 秒：弹幕进不来，里面的敌人持续受伤（12 秒冷却）"},
	"b_burst": {"chars": ["reimu"], "g": "扩", "name": "扩散灵符", "rar": 0, "arch": "擦弹", "desc": "擦弹连击每达到 15，向四周放出 8 张追踪符札"},
	"b_coin": {"chars": ["reimu"], "g": "赛", "name": "赛钱攻击", "rar": 0, "arch": "钱", "desc": "每捡起一枚钱，就向敌人掷出一枚贯穿的铜钱"},
	"b_sense": {"chars": ["reimu"], "g": "觉", "name": "巫女的直觉", "rar": 1, "arch": "擦弹", "desc": "敌弹贴到身边的一瞬间，所有敌弹变慢 1.2 秒（9 秒冷却）"},
	"shanghai": {"g": "沪", "name": "上海人偶", "rar": 0, "arch": "使魔", "desc": "获得 1 个绕身飞行、自动瞄准射击的使魔"},
	"hourai": {"g": "莱", "name": "蓬莱人偶", "rar": 1, "arch": "使魔", "desc": "再获得 1 个使魔；使魔伤害 +30%"},
	"puppeteer": {"g": "线", "name": "人形师的线", "rar": 2, "arch": "使魔", "desc": "获得 1 个使魔；使魔数量与射速翻倍；自机的伤害 -40%"},
	# —— 系列秘符：只有拥有该系列的攻符时才会出现（fam）
	"am_combo": {"fam": "amulet", "arch": "符札", "g": "连", "name": "连击护符", "rar": 1, "desc": "符札系：擦弹连击带来的额外符札上限 +3"},
	"am_seal": {"fam": "amulet", "arch": "符札", "g": "封", "name": "博丽结界", "rar": 0, "desc": "符札系攻符命中时，擦弹连击 +1"},
	"am_stick": {"fam": "amulet", "arch": "符札", "g": "贴", "name": "贴符爆破", "rar": 1, "desc": "符札系攻符会贴在敌人身上，贴满 30 张时一起引爆，并消除附近的敌弹"},
	"am_orbit": {"fam": "amulet", "arch": "符札", "g": "环", "name": "护身灵符", "rar": 2, "desc": "擦弹连击每达到 20，身边多 2 张环绕的符札（最多 8 张），每张替你挡下 1 发敌弹"},
	"yy_gate": {"fam": "yinyang", "arch": "阴阳玉", "g": "宝", "name": "阴阳宝玉", "rar": 1, "desc": "阴阳玉子技能的门槛 40 → 28"},
	"yy_split": {"fam": "yinyang", "arch": "阴阳玉", "g": "鬼", "name": "阴阳鬼神玉", "rar": 1, "desc": "子技能第三段分裂出的小阴阳玉数量翻倍"},
	"yy_p": {"fam": "yinyang", "arch": "阴阳玉", "g": "秘", "name": "博丽的秘宝", "rar": 0, "desc": "阴阳玉消弹时有 6% 概率掉落 P 点"},
	"yy_spin": {"fam": "yinyang", "arch": "阴阳玉", "g": "妙", "name": "梦想妙珠", "rar": 0, "desc": "子技能之后 5 秒内，阴阳玉转速 ×2、消弹不再有间隔"},
	"yy_epic": {"fam": "yinyang", "arch": "阴阳玉", "g": "反", "name": "阴阳反转", "rar": 2, "desc": "子技能之后 5 秒内，阴阳玉消掉的子弹也算作擦弹"},
	"nd_mirror": {"fam": "needle", "arch": "封魔针", "g": "境", "name": "无我之境", "rar": 1, "desc": "集中满 5 层时，擦弹范围 +50%"},
	"nd_mount": {"fam": "needle", "arch": "封魔针", "g": "山", "name": "针山", "rar": 1, "desc": "集中满 5 层时，每 2 秒向四周射出一圈针"},
	"nd_fast": {"fam": "needle", "arch": "封魔针", "g": "速", "name": "速攻集中", "rar": 0, "desc": "集中叠层速度 ×1.6"},
	"nd_epic": {"fam": "needle", "arch": "封魔针", "g": "破", "name": "破魔矢", "rar": 2, "desc": "集中满 5 层时，封魔针会击碎沿途的敌弹（每根针最多 2 发）"},
	"ls_vent": {"fam": "laser", "arch": "镭射", "g": "回", "name": "过载回路", "rar": 1, "desc": "过热满时，自动放出一道持续 1 秒的细火花"},
	"ls_keep": {"fam": "laser", "arch": "镭射", "g": "持", "name": "余热", "rar": 0, "desc": "过热冷却速度减半"},
	"ls_burn": {"fam": "laser", "arch": "镭射", "g": "烧", "name": "光热烧却", "rar": 1, "desc": "过热超过一半时，镭射会烧掉光束碰到的敌弹"},
	"ls_epic": {"fam": "laser", "arch": "镭射", "g": "棱", "name": "三棱镜", "rar": 2, "desc": "镭射命中后折射向另一个敌人，造成 50% 伤害；场上只有一个敌人时，改为镭射伤害 +25%"},
	"st_grav": {"fam": "star", "arch": "星屑", "g": "引", "name": "引力", "rar": 0, "desc": "流星计量需要的移动距离 -35%"},
	"st_big": {"fam": "star", "arch": "星屑", "g": "陨", "name": "陨星", "rar": 1, "desc": "移动降下的流星雨数量翻倍，流星可穿透"},
	"st_const": {"fam": "star", "arch": "星屑", "g": "座", "name": "夜空的星座", "rar": 1, "desc": "星屑系每命中 5 次点亮一颗星，满 3 颗连成星座，伤害里面的敌人并消除敌弹"},
	"st_epic": {"fam": "star", "arch": "星屑", "g": "河", "name": "银河之夜", "rar": 2, "desc": "每次降下流星雨时，敌弹减速 1.5 秒，符卡充能 +0.05 格"},
	"fm_array": {"fam": "familiar", "arch": "使魔", "g": "阵", "name": "人偶阵", "rar": 1, "desc": "使魔处于「原地」模式时伤害 +50%"},
	"fm_home": {"fam": "familiar", "arch": "使魔", "g": "归", "name": "归巢", "rar": 0, "desc": "使魔飞回汇合的一瞬间，消除自机身边的敌弹"},
	"fm_guard": {"fam": "familiar", "arch": "使魔", "g": "护", "name": "人偶护卫", "rar": 0, "desc": "每个使魔每 0.8 秒可以挡掉一发碰到它的敌弹"},
	"fm_wire": {"fam": "familiar", "arch": "使魔", "g": "丝", "name": "魔力之线", "rar": 2, "desc": "你和每个使魔之间拉起一条线，碰到线的敌人持续受伤，敌弹会被切断"},
	"pl_castle": {"fam": "pillar", "arch": "御柱", "g": "城", "name": "坚城", "rar": 0, "desc": "御柱、注连绳留在场上的时间 ×2"},
	"pl_quake": {"fam": "pillar", "arch": "御柱", "g": "震", "name": "地震", "rar": 1, "desc": "御柱落地时放出冲击波，伤害附近的敌人并消除附近敌弹"},
	"pl_yasaka": {"fam": "pillar", "arch": "御柱", "g": "坂", "name": "八坂之神", "rar": 1, "desc": "御柱系伤害 +40%；挡下子弹的充能翻倍"},
	"pl_epic": {"fam": "pillar", "arch": "御柱", "g": "祝", "name": "风祝", "rar": 2, "desc": "被御柱挡下的敌弹会反弹回去，变成追踪弹攻击敌人"},
	"rf_range": {"fam": "rift", "arch": "境界裂隙", "g": "境", "name": "境界操作", "rar": 0, "desc": "黑洞的吸取范围 +50%"},
	"rf_quad": {"fam": "rift", "arch": "境界裂隙", "g": "四", "name": "四重结界", "rar": 1, "desc": "黑洞射出的弹数翻倍"},
	"rf_train": {"fam": "rift", "arch": "境界裂隙", "g": "车", "name": "废线下车之旅", "rar": 1, "desc": "黑洞关上时，一列废弃的电车从下方冲过，撞伤敌人、撞散敌弹"},
	"rf_epic": {"fam": "rift", "arch": "境界裂隙", "g": "生", "name": "生与死的境界", "rar": 2, "desc": "黑洞门槛 -25%；黑洞存在期间自机无敌"},
	"kn_doll": {"fam": "knife", "arch": "飞刀", "g": "偶", "name": "杀人玩偶", "rar": 1, "desc": "飞刀系：每第 10 把刀必定暴击（伤害×3）"},
	"kn_watch": {"fam": "knife", "arch": "飞刀", "g": "表", "name": "银之怀表", "rar": 0, "desc": "幻象飞刀攒满一轮所需时间 -30%"},
	"kn_back": {"fam": "knife", "arch": "飞刀", "g": "倒", "name": "时间倒流", "rar": 1, "desc": "飞刀飞到屏幕边缘后会折返一次，再飞向敌人（威力 60%）"},
	"kn_epic": {"fam": "knife", "arch": "飞刀", "g": "私", "name": "私人空间", "rar": 2, "desc": "幻象飞刀齐射的一瞬间，自机附近的敌弹停止 0.8 秒"},
	"bt_feast": {"fam": "bat", "arch": "蝙蝠", "g": "宴", "name": "血之盛宴", "rar": 1, "desc": "增殖期间，蝙蝠命中时为符卡槽充能"},
	"bt_night": {"fam": "bat", "arch": "蝙蝠", "g": "夜", "name": "夜之王", "rar": 0, "desc": "增殖持续时间 +3 秒"},
	"bt_mist": {"fam": "bat", "arch": "蝙蝠", "g": "雾", "name": "红雾异变", "rar": 1, "desc": "增殖期间升起红雾，所有敌弹慢 30%"},
	"bt_epic": {"fam": "bat", "arch": "蝙蝠", "g": "城", "name": "不夜城", "rar": 2, "desc": "增殖期间，自机被蝙蝠环绕，可挡下一次被弹"},
	"ic_perfect": {"fam": "ice", "arch": "冰", "g": "冻", "name": "完美冻结", "rar": 1, "desc": "被冻住的敌人受到的伤害 +40%"},
	"ic_fairy": {"fam": "ice", "arch": "冰", "g": "精", "name": "冰之妖精", "rar": 0, "desc": "冻住的敌人被击破时，碎裂消弹的范围 ×1.5"},
	"ic_spike": {"fam": "ice", "arch": "冰", "g": "凌", "name": "冰凌护身", "rar": 1, "desc": "每冻住一个敌人，身边多一根冰凌（最多 5 根），每根挡下一发敌弹并反击"},
	"ic_epic": {"fam": "ice", "arch": "冰", "g": "零", "name": "绝对零度", "rar": 2, "desc": "敌人被冻住的一瞬间，它附近的敌弹化作追踪冰晶射向敌人"},
	"fr_ember": {"fam": "fire", "arch": "火", "g": "余", "name": "余火", "rar": 0, "desc": "燃烧中的敌人倒下后，原地留下一团火 4 秒，点燃敌人、烧掉敌弹"},
	"fr_phoenix": {"fam": "fire", "arch": "火", "g": "凤", "name": "不死鸟", "rar": 1, "desc": "燃烧的伤害 +40%；燃烧爆炸的范围和伤害 +50%，可以继续连锁"},
	"fr_fujiwara": {"fam": "fire", "arch": "火", "g": "藤", "name": "藤原之火", "rar": 0, "desc": "被弹（或决死）时，身边爆发火焰：点燃附近敌人并消除身边的敌弹"},
	"fr_epic": {"fam": "fire", "arch": "火", "g": "生", "name": "浴火重生", "rar": 2, "desc": "每章一次，心归零时在火中复活：回 1 心，清空敌弹并点燃所有敌人"},
	"sl_see": {"fam": "slash", "arch": "斩", "g": "见", "name": "见切", "rar": 0, "desc": "擦弹之后，下一刀的范围和伤害都 ×1.5"},
	"sl_bolt": {"fam": "slash", "arch": "斩", "g": "断", "name": "断迷", "rar": 0, "desc": "每砍掉 1 发敌弹，就从那里飞出一道剑气，追向敌人"},
	"sl_back": {"fam": "slash", "arch": "斩", "g": "燕", "name": "燕返", "rar": 1, "desc": "每次斩击之后立刻反手再斩一次（60% 伤害）"},
	"sl_exec": {"fam": "slash", "arch": "斩", "g": "命", "name": "生死流转斩", "rar": 1, "desc": "斩击命中体力低于 20% 的小怪时直接斩杀；对 Boss 和精英的伤害 +20%"},
	"sl_mark": {"fam": "slash", "arch": "斩", "g": "津", "name": "迷津慈航斩", "rar": 1, "desc": "六根清净斩的斩痕在场上留 2.5 秒，持续伤害敌人，并斩断碰到的敌弹"},
	"sl_epic": {"fam": "slash", "arch": "斩", "g": "劫", "name": "一念无量劫", "rar": 2, "desc": "六根清净斩变成 12 刀；释放时敌弹几乎停住 1.4 秒"},
	"bo_rod": {"fam": "bolt", "arch": "雷", "g": "针", "name": "避雷针", "rar": 0, "desc": "放电时，把那个敌人周围的敌弹一起击碎"},
	"bo_cloud": {"fam": "bolt", "arch": "雷", "g": "衣", "name": "羽衣摩擦", "rar": 0, "desc": "擦弹时放出一道电光，打中最近的敌人并留下 1 层静电"},
	"bo_spread": {"fam": "bolt", "arch": "雷", "g": "感", "name": "静电感应", "rar": 1, "desc": "放电时，被波及的敌人身上也各多 2 层静电"},
	"bo_epic": {"fam": "bolt", "arch": "雷", "g": "鸣", "name": "神鸣", "rar": 2, "desc": "静电只要 4 层就放电；放电时天雷打穿整列敌人，本体受到的伤害 +60%"},
	"mn_eye": {"fam": "moon", "arch": "月", "g": "波", "name": "波长扰乱", "rar": 1, "desc": "暴击时，附近的敌弹被波长扰乱、向两侧偏开"},
	"mn_tide": {"fam": "moon", "arch": "月", "g": "潮", "name": "潮汐", "rar": 0, "desc": "没打出暴击时，月运只减 1 层，不再清零"},
	"mn_full": {"fam": "moon", "arch": "月", "g": "满", "name": "月光柱", "rar": 1, "desc": "月运叠满后打出暴击时，月光从天上照下来，贯穿那个敌人所在的整列（1.5 秒冷却）"},
	"mn_epic": {"fam": "moon", "arch": "月", "g": "都", "name": "月都的科学", "rar": 2, "desc": "月系的 5 倍暴击变为 8 倍；月运上限 +3"},
	"slow_shield": {"g": "明", "name": "不动明王", "rar": 1, "arch": "低速", "desc": "保持专注 2 秒后获得一层护盾，可挡一次被弹（12 秒冷却）"},
	"sniper": {"g": "狙", "name": "一击必杀", "rar": 2, "arch": "低速", "desc": "所有符札射速减半，伤害 ×2.4；符卡的伤害也 ×2.4"},
	"n_coin": {"g": "财", "name": "破财消灾", "rar": 1, "desc": "被弹时花 50 钱抵消这次伤害（每场战斗一次）"},
	"n_point": {"g": "点", "name": "灵点飞弹", "rar": 1, "arch": "符卡", "desc": "每吸收 2 个灵点，射出一颗追踪弹"},
	"n_push": {"g": "前", "name": "寸步不让", "rar": 0, "desc": "离屏幕上方越近，伤害越高（最多 +40%）"},
	"n_clean": {"g": "云", "name": "行云流水", "rar": 0, "desc": "每 10 秒没被弹，伤害 +6%（最多 +36%）；被弹后重新算"},
	"n_beat": {"g": "拍", "name": "付丧神的节拍", "rar": 1, "arch": "爆发", "desc": "每 8 秒打一次拍子，接下来 2 秒攻符的射速翻倍"},
	"n_chain": {"g": "佳", "name": "渐入佳境", "rar": 1, "arch": "符卡", "desc": "每放一次符卡，这场战斗里之后的符卡伤害 +30%（最多 +120%）"},
	"thorn": {"g": "棘", "name": "荆棘护符", "rar": 0, "desc": "被弹时对全屏敌人造成 100 伤害"},
}

const ENEMIES := {
	"fairy": {"tex": "c_fairy", "anim": true, "hp": 38.0, "r": 7.0, "coins": 1, "atk": "aim1", "cd": 1.6},
	"fairy_red": {"tex": "c_fairy_red", "anim": true, "hp": 55.0, "r": 7.0, "coins": 2, "atk": "fan3", "cd": 1.95},
	"bigfairy": {"tex": "c_bigfairy", "anim": true, "hp": 260.0, "r": 9.0, "coins": 5, "atk": "ring", "cd": 2.1},
	"kedama": {"tex": "kedama", "anim": true, "hp": 20.0, "r": 6.0, "coins": 1, "atk": "", "cd": 9.0},
	# 第二章
	"maid": {"tex": "c_maid", "anim": true, "hp": 40.0, "r": 7.0, "coins": 1, "atk": "burst3", "cd": 1.8},
	"book": {"tex": "book", "hp": 60.0, "r": 7.0, "coins": 2, "atk": "ring8", "cd": 2.0},
	"bigbook": {"tex": "book", "hp": 280.0, "r": 8.0, "coins": 5, "atk": "spiral", "cd": 0.45},
	"bat": {"tex": "bat", "anim": true, "hp": 20.0, "r": 6.0, "coins": 1, "atk": "aim1", "cd": 1.4},
	# 第三章
	"rabbit": {"tex": "c_rabbit", "hp": 42.0, "r": 7.0, "coins": 1, "atk": "fan5", "cd": 2.0},
	"bamboo": {"tex": "c_bamboo", "anim": true, "hp": 58.0, "r": 7.0, "coins": 2, "atk": "cross", "cd": 1.5},
	"bigghost": {"tex": "ghost_big", "hp": 300.0, "r": 10.0, "coins": 5, "atk": "ringaim", "cd": 2.2},
	"ghost": {"tex": "ghost", "hp": 22.0, "r": 6.0, "coins": 1, "atk": "slowbig", "cd": 1.6},
	# 各地点的专属小怪（角色路线用）
	"shroom": {"tex": "mob_shroom", "hp": 50.0, "r": 7.0, "coins": 2, "atk": "spore", "cd": 2.2},
	"bigshroom": {"tex": "mob_bigshroom", "hp": 260.0, "r": 10.0, "coins": 5, "atk": "sporering", "cd": 2.3},
	"rose": {"tex": "mob_rose", "hp": 58.0, "r": 7.0, "coins": 2, "atk": "petal", "cd": 1.9},
	"plush": {"tex": "mob_plush", "hp": 42.0, "r": 7.0, "coins": 1, "atk": "cotton", "cd": 1.9},
	"bigplush": {"tex": "mob_bigplush", "hp": 290.0, "r": 10.0, "coins": 5, "atk": "rainbow", "cd": 1.5},
	"lantern": {"tex": "mob_lantern", "hp": 38.0, "r": 7.0, "coins": 1, "atk": "ember", "cd": 1.7},
	"biglantern": {"tex": "mob_biglantern", "hp": 260.0, "r": 10.0, "coins": 5, "atk": "emberring", "cd": 2.1},
	"flutter": {"tex": "mob_flutter", "hp": 58.0, "r": 7.0, "coins": 2, "atk": "flutter", "cd": 1.8},
	"wisp": {"tex": "mob_wisp", "hp": 24.0, "r": 6.0, "coins": 1, "atk": "wisp", "cd": 1.7},
	"skull": {"tex": "mob_skull", "hp": 52.0, "r": 7.0, "coins": 2, "atk": "bone", "cd": 2.0},
	"jizo": {"tex": "mob_jizo", "hp": 280.0, "r": 10.0, "coins": 5, "atk": "stone", "cd": 2.2},
	"frog": {"tex": "mob_frog", "hp": 42.0, "r": 7.0, "coins": 1, "atk": "hop", "cd": 2.2},
	"bigfrog": {"tex": "mob_bigfrog", "hp": 290.0, "r": 10.0, "coins": 5, "atk": "ripple", "cd": 2.2},
	"crow": {"tex": "mob_crow", "hp": 24.0, "r": 6.0, "coins": 1, "atk": "feather", "cd": 1.8},
	"shoot": {"tex": "mob_shoot", "hp": 56.0, "r": 7.0, "coins": 2, "atk": "sprout", "cd": 1.7},
	"mochi": {"tex": "mob_mochi", "hp": 44.0, "r": 7.0, "coins": 1, "atk": "mochi", "cd": 1.9},
	"bigmochi": {"tex": "mob_bigmochi", "hp": 300.0, "r": 10.0, "coins": 5, "atk": "veil", "cd": 2.1},
	"firefly": {"tex": "mob_firefly", "hp": 22.0, "r": 6.0, "coins": 1, "atk": "glow", "cd": 1.3},
	"sign": {"tex": "mob_sign", "hp": 46.0, "r": 7.0, "coins": 1, "atk": "detour", "cd": 1.9},
	"lamp": {"tex": "mob_lamp", "hp": 60.0, "r": 7.0, "coins": 2, "atk": "lamp", "cd": 2.4},
	"bigclock": {"tex": "mob_clock", "hp": 320.0, "r": 11.0, "coins": 6, "atk": "clock", "cd": 0.9},
	"gapfly": {"tex": "mob_gapfly", "hp": 26.0, "r": 6.0, "coins": 1, "atk": "flutter", "cd": 1.9},
	# 月都的三组小怪
	"mrabbit": {"tex": "c_mrabbit", "hp": 56.0, "r": 7.0, "coins": 2, "atk": "volley", "cd": 1.9},
	"lunapeach": {"tex": "mob_lunapeach", "hp": 44.0, "r": 7.0, "coins": 1, "atk": "peachpit", "cd": 2.0},
	"rover": {"tex": "mob_rover", "hp": 300.0, "r": 10.0, "coins": 5, "atk": "tracks", "cd": 2.1},
	"moonstone": {"tex": "mob_moonstone", "hp": 26.0, "r": 6.0, "coins": 1, "atk": "facet", "cd": 1.8},
	"dsheep": {"tex": "mob_dsheep", "hp": 46.0, "r": 7.0, "coins": 1, "atk": "fleece", "cd": 2.0},
	"pillow": {"tex": "mob_pillow", "hp": 54.0, "r": 7.0, "coins": 2, "atk": "down", "cd": 2.0},
	"baku": {"tex": "mob_baku", "hp": 300.0, "r": 10.0, "coins": 5, "atk": "dreamball", "cd": 2.2},
	"alarm": {"tex": "mob_alarm", "hp": 24.0, "r": 6.0, "coins": 1, "atk": "ringing", "cd": 1.9},
	"moonflag": {"tex": "mob_moonflag", "hp": 48.0, "r": 7.0, "coins": 1, "atk": "stripes", "cd": 2.1},
	"probe": {"tex": "mob_probe", "hp": 54.0, "r": 7.0, "coins": 2, "atk": "scan", "cd": 2.1},
	"mooncannon": {"tex": "mob_mooncannon", "hp": 310.0, "r": 10.0, "coins": 5, "atk": "cannon", "cd": 2.3},
	"robe": {"tex": "mob_robe", "hp": 24.0, "r": 6.0, "coins": 1, "atk": "drape", "cd": 1.8},
	# 命莲寺的三组小怪
	# 后户之国（终章的另一条路）
	"foldfan": {"tex": "mob_foldfan", "hp": 46.0, "r": 7.0, "coins": 1, "atk": "fanwave", "cd": 2.1},
	"dancer": {"tex": "mob_dancer", "hp": 60.0, "r": 7.0, "coins": 2, "atk": "twirl", "cd": 2.2},
	"nohmask": {"tex": "mob_nohmask", "hp": 320.0, "r": 11.0, "coins": 6, "atk": "masks", "cd": 2.0},
	"bambooshoot": {"tex": "mob_bambooshoot", "hp": 30.0, "r": 6.0, "coins": 1, "atk": "sprout", "cd": 1.9},
	"caterpillar": {"tex": "mob_caterpillar", "hp": 46.0, "r": 7.0, "coins": 1, "atk": "crawl", "cd": 2.0},
	"acorn": {"tex": "mob_acorn", "hp": 30.0, "r": 6.0, "coins": 1, "atk": "nut", "cd": 1.9},
	"chrysalis": {"tex": "mob_chrysalis", "hp": 320.0, "r": 11.0, "coins": 6, "atk": "hatch", "cd": 2.2},
	"scarecrow": {"tex": "mob_scarecrow", "hp": 60.0, "r": 7.0, "coins": 2, "atk": "shoo", "cd": 2.2},
	"cleaver": {"tex": "mob_cleaver", "hp": 46.0, "r": 7.0, "coins": 1, "atk": "chop", "cd": 2.1},
	"crystal": {"tex": "mob_crystal", "hp": 46.0, "r": 7.0, "coins": 1, "atk": "flake", "cd": 2.1},
	"komainu": {"tex": "mob_komainu", "hp": 320.0, "r": 11.0, "coins": 6, "atk": "roar", "cd": 2.1},
	"starlamp": {"tex": "mob_starlamp", "hp": 34.0, "r": 6.0, "coins": 1, "atk": "dipper", "cd": 2.0},
	"mokugyo": {"tex": "mob_mokugyo", "hp": 42.0, "r": 7.0, "coins": 1, "atk": "knock", "cd": 2.0},
	"lotuslamp": {"tex": "mob_lotuslamp", "hp": 54.0, "r": 7.0, "coins": 2, "atk": "lotus", "cd": 1.9},
	"bigbell": {"tex": "mob_bigbell", "hp": 265.0, "r": 10.0, "coins": 5, "atk": "toll", "cd": 2.2},
	"beads": {"tex": "mob_beads", "hp": 22.0, "r": 6.0, "coins": 1, "atk": "rosary", "cd": 1.8},
	"ladle": {"tex": "mob_ladle", "hp": 42.0, "r": 7.0, "coins": 1, "atk": "scoop", "cd": 2.0},
	"minianchor": {"tex": "mob_minianchor", "hp": 56.0, "r": 7.0, "coins": 2, "atk": "anchorlet", "cd": 1.9},
	"takaraship": {"tex": "mob_takaraship", "hp": 265.0, "r": 10.0, "coins": 5, "atk": "cargo", "cd": 2.2},
	"jellyfish": {"tex": "mob_jellyfish", "hp": 22.0, "r": 6.0, "coins": 1, "atk": "jelly", "cd": 1.9},
	"ufo": {"tex": "mob_ufo", "hp": 42.0, "r": 7.0, "coins": 1, "atk": "saucer", "cd": 2.0},
	"minipagoda": {"tex": "mob_minipagoda", "hp": 54.0, "r": 7.0, "coins": 2, "atk": "pagodaray", "cd": 2.2},
	"nyudo": {"tex": "mob_nyudo", "hp": 265.0, "r": 10.0, "coins": 5, "atk": "punch", "cd": 2.2},
	"mouse": {"tex": "mob_mouse", "hp": 22.0, "r": 6.0, "coins": 1, "atk": "nibble", "cd": 1.8},
	# 旧地狱的三组小怪
	"onimask": {"tex": "mob_onimask", "hp": 46.0, "r": 7.0, "coins": 1, "atk": "glare", "cd": 2.0},
	"tokkuri": {"tex": "mob_tokkuri", "hp": 54.0, "r": 7.0, "coins": 2, "atk": "pour", "cd": 1.9},
	"sakebarrel": {"tex": "mob_sakebarrel", "hp": 290.0, "r": 10.0, "coins": 5, "atk": "barrel", "cd": 2.2},
	"dice": {"tex": "mob_dice", "hp": 24.0, "r": 6.0, "coins": 1, "atk": "dice", "cd": 1.7},
	"coal": {"tex": "mob_coal", "hp": 44.0, "r": 7.0, "coins": 1, "atk": "cinder", "cd": 2.0},
	"geyser": {"tex": "mob_geyser", "hp": 56.0, "r": 7.0, "coins": 2, "atk": "geyser", "cd": 2.0},
	"boiler": {"tex": "mob_boiler", "hp": 300.0, "r": 10.0, "coins": 5, "atk": "boiler", "cd": 2.2},
	"hellcrow": {"tex": "mob_hellcrow", "hp": 24.0, "r": 6.0, "coins": 1, "atk": "dive", "cd": 1.7},
	"stainglass": {"tex": "mob_stainglass", "hp": 46.0, "r": 7.0, "coins": 1, "atk": "glass", "cd": 2.0},
	"zfairy": {"tex": "mob_zfairy", "hp": 52.0, "r": 7.0, "coins": 2, "atk": "zombie", "cd": 2.0},
	"catcart": {"tex": "mob_catcart", "hp": 290.0, "r": 10.0, "coins": 5, "atk": "wheel", "cd": 2.2},
	"heartrose": {"tex": "mob_heartrose", "hp": 24.0, "r": 6.0, "coins": 1, "atk": "thorn", "cd": 1.9},
	# 第三章和终章的第三组小怪：永远亭的药房、后户之国
	"pill": {"tex": "mob_pill", "hp": 44.0, "r": 7.0, "coins": 1, "atk": "capsule", "cd": 2.0},
	"syringe": {"tex": "mob_syringe", "hp": 56.0, "r": 7.0, "coins": 2, "atk": "inject", "cd": 2.0},
	"mortar": {"tex": "mob_mortar", "hp": 300.0, "r": 10.0, "coins": 5, "atk": "pound", "cd": 2.1},
	"moonfly": {"tex": "mob_moonfly", "hp": 22.0, "r": 6.0, "coins": 1, "atk": "crescent", "cd": 1.8},
	"door": {"tex": "mob_door", "hp": 46.0, "r": 7.0, "coins": 1, "atk": "peek", "cd": 2.1},
	"tsuzumi": {"tex": "mob_tsuzumi", "hp": 60.0, "r": 7.0, "coins": 2, "atk": "beat", "cd": 2.2},
	"bigdoor": {"tex": "mob_bigdoor", "hp": 320.0, "r": 11.0, "coins": 6, "atk": "backdoor", "cd": 2.0},
	"myoga": {"tex": "mob_myoga", "hp": 26.0, "r": 6.0, "coins": 1, "atk": "encore", "cd": 1.9},
	# 第一、二章的第二组小怪
	"drop": {"tex": "mob_drop", "hp": 42.0, "r": 7.0, "coins": 1, "atk": "drip", "cd": 1.8},
	"icicle": {"tex": "mob_icicle", "hp": 56.0, "r": 7.0, "coins": 2, "atk": "icicle", "cd": 1.9},
	"snowman": {"tex": "mob_snowman", "hp": 265.0, "r": 10.0, "coins": 5, "atk": "snow", "cd": 2.1},
	"dragonfly": {"tex": "mob_dragonfly", "hp": 22.0, "r": 6.0, "coins": 1, "atk": "aim1", "cd": 1.5},
	"teacup": {"tex": "mob_teacup", "hp": 42.0, "r": 7.0, "coins": 1, "atk": "steam", "cd": 2.0},
	"candle": {"tex": "mob_candle", "hp": 58.0, "r": 7.0, "coins": 2, "atk": "candle", "cd": 1.8},
	"armor": {"tex": "mob_armor", "hp": 290.0, "r": 10.0, "coins": 5, "atk": "rampart", "cd": 2.1},
	"tcard": {"tex": "mob_tcard", "hp": 22.0, "r": 6.0, "coins": 1, "atk": "cards", "cd": 1.7},
	"potion": {"tex": "mob_potion", "hp": 42.0, "r": 7.0, "coins": 1, "atk": "splash", "cd": 2.0},
	"beetle": {"tex": "mob_beetle", "hp": 56.0, "r": 7.0, "coins": 2, "atk": "horn", "cd": 1.8},
	"owl": {"tex": "mob_owl", "hp": 265.0, "r": 10.0, "coins": 5, "atk": "hoot", "cd": 2.2},
	"moth": {"tex": "mob_moth", "hp": 22.0, "r": 6.0, "coins": 1, "atk": "dust", "cd": 1.3},
	"wcan": {"tex": "mob_wcan", "hp": 42.0, "r": 7.0, "coins": 1, "atk": "sprinkle", "cd": 2.0},
	"tulip": {"tex": "mob_tulip", "hp": 56.0, "r": 7.0, "coins": 2, "atk": "bloom", "cd": 2.0},
	"hedge": {"tex": "mob_hedge", "hp": 270.0, "r": 10.0, "coins": 5, "atk": "leafring", "cd": 2.1},
	"bee": {"tex": "mob_bee", "hp": 20.0, "r": 6.0, "coins": 1, "atk": "sting", "cd": 1.8},
	"block": {"tex": "mob_block", "hp": 44.0, "r": 7.0, "coins": 1, "atk": "square", "cd": 2.1},
	"key": {"tex": "mob_key", "hp": 56.0, "r": 7.0, "coins": 2, "atk": "chain", "cd": 1.8},
	"jackbox": {"tex": "mob_jackbox", "hp": 290.0, "r": 10.0, "coins": 5, "atk": "surprise", "cd": 2.1},
	"daruma": {"tex": "mob_daruma", "hp": 44.0, "r": 7.0, "coins": 1, "atk": "bounce", "cd": 1.7},
	"dango": {"tex": "mob_dango", "hp": 54.0, "r": 7.0, "coins": 2, "atk": "skewer", "cd": 1.8},
	"tanuki": {"tex": "mob_tanuki", "hp": 265.0, "r": 10.0, "coins": 5, "atk": "leaves", "cd": 2.2},
	"sparrow": {"tex": "mob_sparrow", "hp": 22.0, "r": 6.0, "coins": 1, "atk": "feather", "cd": 1.6},
	"sensu": {"tex": "mob_sensu", "hp": 42.0, "r": 7.0, "coins": 1, "atk": "foldfan", "cd": 2.0},
	"ghostsword": {"tex": "mob_ghostsword", "hp": 58.0, "r": 7.0, "coins": 2, "atk": "cut", "cd": 1.9},
	"toro": {"tex": "mob_toro", "hp": 295.0, "r": 10.0, "coins": 5, "atk": "cherry", "cd": 2.2},
	"sakura": {"tex": "mob_sakura", "hp": 22.0, "r": 6.0, "coins": 1, "atk": "glow", "cd": 1.3},
	"sotoba": {"tex": "mob_sotoba", "hp": 42.0, "r": 7.0, "coins": 1, "atk": "plank", "cd": 2.0},
	"higan": {"tex": "mob_higan", "hp": 56.0, "r": 7.0, "coins": 2, "atk": "lily", "cd": 2.0},
	"tomb": {"tex": "mob_tomb", "hp": 280.0, "r": 10.0, "coins": 5, "atk": "grave", "cd": 2.3},
	"wsnake": {"tex": "mob_wsnake", "hp": 44.0, "r": 7.0, "coins": 1, "atk": "slither", "cd": 2.3},
	"gohei": {"tex": "mob_gohei", "hp": 56.0, "r": 7.0, "coins": 2, "atk": "shide", "cd": 1.8},
	"cog": {"tex": "mob_cog", "hp": 290.0, "r": 10.0, "coins": 5, "atk": "cog", "cd": 0.75},
	"momiji": {"tex": "mob_momiji", "hp": 22.0, "r": 6.0, "coins": 1, "atk": "glow", "cd": 1.3},
	# 第一、二章的第三组小怪
	"foam": {"tex": "mob_foam", "hp": 42.0, "r": 7.0, "coins": 1, "atk": "float", "cd": 2.0},
	"carp": {"tex": "mob_carp", "hp": 56.0, "r": 7.0, "coins": 2, "atk": "tailflip", "cd": 1.9},
	"turtle": {"tex": "mob_turtle", "hp": 265.0, "r": 10.0, "coins": 5, "atk": "shell", "cd": 2.2},
	"skater": {"tex": "mob_skater", "hp": 22.0, "r": 6.0, "coins": 1, "atk": "skate", "cd": 1.8},
	"fork": {"tex": "mob_fork", "hp": 44.0, "r": 7.0, "coins": 1, "atk": "prong", "cd": 2.0},
	"vase": {"tex": "mob_vase", "hp": 58.0, "r": 7.0, "coins": 2, "atk": "shards", "cd": 1.9},
	"chandelier": {"tex": "mob_chandelier", "hp": 290.0, "r": 10.0, "coins": 5, "atk": "crystal", "cd": 2.2},
	"quill": {"tex": "mob_quill", "hp": 22.0, "r": 6.0, "coins": 1, "atk": "ink", "cd": 1.8},
	"fallstar": {"tex": "mob_fallstar", "hp": 42.0, "r": 7.0, "coins": 1, "atk": "twinkle", "cd": 2.1},
	"webber": {"tex": "mob_webber", "hp": 56.0, "r": 7.0, "coins": 2, "atk": "web", "cd": 1.9},
	"stump": {"tex": "mob_stump", "hp": 265.0, "r": 10.0, "coins": 5, "atk": "acorn", "cd": 2.2},
	"broom": {"tex": "mob_broom", "hp": 22.0, "r": 6.0, "coins": 1, "atk": "trail", "cd": 1.8},
	"inkpot": {"tex": "mob_inkpot", "hp": 44.0, "r": 7.0, "coins": 1, "atk": "blot", "cd": 2.0},
	"scroll": {"tex": "mob_scroll", "hp": 58.0, "r": 7.0, "coins": 2, "atk": "unroll", "cd": 1.9},
	"globe": {"tex": "mob_globe", "hp": 290.0, "r": 10.0, "coins": 5, "atk": "orrery", "cd": 2.2},
	"bookmark": {"tex": "mob_bookmark", "hp": 22.0, "r": 6.0, "coins": 1, "atk": "page", "cd": 1.8},
	"snail": {"tex": "mob_snail", "hp": 42.0, "r": 7.0, "coins": 1, "atk": "coil", "cd": 2.0},
	"ladybug": {"tex": "mob_ladybug", "hp": 56.0, "r": 7.0, "coins": 2, "atk": "spots", "cd": 1.9},
	"gargoyle": {"tex": "mob_gargoyle", "hp": 265.0, "r": 10.0, "coins": 5, "atk": "wings", "cd": 2.2},
	"rosefly": {"tex": "mob_rosefly", "hp": 22.0, "r": 6.0, "coins": 1, "atk": "swap", "cd": 1.8},
	"tinman": {"tex": "mob_tinman", "hp": 44.0, "r": 7.0, "coins": 1, "atk": "march", "cd": 2.0},
	"crayon": {"tex": "mob_crayon", "hp": 58.0, "r": 7.0, "coins": 2, "atk": "scribble", "cd": 1.9},
	"rockhorse": {"tex": "mob_rockhorse", "hp": 290.0, "r": 10.0, "coins": 5, "atk": "rock", "cd": 2.2},
	"ball": {"tex": "mob_ball", "hp": 22.0, "r": 6.0, "coins": 1, "atk": "dribble", "cd": 1.8},
	"kite": {"tex": "mob_kite", "hp": 42.0, "r": 7.0, "coins": 1, "atk": "kitetail", "cd": 2.0},
	"hanabi": {"tex": "mob_hanabi", "hp": 56.0, "r": 7.0, "coins": 2, "atk": "firework", "cd": 1.9},
	"yatai": {"tex": "mob_yatai", "hp": 265.0, "r": 10.0, "coins": 5, "atk": "noren", "cd": 2.2},
	"geta": {"tex": "mob_geta", "hp": 22.0, "r": 6.0, "coins": 1, "atk": "clack", "cd": 1.8},
	"ricebowl": {"tex": "mob_ricebowl", "hp": 44.0, "r": 7.0, "coins": 1, "atk": "grains", "cd": 1.9},
	"chime": {"tex": "mob_chime", "hp": 58.0, "r": 7.0, "coins": 2, "atk": "chime", "cd": 1.9},
	"zenrock": {"tex": "mob_zenrock", "hp": 290.0, "r": 10.0, "coins": 5, "atk": "zen", "cd": 2.2},
	"crane": {"tex": "mob_crane", "hp": 22.0, "r": 6.0, "coins": 1, "atk": "crane", "cd": 1.8},
	"incense": {"tex": "mob_incense", "hp": 42.0, "r": 7.0, "coins": 1, "atk": "smoke", "cd": 2.0},
	"grabhand": {"tex": "mob_grabhand", "hp": 56.0, "r": 7.0, "coins": 2, "atk": "grab", "cd": 1.9},
	"bigskull": {"tex": "mob_bigskull", "hp": 265.0, "r": 10.0, "coins": 5, "atk": "teeth", "cd": 2.2},
	"pinwheel": {"tex": "mob_pinwheel", "hp": 22.0, "r": 6.0, "coins": 1, "atk": "spinner", "cd": 1.8},
	"suzu": {"tex": "mob_suzu", "hp": 44.0, "r": 7.0, "coins": 1, "atk": "jingle", "cd": 2.0},
	"ema": {"tex": "mob_ema", "hp": 58.0, "r": 7.0, "coins": 2, "atk": "wish", "cd": 1.9},
	"torii": {"tex": "mob_torii", "hp": 290.0, "r": 10.0, "coins": 5, "atk": "gate", "cd": 2.2},
	"uchiwa": {"tex": "mob_uchiwa", "hp": 22.0, "r": 6.0, "coins": 1, "atk": "gust", "cd": 1.8},
	# 机制小怪（tex 写 "@0/@1/@2" 表示借用本章第几种杂鱼的外观）
	"a_doll": {"tex": "doll", "hp": 70.0, "r": 5.0, "coins": 1, "atk": "fan3", "cd": 1.9},
	"a_head": {"tex": "c_sekihead", "hp": 90.0, "r": 7.0, "coins": 1, "atk": "aim1", "cd": 1.7},
	"a_mirror": {"tex": "c_reimu", "hp": 170.0, "r": 7.0, "coins": 2, "atk": "", "cd": 9.0, "tint": Color(0.6, 0.75, 1.0)},
	"a_flan": {"tex": "c_flandre", "hp": 170.0, "r": 7.0, "coins": 2, "atk": "", "cd": 9.0},
	"familiar": {"tex": "familiar", "hp": 26.0, "r": 5.0, "coins": 1, "atk": "aim1", "cd": 2.4},
	"m_shield": {"tex": "@2", "hp": 150.0, "r": 9.0, "coins": 6, "atk": "ring", "cd": 2.0, "mech": "shield", "name": "使魔护盾"},
	"m_split": {"tex": "kedama", "anim": true, "hp": 80.0, "r": 9.0, "coins": 1, "atk": "", "cd": 9.0, "mech": "split", "scale": 1.8, "tint": Color(1.0, 0.85, 1.0)},
	"m_bomber": {"tex": "kedama", "anim": true, "hp": 26.0, "r": 6.0, "coins": 1, "atk": "", "cd": 9.0, "mech": "bomber", "tint": Color(1.0, 0.55, 0.55)},
	"m_mine": {"tex": "@1", "hp": 64.0, "r": 7.0, "coins": 2, "atk": "mine", "cd": 1.5, "mech": "mine", "tint": Color(0.85, 0.7, 1.0)},
	"m_sniper": {"tex": "@0", "hp": 50.0, "r": 7.0, "coins": 2, "atk": "snipe", "cd": 3.0, "mech": "sniper", "tint": Color(1.0, 0.7, 0.7)},
	"m_guard": {"tex": "@2", "hp": 190.0, "r": 9.0, "coins": 5, "atk": "ring8", "cd": 2.6, "mech": "guard", "tint": Color(1.0, 0.9, 0.55)},
	"m_runner": {"tex": "@0", "hp": 70.0, "r": 7.0, "coins": 10, "atk": "", "cd": 9.0, "mech": "runner", "tint": Color(1.0, 0.95, 0.5)},
	"m_gap": {"tex": "@0", "hp": 80.0, "r": 7.0, "coins": 3, "atk": "fan3", "cd": 1.3, "mech": "gap", "tint": Color(0.85, 0.6, 1.0)},   # 终章：钻进隙间，从屏幕下方冲出来
	"m_mirror": {"tex": "@0", "hp": 60.0, "r": 7.0, "coins": 2, "atk": "fan3", "cd": 1.3, "mech": "mirror", "tint": Color(0.6, 0.95, 1.0)},
	# 第四章
	"eye": {"tex": "eye", "hp": 44.0, "r": 7.0, "coins": 1, "atk": "burst3", "cd": 1.6},
	"shiki": {"tex": "shiki", "hp": 60.0, "r": 6.0, "coins": 2, "atk": "cross", "cd": 1.2},
	"bigeye": {"tex": "eye_big", "hp": 320.0, "r": 10.0, "coins": 6, "atk": "ringaim", "cd": 1.9},
}

## "ease"：出弹快慢（写在 Boss 上或某一张符卡上，两个相乘）。小于 1 变慢，大于 1 变密。数值按「真人版」机器人的被弹率定的（tools/bench.py --human）
## phases 里带 "lw": n 的是「Last Word」：异变等级 n 以上才会接在最后放出来。
## phases 里带 "alt": n 的是候补符卡：每局有一半机会换掉第 n 张（见 enemies.pick_phases）
const BOSSES := {
	"alice": {"name": "爱丽丝", "tex": "c_alice", "r": 9.0, "coins": 90, "ease": 0.85, "phases": [
		{"name": "咒符「上海人偶」", "hp": 1650.0, "pat": "alice1"},
		{"name": "战符「小小军势」", "hp": 1800.0, "pat": "alice2", "ease": 0.84},
		{"name": "诅咒「魔彩光的上海人偶」", "hp": 1900.0, "pat": "alice3"},
		{"name": "苍符「博爱的法兰西人偶」", "hp": 1800.0, "pat": "alice4", "ease": 0.88, "alt": 1},
		{"name": "回符「轮回的西藏人偶」", "hp": 1900.0, "pat": "alice5", "ease": 0.9, "alt": 2},
		{"name": "「猎奇剧团里的怪人」", "hp": 750.0, "pat": "lwali", "ease": 1.3, "lw": 9}]},
	"patchouli_b": {"name": "帕秋莉", "tex": "c_patchouli", "r": 9.0, "coins": 100, "phases": [
		{"name": "火符「火神之光」", "hp": 1850.0, "pat": "patb1", "ease": 0.85},
		{"name": "火水符「燃素之雨」", "hp": 1750.0, "pat": "pat1", "ease": 0.76},
		{"name": "日符「皇家烈焰」", "hp": 1600.0, "pat": "patb3", "ease": 1.2},
		{"name": "火水木金土符「贤者之石」", "hp": 1750.0, "pat": "patb4", "alt": 1},
		{"name": "水木符「水精灵」", "hp": 1600.0, "pat": "patb5", "alt": 2},
		{"name": "日月符「皇家钻戒」", "hp": 1200.0, "pat": "lwpat", "lw": 6}]},
	"sakuya_e": {"name": "十六夜咲夜", "tex": "c_sakuya", "r": 9.0, "coins": 50, "phases": [
		{"name": "", "hp": 600.0, "pat": "saku0"},
		{"name": "幻象「月神之钟」", "hp": 1020.0, "pat": "saku1", "ease": 0.73},
		{"name": "奇术「误导」", "hp": 1020.0, "pat": "saku4", "alt": 1},
		{"name": "幻在「钟表的残骸」", "hp": 1020.0, "pat": "saku5", "alt": 1}]},
	"sakuya_r": {"name": "十六夜咲夜", "tex": "c_sakuya", "ach": "sakuya", "r": 9.0, "coins": 90, "ease": 0.61, "phases": [
		{"name": "奇术「误导」", "hp": 1400.0, "pat": "saku4"},
		{"name": "幻世「The World」", "hp": 1500.0, "pat": "saku2"},
		{"name": "幻符「杀人玩偶」", "hp": 1600.0, "pat": "saku3", "ease": 0.77},
		{"name": "幻象「月神之钟」", "hp": 1400.0, "pat": "saku1", "ease": 0.73, "alt": 0},
		{"name": "时符「完美空间」", "hp": 1500.0, "pat": "saku6", "alt": 1},
		{"name": "「收缩的世界」", "hp": 750.0, "pat": "lwsak", "ease": 1.2, "lw": 9}]},
	"koakuma": {"name": "小恶魔", "tex": "c_koakuma", "r": 9.0, "coins": 50, "phases": [
		{"name": "", "hp": 480.0, "pat": "koa0"},
		{"name": "书架「整理不完的藏书」", "hp": 820.0, "pat": "koa1", "ease": 0.95},
		{"name": "魔符「恶作剧的代价」", "hp": 820.0, "pat": "koa2", "ease": 1.02, "alt": 1},
		{"name": "催书「逾期未还的书」", "hp": 820.0, "pat": "koa3", "alt": 1}]},
	"remilia": {"name": "蕾米莉亚", "tex": "c_remilia", "r": 9.0, "coins": 110, "phases": [
		{"name": "天罚「大卫之星」", "hp": 1400.0, "pat": "rem1"},
		{"name": "红符「绯红射击」", "hp": 1500.0, "pat": "rem2"},
		{"name": "「红色的幻想乡」", "hp": 1600.0, "pat": "rem3"},
		{"name": "神枪「冈格尼尔之枪」", "hp": 1500.0, "pat": "rem4", "alt": 1},
		{"name": "冥符「红色冥界」", "hp": 1600.0, "pat": "rem5", "alt": 2},
		{"name": "红魔「绯红恶魔」", "hp": 1200.0, "pat": "lwrem", "lw": 6}]},
	"flandre": {"name": "芙兰朵露", "tex": "c_flandre", "r": 9.0, "coins": 110, "phases": [
		{"name": "禁忌「莱瓦汀」", "hp": 1400.0, "pat": "fla1"},
		{"name": "禁忌「四重存在」", "hp": 1500.0, "pat": "fla2"},
		{"name": "QED「495年的波纹」", "hp": 1600.0, "pat": "fla3"},
		{"name": "禁弹「星弧破碎」", "hp": 1500.0, "pat": "fla4", "ease": 0.74, "alt": 1},
		{"name": "禁忌「恋之迷宫」", "hp": 1600.0, "pat": "fla5", "alt": 2},
		{"name": "秘弹「之后就一个人都没有了吗？」", "hp": 1200.0, "pat": "lwfla", "lw": 6}]},
	"mystia": {"name": "米斯蒂娅", "tex": "c_mystia", "r": 9.0, "coins": 45, "phases": [
		{"name": "", "hp": 480.0, "pat": "mys0", "ease": 0.91},
		{"name": "声符「枭的夜鸣声」", "hp": 800.0, "pat": "mys1", "ease": 0.94},
		{"name": "夜雀「午夜的合唱指挥」", "hp": 800.0, "pat": "mys2", "ease": 0.62, "alt": 1},
		{"name": "毒符「毒蛾的鳞粉」", "hp": 800.0, "pat": "mys3", "alt": 1}]},
	"keine": {"name": "上白泽慧音", "tex": "c_keine", "r": 9.0, "coins": 90, "ease": 0.78, "phases": [
		{"name": "国符「三种神器」", "hp": 1400.0, "pat": "kei1"},
		{"name": "旧史「旧秘境史」", "hp": 1500.0, "pat": "kei2"},
		{"name": "虚史「幻想乡传说」", "hp": 1600.0, "pat": "kei3"},
		{"name": "产灵「最初的金字塔」", "hp": 1500.0, "pat": "kei4", "alt": 1},
		{"name": "未来「高天原」", "hp": 1600.0, "pat": "kei5", "alt": 2},
		{"name": "「日出国之天子」", "hp": 750.0, "pat": "lwkei", "lw": 9}]},
	"chen": {"name": "橙", "tex": "c_chen", "r": 9.0, "coins": 50, "phases": [
		{"name": "", "hp": 480.0, "pat": "chen0"},
		{"name": "式符「飞翔晴明」", "hp": 820.0, "pat": "chen1", "ease": 1.2},
		{"name": "鬼符「青鬼赤鬼」", "hp": 820.0, "pat": "chen2", "alt": 1},
		{"name": "仙符「凤凰展翅」", "hp": 820.0, "pat": "chen3", "alt": 1}]},
	"youmu": {"name": "魂魄妖梦", "tex": "c_youmu", "r": 9.0, "coins": 50, "phases": [
		{"name": "", "hp": 480.0, "pat": "you0", "ease": 0.73},
		{"name": "人符「现世斩」", "hp": 820.0, "pat": "you1"},
		{"name": "剑伎「樱花闪闪」", "hp": 820.0, "pat": "you2", "ease": 0.98, "alt": 1},
		{"name": "狱界剑「二百由旬之一闪」", "hp": 820.0, "pat": "you3", "alt": 1}]},
	"yuyuko": {"ease": 0.95, "name": "西行寺幽幽子", "tex": "c_yuyuko", "r": 9.0, "coins": 110, "phases": [
		{"name": "亡乡「亡我乡」", "hp": 1400.0, "pat": "yyk1"},
		{"name": "蝶符「凤蝶纹的死枪」", "hp": 1500.0, "pat": "yyk2"},
		{"name": "「反魂蝶」", "hp": 1600.0, "pat": "yyk3", "ease": 0.95},
		{"name": "死符「醉人之生、死之梦幻」", "hp": 1500.0, "pat": "yyk4", "alt": 1},
		{"name": "樱符「完全墨染的樱花」", "hp": 1600.0, "pat": "yyk5", "alt": 2},
		{"name": "「西行寺无余涅槃」", "hp": 1200.0, "pat": "lwyyk", "lw": 6}]},
	"kogasa": {"name": "多多良小伞", "tex": "c_kogasa", "r": 9.0, "coins": 45, "phases": [
		{"name": "", "hp": 480.0, "pat": "kog0", "ease": 0.98},
		{"name": "伞符「大颗的泪雨」", "hp": 800.0, "pat": "kog1"},
		{"name": "化符「遗忘之伞的夜行列车」", "hp": 800.0, "pat": "kog2", "ease": 0.8, "alt": 1},
		{"name": "光晕「唐伞惊吓闪光」", "hp": 800.0, "pat": "kog3", "alt": 1}]},
	"komachi": {"name": "小野塚小町", "tex": "c_komachi", "r": 9.0, "coins": 50, "phases": [
		{"name": "", "hp": 480.0, "pat": "kom0"},
		{"name": "死神「彼岸归航」", "hp": 820.0, "pat": "kom1"},
		{"name": "投钱「过夜的钱不留」", "hp": 820.0, "pat": "kom2", "alt": 1},
		{"name": "古雨「黄泉中有旅途之雨」", "hp": 820.0, "pat": "kom3", "alt": 1}]},
	"sumireko": {"name": "宇佐见堇子", "tex": "c_sumireko", "r": 9.0, "coins": 90, "ease": 1.0, "phases": [
		{"name": "枪符「3D打印枪」", "hp": 1400.0, "pat": "smi1", "ease": 0.56},
		{"name": "念力「念动力 电波塔」", "hp": 1500.0, "pat": "smi2", "ease": 0.68},
		{"name": "「幻视吧！异世界的狂气」", "hp": 1600.0, "pat": "smi3", "ease": 0.78},
		{"name": "超能力「念力传送」", "hp": 1500.0, "pat": "smi4", "ease": 0.72, "alt": 1},
		{"name": "念力「精神爆发」", "hp": 1600.0, "pat": "smi5", "alt": 2},
		{"name": "纸符「ESP 卡手里剑」", "hp": 750.0, "pat": "lwsmi", "lw": 9}]},
	"aya": {"name": "射命丸文", "tex": "c_aya", "r": 9.0, "coins": 50, "phases": [
		{"name": "", "hp": 480.0, "pat": "aya0"},
		{"name": "风神「天狗颪」", "hp": 820.0, "pat": "aya1"},
		{"name": "疾风「风神少女」", "hp": 820.0, "pat": "aya2", "ease": 0.85, "alt": 1},
		{"name": "岐符「天之八衢」", "hp": 820.0, "pat": "aya3", "alt": 1}]},
	"nitori": {"ease": 1.15, "name": "河城荷取", "tex": "c_nitori", "r": 9.0, "coins": 50, "phases": [
		{"name": "", "hp": 480.0, "pat": "nit0"},
		{"name": "光学「光学迷彩」", "hp": 820.0, "pat": "nit1"},
		{"name": "洪水「泥泞泛滥」", "hp": 820.0, "pat": "nit2", "alt": 1},
		{"name": "河童「妖怪黄瓜」", "hp": 820.0, "pat": "nit3", "alt": 1}]},
	"wakasagi": {"ease": 0.9, "name": "若鹭姬", "tex": "c_wakasagi", "r": 9.0, "coins": 90, "phases": [
		{"name": "水符「尾鳍拍击」", "hp": 1400.0, "pat": "wak1"},
		{"name": "鳞符「鳞之波」", "hp": 1500.0, "pat": "wak2", "ease": 0.61},
		{"name": "鳞符「逆鳞的惊涛」", "hp": 1600.0, "pat": "wak3", "ease": 0.88},
		{"name": "潮符「湖中的潮汐波」", "hp": 1500.0, "pat": "wak4", "alt": 1},
		{"name": "鱼符「鱼群」", "hp": 1600.0, "pat": "wak5", "alt": 2},
		{"name": "歌符「人鱼之歌」", "hp": 750.0, "pat": "lwwak", "lw": 9}]},
	"narumi": {"ease": 1.2, "name": "矢田寺成美", "tex": "c_narumi", "r": 9.0, "coins": 90, "phases": [
		{"name": "魔符「顷刻菩提」", "hp": 1700.0, "pat": "nar1"},
		{"name": "魔符「弹丸魔像」", "hp": 1850.0, "pat": "nar2"},
		{"name": "地藏「罪业救赎」", "hp": 1950.0, "pat": "nar3", "ease": 1.1},
		{"name": "魔符「活体巨大弹宠物」", "hp": 1850.0, "pat": "nar4", "ease": 1.2, "alt": 1},
		{"name": "地藏「菩萨践踏」", "hp": 1950.0, "pat": "nar5", "alt": 2},
		{"name": "魔符「慈爱的地藏」", "hp": 750.0, "pat": "lwnar", "lw": 9}]},
	"yuuka": {"name": "风见幽香", "tex": "c_yuuka", "r": 9.0, "coins": 90, "ease": 1.02, "phases": [
		{"name": "花符「幻想乡的开花」", "hp": 1700.0, "pat": "yuu1", "ease": 1.02},
		{"name": "幻想「花鸟风月、啸风弄月」", "hp": 1850.0, "pat": "yuu2"},
		{"name": "起源「Master Spark」", "hp": 1950.0, "pat": "yuu3"},
		{"name": "花符「朝着你开的花田」", "hp": 1700.0, "pat": "yuu4", "alt": 0},
		{"name": "花符「数不完的葵花籽」", "hp": 1850.0, "pat": "yuu5", "alt": 1},
		{"name": "花符「四季同开的花田」", "hp": 750.0, "pat": "lwyuu", "lw": 9}]},
	"sekibanki": {"name": "赤蛮奇", "tex": "c_sekibanki", "r": 9.0, "coins": 90, "phases": [
		{"name": "飞符「飞行之头」", "hp": 1400.0, "pat": "sek1", "ease": 1.35},
		{"name": "首符「闭目射击」", "hp": 1500.0, "pat": "sek2", "ease": 0.94},
		{"name": "飞头「倍增之头」", "hp": 1600.0, "pat": "sek3", "ease": 0.88},
		{"name": "飞头「无头骑士之夜」", "hp": 1500.0, "pat": "sek4", "alt": 1},
		{"name": "眼光「地狱之光」", "hp": 1600.0, "pat": "sek5", "alt": 2},
		{"name": "飞头「第七个头」", "hp": 750.0, "pat": "lwsek", "ease": 0.72, "lw": 9}]},
	"yoshika": {"name": "宫古芳香", "tex": "c_yoshika", "r": 9.0, "coins": 90, "ease": 1.1, "phases": [
		{"name": "毒爪「剧毒抹消」", "hp": 1400.0, "pat": "yos1", "ease": 0.78},
		{"name": "回复「借由欲望的恢复」", "hp": 1500.0, "pat": "yos2", "ease": 1.1},
		{"name": "欲灵「贪分欲吞噬者」", "hp": 1600.0, "pat": "yos3", "ease": 1.1},
		{"name": "毒爪「不死杀人鬼」", "hp": 1500.0, "pat": "yos4", "ease": 0.75, "alt": 1},
		{"name": "毒爪「僵尸之爪」", "hp": 1600.0, "pat": "yos5", "alt": 2},
		{"name": "欲符「赚钱欲灵招来」", "hp": 750.0, "pat": "lwyos", "lw": 9}]},
	"eiki": {"name": "四季映姬", "tex": "c_eiki", "r": 9.0, "coins": 110, "phases": [
		{"name": "罪符「彷徨的大罪」", "hp": 1400.0, "pat": "eik1"},
		{"name": "审判「十王审判」", "hp": 1500.0, "pat": "eik2", "ease": 0.8},
		{"name": "审判「最后审判」", "hp": 1600.0, "pat": "eik3"},
		{"name": "审判「净颇梨审判」", "hp": 1500.0, "pat": "eik4", "alt": 1},
		{"name": "谎言「狼之舌」", "hp": 1600.0, "pat": "eik5", "alt": 2},
		{"name": "审判「有罪或无罪」", "hp": 1200.0, "pat": "lweik", "lw": 6}]},
	"satori": {"name": "古明地觉", "tex": "c_satori", "r": 9.0, "coins": 110, "phases": [
		{"name": "想起「恐怖的回忆」", "hp": 1400.0, "pat": "sat1"},
		{"name": "想起「夜雾的幻影杀人鬼」", "hp": 1500.0, "pat": "sat2", "ease": 0.8},
		{"name": "想起「二重黑死蝶」", "hp": 1600.0, "pat": "sat3"},
		{"name": "心花「害怕相机的蔷薇」", "hp": 1500.0, "pat": "sat4", "ease": 0.85, "alt": 1},
		{"name": "想起「波与粒的界线」", "hp": 1600.0, "pat": "sat5", "alt": 2},
		{"name": "脑符「脑指纹」", "hp": 1200.0, "pat": "lwsat", "lw": 6}]},
	"suwako": {"name": "洩矢诹访子", "tex": "c_suwako", "r": 9.0, "coins": 110, "phases": [
		{"name": "开宴「二拜二拍一拜」", "hp": 1400.0, "pat": "suw1", "ease": 0.88},
		{"name": "神具「洩矢的铁轮」", "hp": 1500.0, "pat": "suw2"},
		{"name": "土著神「小小青蛙不输风雨」", "hp": 1600.0, "pat": "suw3", "ease": 0.6},
		{"name": "源符「厌川的翡翠」", "hp": 1500.0, "pat": "suw4", "alt": 1},
		{"name": "土著神「宝永四年的赤蛙」", "hp": 1600.0, "pat": "suw5", "alt": 2},
		{"name": "祟神「赤口大人」", "hp": 1200.0, "pat": "lwsuw", "lw": 6}]},
	"sanae": {"name": "东风谷早苗", "tex": "c_sanae", "r": 9.0, "coins": 110, "phases": [
		{"name": "秘术「灰色奇术」", "hp": 1400.0, "pat": "san1", "ease": 1.07},
		{"name": "奇迹「白昼的客星」", "hp": 1500.0, "pat": "san2"},
		{"name": "准备「召请建御名方神」", "hp": 1600.0, "pat": "san3"},
		{"name": "开海「摩西之奇迹」", "hp": 1500.0, "pat": "san4", "alt": 1, "ease": 0.92},
		{"name": "奇迹「神秘果」", "hp": 1600.0, "pat": "san5", "alt": 2},
		{"name": "大奇迹「八坂之神风」", "hp": 1200.0, "pat": "lwsan", "ease": 0.89, "lw": 6}]},
	"ran": {"name": "八云蓝", "tex": "c_ran", "r": 9.0, "coins": 60, "phases": [
		{"name": "", "hp": 700.0, "pat": "ran0", "ease": 0.75},
		{"name": "式神「十二神将之宴」", "hp": 1200.0, "pat": "ran1", "ease": 0.86},
		{"name": "幻神「饭纲权现降临」", "hp": 1200.0, "pat": "ran2", "ease": 1.24, "alt": 1},
		{"name": "式神「仙狐思念」", "hp": 1200.0, "pat": "ran3", "alt": 1}]},
	"suika": {"name": "伊吹萃香", "tex": "c_suika", "r": 9.0, "coins": 60, "phases": [
		{"name": "", "hp": 700.0, "pat": "sui0", "ease": 1.06},
		{"name": "「百万鬼夜行」", "hp": 1200.0, "pat": "sui1", "ease": 1.06},
		{"name": "萃鬼「天手力男投」", "hp": 1200.0, "pat": "sui2", "ease": 0.54, "alt": 1},
		{"name": "鬼火「超高密度磷祸术」", "hp": 1200.0, "pat": "sui3", "ease": 1.3, "alt": 1}]},
	"yukari": {"name": "八云紫", "tex": "c_yukari", "r": 9.0, "coins": 150, "phases": [
		{"name": "境符「四重结界」", "hp": 1500.0, "pat": "yuk1", "ease": 1.15},
		{"name": "结界「光与暗的网目」", "hp": 1600.0, "pat": "yuk2", "ease": 1.03},
		{"name": "「弹幕结界」", "hp": 1800.0, "pat": "yuk3"},
		{"name": "幻巢「飞光虫之巢」", "hp": 1600.0, "pat": "yuk4", "ease": 0.72, "alt": 1},
		{"name": "罔两「八云紫的神隐」", "hp": 1800.0, "pat": "yuk5", "alt": 2},
		{"name": "「深弹幕结界 -梦幻泡影-」", "hp": 1500.0, "pat": "lwyuk", "lw": 3}]},
	"okina": {"name": "摩多罗隐岐奈", "tex": "c_okina", "r": 9.0, "coins": 150, "phases": [
		{"name": "后符「秘神的后光」", "hp": 1650.0, "pat": "okn1", "ease": 1.22},
		{"name": "秘仪「弹幕的玉茧」", "hp": 1800.0, "pat": "okn2", "ease": 1.22},
		{"name": "「背面的暗黑猿乐」", "hp": 2000.0, "pat": "okn3", "ease": 1.28},
		{"name": "秘仪「七星之剑」", "hp": 1800.0, "pat": "okn4", "alt": 1},
		{"name": "秘仪「后户的狂言」", "hp": 2000.0, "pat": "okn5", "alt": 2},
		{"name": "「Anarchy Bullet Hell」", "hp": 1500.0, "pat": "lwokn", "ease": 1.1, "lw": 3}]},
	"eternity": {"name": "爱塔妮缇拉尔瓦", "tex": "c_eternity", "r": 9.0, "coins": 60, "phases": [
		{"name": "", "hp": 700.0, "pat": "ete0"},
		{"name": "蝶符「凤蝶的鳞粉」", "hp": 1200.0, "pat": "ete1", "ease": 0.82},
		{"name": "蝶符「盛夏振翅」", "hp": 1200.0, "pat": "ete2", "ease": 1.9, "alt": 1},
		{"name": "蝶符「细碎鳞粉」", "hp": 1200.0, "pat": "ete3", "ease": 0.88, "alt": 1}]},
	"nemuno": {"name": "坂田合欢", "tex": "c_nemuno", "r": 9.0, "coins": 60, "phases": [
		{"name": "", "hp": 700.0, "pat": "nem0", "ease": 1.25},
		{"name": "雨符「被囚禁的秋雨」", "hp": 1200.0, "pat": "nem1"},
		{"name": "刃符「山姥的菜刀研磨」", "hp": 1200.0, "pat": "nem2", "alt": 1},
		{"name": "尽符「深山谋杀」", "hp": 1200.0, "pat": "nem3", "alt": 1}]},
	"aunn": {"name": "高丽野阿吽", "tex": "c_aunn", "r": 9.0, "coins": 60, "phases": [
		{"name": "", "hp": 700.0, "pat": "aun0"},
		{"name": "犬符「野犬的散步」", "hp": 1200.0, "pat": "aun1"},
		{"name": "陀螺「狛犬旋转」", "hp": 1200.0, "pat": "aun2", "alt": 1},
		{"name": "狛符「单人式阿吽的呼吸」", "hp": 1200.0, "pat": "aun3", "ease": 1.6, "alt": 1}]},
	"maisatono": {"name": "舞＆里乃", "tex": "c_maisatono", "r": 9.0, "coins": 60, "phases": [
		{"name": "", "hp": 700.0, "pat": "mst0", "ease": 1.25},
		{"name": "竹符「Bamboo Spear Dance」", "hp": 1200.0, "pat": "mst1", "ease": 1.6},
		{"name": "舞符「Behind Festival」", "hp": 1200.0, "pat": "mst2", "ease": 1.65, "alt": 1},
		{"name": "狂舞「天狗怖吓」", "hp": 1200.0, "pat": "mst3", "ease": 1.25, "alt": 1}]},
	"okina_b": {"name": "摩多罗隐岐奈", "tex": "c_okina", "ach": "okina", "r": 9.0, "coins": 150, "phases": [
		{"name": "「里·吹拂樱花」", "hp": 1650.0, "pat": "okb1"},
		{"name": "「里·完美夏冰」", "hp": 1800.0, "pat": "okb2"},
		{"name": "「里·疯狂秋风」", "hp": 2000.0, "pat": "okb3", "ease": 1.35},
		{"name": "「里·极端寒冬」", "hp": 1650.0, "pat": "okb4", "alt": 0},
		{"name": "秘仪「背叛的后方射击」", "hp": 1800.0, "pat": "okb5", "ease": 1.2, "alt": 1},
		{"name": "秘仪「无纽带的艺人」", "hp": 2000.0, "pat": "okb6", "ease": 0.9, "alt": 2},
		{"name": "秘仪「摩多罗苦谛」", "hp": 1500.0, "pat": "lwokb", "ease": 1.2, "lw": 3}]},
	"letty": {"name": "蕾蒂", "tex": "c_letty", "r": 9.0, "coins": 45, "phases": [
		{"name": "", "hp": 480.0, "pat": "let0"},
		{"name": "寒符「延长的冬日」", "hp": 800.0, "pat": "let1", "ease": 1.1},
		{"name": "白符「波状光」", "hp": 800.0, "pat": "let2", "ease": 0.98, "alt": 1},
		{"name": "冬符「花之凋零」", "hp": 800.0, "pat": "let3", "alt": 1}]},
	"wriggle": {"name": "莉格露", "tex": "c_wriggle", "r": 9.0, "coins": 45, "phases": [
		{"name": "", "hp": 480.0, "pat": "wri0"},
		{"name": "灯符「萤火现象」", "hp": 800.0, "pat": "wri1", "ease": 1.2},
		{"name": "蠢符「小虫风暴」", "hp": 800.0, "pat": "wri2", "ease": 0.78, "alt": 1},
		{"name": "蠢符「夜虫龙卷」", "hp": 800.0, "pat": "wri3", "alt": 1}]},
	"hina": {"ease": 1.15, "name": "键山雏", "tex": "c_hina", "r": 9.0, "coins": 50, "phases": [
		{"name": "", "hp": 480.0, "pat": "hin0", "ease": 1.2},
		{"name": "厄符「厄运」", "hp": 820.0, "pat": "hin1", "ease": 1.02},
		{"name": "疵符「破裂的护符」", "hp": 820.0, "pat": "hin2", "ease": 0.9, "alt": 1},
		{"name": "创符「流放人偶」", "hp": 820.0, "pat": "hin3", "alt": 1}]},
	"medicine": {"ease": 1.2, "name": "梅蒂欣", "tex": "c_medicine", "r": 9.0, "coins": 50, "phases": [
		{"name": "", "hp": 480.0, "pat": "med0", "ease": 1.35},
		{"name": "毒符「神经之毒」", "hp": 820.0, "pat": "med1"},
		{"name": "雾符「毒气花园」", "hp": 820.0, "pat": "med2", "ease": 0.90, "alt": 1},
		{"name": "毒符「忧郁之毒」", "hp": 820.0, "pat": "med3", "alt": 1}]},
	"kagerou": {"name": "今泉影狼", "tex": "c_kagerou", "r": 9.0, "coins": 55, "phases": [
		{"name": "", "hp": 480.0, "pat": "kag0"},
		{"name": "牙符「月下的犬齿」", "hp": 820.0, "pat": "kag1", "ease": 1.12},
		{"name": "变身「三角齿」", "hp": 820.0, "pat": "kag2", "ease": 0.62, "alt": 1},
		{"name": "咆哮「满月的远吠」", "hp": 820.0, "pat": "kag3", "alt": 1}]},
	"seiran": {"name": "清兰", "tex": "c_seiran", "r": 9.0, "coins": 55, "phases": [
		{"name": "", "hp": 480.0, "pat": "sei0", "ease": 1.35},
		{"name": "弹符「鹰已击中」", "hp": 820.0, "pat": "sei1"},
		{"name": "铳符「Lunatic Gun」", "hp": 820.0, "pat": "sei2", "ease": 1.12, "alt": 1},
		{"name": "凶弹「高速撞击」", "hp": 820.0, "pat": "sei3", "alt": 1}]},
	"iku": {"name": "永江衣玖", "tex": "c_iku", "r": 9.0, "coins": 60, "phases": [
		{"name": "", "hp": 700.0, "pat": "iku0", "ease": 0.86},
		{"name": "龙鱼「龙宫使者的游泳弹」", "hp": 1200.0, "pat": "iku1"},
		{"name": "棘符「雷云棘鱼」", "hp": 1200.0, "pat": "iku2", "ease": 1.25, "alt": 1},
		{"name": "电符「雷鼓弹」", "hp": 1200.0, "pat": "iku3", "alt": 1}]},
	"koishi": {"ease": 1.25, "name": "古明地恋", "tex": "c_koishi", "r": 9.0, "coins": 60, "phases": [
		{"name": "", "hp": 700.0, "pat": "koi0", "ease": 1.36},
		{"name": "本能「本我的解放」", "hp": 1200.0, "pat": "koi1", "ease": 1.09},
		{"name": "抑制「超我」", "hp": 1200.0, "pat": "koi2", "alt": 1},
		{"name": "深层「无意识的基因」", "hp": 1200.0, "pat": "koi3", "alt": 1}]},
	"rumia": {"name": "露米娅", "tex": "c_rumia", "r": 9.0, "coins": 45, "phases": [
		{"name": "", "hp": 480.0, "pat": "rumia0"},
		{"name": "夜符「夜雀之歌」", "hp": 800.0, "pat": "rumia1", "ease": 0.75},
		{"name": "暗符「境界线」", "hp": 800.0, "pat": "rumia2", "ease": 0.67, "alt": 1},
		{"name": "月符「月亮光」", "hp": 800.0, "pat": "rumia3", "alt": 1}]},
	"daiyousei": {"name": "大妖精", "tex": "c_daiyousei", "anim": true, "r": 9.0, "coins": 45, "phases": [
		{"name": "", "hp": 480.0, "pat": "dai0", "ease": 0.88},
		{"name": "妖精「绿野之风」", "hp": 800.0, "pat": "dai1", "ease": 1.02},
		{"name": "妖精「湖上的轮舞」", "hp": 800.0, "pat": "dai2", "alt": 1},
		{"name": "妖精「湖面捉迷藏」", "hp": 800.0, "pat": "dai3", "alt": 1}]},
	"cirno": {"ease": 0.9, "name": "琪露诺", "tex": "c_cirno", "anim": true, "r": 9.0, "coins": 90, "phases": [
		{"name": "冰符「冰瀑」", "hp": 1400.0, "pat": "cirno1", "ease": 0.92},
		{"name": "冻符「完美冻结」", "hp": 1500.0, "pat": "cirno2"},
		{"name": "雪符「钻石风暴」", "hp": 1600.0, "pat": "cirno3", "ease": 0.76},
		{"name": "雹符「冰雹暴风」", "hp": 1400.0, "pat": "cirno4", "ease": 0.77, "alt": 0},
		{"name": "冻符「冷冻之神」", "hp": 1500.0, "pat": "cirno5", "alt": 1},
		{"name": "冰王「冰霜之王」", "hp": 750.0, "pat": "lwcir", "ease": 0.85, "lw": 9}]},
	"meiling": {"name": "红美铃", "tex": "c_meiling", "r": 9.0, "coins": 50, "phases": [
		{"name": "", "hp": 480.0, "pat": "mei0", "ease": 0.94},
		{"name": "华符「芳华绚烂」", "hp": 820.0, "pat": "mei1", "ease": 0.76},
		{"name": "彩符「极彩台风」", "hp": 820.0, "pat": "mei2", "ease": 0.69, "alt": 1},
		{"name": "虹符「彩虹的风铃」", "hp": 820.0, "pat": "mei3", "alt": 1}]},
	"patchouli": {"name": "帕秋莉", "tex": "c_patchouli", "r": 9.0, "coins": 50, "phases": [
		{"name": "", "hp": 480.0, "pat": "pat0", "ease": 1.29},
		{"name": "火水符「燃素之雨」", "hp": 820.0, "pat": "pat1", "ease": 0.58},
		{"name": "木符「风灵的角笛」", "hp": 820.0, "pat": "pat2", "alt": 1},
		{"name": "水符「水精公主」", "hp": 820.0, "pat": "pat3", "alt": 1}]},
	"sakuya": {"ease": 0.88, "name": "十六夜咲夜", "tex": "c_sakuya", "r": 9.0, "coins": 100, "phases": [
		{"name": "幻象「月神之钟」", "hp": 1400.0, "pat": "saku1", "ease": 0.73},
		{"name": "幻世「The World」", "hp": 1500.0, "pat": "saku2"},
		{"name": "幻符「杀人玩偶」", "hp": 1600.0, "pat": "saku3", "ease": 0.82},
		{"name": "奇术「误导」", "hp": 1400.0, "pat": "saku4", "alt": 0},
		{"name": "时符「完美空间」", "hp": 1500.0, "pat": "saku6", "alt": 1},
		{"name": "「收缩的世界」", "hp": 1200.0, "pat": "lwsak", "lw": 6}]},
	"tewi": {"name": "因幡帝", "tex": "c_tewi", "r": 9.0, "coins": 55, "phases": [
		{"name": "", "hp": 480.0, "pat": "tewi0", "ease": 0.78},
		{"name": "兔符「因幡的素兔」", "hp": 820.0, "pat": "tewi1"},
		{"name": "兔符「开运大纹」", "hp": 820.0, "pat": "tewi2", "ease": 0.92, "alt": 1},
		{"name": "借符「大穴牟迟大人的药」", "hp": 820.0, "pat": "tewi3", "ease": 1.3, "alt": 1}]},
	"reisen": {"ease": 0.85, "name": "铃仙", "tex": "c_reisen", "r": 9.0, "coins": 55, "phases": [
		{"name": "", "hp": 480.0, "pat": "rei0", "ease": 0.96},
		{"name": "幻波「赤眼催眠」", "hp": 820.0, "pat": "rei1", "ease": 0.9},
		{"name": "散符「真实之月」", "hp": 820.0, "pat": "rei2", "ease": 1.17, "alt": 1},
		{"name": "幻爆「近眼花火」", "hp": 820.0, "pat": "rei3", "alt": 1}]},
	# ---- 月都（第三章的另一条路）
	"doremy": {"name": "哆来咪", "tex": "c_doremy", "r": 9.0, "coins": 55, "ease": 1.08, "phases": [
		{"name": "", "hp": 480.0, "pat": "dor0", "ease": 1.2},
		{"name": "梦符「绯红色的噩梦」", "hp": 820.0, "pat": "dor1", "ease": 0.9},
		{"name": "梦符「捕梦网」", "hp": 820.0, "pat": "dor2", "ease": 1.2, "alt": 1},
		{"name": "超特急「梦幻快车」", "hp": 820.0, "pat": "dor3", "alt": 1}]},
	"ringo": {"name": "铃瑚", "tex": "c_ringo", "r": 9.0, "coins": 55, "ease": 1.34, "phases": [
		{"name": "", "hp": 480.0, "pat": "rin0", "ease": 1.3},
		{"name": "兔符「草莓团子」", "hp": 820.0, "pat": "rin1", "ease": 1.25},
		{"name": "兔符「浆果浆果团子」", "hp": 820.0, "pat": "rin2", "ease": 1.4, "alt": 1},
		{"name": "赏月「九月的满月」", "hp": 820.0, "pat": "rin3", "ease": 1.3, "alt": 1}]},
	"clownpiece": {"name": "克劳恩皮丝", "tex": "c_clownpiece", "r": 9.0, "coins": 55, "ease": 1.05, "phases": [
		{"name": "", "hp": 480.0, "pat": "clo0", "ease": 1.2},
		{"name": "狱符「地狱月食」", "hp": 820.0, "pat": "clo1", "ease": 1.15},
		{"name": "狱符「闪光与条纹」", "hp": 820.0, "pat": "clo2", "ease": 0.88, "alt": 1},
		{"name": "狱炎「擦弹地狱火」", "hp": 820.0, "pat": "clo3", "ease": 0.74, "alt": 1}]},
	# 命莲寺（第一章的另一条路）
	"nazrin": {"ease": 0.9, "name": "娜兹玲", "tex": "c_nazrin", "r": 9.0, "coins": 45, "phases": [
		{"name": "", "hp": 480.0, "pat": "naz0", "ease": 1.7},
		{"name": "棒符「忙碌探宝棒」", "hp": 800.0, "pat": "naz1"},
		{"name": "搜符「黄金探测器」", "hp": 800.0, "pat": "naz2", "ease": 1.4, "alt": 1},
		{"name": "视符「娜兹玲灵摆」", "hp": 800.0, "pat": "naz3", "ease": 1.25, "alt": 1}]},
	"ichirin": {"name": "云居一轮", "tex": "c_ichirin", "r": 9.0, "coins": 45, "phases": [
		{"name": "", "hp": 480.0, "pat": "ich0", "ease": 1.5},
		{"name": "铁拳「问答无用妖怪拳」", "hp": 800.0, "pat": "ich1", "ease": 0.76},
		{"name": "拳符「天网沙袋」", "hp": 800.0, "pat": "ich2", "ease": 0.9, "alt": 1},
		{"name": "忿怒「天变巨眼焚身」", "hp": 800.0, "pat": "ich3", "ease": 1.7, "alt": 1}]},
	"murasa": {"name": "村纱水蜜", "tex": "c_murasa", "r": 9.0, "coins": 45, "phases": [
		{"name": "", "hp": 480.0, "pat": "mur0", "ease": 1.5},
		{"name": "倾覆「击沉之锚」", "hp": 800.0, "pat": "mur1", "ease": 0.85},
		{"name": "溺符「沉底漩涡」", "hp": 800.0, "pat": "mur2", "alt": 1},
		{"name": "港符「幽灵船之港」", "hp": 800.0, "pat": "mur3", "ease": 0.6, "alt": 1}]},
	"shou": {"ease": 0.77, "name": "寅丸星", "tex": "c_shou", "r": 9.0, "coins": 90, "phases": [
		{"name": "宝塔「闪亮财宝」", "hp": 1400.0, "pat": "sho1", "ease": 1.55},
		{"name": "法力「至宝之独钴杵」", "hp": 1500.0, "pat": "sho3", "ease": 1.5},
		{"name": "光符「正义之威光」", "hp": 1600.0, "pat": "sho2", "ease": 2.1},
		{"name": "天符「焦土曼荼罗」", "hp": 1400.0, "pat": "sho5", "ease": 0.68, "alt": 0},
		{"name": "光符「净化之魔」", "hp": 1500.0, "pat": "sho4", "ease": 0.8, "alt": 1},
		{"name": "「完全净化」", "hp": 750.0, "pat": "lwsho", "ease": 0.88, "lw": 9}]},
	"byakuren": {"ease": 0.79, "name": "圣白莲", "tex": "c_byakuren", "r": 9.0, "coins": 90, "phases": [
		{"name": "魔法「紫云之兆」", "hp": 1400.0, "pat": "bya1"},
		{"name": "魔法「魔法之蝶」", "hp": 1500.0, "pat": "bya2", "ease": 1.6},
		{"name": "光魔「星之漩涡」", "hp": 1600.0, "pat": "bya3", "ease": 1.8},
		{"name": "飞钵「传说的飞空圆盘」", "hp": 1400.0, "pat": "bya4", "ease": 1.5, "alt": 0},
		{"name": "大魔法「魔神复诵」", "hp": 1500.0, "pat": "bya5", "ease": 1.5, "alt": 1},
		{"name": "「圣尼公之大空卷轴」", "hp": 750.0, "pat": "lwbya", "ease": 0.64, "lw": 9}]},
	"kisume": {"name": "琪斯美", "tex": "c_kisume", "r": 9.0, "coins": 50, "phases": [
		{"name": "", "hp": 480.0, "pat": "kis0"},
		{"name": "怪奇「钓瓶落之怪」", "hp": 820.0, "pat": "kis1", "ease": 1.6},
		{"name": "钓瓶「飞入井中」", "hp": 820.0, "pat": "kis2", "ease": 1.3, "alt": 1},
		{"name": "钓瓶「井下的毁灭者」", "hp": 820.0, "pat": "kis3", "alt": 1}]},
	"kutaka": {"name": "庭渡久侘歌", "tex": "c_kutaka", "r": 9.0, "coins": 50, "phases": [
		{"name": "", "hp": 480.0, "pat": "kut0", "ease": 1.7},
		{"name": "水符「分水的试练」", "hp": 820.0, "pat": "kut1", "ease": 0.85},
		{"name": "光符「瞭望的试练」", "hp": 820.0, "pat": "kut2", "ease": 0.85, "alt": 1},
		{"name": "鬼符「鬼渡的试练」", "hp": 820.0, "pat": "kut3", "ease": 1.2, "alt": 1}]},
	"orin": {"name": "火焰猫燐", "tex": "c_orin", "r": 9.0, "coins": 50, "ease": 1.15, "phases": [
		{"name": "", "hp": 480.0, "pat": "ori0", "ease": 1.6},
		{"name": "猫符「怨灵猫乱步」", "hp": 820.0, "pat": "ori1", "ease": 1.35},
		{"name": "咒精「僵尸妖精」", "hp": 820.0, "pat": "ori2", "ease": 1.55, "alt": 1},
		{"name": "赎罪「旧地狱的针山」", "hp": 820.0, "pat": "ori3", "alt": 1}]},
	"yuugi": {"name": "星熊勇仪", "tex": "c_yuugi", "r": 9.0, "coins": 110, "phases": [
		{"name": "怪轮「地狱之苦轮」", "hp": 1400.0, "pat": "yug1"},
		{"name": "枷符「罪人不释之枷」", "hp": 1500.0, "pat": "yug2"},
		{"name": "四天王奥义「三步必杀」", "hp": 1600.0, "pat": "yug3"},
		{"name": "鬼声「毁灭之咆哮」", "hp": 1400.0, "pat": "yug5", "ease": 0.9, "alt": 0},
		{"name": "力业「大江山岚」", "hp": 1500.0, "pat": "yug4", "ease": 1.45, "alt": 1},
		{"name": "鬼符「怪力乱神」", "hp": 1250.0, "pat": "lwyug", "ease": 0.9, "lw": 6}]},
	"utsuho": {"name": "灵乌路空", "tex": "c_utsuho", "r": 9.0, "coins": 110, "ease": 0.87, "phases": [
		{"name": "核热「核聚变」", "hp": 1400.0, "pat": "uts1"},
		{"name": "爆符「百万耀斑」", "hp": 1500.0, "pat": "uts2"},
		{"name": "「地狱的人造太阳」", "hp": 1600.0, "pat": "uts3", "ease": 0.62},
		{"name": "焰星「十凶星」", "hp": 1400.0, "pat": "uts4", "ease": 0.95, "alt": 0},
		{"name": "核热「核反应失控」", "hp": 1500.0, "pat": "uts5", "alt": 1},
		{"name": "「地底太阳」", "hp": 1250.0, "pat": "lwuts", "lw": 6}]},
	"yorihime": {"name": "绵月依姬", "tex": "c_yorihime", "r": 9.0, "coins": 55, "ease": 1.12, "phases": [
		{"name": "", "hp": 480.0, "pat": "yor0", "ease": 1.6},
		{"name": "神灵「火雷神」", "hp": 820.0, "pat": "yor1", "ease": 1.35},
		{"name": "神灵「天津瓮星」", "hp": 820.0, "pat": "yor2", "ease": 1.35, "alt": 1},
		{"name": "神灵「天照大御神」", "hp": 820.0, "pat": "yor3", "alt": 1}]},
	"sagume": {"name": "稀神探女", "tex": "c_sagume", "r": 9.0, "coins": 110, "ease": 1.1, "phases": [
		{"name": "玉符「乌合之咒」", "hp": 1400.0, "pat": "sag1"},
		{"name": "玉符「秽身探知型水雷」", "hp": 1500.0, "pat": "sag2", "ease": 1.15},
		{"name": "玉符「众神的弹冠」", "hp": 1600.0, "pat": "sag3", "ease": 1.6},
		{"name": "玉符「铜墙铁壁的阴阳玉」", "hp": 1500.0, "pat": "sag4", "alt": 1},
		{"name": "玉符「众神的难摄之弹冠」", "hp": 1600.0, "pat": "sag5", "ease": 1.3, "alt": 2},
		{"name": "「孤翼的白鹭」", "hp": 1350.0, "pat": "lwsag", "ease": 1.05, "lw": 3}]},
	"junko": {"name": "纯狐", "tex": "c_junko", "r": 9.0, "coins": 110, "ease": 1.14, "phases": [
		{"name": "「掌上的纯光」", "hp": 1400.0, "pat": "jun1", "ease": 0.93},
		{"name": "「杀意的百合」", "hp": 1500.0, "pat": "jun2"},
		{"name": "「战栗的寒冷之星」", "hp": 1600.0, "pat": "jun3", "ease": 1.4},
		{"name": "「原始的神灵界」", "hp": 1400.0, "pat": "jun6", "alt": 0},
		{"name": "「地上秽的纯化」", "hp": 1500.0, "pat": "jun4", "alt": 1},
		{"name": "纯符「纯粹的弹幕地狱」", "hp": 1600.0, "pat": "jun5", "alt": 2},
		{"name": "「用于杀人的纯粹弹幕」", "hp": 1350.0, "pat": "lwjun", "lw": 3}]},
	"kaguya": {"name": "蓬莱山辉夜", "tex": "c_kaguya", "r": 9.0, "coins": 110, "phases": [
		{"name": "难题「佛御石之钵」", "hp": 1400.0, "pat": "kagu1", "ease": 1.35},
		{"name": "难题「火鼠的皮衣」", "hp": 1500.0, "pat": "kagu2", "ease": 0.93},
		{"name": "难题「蓬莱的玉枝」", "hp": 1600.0, "pat": "kagu3", "ease": 0.58},
		{"name": "难题「龙颈之玉」", "hp": 1500.0, "pat": "kagu4", "alt": 1},
		{"name": "难题「燕的子安贝」", "hp": 1600.0, "pat": "kagu5", "alt": 2},
		{"name": "「蓬莱的树海」", "hp": 1350.0, "pat": "lwkag", "lw": 3}]},
	"eirin": {"name": "八意永琳", "tex": "c_eirin", "r": 9.0, "coins": 110, "phases": [
		{"name": "天丸「壶中的天地」", "hp": 1400.0, "pat": "eir1", "ease": 1.09},
		{"name": "天咒「阿波罗13」", "hp": 1500.0, "pat": "eir2"},
		{"name": "秘术「天文密葬法」", "hp": 1600.0, "pat": "eir3"},
		{"name": "觉神「神代的记忆」", "hp": 1500.0, "pat": "eir4", "alt": 1},
		{"name": "禁药「蓬莱之药」", "hp": 1600.0, "pat": "eir5", "alt": 2},
		{"name": "苏活「生命游戏」", "hp": 1400.0, "pat": "eir6", "alt": 0},
		{"name": "「天网蛛网捕蝶之法」", "hp": 1350.0, "pat": "lweir", "lw": 3}]},
	# ---- Extra 关
	"keine_ex": {"name": "满月的慧音", "tex": "c_keine", "r": 9.0, "coins": 60, "phases": [
		{"name": "转世「一条归桥」", "hp": 1500.0, "pat": "kex1"},
		{"name": "新史「新幻想史 -现代史-」", "hp": 1600.0, "pat": "kex2"}]},
	"mokou_ex": {"name": "藤原妹红", "tex": "c_mokou", "r": 9.0, "coins": 120, "phases": [
		{"name": "时效「月岩笠的诅咒」", "hp": 1400.0, "pat": "mok1"},
		{"name": "不死「火鸟 -凤翼天翔-」", "hp": 1400.0, "pat": "mok2"},
		{"name": "灭罪「正直者之死」", "hp": 1300.0, "pat": "mok3"},
		{"name": "虚人「无」", "hp": 1400.0, "pat": "mok4"},
		{"name": "不灭「不死鸟之尾」", "hp": 1400.0, "pat": "mok5", "ease": 0.86},
		{"name": "蓬莱「凯风快晴 -富士火山-」", "hp": 1500.0, "pat": "mok6"},
		{"name": "「不死鸟附体」", "hp": 1400.0, "pat": "mok7"},
		{"name": "「蓬莱人形」", "hp": 2000.0, "pat": "mok8", "time": 60.0}]},
	"kaguya_ex": {"name": "认真的辉夜", "tex": "c_kaguya", "r": 9.0, "coins": 120, "phases": [
		{"name": "神宝「耀眼的龙玉」", "hp": 1700.0, "pat": "kax1"},
		{"name": "神宝「佛体的金刚石」", "hp": 1700.0, "pat": "kax2"},
		{"name": "神宝「火蜥蜴之盾」", "hp": 1700.0, "pat": "kax3"},
		{"name": "神宝「蓬莱的玉枝 -梦色之乡-」", "hp": 1700.0, "pat": "kax4", "ease": 0.90},
		{"name": "「蓬莱的树海」", "hp": 1700.0, "pat": "lwkag"},
		{"name": "「永夜归返 -拂晓-」", "hp": 2200.0, "pat": "kax5", "time": 60.0}]},
	# ---- Extra 关·地狱（符卡在 spells_hell.gd；赫卡提亚有三个身体，每张符卡的 tex 写明由哪一个来放）
	"clownpiece_ex": {"name": "地狱的皮丝", "tex": "c_clownpiece", "r": 9.0, "coins": 60, "phases": [
		{"name": "地狱「条纹状的深渊」", "hp": 1100.0, "pat": "cex1", "ease": 1.3},
		{"name": "「伪阿波罗」", "hp": 1100.0, "pat": "cex2"},
		{"name": "「阿波罗捏造说」", "hp": 1200.0, "pat": "cex3", "ease": 1.3}]},
	"hecatia_ex": {"name": "赫卡提亚", "tex": "c_hecatia", "r": 9.0, "coins": 120, "phases": [
		{"name": "异界「逢魔之刻」", "hp": 1400.0, "pat": "hec1"},
		{"name": "地球「邪秽在身」", "hp": 1400.0, "pat": "hec2", "ease": 0.84, "tex": "c_hecatia_e"},
		{"name": "月「阿波罗反射镜」", "hp": 1400.0, "pat": "hec3", "ease": 0.95, "tex": "c_hecatia_m"},
		{"name": "异界「地狱的非理想弹幕」", "hp": 1400.0, "pat": "hec4", "ease": 1.45},
		{"name": "地球「落向地狱的雨」", "hp": 1400.0, "pat": "hec5", "ease": 0.92, "tex": "c_hecatia_e"},
		{"name": "月「月狂冲击」", "hp": 1500.0, "pat": "hec6", "ease": 0.9, "tex": "c_hecatia_m"},
		{"name": "「三位一体论狂想曲」", "hp": 1500.0, "pat": "hec7"},
		{"name": "「最初与最后的无名弹幕」", "hp": 2100.0, "pat": "hec8", "time": 60.0}]},
	# —— 道中乱入（mids.gd）：每次只放一张
	"lily": {"ease": 0.92, "name": "莉莉霍瓦特", "tex": "c_lily", "r": 9.0, "coins": 20, "mid": true, "phases": [
		{"name": "春符「惊喜之春」", "hp": 620.0, "pat": "lily1", "ease": 1.10, "time": 30.0}]},
	"shizuha": {"name": "秋静叶", "tex": "c_shizuha", "r": 9.0, "coins": 20, "mid": true, "phases": [
		{"name": "叶符「纷乱的落叶」", "hp": 620.0, "pat": "shi1", "ease": 1.15, "time": 30.0},
		{"name": "枯道「遗失的叶堆」", "hp": 620.0, "pat": "shi2", "ease": 1.10, "time": 30.0, "alt": 0}]},
	"minoriko": {"name": "秋穰子", "tex": "c_minoriko", "r": 9.0, "coins": 20, "mid": true, "phases": [
		{"name": "秋符「无常秋日与少女的心」", "hp": 620.0, "pat": "min1", "ease": 1.35, "time": 30.0},
		{"name": "丰收「谷物神的允诺」", "hp": 620.0, "pat": "min2", "ease": 0.62, "time": 30.0, "alt": 0}]},
	"kyouko": {"name": "幽谷响子", "tex": "c_kyouko", "r": 9.0, "coins": 20, "mid": true, "phases": [
		{"name": "响符「山谷回音」", "hp": 620.0, "pat": "kyo1", "ease": 0.90, "time": 30.0},
		{"name": "大声「激动呀呼」", "hp": 620.0, "pat": "kyo2", "ease": 0.72, "time": 30.0, "alt": 0}]},
	"yamame": {"name": "黑谷山女", "tex": "c_yamame", "r": 9.0, "coins": 20, "mid": true, "phases": [
		{"name": "罠符「捕捉之网」", "hp": 620.0, "pat": "yam1", "ease": 1.0, "time": 30.0},
		{"name": "瘴气「原因不明的热病」", "hp": 620.0, "pat": "yam2", "ease": 1.0, "time": 30.0, "alt": 0}]},
	"parsee": {"ease": 0.9, "name": "水桥帕露西", "tex": "c_parsee", "r": 9.0, "coins": 20, "mid": true, "phases": [
		{"name": "妒符「绿眼怪兽」", "hp": 620.0, "pat": "par1", "ease": 1.50, "time": 30.0},
		{"name": "开花爷爷「小白的灰烬」", "hp": 620.0, "pat": "par2", "ease": 1.20, "time": 30.0, "alt": 0}]},
	"kokoro": {"name": "秦心", "tex": "c_kokoro", "r": 9.0, "coins": 20, "mid": true, "phases": [
		{"name": "忧面「杞人忧地」", "hp": 620.0, "pat": "kok1", "ease": 1.0, "time": 30.0},
		{"name": "凭依「喜怒哀乐附体」", "hp": 620.0, "pat": "kok2", "ease": 1.0, "time": 30.0, "alt": 0}]},
	"seiga": {"name": "霍青娥", "tex": "c_seiga", "r": 9.0, "coins": 20, "mid": true, "phases": [
		{"name": "邪符「养小鬼」", "hp": 620.0, "pat": "sei1", "ease": 1.0, "time": 30.0},
		{"name": "道符「道胎动」", "hp": 620.0, "pat": "sei2", "ease": 1.0, "time": 30.0, "alt": 0}]},
	"raiko": {"name": "堀川雷鼓", "tex": "c_raiko", "r": 9.0, "coins": 20, "mid": true, "phases": [
		{"name": "一鼓「暴乱宫太鼓」", "hp": 620.0, "pat": "rai1", "ease": 0.92, "time": 30.0},
		{"name": "五鼓「雷电拨浪鼓」", "hp": 620.0, "pat": "rai2", "ease": 0.92, "time": 30.0, "alt": 0}]},
	"tenshi": {"name": "比那名居天子", "tex": "c_tenshi", "r": 9.0, "coins": 20, "mid": true, "phases": [
		{"name": "要石「天地开辟之挤压」", "hp": 620.0, "pat": "ten1", "ease": 0.90, "time": 30.0},
		{"name": "「全人类的绯想天」", "hp": 620.0, "pat": "ten2", "ease": 1.40, "time": 30.0, "alt": 0}]},
}

## mobs: 波次生成用的四种角色 [排成一排的, 火力点, 大型, 成串冲下来的]；mobs2、mobs3: 另外的组，每场战斗随机用其中一组
## 某一章的另一条路：出发时（第一章）或打完上一章在岔路口选（run.way）。没写的沿用 CHAPTERS
const WAYS := {1: {"temple": {"name": "第一章 命莲寺", "bg": "temple", "elites": ["nazrin", "ichirin", "murasa"], "boss": "shou", "boss2": "byakuren",
	"mobs": ["mokugyo", "lotuslamp", "bigbell", "beads"], "mobs2": ["ladle", "minianchor", "takaraship", "jellyfish"], "mobs3": ["ufo", "minipagoda", "nyudo", "mouse"]}}, 2: {"under": {"name": "第二章 旧地狱", "bg": "under", "elites": ["kisume", "kutaka", "orin"], "boss": "yuugi", "boss2": "utsuho",
	"mobs": ["onimask", "tokkuri", "sakebarrel", "dice"], "mobs2": ["coal", "geyser", "boiler", "hellcrow"], "mobs3": ["stainglass", "zfairy", "catcart", "heartrose"]}}, 3: {"moon": {"name": "第三章 寂静月都", "bg": "moon", "elites": ["doremy", "ringo", "clownpiece", "yorihime"], "boss": "sagume", "boss2": "junko",
	"mobs": ["mrabbit", "lunapeach", "rover", "moonstone"], "mobs2": ["dsheep", "pillow", "baku", "alarm"], "mobs3": ["moonflag", "probe", "mooncannon", "robe"]}}, 4: {"back": {"name": "终章 后户之国", "bg": "backdoor", "elites": ["eternity", "nemuno", "aunn", "maisatono"], "boss": "okina", "boss2": "okina_b",
	"mobs": ["foldfan", "dancer", "nohmask", "bambooshoot"], "mobs2": ["caterpillar", "acorn", "chrysalis", "scarecrow"], "mobs3": ["cleaver", "crystal", "komainu", "starlamp"]}}}
const CHAPTERS := {
	1: {"name": "第一章 雾之湖", "bg": "lake", "elites": ["rumia", "daiyousei", "letty"], "boss": "cirno", "mobs": ["fairy", "fairy_red", "bigfairy", "kedama"], "mobs2": ["drop", "icicle", "snowman", "dragonfly"], "mobs3": ["foam", "carp", "turtle", "skater"], "specials": ["m_split", "m_bomber", "m_runner", "m_shield"]},
	2: {"name": "第二章 红魔馆", "bg": "mansion", "elites": ["meiling", "patchouli", "koakuma"], "boss": "sakuya", "mobs": ["maid", "book", "bigbook", "bat"], "mobs2": ["teacup", "candle", "armor", "tcard"], "mobs3": ["fork", "vase", "chandelier", "quill"], "specials": ["m_shield", "m_mine", "m_sniper", "m_runner", "m_bomber"]},
	3: {"name": "第三章 迷途竹林", "bg": "bamboo", "elites": ["tewi", "reisen", "kagerou", "seiran"], "boss": "kaguya", "boss2": "eirin", "mobs": ["rabbit", "bamboo", "bigghost", "ghost"], "mobs2": ["mochi", "shoot", "bigmochi", "firefly"], "mobs3": ["pill", "syringe", "mortar", "moonfly"], "specials": ["m_mirror", "m_sniper", "m_guard", "m_split", "m_mine"]},
	4: {"name": "终章 境界的缝隙", "bg": "gap", "elites": ["ran", "suika", "koishi", "iku"], "boss": "yukari", "boss2": "okina", "mobs": ["eye", "shiki", "bigeye", "ghost"], "mobs2": ["sign", "lamp", "bigclock", "gapfly"], "mobs3": ["door", "tsuzumi", "bigdoor", "myoga"], "specials": ["m_gap", "m_gap", "m_shield", "m_mirror", "m_mine", "m_bomber", "m_guard", "m_sniper"]},
}

## 异变等级：通关后解锁下一级，每级在之前的基础上再加一条（按角色分别记录）
const ASC := [
	"敌弹速度 +5%", "敌人血量 +10%", "商店价格 +20%", "神社休息只回 1 心", "敌人射击频率 +10%",
	"开局的心 -1", "精英与 Boss 血量再 +12%", "战斗奖励少一个选项", "敌弹速度再 +7%", "开局没有符卡，符卡充能 -25%",
]

## 每日异变的规则：每天从 good 和 bad 里各抽一条。[名字, 说明]
## 道中天气（名字取自《东方绯想天》）：[名字, 说明, 出现权重]
const WEATHER := {
	"kaisei": ["快晴", "擦弹范围 +40%；敌弹速度 +8%", 3.0],
	"kirisame": ["雾雨", "你的伤害 +25%；敌人射击频率 +15%", 3.0],
	"souten": ["苍天", "符卡充能 +60%；攻符的射速 -12%", 3.0],
	"hyou": ["雹", "敌弹速度 -15%；你的伤害 -15%", 3.0],
	"hanagumori": ["花昙", "你的伤害 +25%；这场战斗符卡不会充能", 2.5],
	"noumu": ["浓雾", "击破 25 个敌人时回 1 心；你的伤害 -12%", 2.5],
	"fuuu": ["风雨", "钱和 P 点自动飞过来；敌弹速度 +10%", 3.0],
	"taifuu": ["台风", "掉落的钱翻倍；敌弹会被横风吹偏", 3.0],
	"tenkiame": ["天气雨", "擦弹充能翻倍；击破敌人不再充能", 2.5],
	"hizakari": ["烈日", "敌人持续受到灼烧；你的伤害 -10%", 2.5],
	"kyokkou": ["极光", "每 9 秒换一种天气", 2.0],
	"hisouten": ["绯想天", "你的伤害 +50%；敌弹速度 +10%，敌人射击频率 +15%", 1.0],
}
const DAILY_GOOD := {
	"d_money": ["天降赛钱", "捡到的钱变成两倍"],
	"d_epic": ["秘藏的符", "开局就有一张史诗秘符"],
	"d_relic": ["两件行李", "开局就有两件宝具"],
	"d_charge": ["符卡决斗", "符卡充能快 60%"],
	"d_graze": ["擦肩而过", "擦弹范围大 40%"],
	"d_arms": ["有备而来", "开局多带一张攻符，两张都是 Lv2"],
}
const DAILY_BAD := {
	"d_fast": ["急性子的夜", "敌弹速度 +15%"],
	"d_rate": ["不眠之夜", "敌人射击频率 +20%"],
	"d_alt": ["别的一面", "Boss 一定使用候补符卡，精英和 Boss 体力 +15%"],
	"d_shop": ["物价飞涨", "香霖堂的商品贵 60%"],
	"d_frail": ["带病出门", "心的上限 -1"],
	"d_norest": ["神社关门", "不能在神社休息回心，只能祈愿和求签"],
}
## 只有「自选规则」里才有的规则（每日异变不会抽到）
const RULES_MORE := {
	"c_hp": ["铁打的身子", "心的上限 +2"],
	"c_skill": ["满腹秘策", "开局就有三张秘符"],
	"c_loot": ["顺手牵羊", "开局就有一件章末 Boss 的战利品"],
	"c_shard": ["捷径", "开局集齐 3 片境界碎片，打完第三章一定能到终章"],
	"c_sky": ["天有不测", "每场普通战斗都有天气"],
	"c_duo": ["少而精", "攻符栏位只有 2 个；你的伤害 +70%"],
	"c_glass": ["玻璃人偶", "开局心的上限只有 1；你的伤害 +80%"],
	"c_dark": ["伸手不见五指", "战斗里只看得清身边一圈"],
	"c_elite": ["强敌环伺", "普通战斗有一半换成精英"],
	"c_lw": ["压箱底的一张", "章末 Boss 一定会放 Last Word"],
	"c_bomb": ["灵力枯竭", "符卡充能减半"],
	"c_double": ["雪上加霜", "每次被弹扣 2 颗心"],
}
## 自选规则的挑战值：负数是占便宜，正数是加难。异变等级每级另加 1，轻松 -3
const RULE_PT := {
	"d_money": -1, "d_epic": -1, "d_relic": -1, "d_charge": -1, "d_graze": -1, "d_arms": -2, "c_hp": -2, "c_skill": -2, "c_loot": -1,
	"c_shard": 0, "c_sky": 0, "c_duo": 0,
	"d_shop": 1, "d_frail": 1, "d_norest": 1, "d_alt": 1, "c_bomb": 1, "d_fast": 2, "d_rate": 2, "c_dark": 2, "c_elite": 2, "c_lw": 2, "c_glass": 3, "c_double": 3,
}
const RULE_NOT := [["c_hp", "c_glass"], ["d_frail", "c_glass"], ["c_double", "c_glass"], ["c_hp", "d_frail"], ["d_charge", "c_bomb"]]

static func rule_def(id: String) -> Array:
	return DAILY_GOOD.get(id, DAILY_BAD.get(id, RULES_MORE.get(id, [])))

## 成就：只做记录，不给数值奖励
const ACH := {
	"kit_win": ["另一种解法", "用第二套装备通关"],
	"rule1": ["自己定的规矩", "用「自选规则」通关"],
	"rule8": ["自讨苦吃", "用「自选规则」通关，挑战值 8 以上"],
	"hisouten": ["绯想天之下", "在天气「绯想天」里无伤打赢一场战斗"],
	"seal": ["不该打开的东西", "打开一个贴着封条的箱子"],
	"first_win": ["异变解决", "第一次通关"],
	"true_end": ["境界的彼方", "集齐 3 片境界碎片，解决终章的异变"],
	"marisa_win": ["普通的魔法使", "用魔理沙通关"],
	"remilia_win": ["永远鲜红的幼月", "用蕾米莉亚通关"],
	"boss_flandre": ["恶魔的妹妹", "击败芙兰朵露"],
	"mokou_win": ["蓬莱的人之形", "用妹红通关"],
	"boss_keine": ["历史的满月", "击败上白泽慧音"],
	"boss_yuyuko": ["华胥的亡灵", "击败西行寺幽幽子"],
	"rebirth3": ["不死鸟", "一局内浴火重生 3 次"],
	"renko_win": ["秘封俱乐部", "用莲子通关"],
	"boss_sumireko": ["初代会长", "击败宇佐见堇子"],
	"boss_sanae": ["现代的现人神", "击败东风谷早苗"],
	"boss_cirno": ["最强？", "击败琪露诺"],
	"boss_alice": ["七色的人偶使", "击败爱丽丝"],
	"boss_sakuya": ["完美潇洒的从者", "击败十六夜咲夜"],
	"boss_patchouli": ["不动的大图书馆", "击败帕秋莉（Boss）"],
	"quest1": ["有求必应", "第一次完成委托"],
	"quest10": ["幻想乡的万事屋", "累计完成 10 次委托"],
	"extra": ["蓬莱人形", "打通 Extra 关"],
	"extra0": ["不死鸟也认输", "打通 Extra 关，全程被弹不超过 3 次"],
	"extra2": ["欢迎来到地狱", "打通 Extra 关·地狱"],
	"extra20": ["三个世界都认得你", "打通 Extra 关·地狱，全程被弹不超过 3 次"],
	"rush": ["连战连胜", "在符卡连战里打赢全部 7 个对手"],
	"boss_wakasagi": ["水面下的歌声", "击败若鹭姬"],
	"boss_narumi": ["石头脑袋", "击败矢田寺成美"],
	"boss_yuuka": ["四季鲜花之主", "击败风见幽香"],
	"boss_sekibanki": ["数清楚了吗", "击败赤蛮奇"],
	"boss_yoshika": ["你是谁来着", "击败宫古芳香"],
	"boss_eiki": ["无罪释放", "击败四季映姬"],
	"boss_satori": ["心事被看穿", "击败古明地觉"],
	"boss_suwako": ["池子里的神明", "击败洩矢诹访子"],
	"boss_remilia": ["绯红的命运", "用灵梦击败蕾米莉亚"],
	"boss_eirin": ["月之头脑", "击败八意永琳"],
	"boss_kaguya": ["永远与须臾的罪人", "击败蓬莱山辉夜"],
	"boss_sagume": ["不能说的话", "在月都击败稀神探女"],
	"boss_junko": ["纯粹的敌意", "在月都击败纯狐"],
	"boss_shou": ["宝塔还在手里", "在命莲寺击败寅丸星"],
	"boss_byakuren": ["南无三", "在命莲寺击败圣白莲"],
	"threeways": ["哪条路都熟", "一局里走过命莲寺、旧地狱，又打穿寂静月都"],
	"boss_yuugi": ["酒洒了一滴", "在旧地狱击败星熊勇仪"],
	"boss_utsuho": ["地底也要天黑", "在旧地狱击败灵乌路空"],
	"twoways": ["上天入地", "一局里走过旧地狱，又打穿寂静月都"],
	"pair1": ["相得益彰", "带着凑成「搭配」的两种攻符打赢一场"],
	"boss_yukari": ["境界的妖怪", "击败八云紫"],
	"backway": ["从背面来的客人", "走后户之国那条路，解决终章的异变"],
	"fourways": ["今晚绕了远路", "同一局里走过命莲寺、旧地狱、月都和后户之国"],
	"boss_okina": ["后户之神", "击败摩多罗隐岐奈"],
	"nohit_boss": ["毫发无伤", "一次都没被弹地击败任意 Boss"],
	"capture1": ["符卡收取", "第一次收取符卡（一张符卡内不被弹、不放符卡）"],
	"capture20": ["收藏家", "累计收取 20 张符卡"],
	"capture50": ["弹幕收藏家", "累计收取 50 次符卡"],
	"daily1": ["今日事今日毕", "解决一次每日异变"],
	"daily7": ["一周的夜行", "在 7 天里解决过每日异变"],
	"lastword": ["Last Word", "收取一张异变等级 3 以上才会出现的压箱底符卡"],
	"timestop": ["我的世界", "收取幻世「The World」"],
	"bomb3": ["憋个大的", "一次用掉 3 格符卡"],
	"deathbomb": ["千钧一发", "第一次决死成功"],
	"combo50": ["如履薄冰", "擦弹连击达到 50"],
	"combo100": ["弹幕中的舞者", "擦弹连击达到 100"],
	"rich": ["赛钱箱满了", "同时持有 500 钱"],
	"skills6": ["六符齐备", "带满 6 张秘符"],
	"trial": ["闲庭信步", "弹幕试炼拿到一枚金牌"],
	"trial_hard": ["艺高人胆大", "加难的弹幕试炼拿到金牌"],
	"trial_all": ["大满贯", "每一种弹幕试炼都拿过金牌"],
	"loot1": ["雁过拔毛", "从 Boss 那里拿到一件战利品"],
	"ally1": ["旅途的伙伴", "和一位同行者一起打赢 3 场"],
	"photo1": ["今天的头条", "在「文花帖」里拍成一张符卡"],
	"photo20": ["特约记者", "「文花帖」拍成 20 张"],
	"photo_all": ["文文。新闻总编", "「文花帖」全部拍成"],
	"ally_all": ["一路上都是熟人", "和每一位同行者都走完过一程"],
	"mob30": ["路上认识的家伙", "图鉴里认识 30 种小怪"],
	"moball": ["百鬼夜行绘卷", "图鉴里认识全部小怪"],
	"loot10": ["幻想乡失物招领处", "图鉴里集齐 10 件战利品"],
	"mid1": ["不速之客", "赶走一位道中乱入的人"],
	"midall": ["来者皆是客", "赶走过全部十位道中乱入的人"],
	"reso2": ["一门心思", "同一个系列凑齐 5 张符札，达成强共鸣"],
	"allmax": ["炉火纯青", "同时拥有 4 张 Lv3 的攻符"],
	"shards3": ["缝隙的钥匙", "一局内集齐 3 片境界碎片"],
	"epic": ["改写规则", "获得一件史诗宝具或史诗秘符"],
	"forget": ["断舍离", "在神社遗忘一张秘符"],
	"kills1000": ["退治专家", "累计击破 1000 个敌人"],
	"asc1": ["异变升级", "在异变等级 1 以上通关"],
	"asc5": ["大异变", "在异变等级 5 以上通关"],
	"asc10": ["幻想乡的守护者", "在异变等级 10 通关"],
}

## 改过译名的符卡：旧存档里的收取、练习记录要搬到新名字下面
const SPELL_OLD := {
	"sumireko:超能「ESP 卡片占卜」": "纸符「ESP 卡手里剑」",
	"sumireko:念力「瞬间移动」": "超能力「念力传送」",
	"eiki:审判「有罪还是无罪」": "审判「有罪或无罪」",
	"alice:咒诅「魔彩光的上海人偶」": "诅咒「魔彩光的上海人偶」",
	"alice:「格兰吉涅尔座的怪人」": "「猎奇剧团里的怪人」",
	"mystia:夜雀「深夜的合唱大师」": "夜雀「午夜的合唱指挥」",
	"keine:「日出国的天子」": "「日出国之天子」",
	"kogasa:化符「忘却之伞的夜行列车」": "化符「遗忘之伞的夜行列车」",
	"wakasagi:潮符「湖之潮汐波」": "潮符「湖中的潮汐波」",
	"wakasagi:歌符「湖底的摇篮曲」": "歌符「人鱼之歌」",
	"narumi:魔符「瞬间菩提」": "魔符「顷刻菩提」",
	"narumi:魔符「子弹魔像」": "魔符「弹丸魔像」",
	"narumi:魔符「宠物巨大弹生命体」": "魔符「活体巨大弹宠物」",
	"narumi:地藏「雪夜的笠地藏」": "魔符「慈爱的地藏」",
	"sekibanki:飞符「飞头」": "飞符「飞行之头」",
	"sekibanki:飞头「倍增之首」": "飞头「倍增之头」",
	"sekibanki:飞头「七颗头」": "飞头「第七个头」",
	"yoshika:欲灵「贪分欲吃」": "欲灵「贪分欲吞噬者」",
	"yoshika:毒爪「不死的杀人鬼」": "毒爪「不死杀人鬼」",
	"yoshika:死灵「贪吃的墓地」": "欲符「赚钱欲灵招来」",
	"sanae:开海「摩西的奇迹」": "开海「摩西之奇迹」",
	"letty:寒符「挥之不去的寒意」": "寒符「延长的冬日」",
	"letty:白符「起伏的光」": "白符「波状光」",
	"hina:疵痕「破裂的护符」": "疵符「破裂的护符」",
	"keine_ex:新史「新幻想史 -未来史-」": "新史「新幻想史 -现代史-」",
}

## 边玩边学：第一次碰到时提示一次。前半是战斗里屏幕上方的小字，后半是界面上的说明框（标题, 正文）
## 弹幕试炼：出题人、题目（goal：dodge 少被弹 / graze 多擦弹 / collect 接东西）、台词
const TRIALS := {
	"tr_aya": {"id": "aya", "who": "射命丸文", "short": "文", "tex": "c_aya", "art": "ev_tengu", "name": "贴近取材", "goal": "graze",
		"say": "远远地躲开可拍不出好照片。来，再贴近一点，再近一点！", "win": "完美！这张放头版，标题我都想好了！", "ok": "有几张能用。下次胆子再大一点就好了。", "bad": "全是背影……这期还是登天气预报吧。"},
	"tr_seija": {"id": "seija", "who": "鬼人正邪", "short": "正邪", "tex": "c_seija", "art": "ev_seija", "name": "里外颠倒", "goal": "dodge",
		"say": "弹幕就该从上往下飞？谁规定的？今天全给你反过来。", "win": "啧，一下都没中。真没劲……才怪，你别得意！", "ok": "哼，也就中了一两下。我最讨厌这种不上不下的家伙。", "bad": "哈哈哈！被打得好！……这个给你，快滚快滚。"},
	"tr_mystia": {"id": "mystia", "who": "米斯蒂娅·萝蕾拉", "short": "米斯蒂娅", "tex": "c_mystia", "art": "ev_road", "pt": "c_mystia", "name": "夜盲", "goal": "dodge", "dark": true,
		"say": "听了我的歌，晚上就什么都看不见啦～能走到我的摊子前吗？", "win": "咦，你看得见呀？！那，今天这顿我请客！", "ok": "摸黑走到这里也很厉害了～来，吃一串。", "bad": "撞得满头包呢。八目鳗治夜盲，要不要来一份？"},
	"tr_youmu": {"id": "youmu", "who": "魂魄妖梦", "short": "妖梦", "tex": "c_youmu", "art": "ev_haku", "pt": "c_youmu", "name": "斩痕", "goal": "graze",
		"say": "请看着刀光走。离得越近，越能明白剑的去向。", "win": "连衣角都没有乱……受教了。", "ok": "步法不错，就是心还有一点急。", "bad": "躲得太远了。剑可不会等人。"},
	"tr_nitori": {"id": "nitori", "who": "河城荷取", "short": "荷取", "tex": "c_nitori", "art": "ev_kappa", "name": "放水试验", "goal": "dodge",
		"say": "新的水泵要做耐压测试，盟友帮忙站在下面就行。放心，只是水！", "win": "一滴都没沾到？！数据表要重做了！", "ok": "只湿了一点点，算合格品！", "bad": "成了落汤鸡……毛巾和补偿都给你。"},
	"tr_suika": {"id": "suika", "who": "伊吹萃香", "short": "萃香", "tex": "c_suika", "art": "ev_shrine", "pt": "c_suika", "name": "聚散", "goal": "graze",
		"say": "喝酒就要热闹！我把弹幕都聚过来，你在里头转一圈给我看看！", "win": "好身手！就冲这个，再干一杯！", "ok": "还行还行，就是喝得不够多。", "bad": "哈哈哈，脚都软了嘛！明明喝醉的是我。"},
	"tr_nazrin": {"id": "nazrin", "who": "娜兹玲", "short": "娜兹玲", "tex": "c_nazrin", "art": "ev_dowser", "name": "探宝摆", "goal": "collect", "item": "金块",
		"say": "探宝棒有反应，上面要掉东西了。人手不够，你来接，我分你一份。", "win": "一块都没浪费。你要不要考虑换份工作？", "ok": "收成还可以。剩下的让老鼠们去捡。", "bad": "……下次我还是找老鼠帮忙吧。"},
	"tr_mai": {"id": "mai", "who": "丁礼田舞", "short": "舞", "tex": "c_mai", "art": "ev_doors", "name": "踩着拍子", "goal": "dodge",
		"say": "弹幕也要跟着拍子走！一、二、停——停下来的时候，想好下一步踩哪里！", "win": "好厉害，一拍都没踩错！要不要来当我们的伴舞？", "ok": "中间漏了几拍，不过跳得很开心！", "bad": "手脚全打结啦。没关系，跳舞就是要多摔几次！"},
	"tr_satono": {"id": "satono", "who": "尔子田里乃", "short": "里乃", "tex": "c_satono", "art": "ev_doors", "name": "背后的掌声", "goal": "graze",
		"say": "你的背后也有门哦。掌声会从后面传过来，别躲太远，好好听。", "win": "听得真仔细。师父大人也会夸你的。", "ok": "听见了一半吧？背后的门，下次再留意一点。", "bad": "光顾着看前面了呢。背后可是很热闹的。"},
	"tr_tewi": {"id": "tewi", "who": "因幡帝", "short": "帝", "tex": "c_tewi", "art": "ev_bamboo", "pt": "c_tewi", "name": "兔子的运气", "goal": "collect", "item": "四叶草",
		"say": "天上会掉四叶草哦！接得越多，运气越好。这次真的没骗你。", "win": "哇，全接住了！你的运气连我都要羡慕了。", "ok": "普普通通的好运，也是好运嘛。", "bad": "哎呀，运气都掉在地上了。"},
}

const TIPS := {
	"move": "按住屏幕任意位置拖动，人物就跟着走",
	"slow": "松开手指会进入慢动作，可以换个地方落指",
	"graze": "贴着敌弹飞过叫「擦弹」，会给符卡槽充能",
	"bomb": "符卡槽存满了一格：按右下角，清掉敌弹",
	"hit": "被打中了。画面闪白的一瞬间按符卡，能抵消",
	"line": "飞到上面的虚线以上，道具会全部吸过来",
	"spell": "这是符卡。期间不被弹、不放符卡就算「收取」",
	"fam": "点「跟随 / 原地」，可以让使魔停在那里",
	"map": ["地图", "选一条路，从下往上走，最上面是 Boss。\n\n剑是战斗；鬼面是精英，更难，但会给宝具。\n钱袋是商店，箱子是宝箱，圆圈是弹幕试炼，人影是偶遇，鸟居是神社，问号是事件。\n\n中途退出会自动存档。"],
	"quest": ["委托", "左上角的卷轴是委托。接下一份，在这一章里完成就有谢礼；没完成也没关系。"],
	"shard": ["境界碎片", "地图最下面一行写着这一章的碎片怎么拿，点一下能看全部条件。\n\n一局里集齐 3 片，才见得到幕后的人。"],
	"reward": ["选一张符札", "攻符会自动攻击，最多带 4 张。\n秘符不攻击，但会改变打法，最多带 6 张。\n\n金色小字写着它和你手上的牌怎么配合。同一系列凑满 3 张会「共鸣」，伤害更高。"],
	"shop": ["香霖堂", "上面四页是不同的货。点一下先看说明，不会马上买。\n\n都不想要，可以花钱换一批。"],
	"trial": ["弹幕试炼", "只躲不打的小游戏，被弹不会扣心。\n\n按成绩给金、银、铜牌，奖励不一样。\n\n觉得吃力，也可以不接受，直接走。"],
	"rest": ["神社", "休息和祈愿只能选一样。\n\n遗忘秘符、投赛钱求签不占这次机会。"],
}

## 游戏说明（标题界面能看；第一次开始新游戏时只弹出第一页，其余的边玩边提示）
const TUTORIAL := [
	["操作", "按住屏幕任意位置拖动来移动，射击是自动的。\n\n松手会进入慢动作（最多 2 秒），方便喘口气、重新落指。\n\n身上的小红点才是被弹判定，比看上去小得多。\n\n右下角是符卡按钮，右上角是暂停。\n\n按钮位置、灵敏度这些在设置里改。"],
	["擦弹与符卡", "让敌弹贴着身体擦过去叫「擦弹」，会给符卡槽充能。连续擦弹有连击，连得越多充得越快。\n\n符卡槽可以存好几格。按下符卡会一次用掉所有存满的格——存得越多，放出来越强。\n\n符卡消掉的敌弹会变成青色的「灵点」，吸收后本场战斗的擦弹范围和伤害都会提高。\n\n小怪偶尔会掉红色的「P」，吃一个等于擦弹 3 次的充能。\n\n屏幕上方有一条淡淡的虚线「收取线」：飞到线上面，场上的道具会全部被吸过来。"],
	["构筑", "攻符：会攻击的符札，最多 4 张，Lv2 加数值，Lv3 二选一换一种打法，还能装「改造」。\n\n秘符：不攻击、但改变打法的符札，最多带 6 张。\n\n宝具：以数值加成为主，从精英、Boss、商店和事件获得。\n\n战斗后的奖励是几选一，金色小字会提示它和你手上的什么牌配合；三张都不想要，可以花钱重抽。\n\n地图底部的「行囊」能随时查看手上的东西。"],
	["系列", "攻符分成不同「系列」：符札、阴阳玉、封魔针、镭射、星屑、使魔、御柱、境界裂隙……\n\n每个系列有自己的玩法，屏幕左下角会显示它的计量。同系列的攻符和秘符叠得越多越强：攻符和秘符加起来满 3 张就会「共鸣」，这个系列的攻符伤害 +10%，满 5 张 +25%。\n\n有些系列两两之间还有「搭配」，比如御柱能引雷。拿牌时的金色小字会提示，行囊里也能查。\n\n有使魔时，符卡按钮旁会出现「跟随 / 原地」切换按钮。"],
	["搭配", ""],   # 正文由 PAIRS 生成（见 UI.tutorial）
	["地图", "每章 7 层加一个 Boss，路线自己选。\n\n战斗：打完选奖励。　精英：更难，掉宝具。\n宝箱：三个箱子选一个。\n试炼：只躲不打，被弹不扣心，按成绩给奖励。\n事件：对话和选择，有赚有赔。\n商店：四个分页，可以花钱换一批货；每批货有一张可以替换旧秘符的「交换」秘符。\n神社：回心或强化攻符（二选一），还能遗忘秘符、投赛钱求签。\n\n有些战斗节点下面写着天气，有好处也有坏处，点地图最下面一行可以看说明。\n\n地图左上角的卷轴是「委托」：前三章每章有两份，选一份接下，在这一章里完成就有谢礼，没完成也没关系。\n\n中途退出会自动存档，下次从「继续游戏」接着打。"],
	["进阶", "Boss 的每张符卡都有限时，时间到会自动进入下一张。\n\n一张符卡期间不被弹、不放符卡就是「收取」，有额外奖励。\n\n被弹的一瞬间画面会闪白、时间变慢：这时立刻按符卡，就能抵消这次被弹，叫「决死」。\n\n前三章各藏着一片「境界碎片」，拿法都不一样，地图底部有提示。一局集齐 3 片才能见到幕后的人。\n\n觉得太难，可以在选择角色的界面把难度换成「轻松」。\n\n精英和 Boss 的符卡有候补，每局遇到的可能不一样；图鉴里可以单独练习。\n\n用某个角色通关后，会解锁这个角色的「异变等级」和第二套装备，还有「每日异变」和「符卡连战」，都在「其他玩法」那一页。\n\n异变等级到 3、6、9 时，Boss 最后会多放一张「Last Word」。打败终章的 Boss 后，会开放「Extra 关」。\n\n电脑上的操作：方向键移动、Shift 低速、X 符卡、Esc 暂停。"],
]

## 角色。speed/dmg 是倍率；route 覆盖对应章节的名字、背景、精英和 Boss
const CHARS := {
	"reimu": {"short": "灵梦", "name": "博丽灵梦", "title": "乐园的巫女", "hearts": 5, "speed": 1.0, "dmg": 1.15, "start": "amulet",
		"traits": "5 心 · 判定小 · 追踪符札\n符卡：梦想封印（追踪光球）", "unlock": "",
		"kit": {"start": "needle", "traits": "5 心 · 判定小 · 封魔针\n初始：封魔针（正前方高伤害）\n符卡：封魔阵（跟着自己的方阵和光柱）",
			"bombs": ["", "梦符「封魔阵」", "神技「八方龙杀阵」", "大结界「博丽弹幕结界」"]},
		"bombs": ["", "灵符「梦想封印」", "神灵「梦想封印·瞬」", "「梦想天生」"], "route": {1: {"boss2": "wakasagi"}, 2: {"boss2": "remilia"}},
		"intro": "夜已经很深了，月亮却一动不动。妖精们吵得人睡不着——又是哪里的异变吧。",
		"end": "境界被拨回了原位，漫长的夜晚终于结束。\n紫打着哈欠缩回了隙间里。",
		"end_normal": "辉夜认输了，可月亮还是有点不对劲。"},
	"marisa": {"short": "魔理沙", "name": "雾雨魔理沙", "title": "普通的魔法使", "hearts": 4, "speed": 1.16, "dmg": 1.3, "start": "laser",
		"traits": "4 心 · 移动快 · 伤害 +30%\n八卦炉：每场战斗开始时符卡至少有 1 格\n初始：双道魔法镭射（贯穿直线）\n符卡：极限火花（持续的巨型光炮）", "unlock": "用任意角色击败第一章的 Boss",
		"kit": {"start": "star", "traits": "4 心 · 移动快 · 伤害 +30%\n八卦炉：每场战斗开始时符卡至少有 1 格\n初始：星屑弹（散开、会反弹）\n符卡：星尘幻想（大星星旋转着飞散）",
			"bombs": ["", "魔符「星尘幻想」", "魔符「银河」", "星符「龙陨流星」"]},
		"bombs": ["", "恋符「极限火花」", "恋心「二重火花」", "魔炮「终极火花」"],
		"route": {
			1: {"name": "第一章 魔法森林", "bg": "forest", "elites": ["rumia", "daiyousei", "wriggle"], "boss": "alice", "boss2": "narumi", "mobs": ["fairy", "shroom", "bigshroom", "kedama"], "mobs2": ["potion", "beetle", "owl", "moth"], "mobs3": ["fallstar", "webber", "stump", "broom"]},
			2: {"name": "第二章 大图书馆", "bg": "mansion", "elites": ["meiling", "sakuya_e", "koakuma"], "boss": "patchouli_b", "boss2": "flandre", "mobs3": ["inkpot", "scroll", "globe", "bookmark"]}},
		"intro": "天一直不亮。这么长的夜晚，正适合去红魔馆「借」几本书——顺便看看是谁干的好事。",
		"end": "境界拨回去了。魔理沙抱着一摞「借来」的书，在天亮前溜回了森林。",
		"end_normal": "辉夜的难题解完了，可天还是没亮。好像还有个更大的家伙躲在后面。"},
	"remilia": {"short": "蕾米莉亚", "name": "蕾米莉亚·斯卡蕾特", "title": "永远鲜红的幼月", "hearts": 4, "speed": 1.1, "dmg": 1.1, "start": "gungnir",
		"traits": "4 心 · 移动较快 · 蝙蝠系更强\n吸血：每打赢一个精英回复 1 心\n初始：神枪（贯穿 + 小蝙蝠）\n符卡：不夜城红（十字光柱）", "unlock": "用任意角色击败第三章的 Boss",
		"kit": {"start": "bat", "traits": "4 心 · 移动较快 · 蝙蝠系更强\n吸血：每打赢一个精英回复 1 心\n初始：绯红蝙蝠（自动追踪）\n符卡：吸血鬼之夜（敌弹变成蝙蝠）",
			"bombs": ["", "红蝙蝠「吸血鬼之夜」", "蝙蝠「吸血鬼横扫」", "红魔符「血腥灾厄」"]},
		"bombs": ["", "红符「不夜城红」", "红魔「绯红恶魔」", "「红色的幻想乡」"],
		"route": {
			1: {"name": "第一章 蔷薇庭院", "bg": "garden", "elites": ["meiling", "rumia", "wriggle"], "boss": "sakuya_r", "boss2": "yuuka", "mobs": ["fairy", "rose", "bigfairy", "bat"], "mobs2": ["wcan", "tulip", "hedge", "bee"], "mobs3": ["snail", "ladybug", "gargoyle", "rosefly"]},
			2: {"name": "第二章 地下密室", "bg": "cellar", "elites": ["patchouli", "koakuma", "medicine"], "boss": "flandre", "boss2": "satori", "mobs": ["plush", "book", "bigplush", "bat"], "mobs2": ["block", "key", "jackbox", "tcard"], "mobs3": ["tinman", "crayon", "rockhorse", "ball"]}},
		"intro": "夜晚长一点本来是好事。可月亮停着不动，命运也看不清了——这可不行。大小姐决定亲自出门问个明白。",
		"end": "天终于要亮了。蕾米莉亚撑开阳伞，慢悠悠地往家走：「夜晚还是有尽头的好，这样才会期待下一个。」",
		"end_normal": "辉夜认输了，月亮却还是停在那里。真正动手的人，藏在命运的缝隙后面。"},
	"mokou": {"short": "妹红", "name": "藤原妹红", "title": "蓬莱的人之形", "hearts": 3, "speed": 1.05, "dmg": 1.15, "start": "flame_claw",
		"traits": "3 心 · 浴火重生 2 次（心归零时回 2 心）\n初始：凤翼爪（近身火焰）\n符卡：凤翼天翔（火鸟群）\n火系亲和：燃烧爆炸范围 +25%", "unlock": "用两个不同的角色通关",
		"kit": {"start": "fire", "traits": "3 心 · 浴火重生 2 次（心归零时回 2 心）\n初始：凤凰火羽（点燃敌人）\n符卡：火焰大旋风（吸走敌弹）",
			"bombs": ["", "焰符「自灭火焰大旋风」", "不灭「不死鸟之尾」", "「凤凰附体」"]},
		"bombs": ["", "不死「凤翼天翔」", "蓬莱「凯风快晴」", "「不死鸟再诞」"],
		"route": {
			1: {"name": "第一章 人间之里", "bg": "village", "elites": ["mystia", "rumia", "kogasa"], "boss": "keine", "boss2": "sekibanki", "mobs": ["lantern", "fairy_red", "biglantern", "kedama"], "mobs2": ["daruma", "dango", "tanuki", "sparrow"], "mobs3": ["kite", "hanabi", "yatai", "geta"]},
			2: {"name": "第二章 白玉楼", "bg": "hakugyoku", "elites": ["youmu", "chen", "komachi"], "boss": "yuyuko", "boss2": "eiki", "mobs": ["ghost", "flutter", "bigghost", "wisp"], "mobs2": ["sensu", "ghostsword", "toro", "sakura"], "mobs3": ["ricebowl", "chime", "zenrock", "crane"]}},
		"intro": "满月不肯落下，慧音就一直变不回来。活了一千多年的人，对漫长的夜晚早就习惯了——可这一晚，得有人去结束它。",
		"end": "月亮落下去了。慧音头上的角不见了，正趴在桌上打瞌睡。妹红往炉子里添了一把火，等天亮。",
		"end_normal": "把辉夜揍了一顿，心情是好了不少，月亮却还是没动。看来这次真不是她干的。"},
	"renko": {"short": "莲子", "name": "宇佐见莲子", "title": "秘封俱乐部", "hearts": 4, "speed": 1.1, "dmg": 1.15, "start": "twin_star",
		"traits": "4 心 · 梅莉在镜像的位置同行，\n每章开始给你 1 层护身结界\n初始：秘封双星（两人一起射击）\n符卡：广重号（列车横穿战场）\n星屑系亲和：流星雨来得更快", "unlock": "击败终章的 Boss",
		"kit": {"start": "rift", "traits": "4 心 · 梅莉在镜像的位置同行，\n每章开始给你 1 层护身结界\n初始：境界裂隙（从敌人身边射出）\n符卡：境界线（横穿战场的裂缝）",
			"bombs": ["", "秘封「梦违科学世纪」", "秘封「鸟船遗迹」", "秘封「伊奘诺物质」"]},
		"bombs": ["", "秘封「广重36号」", "秘封「卯酉东海道」", "「科学世纪的少年少女」"],
		"route": {
			1: {"name": "第一章 莲台野", "bg": "rendaino", "elites": ["kogasa", "komachi", "mystia"], "boss": "sumireko", "boss2": "yoshika", "mobs": ["wisp", "skull", "jizo", "ghost"], "mobs2": ["sotoba", "higan", "tomb", "moth"], "mobs3": ["incense", "grabhand", "bigskull", "pinwheel"]},
			2: {"name": "第二章 守矢神社", "bg": "moriya", "elites": ["aya", "nitori", "hina"], "boss": "sanae", "boss2": "suwako", "mobs": ["frog", "fairy_red", "bigfrog", "crow"], "mobs2": ["wsnake", "gohei", "cog", "momiji"], "mobs3": ["suzu", "ema", "torii", "uchiwa"]}},
		"intro": "莲台野的墓前，梅莉看见了境界的裂缝。再睁开眼时，天上的星星都停在同一个时刻——凌晨两点三十分，一秒也不走。",
		"end": "两人在京都的咖啡馆里醒来，表针又开始走了。「呐，梅莉，刚才那个梦……」「我也梦到了哦。」桌上多了一枚没见过的旧铜钱。",
		"end_normal": "竹林里的公主也不知道时间停住的原因。莲子抬头看星星，还是两点三十分。「梅莉，你说谁能动得了境界？」"},
}

## 其他角色的 Boss 战前对话（没写的沿用灵梦的）。说话人 "me" = 自机
const TALKS_BY := {"marisa": {
	"wriggle": {"lines": [
		["boss", "又是你！上次用扫帚把我的萤火虫吹散了一地！"],
		["me", "那是起飞，不是打扫。"],
		["boss", "今晚天一直黑着，它们都累坏了。你还要从中间穿过去？"]],
	 "choices": [
		{"text": "「让一让，我赶时间。」", "op": "bomb", "reply": "虫子的愤怒，你尝尝看！"},
		{"text": "「给你带了蘑菇，算赔礼。」", "op": "money", "n": 15, "reply": "……它们说好吃。这个给你，但是气还没消！"}]},
	"koakuma": {"lines": [
		["boss", "魔理沙小姐！总算等到您了！逾期清单，一共四百三十七本！"],
		["me", "我记得是死后归还。"],
		["boss", "帕秋莉大人说，那就请您在这里死一下……我只是传话的！"]],
	 "choices": [
		{"text": "「那就看你能不能催得动。」", "op": "bomb", "reply": "请、请不要小看图书管理员！"},
		{"text": "「先还一本，行了吧。」", "op": "heal", "reply": "真的还了？！我去泡杯茶庆祝……不对！还有四百三十六本！"}]},
	"kagerou": {"lines": [
		["boss", "站住……呜，不是，你别站住，快走！不要看我！"],
		["me", "哇，好大的狼。这毛做成围巾一定很暖和。"],
		["boss", "你、你刚才说什么？！"]],
	 "choices": [
		{"text": "「开玩笑的，别咬我。」", "op": "bomb", "reply": "晚了！我现在很生气！"},
		{"text": "「掉下来的毛能给我一点吗？」", "op": "money", "n": 30, "reply": "掉毛的事不许说出去！……这是封口费，拿好！"}]},
	"seiran": {"lines": [
		["boss", "呀，来偷团子的？"],
		["me", "话别说得那么难听，是试吃。"],
		["boss", "试吃一串，要付十串的钱！"]],
	 "choices": [
		{"text": "「太黑了吧！」", "op": "bomb", "reply": "嫌贵就用子弹付！"},
		{"text": "「拿蘑菇跟你换。」", "op": "heal", "reply": "……这蘑菇能放进团子里吗？先收下了。"}]},
	"koishi": {"lines": [
		["boss", "魔法使的帽子，和我的好像。"],
		["me", "哇！你从哪冒出来的？"],
		["boss", "我刚才戴了一下你的帽子，你没有发现。"]],
	 "choices": [
		{"text": "「帽子可不外借。」", "op": "bomb", "reply": "真小气。你自己不是老借别人的吗？"},
		{"text": "「那你的也给我戴一下。」", "op": "heal", "reply": "好呀。……嗯，不太适合你。"}]},
	"iku": {"lines": [
		["boss", "请留步。前面在打雷。"],
		["me", "打雷的不就是你吗？"],
		["boss", "是的，所以前面在打雷。"]],
	 "choices": [
		{"text": "「比比谁更亮！」", "op": "bomb", "reply": "那么，请小心触电。"},
		{"text": "「羽衣借我挡挡雨？」", "op": "heal", "reply": "不外借。不过站到旁边来是可以的。"}]},
	"flandre": {"lines": [
		["boss", "啊，是魔理沙！又来借书吗？"],
		["me", "被你抢先说了。帕秋莉呢？"],
		["boss", "哮喘犯了，在睡觉。所以今晚图书馆由我来看门！"],
		["me", "……谁想出来的主意啊。书架还好吗？"],
		["boss", "还剩一半！来玩吧，我可是带了硬币的。"]],
	 "choices": [
		{"text": "「一枚可不够陪你玩哦。」", "op": "bomb", "reply": "那就两枚！不够的话，我再去敲存钱罐。"},
		{"text": "「剩下那一半书，我帮你保管。」", "op": "money", "n": 40, "reply": "好呀。这袋硬币也给你，本来就是要付玩耍费的。"}]},
	"eirin": {"lines": [
		["boss", "药柜的锁，换过了哦。"],
		["me", "我还什么都没说！"],
		["boss", "上个月少了三瓶，瓶子上沾着蘑菇粉。"],
		["me", "……先说正事。月亮不动了，是你们干的吧？"],
		["boss", "如果是我做的，不会留下这么明显的痕迹。不过，我也不能让你见公主。"]],
	 "choices": [
		{"text": "「那就只好硬闯了。」", "op": "bomb", "reply": "请便。急救箱我已经准备好了。"},
		{"text": "「药钱……先记账行不行？」", "op": "money", "n": 40, "reply": "倒过来付你试药的钱好了。副作用要记得告诉我。"}]},
	"rumia": {"lines": [
		["boss", "是那样吗～？黑白的，你看起来很好吃。"],
		["me", "我可是蘑菇味的，吃了会做怪梦哦。"],
		["boss", "怪梦也想试试～"]],
	 "choices": [
		{"text": "「那就先尝尝星星的味道。」", "op": "bomb", "reply": "哇，亮晶晶的～！"},
		{"text": "「给你蘑菇，放我过去。」", "op": "money", "n": 15, "reply": "唔，好苦……这个给你，换别的吃的！"}]},
	"daiyousei": {"lines": [
		["boss", "魔、魔理沙小姐！森林里的人偶今晚都怪怪的，请不要再往前了！"],
		["me", "人偶？那不就是爱丽丝家的吗。正好顺路去看看。"],
		["boss", "顺路……您明明是想去偷东西吧！"]],
	 "choices": [
		{"text": "「是借，不是偷。」", "op": "bomb", "reply": "借了不还就是偷呀——！"},
		{"text": "「你这小妖精还挺正直。」", "op": "heal", "reply": "诶、被夸奖了……不、不对！我还是要拦住您！"}]},
	"narumi": {"lines": [
		["boss", "魔理沙。今晚的森林不太对劲，蘑菇只长不谢。"],
		["me", "那不是好事吗？"],
		["boss", "时间停住的东西，不叫活着。我是地藏，这种事一眼就看得出来。"],
		["me", "所以我正要去让它动起来啊。让个路？"],
		["boss", "夜路危险。先让我看看你的魔力够不够走到头。"]],
	 "choices": [
		{"text": "「石头脑袋，接招！」", "op": "bomb", "reply": "石头脑袋可是夸奖。来吧。"},
		{"text": "「回来给你换条新围巾。」", "op": "heal", "reply": "……那就红色的。这个给你，路上保平安。"}]},
	"alice": {"lines": [
		["boss", "大半夜的吵吵闹闹，果然是你。"],
		["me", "哟，爱丽丝。你家人偶满森林乱飞，不管管吗？"],
		["boss", "月亮不对劲，它们的线全乱了。我正烦着呢——你来得正好，陪它们活动活动。"],
		["me", "拿我当沙包啊。行吧，赢了的话，上次那本魔导书借我。"]],
	 "choices": [
		{"text": "「火力就是正义，看好了。」", "op": "bomb", "reply": "还是老样子，一点都不优雅。"},
		{"text": "「打完请我喝茶。」", "op": "heal", "reply": "……茶可以。书，不行。"}]},
	"meiling": {"lines": [
		["boss", "呼……呼……"],
		["me", "睡得真香。那我就不打扰了——"],
		["boss", "哈！抓到了！又是你这个偷书贼！"]],
	 "choices": [
		{"text": "「门番醒着的时候更好打。」", "op": "bomb", "reply": "今天绝对不让你进去！"},
		{"text": "「我是来还书的。」", "op": "money", "n": 25, "reply": "真的？！……等等，你手里是空的啊！这是什么，过路费？"}]},
	"sakuya_e": {"lines": [
		["boss", "图书馆的常客。帕秋莉大人说了，今晚不借。"],
		["me", "我又没说要借，就是进去看看。"],
		["boss", "您每次都这么说。上次「看看」之后，少了十二本。"]],
	 "choices": [
		{"text": "「才十二本，小气。」", "op": "bomb", "reply": "那么，请连本带利地留下点什么吧。"},
		{"text": "「这次真的只看。」", "op": "heal", "reply": "……我姑且相信您一次。前提是您打得过我。"}]},
	"patchouli_b": {"lines": [
		["boss", "……又来了。老鼠。"],
		["me", "说谁老鼠呢。我是来查资料的，正经事。月亮的事你也在查吧？"],
		["boss", "查到了。昼与夜的境界被人挪动了。……书在那边，你不许碰。"],
		["me", "境界？那不就是那个隙间妖怪嘛。谢啦，书我也一起带走了。"],
		["boss", "……看来不把你烧一遍，是讲不通的。"]],
	 "choices": [
		{"text": "「比火力？我奉陪。」", "op": "bomb", "reply": "七曜的魔法，可不只有火。"},
		{"text": "「你哮喘好点没？别勉强。」", "op": "heal", "reply": "……多管闲事。咳。"}]},
	"tewi": {"lines": [
		["boss", "哎呀，魔法使小姐。竹林很大哦，要向导吗？"],
		["me", "你带的路谁敢走。我自己飞过去。"],
		["boss", "飞？那可是会撞上「幸运」的哦～"]],
	 "choices": [
		{"text": "「那就把幸运全打下来。」", "op": "bomb", "reply": "好凶好凶～"},
		{"text": "「幸运卖吗？便宜点。」", "op": "money", "n": 30, "reply": "先给你试用装！赢了再付钱哦。"}]},
	"reisen": {"lines": [
		["boss", "止步。今晚永远亭不接待客人。"],
		["me", "我找你们公主问点事。顺便看看药房有没有好东西。"],
		["boss", "果然是小偷……看着我的眼睛。你还分得清自己在往哪飞吗？"]],
	 "choices": [
		{"text": "「直线飞就行了，简单。」", "op": "bomb", "reply": "那就试试看，你的直线有多直。"},
		{"text": "「你眼睛真好看，借我研究一下？」", "op": "heal", "reply": "不、不借！真是的……"}]},
	"kaguya": {"lines": [
		["boss", "今晚的客人，是黑白的啊。永琳的药少了的话，就是你干的了。"],
		["me", "还没拿呢。先问正事：月亮是你们弄的？"],
		["boss", "很遗憾，这次不是。不过你要是能解开我的难题，我可以告诉你该去问谁。"],
		["me", "难题？我最擅长用火力解题了。"]],
	 "choices": [
		{"text": "「出题吧，公主殿下。」", "op": "bomb", "reply": "呵呵，可别把我的宝物烧坏了。"},
		{"text": "「解开了，宝物归我？」", "op": "money", "n": 40, "reply": "真贪心。这点零花钱先拿着。"}]},
	"suika": {"lines": [
		["boss", "哦，黑白的！来得正好，陪我喝一杯！"],
		["me", "你怎么在这种地方喝酒？"],
		["boss", "紫的地方，月亮近嘛。想过去？先赢过鬼再说。"]],
	 "choices": [
		{"text": "「一杯哪够，整壶拿来！」", "op": "heal", "reply": "哈哈哈！痛快！那就边喝边打！"},
		{"text": "「比力气？我可是靠火力的。」", "op": "bomb", "reply": "火力也是力气！来！"}]},
	"ran": {"lines": [
		["boss", "魔法使。这里不是你该来的地方。"],
		["me", "我找你主人。她把夜晚弄得这么长，害我……呃，多借了好多书。"],
		["boss", "……那不是好事吗。请回吧。"]],
	 "choices": [
		{"text": "「好事也得问清楚。」", "op": "bomb", "reply": "那就没办法了。"},
		{"text": "「你的尾巴借我当枕头？」", "op": "heal", "reply": "……失礼。但，谢谢夸奖。"}]},
	"yukari": {"lines": [
		["boss", "哎呀，来的不是灵梦，是你呀。真稀奇。"],
		["me", "那个巫女估计还在睡。喂，夜晚是你弄长的吧？"],
		["boss", "只是把昼夜的境界挪了一点点。你不也趁机做了不少「好事」吗？"],
		["me", "那是两码事。天不亮，蘑菇都不长了。给我拨回去。"],
		["boss", "呵呵，为了蘑菇啊。那就用你最得意的那一招，说服我看看？"]],
	 "choices": [
		{"text": "「正合我意。极限火花！」", "op": "bomb", "reply": "来吧，让我看看人类的魔法能照亮多少境界。"},
		{"text": "「打完请我喝酒。」", "op": "heal", "reply": "酒可以。不过你顺走的酒器，要先还回来哦。"}]},
	"okina": {"lines": [
		["boss", "欢迎，魔法使。你背后的门，我可是借用过好几次了。"],
		["me", "怪不得最近总觉得后背凉飕飕的。夜晚是你弄长的？"],
		["boss", "动手的是紫。我只是替她看着场子，她睡着了。"],
		["me", "那你替她把境界拨回去不就行了？"],
		["boss", "白白拨回去多没意思。你从别人那里「借」来的魔法，演一场给我看。"]],
	 "choices": [
		{"text": "「看好了，这招没借过！」", "op": "bomb", "reply": "口气不小。那就从正面放给我看！"},
		{"text": "「先还我后背的租金。」", "op": "heal", "reply": "哈哈，有道理。这点精神力就算租金吧。"}]},
}, "remilia": {
	"wriggle": {"lines": [
		["boss", "吸、吸血鬼！这片花园的虫子归我管，不许你欺负它们！"],
		["me", "这片花园归我。上面的虫子，自然也归我。"],
		["boss", "欸？那、那我也归你吗？"]],
	 "choices": [
		{"text": "「不要。你会咬坏蔷薇。」", "op": "bomb", "reply": "我们只吃蚜虫的！太过分了！"},
		{"text": "「让它们飞一会儿，我要看灯。」", "op": "heal", "reply": "……好看吧？好看也要打！"}]},
	"medicine": {"lines": [
		["boss", "地下室里有好多没人玩的玩具。它们都在哭，你听不见吗？"],
		["me", "那是我妹妹玩剩的。没坏已经是奇迹了。"],
		["boss", "果然！我和苏儿要替它们报仇！"]],
	 "choices": [
		{"text": "「小小的人偶，口气倒不小。」", "op": "bomb", "reply": "毒可不分大小！"},
		{"text": "「那你带几个回去吧。」", "op": "money", "n": 25, "reply": "真的？！……谢谢。口袋里的硬币给你，仇还是要报的！"}]},
	"kagerou": {"lines": [
		["boss", "这股气味……是吸血鬼？糟了，偏偏是现在这副样子。"],
		["me", "狼女啊。月亮这么好，躲在竹子后面做什么？"],
		["boss", "就是因为月亮太好了才躲着的！"]],
	 "choices": [
		{"text": "「夜之眷属要抬头挺胸。」", "op": "bomb", "reply": "说得轻巧！那就让你看看我的牙！"},
		{"text": "「红魔馆的浴室借你梳毛。」", "op": "heal", "reply": "……真的可以吗？那打完再去！"}]},
	"seiran": {"lines": [
		["boss", "这么晚还有客人。红色的团子，要不要？"],
		["me", "红色的？是用什么染的？"],
		["boss", "是浆果啦！别用那种眼神看我的杵！"]],
	 "choices": [
		{"text": "「真扫兴。陪我玩一会儿吧。」", "op": "bomb", "reply": "玩可以，别弄脏我的摊子！"},
		{"text": "「包十串，给咲夜带回去。」", "op": "heal", "reply": "谢谢惠顾！这一串算送的！"}]},
	"koishi": {"lines": [
		["boss", "姐姐说，你家地下室也住着一个妹妹。"],
		["me", "……你见过芙兰？"],
		["boss", "见过哦。我们经常一起玩，她没跟你说吗？"]],
	 "choices": [
		{"text": "「有不认识的家伙进了我家？！」", "op": "bomb", "reply": "每天都进去呀，没有人发现。"},
		{"text": "「……她玩得开心吗？」", "op": "heal", "reply": "很开心。她说姐姐最近常来看她。"}]},
	"iku": {"lines": [
		["boss", "晚上好。空气里有一点铁锈味，原来是您。"],
		["me", "天上的使者，也会迷路到这种缝隙里来？"],
		["boss", "云停住了，我只能随波逐流。请多包涵。"]],
	 "choices": [
		{"text": "「那就跳一支舞给我看。」", "op": "bomb", "reply": "龙宫的舞，会有一点麻。"},
		{"text": "「站着不累吗？坐吧。」", "op": "heal", "reply": "承蒙关照。您也请歇一歇。"}]},
	"meiling": {"lines": [
		["boss", "呼……呼……啊！大、大小姐！我没有睡着！"],
		["me", "我什么都没说。门开一下，我要出去。"],
		["boss", "可是咲夜小姐交代过，今晚谁都不许出门，尤其是您……"]],
	 "choices": [
		{"text": "「门番的考试，现在开始。」", "op": "bomb", "reply": "是！那我就不客气了！"},
		{"text": "「让我过去，睡觉的事我不说。」", "op": "money", "n": 25, "reply": "呜……这是我攒的私房钱，请您也别说这个……但是架还是要打的！"}]},
	"rumia": {"lines": [
		["boss", "是那样吗～？红红的，看起来像糖葫芦。"],
		["me", "我是吃人的那一边。看清楚再说话。"],
		["boss", "那我们一起去吃人吧～"]],
	 "choices": [
		{"text": "「没空，下次吧。」", "op": "bomb", "reply": "下次的话，我现在就饿了～！"},
		{"text": "「给你红茶，自己玩去。」", "op": "heal", "reply": "好苦——！……不过暖暖的。"}]},
	"yuuka": {"lines": [
		["me", "谁允许你站在我家的蔷薇中间的？"],
		["boss", "花允许的。它们说，已经很多个晚上没见到太阳了。"],
		["me", "太阳不出来正好。这里是吸血鬼的庭院。"],
		["boss", "可是，花会枯的哦。让花枯掉的家伙，不管是谁，我都会好好欺负一顿。"],
		["me", "哼。夜晚又不是我弄停的，我正要去抓那个家伙。"]],
	 "choices": [
		{"text": "「先教教你做客的规矩。」", "op": "bomb", "reply": "好呀。我也教教你，花是怎么开的。"},
		{"text": "「事情办完，允许你来赏花。」", "op": "heal", "reply": "真是大方的小姑娘。这朵送你，别在帽子上吧。"}]},
	"sakuya_r": {"lines": [
		["boss", "大小姐，夜深了。请回房间。"],
		["me", "夜已经深了好几个晚上了，咲夜。你不觉得奇怪吗？"],
		["boss", "正因为奇怪，才不能让您出门。外面的事，交给我去查就好。"],
		["me", "命运看不清的时候，要自己走过去看。让开。"],
		["boss", "……那么，至少请让我确认，您今晚的状态是万全的。"]],
	 "choices": [
		{"text": "「好好看着你的主人。」", "op": "bomb", "reply": "是。请恕我全力以赴。"},
		{"text": "「回来以后要喝红茶。」", "op": "heal", "reply": "已经备好了。先请您用这一杯。"}]},
	"patchouli": {"lines": [
		["boss", "蕾米。你来地下做什么，出口在上面。"],
		["me", "底下在晃。芙兰醒了吧？"],
		["boss", "月亮停住以后，她就一直很兴奋。我正在加固结界……你现在下去，只会让她更闹。"]],
	 "choices": [
		{"text": "「妹妹的事，当然要姐姐去。」", "op": "bomb", "reply": "……每次都这么说。先证明你不会被她打飞。"},
		{"text": "「帕琪，你脸色好差。」", "op": "heal", "reply": "熬夜而已。咳……拿着，这个护符你用得上。"}]},
	"koakuma": {"lines": [
		["boss", "大小姐！请别往前走了，书架全都倒下来了——"],
		["me", "那你就快点收拾。"],
		["boss", "收拾一排倒两排啊！而且帕秋莉大人说，谁也不许过去！"]],
	 "choices": [
		{"text": "「那就连你一起收拾。」", "op": "bomb", "reply": "诶诶诶？！我、我也是恶魔，不会轻易认输的！"},
		{"text": "「掉在地上的零钱是谁的？」", "op": "money", "n": 25, "reply": "是借书的逾期费……大小姐请收好，别告诉帕秋莉大人是我弄丢的。"}]},
	"satori": {"lines": [
		["me", "……我家的地下室里，什么时候多了个客人？"],
		["boss", "「谁放进来的，咲夜在干什么」。打扰了，斯卡蕾特小姐。是这里的墙和地底通了。"],
		["me", "读别人的心可不礼貌。芙兰呢？"],
		["boss", "在和我家的猫玩。她心里很高兴，请放心。……我来是因为夜晚停了，宠物们都睡不着。"],
		["me", "真巧，我也正要去解决这件事。"],
		["boss", "「让她见识一下谁才是夜晚的主人」。……好的，那就请吧。"]],
	 "choices": [
		{"text": "「那你也该读到结局了。」", "op": "bomb", "reply": "读到了。不过，心里想的和实际发生的，常常不一样。"},
		{"text": "（在心里想着：红茶要加几块糖）", "op": "heal", "reply": "……两块，谢谢。您比传闻中体贴呢。"}]},
	"flandre": {"lines": [
		["boss", "姐姐！你终于来了。夜晚好长好长，我都玩坏三个房间了。"],
		["me", "看得出来。芙兰，回去睡觉。"],
		["boss", "可是天一直不亮呀。天不亮，就还是玩的时间对吧？"],
		["me", "……我正要去让天亮起来。"],
		["boss", "那在你走之前，陪我玩一局。只玩一局，不会弄坏姐姐的——大概。"]],
	 "choices": [
		{"text": "「就一局。认真来吧。」", "op": "bomb", "reply": "哇！最喜欢姐姐了！"},
		{"text": "「赢了的话，带你去看日出。」", "op": "heal", "reply": "真的？……我们两个都会烧焦的吧？哈哈，好啊！"}]},
	"tewi": {"lines": [
		["boss", "哎呀，好气派的小姐。竹林向导，一次只要一百钱哦。"],
		["me", "我能看见命运。你带的路，尽头是个坑。"],
		["boss", "……切。那就走另一条，尽头是我。"]],
	 "choices": [
		{"text": "「两条都不走，我走直线。」", "op": "bomb", "reply": "直线上也有陷阱哦～！"},
		{"text": "「你的命运是把钱交出来。」", "op": "money", "n": 30, "reply": "怎、怎么被你说中了！"}]},
	"reisen": {"lines": [
		["boss", "吸血鬼？永远亭不供应血液，请回吧。"],
		["me", "兔子的血我也喝不惯。让你们主人出来说话。"],
		["boss", "……看着我的眼睛。红色的眼睛，可不是只有您有。"]],
	 "choices": [
		{"text": "「我的更红。」", "op": "bomb", "reply": "那就比比看，谁先移开视线。"},
		{"text": "「波长这么乱，你也几天没睡了吧。」", "op": "heal", "reply": "……请、请不要突然关心我。拿着，提神用的。"}]},
	"eirin": {"lines": [
		["boss", "吸血鬼的贫血，我这里也能治。"],
		["me", "本小姐是来问罪的，不是来看病的。"],
		["boss", "月亮的事吗？很遗憾，今晚我也是被害人。月亮不走，药都熬不成时候。"],
		["me", "哼。那就让开，我去问你家的公主。"],
		["boss", "公主已经休息了。会客时间，由我来决定。"]],
	 "choices": [
		{"text": "「命运说，你会让路的。」", "op": "bomb", "reply": "那就来验证一下。月之头脑，还没算错过。"},
		{"text": "「……贫血的药，拿一份来。」", "op": "heal", "reply": "番茄味的。别告诉别人是我给的。"}]},
	"kaguya": {"lines": [
		["boss", "稀客。五百岁的小姑娘，来我这里撒娇吗？"],
		["me", "论年纪我比不过你，论气派可不会输。月亮是你弄停的？"],
		["boss", "今晚不是我。不过难得有客人听得懂「永远」是什么滋味，陪我解三道题吧。"],
		["me", "我不解题。我只改写答案。"]],
	 "choices": [
		{"text": "「答案就是我赢。」", "op": "bomb", "reply": "真是任性的解法。我喜欢。"},
		{"text": "「宝物我要带回去给妹妹玩。」", "op": "money", "n": 40, "reply": "那孩子会玩坏的吧？先拿这个去哄她。"}]},
	"suika": {"lines": [
		["boss", "咦，是红魔馆的小鬼。"],
		["me", "「鬼」这个字，请加上「吸血」两个字再说。"],
		["boss", "那可不行，真正的鬼就在你眼前呢！"]],
	 "choices": [
		{"text": "「让你见识谁才配叫鬼。」", "op": "bomb", "reply": "好！就是要这股劲头！"},
		{"text": "「……酒里有没有红酒？」", "op": "heal", "reply": "葫芦里只有清酒哦。喏，尝尝！"}]},
	"ran": {"lines": [
		["boss", "红魔馆的主人。这里不接待吸血鬼。"],
		["me", "没有邀请就进不来，是人类编的故事。我想进就进。"],
		["boss", "……那么，由我来充当门槛吧。"]],
	 "choices": [
		{"text": "「那我就踩过去。」", "op": "bomb", "reply": "请小心脚下。"},
		{"text": "「你主人使唤人比我还狠。」", "op": "heal", "reply": "……这句话，我就当没听见。"}]},
	"yukari": {"lines": [
		["boss", "哎呀，吸血鬼小姐。夜晚变长了，你应该最高兴才对呀。"],
		["me", "起初是。可是没有尽头的夜晚，就没有命运可看了。"],
		["boss", "呵呵，原来是无聊了。"],
		["me", "是你把昼夜的境界挪开的吧。把它放回去，我要一个会结束的夜晚。"],
		["boss", "那就让我看看，你的命运里有没有「赢」这个字。"]],
	 "choices": [
		{"text": "「现在就写给你看。」", "op": "bomb", "reply": "好气势。那么——美丽地、残酷地，来吧。"},
		{"text": "「打完来喝茶。咲夜泡的。」", "op": "heal", "reply": "一言为定。点心要和果子哦。"}]},
	"okina": {"lines": [
		["boss", "坐下说话吧，吸血鬼。啊，抱歉，椅子只有我这一把。"],
		["me", "我的城里有更好的椅子。隙间妖怪躲到哪里去了？"],
		["boss", "在睡觉。长夜太长，连它的主人都撑不住了。"],
		["me", "没有主人的夜晚？那就由我收下，再让它结束。"],
		["boss", "口气像个王。那就看看，你有没有坐在这里的资格。"]],
	 "choices": [
		{"text": "「椅子归我，你站着。」", "op": "bomb", "reply": "有意思！那就凭本事来坐坐看！"},
		{"text": "「先上茶。客人还没坐稳呢。」", "op": "heal", "reply": "呵呵，礼数周到。对有礼的客人，我一向大方。"}]},
}, "mokou": {
	"kogasa": {"lines": [
		["boss", "恨～呀～！……咦，怎么是你，吓不到的人。"],
		["me", "一千年里被吓过的次数，早就用完了。"],
		["boss", "村里人都睡了，今晚一个都没吓到，我好饿……"]],
	 "choices": [
		{"text": "「那我也不能站着让你吓。」", "op": "bomb", "reply": "那就打到你吓一跳为止！"},
		{"text": "「笋子吃不吃？」", "op": "heal", "reply": "吃！……可是伞吃笋子填不饱肚子呀！"}]},
	"komachi": {"lines": [
		["boss", "哟，永远不坐船的客人。今天怎么走到这边来了？"],
		["me", "找月亮路过。你不划船，跑来这里偷懒？"],
		["boss", "没有客人嘛。夜晚停着，魂都不肯动身。"]],
	 "choices": [
		{"text": "「那我来给你找点活干。」", "op": "bomb", "reply": "哎哎，我最怕干活了！"},
		{"text": "「船费先给你存着？」", "op": "money", "n": 30, "reply": "别别，存一千年会烂掉的。倒找你一点，换你别跟四季大人说。"}]},
	"kagerou": {"lines": [
		["boss", "妹红小姐？太好了，是熟人……不对，熟人才更不能看！"],
		["me", "你每个月不都这样吗，早看惯了。"],
		["boss", "以前一晚就结束了！这次怎么都不结束！"]],
	 "choices": [
		{"text": "「活动活动就舒服了。」", "op": "bomb", "reply": "那我就不客气了，你反正打不死！"},
		{"text": "「过来，给你烤烤火。」", "op": "heal", "reply": "别烧到毛就行……呼，好暖和。"}]},
	"seiran": {"lines": [
		["boss", "啊，烤鳗鱼摊的常客！要不要换换口味？"],
		["me", "你把摊子摆到竹林里，永远亭那边知道吗？"],
		["boss", "……你不说，他们就不知道。"]],
	 "choices": [
		{"text": "「那就看我心情了。」", "op": "bomb", "reply": "想封口？那就先让你开不了口！"},
		{"text": "「借你的火，帮我烤一下。」", "op": "heal", "reply": "团子还能烤着吃？！……真香！"}]},
	"koishi": {"lines": [
		["boss", "你活了好久好久。那你记得我吗？"],
		["me", "……不记得。我们见过？"],
		["boss", "见过五次哦。每次你都这么说。"]],
	 "choices": [
		{"text": "「这次一定记住。」", "op": "bomb", "reply": "上次你也是这么说的。来吧！"},
		{"text": "「第六次了，坐下烤个火吧。」", "op": "heal", "reply": "好温暖。这次说不定真的能记住呢。"}]},
	"iku": {"lines": [
		["boss", "请不要在这里点火，云会散的。"],
		["me", "散了不是正好？月亮就看得见了。"],
		["boss", "散了的话，我就没有地方站了。"]],
	 "choices": [
		{"text": "「那你飘着吧。」", "op": "bomb", "reply": "您真不会读气氛呢。"},
		{"text": "「好吧，火先收小一点。」", "op": "heal", "reply": "谢谢。作为回礼，请暖暖身子。"}]},
	"mystia": {"lines": [
		["boss", "夜盲啦～夜盲啦～今晚的客人看不见路啦～"],
		["me", "我自己就是灯。老板娘，今晚没出摊？"],
		["boss", "天不亮就收不了摊，收不了摊就进不了货！我唱歌发泄一下不行吗！"]],
	 "choices": [
		{"text": "「那我陪你唱一段。」", "op": "bomb", "reply": "跑调了可不许怪我！"},
		{"text": "「上次的八目鳗钱还你。」", "op": "heal", "reply": "哎？你居然记得！……那送你一串，趁热吃。"}]},
	"rumia": {"lines": [
		["boss", "是那样吗～？你闻起来像烤肉。"],
		["me", "我自己就是烤肉的那团火。咬一口试试？"],
		["boss", "好烫好烫——！"]],
	 "choices": [
		{"text": "「让开，烫伤我不负责。」", "op": "bomb", "reply": "那就先把火吹灭～！"},
		{"text": "「给你烤个红薯，去一边吃。」", "op": "money", "n": 15, "reply": "红薯！……这个亮晶晶的跟你换～"}]},
	"sekibanki": {"lines": [
		["me", "喂，那边披斗篷的。这么晚了，村里人都关门了。"],
		["boss", "我、我就是村里人。普通的、路过的村里人。"],
		["me", "你的头，刚才比身体先转过来。"],
		["boss", "……你看见了？你看见了吧？"],
		["me", "我什么没见过。你混你的，我走我的。"],
		["boss", "不行。被看见了，就得让你忘掉！"]],
	 "choices": [
		{"text": "「你那几颗头，数得过来吗？」", "op": "bomb", "reply": "少、少瞧不起人！九颗我都数得过来！"},
		{"text": "「我不会说出去的。我也不算人。」", "op": "money", "n": 30, "reply": "……真的？那，这个算封口费。但是架还是要打，做给别人看。"}]},
	"keine": {"lines": [
		["boss", "妹红……别过来。今晚的满月，太久了。"],
		["me", "角都长出来好几个晚上了吧。头疼吗？"],
		["boss", "幻想乡的历史一下子全涌进来，停不下来……我怕伤到村里的人。"],
		["me", "那就冲我来。反正我打不坏。"],
		["boss", "……你总是这样说。那么，请你撑住。"]],
	 "choices": [
		{"text": "「把力气全撒出来，就舒服了。」", "op": "bomb", "reply": "对不起……我要上了！"},
		{"text": "「等天亮了，请我喝酒。」", "op": "heal", "reply": "……好。说定了，你可不许不回来。"}]},
	"youmu": {"lines": [
		["boss", "站住。这里是白玉楼，活人不得入内。"],
		["me", "我算不算活人，你可以先查查看。"],
		["boss", "……没有寿命？你、你是那种斩不死的人？"]],
	 "choices": [
		{"text": "「斩斩看就知道了。」", "op": "bomb", "reply": "妖怪所锻造的这把楼观剑，斩不断的东西几乎没有！"},
		{"text": "「你后面飘着一团东西。」", "op": "heal", "reply": "那是我的半身！请不要突然吓人……不对，这是我自己……"}]},
	"chen": {"lines": [
		["boss", "喵！不许再往前走了！蓝大人叫我看着这里！"],
		["me", "蓝？八云家的狐狸。她让你看什么？"],
		["boss", "看……看有没有奇怪的人！你就很奇怪！"]],
	 "choices": [
		{"text": "「眼光不错。」", "op": "bomb", "reply": "哼哼，那我就把你赶出去！"},
		{"text": "「火堆边暖和，要不要过来坐？」", "op": "money", "n": 25, "reply": "……就、就坐一下下。这个给你，不许告诉蓝大人。"}]},
	"eiki": {"lines": [
		["boss", "藤原妹红。你终于到这里来了。"],
		["me", "阎魔大人？你不在彼岸坐着，跑来别人家院子里干什么。"],
		["boss", "夜晚停住以后，死者不再过河，法庭空了。所以我来找平时不会上法庭的人。"],
		["me", "……我这辈子都不会上你的法庭。"],
		["boss", "正因为如此，才要在活着的时候审。你，活得太久，又活得太随便了。"]],
	 "choices": [
		{"text": "「说教等天亮了再听。」", "op": "bomb", "reply": "果然没有悔改之心。那么，现在开庭！"},
		{"text": "「我最近有在给迷路的人带路。」", "op": "heal", "reply": "嗯，这一条已经记在功德里了。……但是，该审的还是要审。"}]},
	"yuyuko": {"lines": [
		["boss", "哎呀，稀客。永远不会来这里的人，居然自己走上来了。"],
		["me", "放心，不是来住的。月亮停住了，你这儿的死人倒是挺精神。"],
		["boss", "是呀，夜晚不结束，大家都舍不得回去睡。赏花的客人太多，点心都不够了。"],
		["me", "这事和你有关吗？"],
		["boss", "和我的老朋友有关。不过，我想先看看——死不了的火，会不会引来我的蝴蝶。"]],
	 "choices": [
		{"text": "「来吧，看谁先烧完。」", "op": "bomb", "reply": "呵呵，真是热闹的夜晚。"},
		{"text": "「你那些蝴蝶，别靠太近。」", "op": "heal", "reply": "担心它们吗？你是个温柔的人呢。"}]},
	"tewi": {"lines": [
		["boss", "啊，是护卫小姐。今天不送人看病，改送自己呀？"],
		["me", "送你家公主一程。"],
		["boss", "哎呀哎呀，又要拆房子了。修理费先付一下吧？"]],
	 "choices": [
		{"text": "「记在辉夜账上。」", "op": "bomb", "reply": "那边的账早就记满啦！"},
		{"text": "「坑是你挖的吧，我差点掉进去。」", "op": "money", "n": 30, "reply": "差点就是没掉嘛！封口费给你～"}]},
	"reisen": {"lines": [
		["boss", "又是您……公主今晚说了，想安静赏月。"],
		["me", "月亮有什么好赏的，都挂了几个晚上了。"],
		["boss", "其实我也这么觉得……不、不行！我还是得拦您！"]],
	 "choices": [
		{"text": "「知道你为难。来吧。」", "op": "bomb", "reply": "失礼了！"},
		{"text": "「村里的药，谢了。」", "op": "heal", "reply": "……那是师匠的功劳。不过，您能这么说我很高兴。"}]},
	"eirin": {"lines": [
		["boss", "公主今晚不见客。尤其是你。"],
		["me", "谁要见那家伙。我来问月亮的事。"],
		["boss", "……你会好好问问题，看来事情真的不小。"],
		["me", "你这话什么意思。"]],
	 "choices": [
		{"text": "「打一场再问，也一样。」", "op": "bomb", "reply": "说得也是。反正你我都有的是时间。"},
		{"text": "「慧音也被月亮害惨了。」", "op": "heal", "reply": "是吗。那么这瓶安神药，你带回去给她。"}]},
	"kaguya": {"lines": [
		["boss", "来得真晚。茶都凉了第三遍了。"],
		["me", "你知道我要来？"],
		["boss", "夜晚这么长，你除了我这里还能去哪儿。"],
		["me", "少废话。月亮是你弄停的吧，跟当年一样。"],
		["boss", "这次真不是我。……不过，你肯信吗？"],
		["me", "不信。"],
		["boss", "呵呵，那就老规矩。"]],
	 "choices": [
		{"text": "「今晚也杀到天亮。」", "op": "bomb", "reply": "天要是会亮就好了。来吧，妹红。"},
		{"text": "「赢了你就告诉我是谁干的。」", "op": "money", "n": 40, "reply": "可以呀。零花钱也先给你，免得你哭着回去。"}]},
	"suika": {"lines": [
		["boss", "喔，不会死的那位！你最适合陪我喝到天亮了。"],
		["me", "天就是不亮，我才来的。"],
		["boss", "唔……那可伤脑筋。我还没喝够呢。"]],
	 "choices": [
		{"text": "「喝完这壶，就让路。」", "op": "heal", "reply": "一言为定！鬼是不会说谎的！"},
		{"text": "「烧酒，会着火哦。」", "op": "bomb", "reply": "那才叫好酒！来吧！"}]},
	"ran": {"lines": [
		["boss", "藤原妹红。紫大人交代过，对你不必留手。"],
		["me", "因为留手也没用？"],
		["boss", "因为你不会介意。"]],
	 "choices": [
		{"text": "「说得对，别客气。」", "op": "bomb", "reply": "那么，失礼了。"},
		{"text": "「你家的猫在白玉楼乱跑。」", "op": "heal", "reply": "橙？！……多谢告知。她没有受伤吧？"}]},
	"yukari": {"lines": [
		["boss", "哎呀，永远活着的人，也会嫌一个夜晚太长吗？"],
		["me", "我不嫌。村里有个人嫌。"],
		["boss", "那位半兽的老师呀。真没想到，你会为了别人跑到这里。"],
		["me", "……少啰嗦。把昼夜的境界放回去。"],
		["boss", "生与死的境界你已经没有了。那就用昼与夜的，陪你烧一场吧。"]],
	 "choices": [
		{"text": "「把这片缝隙也点着。」", "op": "bomb", "reply": "呵呵，别烫到我的被子哦。"},
		{"text": "「烧完了你请客。」", "op": "heal", "reply": "行呀。烤八目鳗怎么样？"}]},
	"okina": {"lines": [
		["boss", "不死的人啊。你的生命力，从背后看简直是一座烧不完的炉子。"],
		["me", "别站在别人背后说话。境界是你挪的？"],
		["boss", "是紫。她睡着了，我来替她收场。"],
		["me", "那就收啊。村里有人等着天亮。"],
		["boss", "为了别人而来的人，跳起舞来最好看。来，让我看看你的火。"]],
	 "choices": [
		{"text": "「小心连门一起烧掉。」", "op": "bomb", "reply": "门有的是。尽管烧！"},
		{"text": "「先借我烤烤手。」", "op": "heal", "reply": "本来就是你的火，拿去吧。"}]},
}, "renko": {
	"mystia": {"lines": [
		["boss", "客人，要不要来一串八目鳗？对夜里看路很有好处哦。"],
		["me", "墓地里开烤鳗鱼摊，客人是谁啊？"],
		["boss", "不挑客人嘛。不过听了我的歌，可能会什么都看不见。"]],
	 "choices": [
		{"text": "「看不见我也知道现在几点。」", "op": "bomb", "reply": "那就让你连几点都听不出来～♪"},
		{"text": "「梅莉也要一串，两串！」", "op": "heal", "reply": "好嘞！……吃饱了吧？那该我唱歌了～♪"}]},
	"hina": {"lines": [
		["boss", "请不要靠近我，厄会传染给你们的。"],
		["me", "厄运的载体……梅莉，能看见吗？"],
		["boss", "她能看见？那更不能过来了。请马上回头。"]],
	 "choices": [
		{"text": "「我们倒霉惯了，不差这点。」", "op": "bomb", "reply": "……那我只好用力把你们推回去了。"},
		{"text": "「刚才捡到的硬币，也算厄吗？」", "op": "money", "n": 25, "reply": "算。所以你最好快点花掉。……还有，回去的路在后面。"}]},
	"kagerou": {"lines": [
		["boss", "人、人类！两个！别看这边，现在不方便！"],
		["me", "梅莉快看，是狼人！满月变身是真的！"],
		["boss", "都说了别看！也别记笔记！"]],
	 "choices": [
		{"text": "「能不能吼一声来听听？」", "op": "bomb", "reply": "呜——！你满意了吧！"},
		{"text": "「梅莉说，毛色很漂亮。」", "op": "heal", "reply": "……是、是吗？谢谢。但是笔记要交出来！"}]},
	"seiran": {"lines": [
		["boss", "人类的客人，还是两位！赏月团子，半价！"],
		["me", "月亮上的兔子真的会捣年糕啊，梅莉！"],
		["boss", "在月亮上捣的是药，团子是到了地上才学的。"]],
	 "choices": [
		{"text": "「能让我们看看那根杵吗？」", "op": "bomb", "reply": "看可以，要用身体来感受哦！"},
		{"text": "「两串，谢谢。」", "op": "heal", "reply": "好嘞！吃饱了再走夜路。"}]},
	"koishi": {"lines": [
		["boss", "那边那位姐姐，一直在看我呢。"],
		["me", "哪里？我什么都没……啊，真的有人。"],
		["boss", "你们俩真好。一个看得见路，一个看得见我。"]],
	 "choices": [
		{"text": "「秘封俱乐部，欢迎新社员。」", "op": "bomb", "reply": "入社考试是打架吗？好呀！"},
		{"text": "「拍张合照留念吧。」", "op": "heal", "reply": "拍了也会忘记的哦。不过，我很高兴。"}]},
	"iku": {"lines": [
		["boss", "两位是从外面的世界来的吧。这里的气压不适合人类。"],
		["me", "梅莉，她的披肩在自己发光！是静电吗？"],
		["boss", "是羽衣。请不要用手摸，会麻。"]],
	 "choices": [
		{"text": "「就摸一下！」", "op": "bomb", "reply": "我提醒过您了。"},
		{"text": "「请问哪边是出口？」", "op": "heal", "reply": "再往前就是。走之前，请先歇一会儿。"}]},
	"kogasa": {"lines": [
		["boss", "恨～呀～！"],
		["me", "……梅莉，你看，会说话的雨伞。"],
		["boss", "被、被观察了？！应该先被吓到才对吧！"]],
	 "choices": [
		{"text": "「哇、好可怕（棒读）。」", "op": "bomb", "reply": "一点感情都没有！气死我啦！"},
		{"text": "「你的构造好有趣，能看看吗？」", "op": "heal", "reply": "诶……还是第一次有人说我有趣……"}]},
	"komachi": {"lines": [
		["boss", "哦？半夜来墓地散步，两位胆子不小。"],
		["me", "你看得见她？"],
		["boss", "当然。不过你俩的寿命，刻度写得不太一样……唔，不是这个时代的？"]],
	 "choices": [
		{"text": "「死神也会好奇？」", "op": "bomb", "reply": "会啊，好奇的时候就不用上班了。来，陪我打一场。"},
		{"text": "「渡河要多少钱？只是调查。」", "op": "money", "n": 20, "reply": "哈哈，活人不收。这几文算我请你们的。"}]},
	"yoshika": {"lines": [
		["boss", "站——住——！前面是……是什么来着？"],
		["me", "墓地。你在看守墓地吧。"],
		["boss", "对！墓地！我是守墓的！……你是谁来着？"],
		["me", "僵尸。关节僵硬，短期记忆缺失，体温等于室温。梅莉，快记下来！"],
		["boss", "梅莉……好吃吗？"]],
	 "choices": [
		{"text": "「不好吃！离她远点！」", "op": "bomb", "reply": "那就先吃你——！"},
		{"text": "「给，合成饭团。」", "op": "heal", "reply": "没有味道！但是好吃！……这个给你！是、是谁给我的来着？"}]},
	"sumireko": {"lines": [
		["boss", "站住！这一带的秘密，是我秘封俱乐部先发现的！"],
		["me", "……秘封俱乐部？"],
		["boss", "没错！初代会长，宇佐见堇子！怎么样，吓到了吧！"],
		["me", "我姓宇佐见。宇佐见莲子。也是秘封俱乐部的。"],
		["boss", "……哈？！等等，我可没批准过新会员！"],
		["me", "梅莉，她好像真的是「初代」。"]],
	 "choices": [
		{"text": "「那就请前辈指教了。」", "op": "bomb", "reply": "好，入会考试现在开始！超能力可是很严格的！"},
		{"text": "「前辈，墓地里太冷了，早点回家。」", "op": "heal", "reply": "用不着你操心！……这个暖宝宝给你，我还有。"}]},
	"aya": {"lines": [
		["boss", "您好，我是清廉正直的射命丸。请问两位从哪里来？"],
		["me", "京都。坐五十三分钟的车就到东京的那种。"],
		["boss", "五十三分钟？我飞过去也差不多。不过这条新闻可以上头版！"]],
	 "choices": [
		{"text": "「要登的话，请写对名字。」", "op": "bomb", "reply": "当然！为了照片好看，请摆出打架的姿势！"},
		{"text": "「稿费呢？」", "op": "money", "n": 25, "reply": "哎呀，真会做生意。预付一点吧。"}]},
	"nitori": {"lines": [
		["boss", "嘘——你看不见我，你看不见我……"],
		["me", "光线在你周围弯折了。是超材料吗？"],
		["boss", "咿？！你、你怎么知道的！人类的技术已经到这一步了吗！"]],
	 "choices": [
		{"text": "「在我们那儿，这是旧技术了。」", "op": "bomb", "reply": "旧、旧的？！河童的尊严不允许！"},
		{"text": "「能把图纸给我看看吗？」", "op": "heal", "reply": "盟友之间可以交换！你先尝尝这根黄瓜。"}]},
	"suwako": {"lines": [
		["boss", "哦？这股气味，是外面世界的。而且，是很后面很后面的外面。"],
		["me", "很后面……您是说，未来？"],
		["boss", "嗯。告诉我，湖边的那座神社，到了你们那时候还在吗？"],
		["me", "变成湖滨公园了。……不过，青蛙还是很多。"],
		["boss", "那就好。来玩一局吧，我好久没和外面的人类玩过了。"]],
	 "choices": [
		{"text": "「规则是什么？」", "op": "bomb", "reply": "很简单，别被作祟到就行。"},
		{"text": "「先拜一拜。二拜，二拍……」", "op": "heal", "reply": "哎呀，还记得呀。真是有礼貌的孩子，给你一点好处。"}]},
	"sanae": {"lines": [
		["boss", "欢迎来到守矢神社！……咦，那条裙子的布料，是外面世界的？"],
		["me", "你能看出来？"],
		["boss", "我以前也住在外面。上学、坐电车、放学去便利店……请问，现在的年轻人还相信神吗？"],
		["me", "我们那个时代，连竹笋都是合成的。"],
		["boss", "合成的……竹笋。看来，必须先让两位见识一下真正的奇迹。"]],
	 "choices": [
		{"text": "「请务必。我带了笔记本。」", "op": "bomb", "reply": "那么，请仔细看好现人神的力量！"},
		{"text": "「便利店的饭团，还有得卖哦。」", "op": "heal", "reply": "真的吗！啊，好怀念……呃，咳咳，神明在看着呢。"}]},
	"tewi": {"lines": [
		["boss", "两位客人，走这边能遇到好事哦～"],
		["me", "梅莉说那边有一个很大的坑。"],
		["boss", "……她眼睛真好使。"]],
	 "choices": [
		{"text": "「幸运是概率问题。」", "op": "bomb", "reply": "那我就让你的概率变成零！"},
		{"text": "「幸运草卖吗？」", "op": "money", "n": 30, "reply": "买一送一！……开玩笑的，看你顺眼，送你点零钱。"}]},
	"reisen": {"lines": [
		["boss", "请停下！前面是永远亭，不接待观光客。"],
		["me", "我们不是来观光的，是社团活动。"],
		["boss", "社团……活动？你旁边那位的波长，怎么像是在两个地方同时存在？"]],
	 "choices": [
		{"text": "「你也看得出来？详细说说。」", "op": "bomb", "reply": "别、别靠过来记笔记！看我的眼睛！"},
		{"text": "「她做梦的时候都这样。」", "op": "heal", "reply": "……请让她多休息。这个安神的药，拿去吧。"}]},
	"eirin": {"lines": [
		["boss", "两位的脉搏，不属于这个世界。是在做梦吧？"],
		["me", "梅莉，有医生一眼就看穿我们了。"],
		["boss", "梦里待得太久，会忘记怎么醒来。这是忠告。"],
		["me", "谢谢。可是现在所有的钟都停在两点三十分，想醒也醒不过来。"],
		["boss", "那就让我看看，你们有没有走到底的体力。"]],
	 "choices": [
		{"text": "「物理系的体力，可别小看。」", "op": "bomb", "reply": "很好。请放松，不会很痛。"},
		{"text": "「能开一张请假条吗？」", "op": "money", "n": 40, "reply": "请假条开好了。这是路上的零用钱。"}]},
	"kaguya": {"lines": [
		["boss", "稀罕的客人。你们身上，有月亮的味道，却没有月亮的臭气。"],
		["me", "月面旅行太贵了，我们没去成。"],
		["boss", "呵呵，不去也好。那里比这里无聊多了。"],
		["me", "请问，现在几点？我从星星上看，一直是两点三十分。"],
		["boss", "谁知道呢。对我来说，几点都一样。"]],
	 "choices": [
		{"text": "「那这道难题，我来解。」", "op": "bomb", "reply": "五个男人都没解开哦。来试试吧。"},
		{"text": "「您就是辉夜姬本人？能签名吗？」", "op": "money", "n": 40, "reply": "千年来头一个要签名的。零花钱也拿去。"}]},
	"suika": {"lines": [
		["boss", "两个人，却只有一个影子。有意思！"],
		["me", "有角。真正的角。梅莉，那个葫芦里的酒一直倒不完。"],
		["boss", "外面的世界，大家都说鬼不存在了吧？"]],
	 "choices": [
		{"text": "「现在开始，我可以作证了。」", "op": "bomb", "reply": "哈哈！那就记清楚一点，别漏了！"},
		{"text": "「请问，可以采访一杯吗？」", "op": "heal", "reply": "爽快！这一杯敬不存在的鬼！"}]},
	"ran": {"lines": [
		["boss", "外来人请止步。前面不是人类该看的地方。"],
		["me", "「不该看的地方」，正是我们的活动内容。"],
		["boss", "……那位金发的小姐，请不要一直盯着我看。"],
		["me", "她说你有九条尾巴，很好摸的样子。"]],
	 "choices": [
		{"text": "「梅莉，记下来。」", "op": "bomb", "reply": "到此为止。请两位回到该回的地方去。"},
		{"text": "「可以摸一下吗？就一下。」", "op": "heal", "reply": "不行。……不过这里风大，把这个披上。"}]},
	"yukari": {"lines": [
		["boss", "哎呀。真是令人怀念的两个人。"],
		["me", "……梅莉？"],
		["boss", "不对哦。她不就在你的旁边吗？"],
		["me", "可是，你们……长得太像了。"],
		["boss", "世上相似的人多得是。相似的梦，也多得是。"],
		["me", "时间为什么停在两点三十分？"],
		["boss", "因为有人希望，这一晚的散步不要结束。……好了，该送迷路的孩子回家了。"]],
	 "choices": [
		{"text": "「回去之前，把秘密告诉我们。」", "op": "bomb", "reply": "秘密要自己揭开才有趣，对吧，秘封俱乐部？"},
		{"text": "「谢谢你，这个梦很好看。」", "op": "heal", "reply": "……真是的。你总是这样，叫人没办法。"}]},
	"okina": {"lines": [
		["boss", "哦？没有邀请函的客人。还是两位。"],
		["me", "那扇门的后面，和梅莉平时看见的缝隙不一样。"],
		["boss", "眼光不错。那边是境界，我这边是后户。你们是从梦的背面掉进来的。"],
		["me", "时间一直停在两点三十分，也是因为门开着？"],
		["boss", "因为看门的人睡着了。想回去的话，就由我来送你们。不过，要先收门票。"]],
	 "choices": [
		{"text": "「门票就是我们的新发现！」", "op": "bomb", "reply": "好奇心吗。这张门票，我收下了！"},
		{"text": "「梅莉，跟紧我。」", "op": "heal", "reply": "呵呵，两个人一起走，就不会迷路。这个拿着。"}]},
}}

## 特定构筑遇到特定 Boss 的额外对话（插在选项之前）。need: 持有的攻符或秘符的 id
## 构筑彩蛋：某一系列的卡占全部攻符+秘符 60% 以上时，遇到这些角色会多几句
const TALK_FAM := {
	"slash": {"nemuno": [["boss", "好刀。平时磨吗？"], ["me", "偶尔。"], ["boss", "偶尔？拿来，我给你磨。"]], "byakuren": [["boss", "刀法很快。不过，拳头更近。"], ["me", "你真的是尼姑吗？"]], "yuugi": [["boss", "有刀不用，光靠拳头也行吧？来！"], ["me", "刀就是我的拳头。"]], "youmu": [["boss", "那、那是我家的剑路！你从哪里学来的？！"], ["me", "看你练剑，看会的。"]], "yuyuko": [["boss", "哎呀，妖梦也没有你这么会切呢。要不要来帮厨？"], ["me", "……包饭吗？"]], "sakuya": [["boss", "近身挥刀？女仆的飞刀可不会等你走过来。"], ["me", "那就连飞刀一起斩。"]], "suika": [["boss", "哦哦，剑客！鬼最喜欢正面对决了！"], ["me", "那就别变成雾躲。"]], "keine": [["boss", "你什么时候学的剑？历史书上可没有这一段。"], ["me", "今天开始补上。"]]},
	"bolt": {"maisatono": [["boss", "打雷了！鼓点有了！里乃，数拍子！"], ["me", "……别踩着雷跳舞啊。"]], "murasa": [["boss", "打雷了！海上打雷最危险了！"], ["me", "都说了这里没有海。"]], "utsuho": [["boss", "电！可以发电吗？"], ["me", "反了。电是我的，你是发电的那个。"]], "kisume": [["boss", "……！（桶上的铁箍噼啪响了一声。）"], ["me", "抱歉，忘了井里是湿的。"]], "tenshi": [["boss", "身上噼里啪啦的……你把衣玖的羽衣偷来了？"], ["me", "天气干燥而已。"]], "raiko": [["boss", "好鼓点！要不要来我们乐队？"], ["me", "等打完这一场再说。"]], "nitori": [["boss", "等等，别对着我的机器放电！会短路的！"], ["me", "那就快点关机。"]], "cirno": [["boss", "头、头发竖起来了！"], ["me", "挺精神的。"]], "suika": [["boss", "哈哈，打雷啦！把肚脐藏好哦。"], ["me", "那是你们鬼的说法吧。"]]},
	"amulet": {"aunn": [["boss", "这张符！和神社柱子上贴的是同一种！"], ["me", "别去撕，那张是真的在镇东西。"]], "ichirin": [["boss", "云山说，纸贴在身上很痒。"], ["me", "云也会痒？"]], "rumia": [["boss", "那些纸片……一直追着人家跑，好烦哦——"], ["me", "符札就是干这个的。"]], "keine": [["boss", "你从前最讨厌的，不就是符札吗。"], ["me", "……用着用着，就习惯了。"]], "mystia": [["boss", "别往我的摊子上贴符！客人会跑光的！"], ["me", "那就把路让开。"]]},
	"yinyang": {"okina_b": [["boss", "阴与阳，正面与背面。这颗球，你拿对了。"], ["me", "它一直往门那边滚，拦都拦不住。"]], "nazrin": [["boss", "探宝棒对着你的球一直在抖。那个值多少？"], ["me", "非卖品。"]], "yuugi": [["boss", "圆滚滚的，能当球拍吗？"], ["me", "你一拍就碎了。"]], "okina": [["boss", "背后也绕着阴阳玉？想得周到。你知道门会开在哪里。"], ["me", "你这种人最喜欢从背后来。"]], "yukari": [["boss", "满身都是阴阳玉呢。博丽的秘宝，可不是拿来当护盾转圈圈的哦。"], ["me", "好用就行。"]], "suika": [["boss", "呜……那颗珠子，以前砸得我好疼。"], ["me", "这次有好几颗。"]]},
	"needle": {"ichirin": [["boss", "云山被针扎了一下，说像是针灸。"], ["me", "第二针收费。"]], "kutaka": [["boss", "针不能带进去！……还是说，要带才能进去？"], ["me", "要带。"], ["boss", "谢谢提醒！"]], "sakuya": [["boss", "针对刀吗。论精准，我可不会输。"], ["me", "那就看谁先失手。"]], "youmu": [["boss", "一根针，也能斩断迷惘吗。"], ["me", "扎一下就知道了。"]]},
	"laser": {"utsuho": [["boss", "你的光好细！要这么粗才对！"], ["me", "细的才打得准。"]], "patchouli": [["boss", "……这道光，我在书里见过。是你借走的那本吧。"], ["me", "研究完就还。"]], "patchouli_b": [["boss", "又是镭射。你到底从我这里借走了几本？"], ["me", "记不清了。"]], "nitori": [["boss", "那道光的波长……我的迷彩偏偏挡不住！"], ["me", "那就省点电，直接出来吧。"]], "sumireko": [["boss", "激光？你们那个时代都能随身带了？"], ["me", "上课用的教鞭，改了一点点。"]]},
	"star": {"eternity": [["boss", "亮晶晶的！是花粉吗？"], ["me", "是星星。别去舔。"]], "byakuren": [["boss", "好漂亮的星星。我的星星，也请看一看。"], ["me", "来，比比谁的更像真的。"]], "utsuho": [["boss", "星星就是很远的太阳！觉大人教的！"], ["me", "这回倒是记住了。"]], "okina": [["boss", "星星吗。我的衣服上也画着，正好是七颗。"], ["me", "那就比比谁的亮。"]], "cirno": [["boss", "星星？！再闪也没有本大爷的冰亮！"], ["me", "那就比比看。"]], "sumireko": [["boss", "星星形状的弹幕！这才像异世界嘛！"], ["me", "照着课本上的星图排的。"]], "sanae": [["boss", "白天也看得见星星——那可是我的奇迹！"], ["me", "是算出来的，不是奇迹。"]], "aya": [["boss", "流星雨？！等等，我换个镜头！"], ["me", "快门要慢一点哦。"]]},
	"familiar": {"nazrin": [["boss", "你的部下还挺听话。喂什么的？"], ["me", "什么都不用喂。"], ["boss", "……真好。"]], "orin": [["boss", "哎呀，你也带着一群小家伙！我们家的僵尸妖精缺人手呢。"], ["me", "不借。"]], "alice": [["boss", "你那些小家伙……摆的位置太随便了。人偶是要用心操纵的。"], ["me", "能打就行吧？"], ["boss", "……下次我教你。"]], "chen": [["boss", "你也有式神呀！它们听话吗？"], ["me", "比你听话。"]], "yuyuko": [["boss", "身边多了好些小家伙，不寂寞了呢。"], ["me", "……别用那种眼神看我。"]]},
	"pillar": {"shou": [["boss", "这根柱子，寺里正好缺一根。"], ["me", "打完送你。"]], "yuugi": [["boss", "这柱子不错！我帮你扔回来？"], ["me", "请别。"]], "meiling": [["boss", "好家伙，满地都是柱子……你要在大门口盖房子吗？"], ["me", "挡子弹用的。"]], "sanae": [["boss", "御、御柱？！那是神奈子大人的！"], ["me", "看着很结实，就借来了。"]], "suika": [["boss", "哦，柱子！正好拿来当酒桌。"], ["me", "你先把它举起来再说。"]]},
	"rift": {"okina_b": [["boss", "用紫的缝隙，来开我的门。你可真会借东西。"], ["me", "两边都不收钱，当然借。"]], "murasa": [["boss", "空中裂开了一道口子……那边是海吗？"], ["me", "不是，别往里舀水！"]], "okina": [["boss", "从紫的缝隙里开火？那扇门的钥匙，可不在她手上。"], ["me", "能打中就行。"]], "yukari": [["boss", "哎呀，用的全是我的隙间呢。要付租金的哦？"], ["me", "记在你式神的账上。"]], "ran": [["boss", "那是紫大人的隙间……你是从哪里学来的？"], ["me", "看多了就会了。"]], "komachi": [["boss", "从那道缝里过河？那可是逃票哦。"], ["me", "学生票有优惠吗？"]], "chen": [["boss", "这个隙间……紫大人来了吗？！"], ["me", "没来。你可以接着玩。"]]},
	"ice": {"eternity": [["boss", "好冷！夏天呢？夏天去哪儿了？"], ["me", "在你那三尺里。守好了。"]], "murasa": [["boss", "水面结冰了！那船不就沉不下去了吗！"], ["me", "这不是好事吗。"]], "utsuho": [["boss", "好凉快！啊，不行，炉子会熄的！"], ["me", "那就让它歇一会儿。"]], "yuugi": [["boss", "来得正好，酒里就缺块冰！"], ["me", "这不是给你加酒里的。"]], "cirno": [["boss", "全是冰！你、你是来拜师的吗？！"], ["me", "……算是吧。"]], "daiyousei": [["boss", "这股寒气……是琪露诺酱的朋友吗？"], ["me", "不，只是借用一下。"]], "flandre": [["boss", "姐姐怎么在丢冰块？夏天到了吗？"], ["me", "……偶尔换换口味。"]], "keine": [["boss", "妹红，你……在用冰？"], ["me", "别说出去。"]], "suika": [["boss", "冰块！太好了，正缺下酒的冰。"], ["me", "这是拿来打你的。"]]},
	"bat": {"aunn": [["boss", "这些孩子，神社的屋檐下也住着几只！"], ["me", "它们付房租吗？"]], "kisume": [["boss", "……（桶里探出半个头，看了看蝙蝠，又缩回去了。）"], ["me", "它们不吃桶。"]], "remilia": [["boss", "我的蝙蝠？怪不得今晚点名少了几只。"], ["me", "自己跟来的，还挺能吃。"]], "sakuya": [["boss", "这些蝙蝠……有大小姐的味道。你和红魔馆是什么关系？"], ["me", "路上跟过来的。"]], "flandre": [["boss", "姐姐的蝙蝠，一只、两只……可以捏坏几只吗？"], ["me", "不可以。"]], "kogasa": [["boss", "哇啊！蝙蝠！……咦，被吓到的怎么是我？"], ["me", "数据已记录：反向惊吓。"]]},
	"moon": {"aunn": [["boss", "月亮在您手里？那天上的那个是谁？"], ["me", "天上的那个坏了。"]], "shou": [["boss", "这是月亮的光……宝塔也在跟着发亮。"], ["me", "它认得出来啊。"]], "eirin": [["boss", "月之弹……配方错了三处，居然还能用。"], ["me", "能用就行。"]], "reisen": [["boss", "月之弹？你的波长……乱得很呢。"], ["me", "乱才打不中嘛。"]], "kaguya": [["boss", "月的力量，在地上被用得这么随便——真让人怀念。"]], "yuyuko": [["boss", "月亮的弹幕。你还在望着月亮吗？"], ["me", "看了一千年，习惯了。"]], "suika": [["boss", "月见酒！你还自己带了月亮来，真懂事。"], ["me", "先打完再喝。"]]},
	"knife": {"nemuno": [["boss", "小刀？切菜都嫌短。"], ["me", "胜在多。"]], "ichirin": [["boss", "刀子扎不到云的。你看，都穿过去了。"], ["me", "那就扎你。"]], "sakuya": [["boss", "全是我的刀……你该不会是来还的吧？"], ["me", "用完就还。"]], "youmu": [["boss", "把刀丢着用……刀是会哭的。"], ["me", "那你替我跟它们道个歉。"]]},
	"fire": {"maisatono": [["boss", "哇，篝火！里乃，今天是营火晚会！"], ["me", "不是给你们伴奏用的。"]], "byakuren": [["boss", "请小心火烛。正殿是木头的。"], ["me", "你先别往正殿那边躲啊。"]], "utsuho": [["boss", "你也会烧火！是同类！那就是朋友！"], ["me", "那能让我过去吗？"], ["boss", "不行！异物！"]], "orin": [["boss", "火候不错呀，要不要来灼热地狱上班？"], ["me", "包吃住吗？"], ["boss", "只包住。永久的。"]], "eirin": [["boss", "请不要在药房附近用火。这里有些东西，炸了我也救不回来。"]], "kaguya": [["boss", "这火……让我想起一个讨厌的家伙。"], ["me", "谁？"], ["boss", "不重要。"]], "flandre": [["boss", "火！姐姐也想要莱瓦汀吗？"], ["me", "那是你的。我只是觉得冷。"]], "suika": [["boss", "好旺的火！来来，烤点东西下酒。"], ["me", "……要烤的就是你。"]]},   # 妹红自己不会触发（见 talk.gd）
}

const TALK_EXTRA := [
	{"char": "renko", "boss": "yukari", "need": "rf_train", "lines": [["boss", "那列旧电车，是我停在那边的。你们怎么开走了？"], ["me", "没有锁，也没有驾驶员。"], ["boss", "本来就没有驾驶员哦。"]]},
	{"char": "reimu", "boss": "yukari", "need": "rf_train", "lines": [["boss", "哎呀，连我的电车都借去了。会开吗？"], ["me", "它自己会往前冲。够用了。"]]},
	{"char": "remilia", "boss": "sakuya_r", "need": "kn_back", "lines": [["boss", "大小姐，刀往回飞的时候，请当心后脑勺。"], ["me", "这种事，要在我学之前说。"]]},
	{"char": "marisa", "boss": "cirno", "need": "ic_spike", "lines": [["boss", "你身上长冰了！要不要紧？"], ["me", "这叫护身。冬天还能省一台冰箱。"]]},
	{"char": "mokou", "boss": "kaguya", "need": "fr_ember", "lines": [["boss", "你走过的地方又烧起来了。这片竹林可是有主人的。"], ["me", "年年烧，年年长，比你还耐烧。"]]},
	{"char": "reimu", "boss": "kaguya", "need": "n_coin", "lines": [["boss", "被打中就付钱？你家的神明，收费真明白。"], ["me", "……别说了，我心疼着呢。"]]},
	{"char": "marisa", "boss": "patchouli_b", "need": "st_const", "lines": [["boss", "把星星连起来的术式……第三排书架，左数第七本。"], ["me", "哈哈，记得真清楚。"]]},
	{"char": "reimu", "boss": "suika", "need": "b_ward", "lines": [["boss", "呜哇，那个阵！博丽家怎么代代都会这招！"], ["me", "专门留给你的。"]]},
	{"char": "reimu", "boss": "yukari", "need": "b_fly", "lines": [["boss", "从一切之中飞起来……你终于想起那种感觉了？"], ["me", "只是懒得躲。"]]},
	{"char": "reimu", "boss": "cirno", "need": "b_coin", "lines": [["boss", "钱、钱飞过来了！可以捡吗？"], ["me", "不行。那是赛钱。"]]},
	{"char": "reimu", "boss": "kaguya", "need": "b_coin", "lines": [["boss", "拿钱砸人的巫女，我活了这么久还是头一次见。"], ["me", "打完会一枚一枚捡回来的。"]]},
	{"char": "renko", "boss": "suika", "need": "h_ticket", "lines": [["boss", "坐车来喝酒的？真周到。"], ["me", "梅莉说，未成年不可以喝。"]]},
	{"char": "reimu", "boss": "cirno", "need": "ice", "lines": [["boss", "等等，你也用冰？！那可是本大爷的专利！"], ["me", "天气凉了，借来用用。"]]},
	{"char": "reimu", "boss": "sakuya", "need": "knife", "lines": [["boss", "……那几把银刀，是我上个月不见的吧。"], ["me", "路上捡的。用完还你。"]]},
	{"char": "reimu", "boss": "yukari", "need": "reflect", "lines": [["boss", "哦？反转结界。把别人的弹幕变成自己的——这点倒是越来越像我了。"], ["me", "别乱认亲戚。"]]},
	{"char": "reimu", "boss": "kaguya", "need": "fire", "lines": [["boss", "火羽……你和妹红是什么关系？"], ["me", "她欠我一顿烤红薯的关系。"]]},
	{"char": "remilia", "boss": "sakuya_r", "need": "knife", "lines": [["boss", "大小姐，那些刀……是从厨房拿的吗？"], ["me", "从你房间拿的。"]]},
	{"char": "remilia", "boss": "patchouli", "need": "r_pact", "lines": [["boss", "血契的术式……你什么时候翻过那本书？"], ["me", "你睡着的时候。"]]},
	{"char": "remilia", "boss": "flandre", "need": "laevatein", "lines": [["boss", "啊！那不是我的莱瓦汀吗！"], ["me", "……放在走廊里会绊倒人。我替你收着而已。"]]},
	{"char": "remilia", "boss": "kaguya", "need": "fire", "lines": [["boss", "吸血鬼也玩火？真不怕把自己烧着。"], ["me", "烧着了也很好看，不是吗？"]]},
	{"char": "remilia", "boss": "yukari", "need": "r_fate", "lines": [["boss", "操纵命运吗。那你看得到这一战的结局吗？"], ["me", "看到了。你会很没面子。"]]},
	{"char": "mokou", "boss": "kaguya", "need": "k_hourai", "lines": [["boss", "把命削得只剩一口气来见我，你还是这么乱来。"], ["me", "反正死不了。你不也是。"]]},
	{"char": "mokou", "boss": "kaguya", "need": "phoenix", "lines": [["boss", "那根尾羽，是你自己拔的？"], ["me", "捡的。……笑什么。"]]},
	{"char": "mokou", "boss": "keine", "need": "k_potato", "lines": [["boss", "你身上怎么有股烤红薯的味道。"], ["me", "带了一个给你。打完再吃。"]]},
	{"char": "mokou", "boss": "yuyuko", "need": "k_potato", "lines": [["boss", "好香。你带了吃的？"], ["me", "……就一个。"], ["boss", "一个也好呀。"]]},
	{"char": "renko", "boss": "yukari", "need": "h_dream", "lines": [["boss", "从梦里醒来的办法，你已经知道了吧？"], ["me", "知道。但还没看完，不想醒。"]]},
	{"char": "renko", "boss": "yukari", "need": "rift", "lines": [["boss", "你们也会开隙间了？学得真快。"], ["me", "梅莉说，她只是照着看见的样子做。"]]},
	{"char": "renko", "boss": "sumireko", "need": "h_photo", "lines": [["boss", "照片拍得不错嘛。要不要投给我的博客？"], ["me", "「博客」……古代的那种？"]]},
	{"char": "renko", "boss": "aya", "need": "h_photo", "lines": [["boss", "这个相机，成像原理是什么？可以让我看看吗？"], ["me", "这是商业机密。"]]},
	{"char": "marisa", "boss": "patchouli_b", "need": "laser", "lines": [["boss", "那个镭射的术式……你又偷看我的笔记了。"], ["me", "借鉴，叫借鉴。"]]},
	{"char": "marisa", "boss": "alice", "need": "doll", "lines": [["boss", "……你背后那两个人偶，是从我家拿的吧。"], ["me", "它们自己跟来的，我可没偷。"]]},
	{"char": "marisa", "boss": "patchouli_b", "need": "m_final", "lines": [["boss", "终极火花……用那种东西，图书馆会塌的。"], ["me", "放心，我瞄得很准。大概。"]]},
	{"char": "marisa", "boss": "yukari", "need": "m_comet", "lines": [["boss", "骑着扫帚直接撞过来？真是野蛮的魔法。"], ["me", "管用就行。"]]},
	{"char": "reimu", "boss": "byakuren", "need": "hold", "lines": [["boss", "符卡留着不用，是在等什么吗？"], ["me", "等你先用完。"]]},
	{"char": "reimu", "boss": "shou", "need": "saisen", "lines": [["boss", "那只赛钱箱……里面是空的？"], ["me", "不许说出来。"]]},
	{"char": "marisa", "boss": "shou", "need": "laser", "lines": [["boss", "这道光，和宝塔的好像。"], ["me", "弯的那种我还没学会，教教我？"]]},
	{"char": "marisa", "boss": "byakuren", "need": "m_comet", "lines": [["boss", "骑着扫帚撞过来的魔法使，我那个时代也有。"], ["me", "后来呢？"], ["boss", "后来都学会刹车了。"]]},
	{"char": "remilia", "boss": "byakuren", "need": "bat", "lines": [["boss", "哎呀，这些孩子也是来听经的吗？"], ["me", "它们倒挂着听，请不要介意。"]]},
	{"char": "remilia", "boss": "shou", "need": "gungnir", "lines": [["boss", "长枪！我也有一支。比试一下枪术如何？"], ["me", "我的是用来扔的。"]]},
	{"char": "mokou", "boss": "murasa", "need": "fire", "lines": [["boss", "火！船最怕火了！"], ["me", "你的船不是喜欢沉吗，烧沉也是沉。"]]},
	{"char": "renko", "boss": "shou", "need": "h_photo", "lines": [["boss", "要拍照吗？请等一下，我把宝塔举高一点。"], ["me", "好的，看这边！……你怎么也会比剪刀手啊。"]]},
	{"char": "reimu", "boss": "yuugi", "need": "hold", "lines": [["boss", "符卡攒着不用？留到最后一口喝，懂行！"], ["me", "只是舍不得用。"]]},
	{"char": "reimu", "boss": "orin", "need": "saisen", "lines": [["boss", "姐姐还背着赛钱箱走路？我的车借你推呀。"], ["me", "不要。上次借你一回，香火钱全是鬼火。"]]},
	{"char": "marisa", "boss": "utsuho", "need": "laser", "lines": [["boss", "那道光！是我的核聚变！"], ["me", "是八卦炉。……配方是从你这儿看来的。"]]},
	{"char": "marisa", "boss": "orin", "need": "m_comet", "lines": [["boss", "撞死的话，记得倒在我车这边哦！"], ["me", "放心，倒下的不会是我。"]]},
	{"char": "remilia", "boss": "yuugi", "need": "gungnir", "lines": [["boss", "好枪！投过来，我用手接！"], ["me", "说话算话哦，鬼。"]]},
	{"char": "remilia", "boss": "utsuho", "need": "bat", "lines": [["boss", "蝙蝠？这里的蝙蝠不长这样！异物！"], ["me", "它们比你们家的有教养。"]]},
	{"char": "mokou", "boss": "utsuho", "need": "fire", "lines": [["boss", "你的火好小！"], ["me", "够烤红薯就行。火太大，什么都剩不下。"]]},
	{"char": "mokou", "boss": "yuugi", "need": "k_potato", "lines": [["boss", "哦！下酒菜自己走过来了！"], ["me", "红薯可以分你，我不行。"]]},
	{"char": "renko", "boss": "utsuho", "need": "h_photo", "lines": [["boss", "你拍的是哪里？眼睛吗？"], ["me", "地底的核聚变炉！物理系的都该来看看。"]]},
	{"char": "marisa", "boss": "kaguya", "need": "moon", "lines": [["boss", "月之弹？地上的魔法使居然会用月都的东西。"], ["me", "从你家兔子那儿学的。"]]},
]

## 其他角色在事件里替换灵梦的台词（按出现顺序）；没列的事件会略过灵梦的那几句
const EVENT_LINES := {"marisa": {
	"挂满短册的竹子": ["「想要魔导书」……这张不会是我以前写的吧？"],
	"兔子们的赌局": ["出老千之前，先把手洗干净啊。"],
	"月光下的药圃": ["割多少都归我？那我可带了麻袋。"],
	"没有尽头的走廊": ["门多好啊。每一扇后面都可能有宝贝。"],
	"两位童子的排练": ["跳多少圈都行，帽子别掉就好。"],
	"另一个自己的字条": ["字这么丑，还真是我写的。"],
	"眼睛们的目光": ["看就看，收你们参观费。"],
	"付丧神的打铁铺": ["这把八卦炉可不许碰。"],
	"寻宝的小老鼠": ["寻宝？算我一份！"],
	"天邪鬼的买卖": ["你说反话，那我反着听就行了吧。"],
	"稗田家的书房": ["我的那一页，能不能改好看点？"],
	"铃瑚的团子摊": ["先给我来一打！"],
	"天狗的悬赏": ["条件说清楚，别耍花样。"],
	"路边的小神社": ["比灵梦家还穷的神社，头一回见。"],
	"河童的摊位": ["你上次卖我的八卦炉配件，一点火就冒烟。"],
	"三月精的恶作剧": ["敢偷到我头上？小偷的祖师爷在这儿呢！"],
	"湖边的茶会": ["红魔馆的茶叶。没人的话，我就不客气了。"],
	"毛玉的大群": ["哎，偏偏挡在这儿。"],
	"香霖的委托": ["香霖，又捡了什么破烂？能用来打架吗？"],
	"迷路的妖精": ["湖在那边，顺着雾飞。别哭了。"],
	"赛钱箱上的猫": ["地狱的猫跑到这儿来了？别抓我帽子。"],
	"流星": ["流星啊。许愿这种事，还是要靠自己的星星。"],
	"图书馆的禁书": ["禁书？那不就是「最值得借的书」的意思吗。"],
	"竹林的陷阱": ["这么明显的陷阱……钱袋倒是真的。"],
	"天狗的采访": ["上次你写我是「黑白小偷」。……好吧，倒也没写错。"],
	"骚灵的排练": ["喂，再大声一点！这才叫夜晚嘛。"],
	"忘记主人的雨伞": ["一只眼睛一条舌头……拿回去能不能当扫帚使？"],
	"写到一半的符": ["灵梦的写法？不，比她的字好看多了。"],
	"永远亭的夜诊": ["你这儿的药，和我的蘑菇比哪个更厉害？"],
	"忘在缝隙里的东西": ["宝山啊！可惜只带了一个箩筐。"],
	"打瞌睡的式神的式神": ["睡得真香。……那只包袱，好像在叫我。"],
}, "remilia": {
	"挂满短册的竹子": ["把愿望交给一根竹子？命运可是要自己抓的。"],
	"兔子们的赌局": ["命运告诉我，两只碗都是空的。"],
	"月光下的药圃": ["让我割草？……咲夜不在，算你运气好。"],
	"没有尽头的走廊": ["比红魔馆的走廊还长。咲夜一定很羡慕。"],
	"两位童子的排练": ["主人在这里，舞可以开始了。"],
	"另一个自己的字条": ["敢用这种口气对我说话的，也只有我了。"],
	"眼睛们的目光": ["跪下的话，就准你们继续看。"],
	"付丧神的打铁铺": ["连雨伞都有副业，时代变了。"],
	"寻宝的小老鼠": ["红魔馆的地底下可没有你要的东西。"],
	"天邪鬼的买卖": ["在我面前说谎，胆子不小。"],
	"稗田家的书房": ["威严那一栏，记得写满。"],
	"铃瑚的团子摊": ["吸血鬼也能吃的吧？"],
	"天狗的悬赏": ["头版的照片要拍左脸。"],
	"路边的小神社": ["没人打理的神社。……和灵梦那里也差不多嘛。"],
	"河童的摊位": ["你卖给咲夜的自动扫地机，把地毯吃掉了。"],
	"三月精的恶作剧": ["敢偷我的东西，看来命运到今晚为止了。"],
	"湖边的茶会": ["是我家的茶叶。谁允许在这儿开茶会的？"],
	"毛玉的大群": ["挡路。……软是挺软的。"],
	"香霖的委托": ["看起来像诅咒道具呢。有意思，它有什么用？"],
	"迷路的妖精": ["湖就在我家门口。跟着雾走，别哭了。"],
	"赛钱箱上的猫": ["两条尾巴的猫？芙兰会喜欢的。"],
	"魔法使的箩筐": ["那个偷书贼的蘑菇。……没收。"],
	"河童的赌局": ["我看得见命运哦。你确定要跟我赌？"],
	"流星": ["我不许愿。我让愿望自己过来。"],
	"图书馆的禁书": ["整座图书馆都是我的。我想看哪本就看哪本。"],
	"竹林的陷阱": ["会飞的人，为什么会掉进坑里呢。"],
	"天狗的采访": ["照片要拍左脸。还有，把「幼小」两个字删掉。"],
	"骚灵的排练": ["吵是吵了点。下次宴会叫她们来吧。"],
	"忘记主人的雨伞": ["不错的伞。可惜，我已经有咲夜替我撑了。"],
	"写到一半的符": ["命运在这里分成两条。让我挑另一条看看。"],
	"永远亭的夜诊": ["五百岁还要看医生？……苦的我可不喝。"],
	"忘在缝隙里的东西": ["那个八云的仓库吗。品味真差。"],
	"打瞌睡的式神的式神": ["猫就该这样睡。小声点，别吵醒她。"],
}, "mokou": {
	"挂满短册的竹子": ["「希望妹红多睡一会儿」……这字，是慧音的吧。"],
	"兔子们的赌局": ["这把戏，八百年前就有人玩过了。"],
	"月光下的药圃": ["我可以帮你烧掉，更快。"],
	"没有尽头的走廊": ["走到头要一千年的话，我倒是走得完。"],
	"两位童子的排练": ["转几圈都会晕吧。"],
	"另一个自己的字条": ["活了这么久，忘记写过什么也正常。"],
	"眼睛们的目光": ["被火光晃到了可别怪我。"],
	"付丧神的打铁铺": ["火候不错。要我帮忙加点火吗？"],
	"寻宝的小老鼠": ["竹林里挖出来的，多半是陷阱。"],
	"天邪鬼的买卖": ["活久了，这种买卖见多了。"],
	"稗田家的书房": ["……别把我写成妖怪。"],
	"铃瑚的团子摊": ["月亮上的家伙，就团子还算顺眼。"],
	"天狗的悬赏": ["无所谓。反正死不了。"],
	"路边的小神社": ["一千年里，见过好多这样的神社。……给你添炷香吧。"],
	"河童的摊位": ["上次的防火手套，一戴就着了。"],
	"三月精的恶作剧": ["……钱包里只有炭哦。站住，别跑。"],
	"湖边的茶会": ["没人看的火最危险。我替他们喝完吧。"],
	"毛玉的大群": ["别靠近我，会烧起来的。"],
	"香霖的委托": ["有诅咒也无所谓，反正我死不了。它有什么用？"],
	"迷路的妖精": ["竹林的向导，今晚兼职带湖边的路。走吧。"],
	"赛钱箱上的猫": ["运尸体的猫？别看我，我没你的生意。"],
	"魔法使的箩筐": ["蘑菇……烤一烤应该能吃。"],
	"河童的赌局": ["我活得够久，见过你这招。"],
	"流星": ["许过的愿望，差不多都忘光了。"],
	"竹林的陷阱": ["这条路我一天走八遍。"],
	"天狗的采访": ["写「竹林有向导，免费」。别的不用写。"],
	"骚灵的排练": ["这首曲子……我大概听过它的第一版。"],
	"忘记主人的雨伞": ["被丢下很久了吧。这种心情，我懂一点。"],
	"写到一半的符": ["写坏了就烧掉重来。我最擅长这个。"],
	"永远亭的夜诊": ["……永琳。别用看标本的眼神看我。"],
	"忘在缝隙里的东西": ["人扔掉的东西，都比我年轻呢。"],
	"打瞌睡的式神的式神": ["真冷的地方。……我来生个小火吧。"],
}, "renko": {
	"挂满短册的竹子": ["「想看见真正的星空」……梅莉，你什么时候写的？"],
	"兔子们的赌局": ["两只碗，期望值是负的。梅莉，别掏钱包。"],
	"月光下的药圃": ["这是天然的药草，梅莉，拍照！"],
	"没有尽头的走廊": ["梅莉说，只有三扇是真的。"],
	"两位童子的排练": ["按角动量算，两圈半最稳。"],
	"另一个自己的字条": ["时间悖论！……不对，也可能只是我喝多了写的。"],
	"眼睛们的目光": ["梅莉在看它们，它们在看我。真不公平。"],
	"付丧神的打铁铺": ["付丧神的副业是锻造……记下来。"],
	"寻宝的小老鼠": ["原理是磁场，还是……她说是直觉。"],
	"天邪鬼的买卖": ["全部取反就是真值。……大概。"],
	"稗田家的书房": ["没有数字化的一手史料！梅莉，快看！"],
	"铃瑚的团子摊": ["月面产的团子，我们那儿都没有。"],
	"天狗的悬赏": ["这算是……签约取材？"],
	"路边的小神社": ["梅莉，这里的鸟居是木头的。真的木头。"],
	"河童的摊位": ["这个齿轮……没有电池也会转？"],
	"三月精的恶作剧": ["光、声音、气配……三种都能操纵？请再来一次，我要记录。"],
	"湖边的茶会": ["梅莉说是天然的茶叶。我们那儿喝不起的。"],
	"毛玉的大群": ["梅莉，别摸。……好吧，可以摸一下。"],
	"香霖的委托": ["这台机器我见过。在博物馆里。"],
	"迷路的妖精": ["看星星的话，这里是……往那边走，三百米。"],
	"赛钱箱上的猫": ["两条尾巴，不是基因改造的。"],
	"魔法使的箩筐": ["野生的蘑菇！我们那边只有合成的。"],
	"河童的赌局": ["期望值是负的。但是……样本也很珍贵。"],
	"流星": ["2 点 30 分 0 秒，流星一颗。许愿的话，算你一个，算我一个。"],
	"竹林的陷阱": ["抛物线算过了，跳得过去。"],
	"天狗的采访": ["纸质的报纸！梅莉，这个能带回去吗？"],
	"骚灵的排练": ["没有扬声器，没有电源。……声音是从哪儿来的？"],
	"忘记主人的雨伞": ["梅莉，它对我眨眼了。你也看见了吧？"],
	"写到一半的符": ["把前提换掉，结论也会变。试试看吧。"],
	"永远亭的夜诊": ["请问有成分表吗？……没有啊。"],
	"忘在缝隙里的东西": ["这个吊环是卯酉东海道的。梅莉，我们来过这里？"],
	"打瞌睡的式神的式神": ["式神还能装式神……是递归呢。"],
}}
const EVENT_SKIP := {"marisa": ["魔法使的箩筐"], "remilia": ["红魔馆的酒窖"], "mokou": ["女仆的茶歇", "红魔馆的酒窖", "图书馆的禁书"], "renko": ["女仆的茶歇", "红魔馆的酒窖", "图书馆的禁书"]}

## Boss 战前对话。choices 的 op: bomb 符卡槽充满 / heal 回1心 / money 得 n 钱
## 精英 / Boss 被击破时说的一句话
const DEFEAT_BY := {   # 某个角色专用的台词，没写的用 DEFEAT
	"marisa": {"flandre": "哈哈，又输了！下次我要带一整袋硬币来。", "yukari": "好啦好啦，境界拨回去就是了。火力这么大，可别把隙间也烧穿了。", "okina": "哈哈哈，正面放的果然更亮！境界我来拨回去，你可以回家数蘑菇了。"},
	"remilia": {"yukari": "好啦好啦，境界拨回去就是了。天要亮了哦，吸血鬼小姐，阳伞带了吗？", "okina": "不愧是坐惯了王座的人。境界这就拨回去，走之前记得撑伞。"},
	"mokou": {"yukari": "好啦好啦，境界拨回去就是了。对你来说，也不过是一千年里的一个晚上吧。", "okina": "好火！境界我来拨回去。去吧，别让等你的人等太久。"},
	"renko": {"yukari": "好啦好啦，境界拨回去就是了。……梅莉就拜托你了。路上小心。", "okina": "门票我收到了。从这扇门出去，就是你们的早晨。别回头看哦。"},
}
## 幕间：打完一章、进入下一章之前的一小段对话。每个角色每章只放一次，之后在「幕间回顾」里看
const INTER := {
	"reimu": {
		2: {"who": "marisa", "name": "雾雨魔理沙", "lines": [["me", "湖上的妖精都闹成这样，红魔馆那边肯定更吵。"], ["it", "哟，灵梦。你也是去红魔馆的？"], ["me", "我是去解决异变的。你手里那个麻袋是怎么回事？"], ["it", "装线索用的，装线索。……你那是什么眼神。"], ["it", "我走后门，你走正门。谁先找到犯人，谁请喝酒。"], ["me", "找到的人为什么还要请客啊。"]]},
		3: {"who": "sakuya", "name": "十六夜咲夜", "lines": [["it", "大小姐说，问题出在竹林那一边。"], ["me", "她怎么知道的？"], ["it", "大小姐说是命运。不过上次她也说是命运，结果只是睡过头了。"], ["me", "……你们家真靠得住啊。"], ["it", "这是路上的点心，请趁热吃。"], ["me", "月亮都停了，茶还会凉吗？"], ["it", "会的。茶可不管月亮怎么样。"]]},
		4: {"who": "aya", "name": "射命丸文", "lines": [["it", "三片碎片都凑齐了！请问您现在的心情如何？"], ["me", "想睡觉。"], ["it", "「巫女扬言三分钟解决战斗」……好，写上了。"], ["me", "我没说过。"], ["it", "对了，八云家的狐狸今晚没出门买油豆腐。您不觉得奇怪吗？"], ["me", "……果然是她啊。难怪今天神社这么清静。"]]},
		11: {"who": "kyouko", "name": "幽谷响子", "lines": [["it", "晚——上——好——！"], ["me", "小声一点。……你们寺里的钟敲了几下了？"], ["it", "一百零八下敲完了，又从一开始敲！还是没有天亮！"], ["me", "所以才吵得整座山都睡不着啊。"], ["it", "睡——不——着——！"], ["me", "……我去让它停下来。"]]},
		12: {"who": "yamame", "name": "黑谷山女", "lines": [["it", "哟，巫女小姐。从那口井下去，就是旧地狱哦。"], ["me", "地底看不见月亮，总该有人睡得着吧？"], ["it", "睡？旧都的人一晚上都在喝酒。不过地底最近特别热，热得有点奇怪。"], ["me", "……又是那只乌鸦。真麻烦。"], ["it", "路上小心感冒。我可没有传染给你哦，今天没有。"]]},
		13: {"who": "doremy", "name": "哆来咪·苏伊特", "lines": [["me", "……我睡着了？"], ["it", "没有。是你走得太远，走进大家的梦里来了。"], ["me", "正好。把月亮放开，我要睡觉。"], ["it", "不是我。月都的人也在问同一件事。要去的话，从这里上去比较近。"]]},
		14: {"who": "aunn", "name": "高丽野阿吽", "lines": [["it", "灵梦小姐！请等一下！那道裂口，请不要从正面进去！"], ["me", "怎么，正面有陷阱？"], ["it", "正面都是眼睛，盯得我尾巴都竖起来了。可是背面有一扇门，闻起来像神社的储藏室。"], ["me", "……我家储藏室怎么会通到这种地方。"], ["it", "我先进去看着！汪！"]]},
	},
	"marisa": {
		2: {"who": "alice", "name": "爱丽丝", "lines": [["it", "你该不会又要去图书馆吧。"], ["me", "天不亮，图书馆就不会关门。这不是好机会吗？"], ["it", "帕秋莉说，再丢一本书，就在窗户上装捕鼠夹。"], ["me", "那我走门。"], ["it", "……顺便帮我把这本还回去。记住，是「还」。"], ["me", "这个字我认识，就是不常用。"]]},
		3: {"who": "patchouli", "name": "帕秋莉", "lines": [["it", "停住的不是月亮，是夜晚本身。书上有写。"], ["me", "早说嘛，我就不用打这一架了。"], ["it", "你进门就开炮，我哪有机会说。……咳咳。"], ["me", "那该去找谁？"], ["it", "古老的月亮，要问住得最久的人。竹林里就有一位。"], ["me", "谢啦！这本先借走，路上看。"], ["it", "……那本是目录。"]]},
		4: {"who": "reimu", "name": "博丽灵梦", "lines": [["it", "你也凑齐了？"], ["me", "三片。闪闪发亮的，正想带回家呢。"], ["it", "别想了，那是境界的碎片。会把这种东西乱丢的，我只认识一个。"], ["me", "那个整天睡懒觉的？"], ["it", "就是她。我一个人去就行，你回去吧。"], ["me", "不行，这次是我先发现的。"], ["it", "……随你。输了可别来神社蹭饭。"]]},
		11: {"who": "kogasa", "name": "多多良小伞", "lines": [["it", "吓——你——一——跳——！"], ["me", "哦，小伞。命莲寺今晚有人吗？"], ["it", "一点都不惊讶……有啊，全都醒着，说要通宵念经。"], ["me", "全都在念经，也就是说，宝物库没有人看？"], ["it", "……你这句话比较吓人。"]]},
		12: {"who": "nitori", "name": "河城荷取", "lines": [["it", "盟友！你要去地底？那正好，帮我看看核融合炉的温度表。"], ["me", "温度表？那边不是有只鸟在管吗。"], ["it", "就是因为她在管啊！她上次说「红色的数字好漂亮」。"], ["me", "那确实得去看看。报酬呢？"], ["it", "炉子没炸，就是最好的报酬。"]]},
		13: {"who": "alice", "name": "爱丽丝", "lines": [["it", "你要从湖里跳进月亮？"], ["me", "倒影开了口子，不跳白不跳。"], ["it", "上一次去月亮的人，是坐火箭去的，还输得很惨。"], ["me", "所以这次我不坐火箭。帮我看着扫帚的备用零件！"]]},
		14: {"who": "narumi", "name": "矢田寺成美", "lines": [["it", "魔理沙，你背后开着一扇门哦。"], ["me", "又来？什么时候开的？"], ["it", "刚才你数碎片的时候。里面吹出来的风，一半热一半冷。"], ["me", "有风就有出口。正门是给老实人走的。"], ["it", "你要是从别的地方出来，记得回森林报个平安。"]]},
	},
	"remilia": {
		2: {"who": "sakuya", "name": "十六夜咲夜", "lines": [["it", "大小姐，地下有些动静。"], ["me", "是芙兰。她也感觉到了，今晚的月亮不对劲。"], ["it", "需要我陪您下去吗？"], ["me", "不必。姐姐去看妹妹，哪用得着带随从。"], ["it", "那么，我去准备两人份的红茶。"], ["me", "三人份。你也辛苦了。"]]},
		3: {"who": "flandre", "name": "芙兰朵露", "lines": [["it", "姐姐要出远门吗？"], ["me", "去竹林散步。月亮坏了，得有人去修。"], ["it", "我也想去。"], ["me", "今晚不行。……下次满月，我带你上屋顶。"], ["it", "拉钩哦。骗人的话，我就把屋顶弄坏。"], ["me", "（命运已经看不清了。可是这个约定，一定会实现。）"]]},
		4: {"who": "patchouli", "name": "帕秋莉", "lines": [["it", "蕾咪，碎片查出来了。是境界的一部分。"], ["me", "八云紫。那个女人又在玩什么花样。"], ["it", "你看不清命运，是因为她把「明天」藏到了缝隙后面。"], ["me", "藏起来的东西，找出来就好。捉迷藏我可从来没输过。"], ["it", "……你每次都让美铃帮你找。"], ["me", "那叫知人善任。"]]},
		11: {"who": "sakuya", "name": "十六夜咲夜", "lines": [["it", "大小姐，那座寺的钟又响了。这是今晚第三百下。"], ["me", "吵得红茶都起波纹了。"], ["it", "要我去请他们安静一些吗？"], ["me", "本小姐亲自去。半夜敲钟的人，多半也在等什么东西。"], ["it", "请带上阳伞。万一真的天亮了呢。"]]},
		12: {"who": "sakuya", "name": "十六夜咲夜", "lines": [["it", "大小姐，图书馆的地板今天特别烫。"], ["me", "地板？"], ["it", "帕秋莉大人说，热气是从很深的地方上来的。红茶已经不用另外加热了。"], ["me", "有人敢在本小姐的脚底下点火。……伞带上。"], ["it", "地底没有太阳，大小姐。"], ["me", "命运告诉我，会有的。"]]},
		13: {"who": "sakuya", "name": "十六夜咲夜", "lines": [["it", "大小姐，月都那边……您还记得上一次吗？"], ["me", "当然记得。沙子不错，海水没有味道，主人不会待客。"], ["it", "那就是要去了。"], ["me", "这次是她们的月亮坏了。上门去看笑话，不去可惜。"]]},
		14: {"who": "sakuya", "name": "十六夜咲夜", "lines": [["it", "大小姐，裂口的背面有一扇门。需要我先去敲门吗？"], ["me", "不用。让本小姐走后门，成何体统。"], ["it", "是。不过，正门那边全是眼睛，会一直盯着您看。"], ["me", "……今晚就当是微服私访。伞拿好。"]]},
	},
	"mokou": {
		2: {"who": "keine", "name": "上白泽慧音", "lines": [["it", "妹红，你脸色不好。先休息一下吧。"], ["me", "死不了的人谈什么休息。倒是你，角都歪了。"], ["it", "都怪满月一直不走！……我查了历史，今晚的事一个字都没有。"], ["me", "没有记载？"], ["it", "像是被人从中间剪掉了一段。冥界的人也许知道些什么。"], ["me", "那就去问问。死人的地方，我反倒最不熟。"]]},
		3: {"who": "youmu", "name": "魂魄妖梦", "lines": [["it", "幽幽子大人说，答案就在您最熟悉的地方。"], ["me", "……竹林啊。绕了一大圈，又要回去了。"], ["it", "大人还说，路上小心，不要死掉。……啊，对不起！"], ["me", "哈哈，没事。这种话好几百年没听人说过了。"], ["it", "那、那请您务必平安！"], ["me", "行。替我谢谢她。"]]},
		4: {"who": "kaguya", "name": "蓬莱山辉夜", "lines": [["it", "真扫兴。难得的永夜，居然不是我弄的。"], ["me", "你还觉得挺遗憾？"], ["it", "当然了。要停，也该由我来停。"], ["me", "犯人在境界的另一头。我去把月亮叫醒。"], ["it", "去吧。明天的那一场先欠着，等你回来再打。"], ["me", "……说得好像我会输一样。"]]},
		11: {"who": "keine", "name": "上白泽慧音", "lines": [["it", "妹红，村里人说，命莲寺的钟停不下来。"], ["me", "敲钟的人不累吗？"], ["it", "他们在等天亮。钟声是报早晨的，早晨不来，就只好一直敲。"], ["me", "……倒是有点明白那种心情。"], ["it", "去看看吧？顺便，把我那本书还给圣。"], ["me", "原来是跑腿啊。"]]},
		12: {"who": "keine", "name": "上白泽慧音", "lines": [["it", "旧地狱？那地方很久以前就不归地狱管了，住着一群被讨厌的妖怪。"], ["me", "听起来会合得来。"], ["it", "里面有鬼，她们最喜欢找人打架喝酒。"], ["me", "听起来更合得来了。"], ["it", "……早点回来。"]]},
		13: {"who": "keine", "name": "上白泽慧音", "lines": [["it", "月都？那不是辉夜的老家吗。"], ["me", "所以才要去看看。一千多年了，总听她提起。"], ["it", "回来的时候别带药。"], ["me", "……放心，那种东西我已经喝过了。"]]},
		14: {"who": "keine", "name": "上白泽慧音", "lines": [["it", "妹红，等等。这道裂口的背面，记着一段被藏起来的历史。"], ["me", "你头上的角还没收回去啊。写的什么？"], ["it", "「秘神看守后门」。只有这一句，后面都被涂掉了。"], ["me", "那就去问本人。你先回去睡一会儿。"], ["it", "天亮之前我都睡不着。早去早回。"]]},
	},
	"renko": {
		2: {"who": "merry", "name": "梅莉", "lines": [["it", "莲子，星星还是没有动。"], ["me", "嗯，两点三十分。不管看几次都一样。"], ["it", "山上有一座神社，那边的境界特别薄。"], ["me", "山上的神社？在我们那边，它应该早就没有了。"], ["it", "所以才要去看看，对吧？"], ["me", "不愧是梅莉，很懂嘛。"]]},
		3: {"who": "sanae", "name": "东风谷早苗", "lines": [["it", "你们也是从外面来的？！好怀念……便利店还在吗？"], ["me", "在是在。不过，草莓都是合成的了。"], ["it", "合成草莓……这就是未来啊！"], ["me", "请问，月亮的事该去哪里打听？"], ["it", "竹林！那里住着真正从月亮上来的人哦。"], ["me", "（梅莉，你听见了吗？月球旅行，今晚就能实现了！）"]]},
		4: {"who": "merry", "name": "梅莉", "lines": [["it", "碎片拼起来了……莲子，我看得见缝隙的另一边。"], ["me", "看见什么了？"], ["it", "有个人坐在那里。……长得有点像我。"], ["me", "害怕吗？"], ["it", "有一点。不过，你会陪我去吧？"], ["me", "秘封俱乐部一共就两个人，少一个就不算活动了。"]]},
		11: {"who": "merry", "name": "梅莉", "lines": [["it", "莲子，你听。钟声。"], ["me", "一百零八下，然后又从头开始。现在是两点三十分，不该敲钟啊。"], ["it", "声音是从那边传来的。那里的境界，像水面一样在晃。"], ["me", "寺庙底下有一艘船的影子……梅莉，你也看见了吧？"], ["it", "嗯，看见了。它在做飞的梦。"]]},
		12: {"who": "merry", "name": "梅莉", "lines": [["it", "莲子，这里的境界不是横着的，是竖着的。一直往下。"], ["me", "往下多深？"], ["it", "有灯，有街道，还有很多人在唱歌。"], ["me", "地底的城市！教科书上写的可是岩浆。"], ["it", "岩浆也有。"], ["me", "……那就都看一遍。"]]},
		13: {"who": "merry", "name": "梅莉", "lines": [["it", "莲子，倒影里的月亮，是朝上的。"], ["me", "月面旅行要花多少钱来着？"], ["it", "我们打工三年都不够。"], ["me", "那今晚就是秘封俱乐部的免费月面旅行！抓紧我的手，要跳了哦。"]]},
		14: {"who": "merry", "name": "梅莉", "lines": [["it", "莲子，这道裂口，我从后面看，是一扇门。"], ["me", "后面？我怎么看都只有一面。"], ["it", "你把手给我，闭上眼睛，往后退一步。"], ["me", "……真的，摸到门把手了。凉的。"], ["it", "要开吗？"], ["me", "秘封俱乐部，什么时候有过不开的门。"]]},
	},
}

## 符卡连战里谁都可能遇到谁：原来的台词是说给某个角色听的，就换成这几句
const DEFEAT_ANY := {
	"keine": "……是我太急躁了。去吧，历史会记住今晚的。",
	"flandre": "哈哈，好开心！下次也要陪我玩哦。……说好了的。",
	"sakuya_r": "……是我失礼了。时间也差不多了，请慢走。",
	"sumireko": "不愧是……幻想乡的人！刚才那招，能再来一次让我录下来吗？",
	"sanae": "输了呢。看来今晚的奇迹，站在你那边。",
	"suwako": "玩得真开心。路过湖边的时候，跟青蛙们打声招呼吧。",
	"yuyuko": "哎呀，输了。打了这么久，肚子都饿了。",
	"satori": "……输了呢。你心里那句「承让」，我听见了。",
	"patchouli_b": "咳咳……今天哮喘又犯了。下次，我会认真的。",
}
const DEFEAT := {
	"doremy": "呼……该醒的是我。请从那边上去，脚步轻一点。",
	"ringo": "啊，最后一串也掉了……算了，掉在月亮上的团子，三秒之内还能吃。",
	"clownpiece": "哇哈哈，好亮！我要去告诉主人，地上有个比太阳还亮的人！",
	"nazrin": "……反应又错了。没有人告诉我，宝物会还手啊。",
	"ichirin": "云山说，他很服气。我也是。下次来听早钟吧……如果有早上的话。",
	"murasa": "咕嘟咕嘟……沉了……好怀念的感觉……",
	"eternity": "翅膀打结了……夏天，先借给你一会儿哦。",
	"nemuno": "哼，刀口卷了。算你有本事，路让给你。……锅里还有，自己盛。",
	"aunn": "呜，没有守住……不过您不是坏人，我闻得出来。请进！",
	"maisatono": "转、转晕了……里乃，哪边是前面？……后面也行！",
	"okina_b": "哈哈，后台的戏也让你演完了。好，境界我来拨回去，从那扇门出去吧。",
	"shou": "是我修行不够……宝塔指的是那边。路上小心，还有，请别告诉娜兹玲我输了。",
	"byakuren": "很好的一拳……不，是很好的一张符。去把早晨带回来吧，花还等着开呢。",
	"kisume": "……（她缩回桶里，绳子慢慢把桶收了上去。）",
	"kutaka": "合格！……请问，刚才是第几题来着？",
	"orin": "输了输了！把我装上车吧，喵。",
	"yuugi": "哈哈哈！洒了，真的洒了一滴！痛快！这条路你随便走！",
	"utsuho": "紧急停机……咦，停机的按钮是哪一个来着？",
	"yorihime": "……承让。八百万的神明，今晚似乎也想让你过去。",
	"sagume": "……（她指了指地上，又把手指放在嘴唇上。）",
	"junko": "真是纯粹的一击。好，今晚就到这里。嫦娥，你又多活了一个晚上。",
	"keine_ex": "……拦不住你啊。她就在前面。请不要太过分。",
	"mokou_ex": "哈……好久没有打得这么痛快了。放心，躺一会儿就好。反正也死不了。",
	"clownpiece_ex": "主人——！这个人真的好亮！您快来看！",
	"hecatia_ex": "三个身体一起上都没有拦住你。好吧，这件衣服送你……不要？真的不要吗？",
	"kaguya_ex": "呵呵……今晚是你赢了，妹红。明天，后天，大后天，还长着呢。",
	"remilia": "……果然和命运说的一样。去吧，记得替我看看月亮那头是什么样子。",	"alice": "……人偶们今晚不太听话。算了，路让给你。",
	"sakuya_r": "……是我失礼了。请带上阳伞，大小姐。早些回来。",
	"koakuma": "呜……书架又全倒了……今晚别想睡了……",
	"flandre": "哈哈，好开心！姐姐，下次也要陪我玩哦。……说好了的。",
	"mystia": "呜……嗓子都唱哑了……下次来吃八目鳗，不给你打折！",
	"keine": "……是我太急躁了。去吧，妹红。历史会记住今晚的。",
	"chen": "喵呜……我要去告诉蓝大人……",
	"youmu": "是我修行不够……请进吧。幽幽子大人在等您。",
	"letty": "呼……好热。果然还是睡到冬天再说吧。",
	"wriggle": "呜……大家快散开，别被踩到……",
	"hina": "……厄都散出去了。你们回去的路上，千万小心脚下。",
	"medicine": "苏儿，我们回去吧……下次多带点毒来。",
	"kagerou": "呜呜……毛都打结了……谁也不许说出去……",
	"seiran": "呜哇，团子全滚到地上了……你要赔我一锅！",
	"iku": "……看气氛，我该退场了。前面请小心脚下。",
	"koishi": "啊，输了。……你马上就会忘记我的，不过没关系。",
	"wakasagi": "呜……不过，打完一架心情好多了。月亮的事，就拜托你啦。",
	"narumi": "够结实了。去吧，走夜路记得看脚下。",
	"yuuka": "呵呵，开得不错。花就先交给你照看，天亮了我再来。",
	"sekibanki": "……头好晕。每一颗都晕。今天的事，不许说出去。",
	"yoshika": "输了……咦？刚才在做什么来着？",
	"eiki": "……判决延期。但你要记住：活着的时间越长，该做的好事就越多。",
	"satori": "……输了呢。你心里那句「承让」，我听见了。请上去吧，夜晚的事就拜托了。",
	"yuyuko": "哎呀，真是温暖的火。下次带点烤的东西来吧。",
	"kogasa": "呜……结果被吓到的是我……",
	"komachi": "哎呀输了输了，正好当作休息。别告诉四季大人啊。",
	"sumireko": "不愧是……秘封俱乐部的后辈？咦，我为什么会这么说？",
	"aya": "号外号外！「外来人大破天狗」！……这篇还是不登了吧。",
	"nitori": "技术上没有输！下次改进一下续航！",
	"suwako": "玩得真开心。回到外面以后，路过湖边的时候，跟青蛙们打声招呼吧。",
	"sanae": "外面的世界……现在是什么样子呢？下次请讲给我听吧。",
	"patchouli_b": "咳……书可以借。但是要登记，要还。听到没有。",
	"sakuya_e": "……大小姐问起来，我就说没看见你。",
	"rumia": "呜……天还没亮，怎么就输了……",
	"daiyousei": "对不起……我只是想保护大家……",
	"cirno": "这、这次不算！我还没认真呢！",
	"meiling": "哎呀……又要被咲夜小姐骂了……",
	"patchouli": "咳咳……哮喘发作的时候，不该出来的……",
	"sakuya": "……请进吧。不过，大小姐的事，请别太为难她。",
	"tewi": "嘿嘿，输给你算我倒霉。要不要买个幸运护身符？",
	"reisen": "波长……被看穿了？怎么可能……",
	"kaguya": "呵呵，难题全解开了呢。那么，月亮的事——去问问隙间里的那位吧。",
	"eirin": "……诊断结束，你很健康。停住月亮的人不在这里，去境界的另一边找吧。",
	"ran": "……紫大人在里面等你。",
	"suika": "哈哈哈，输了输了！痛快！回去的路上，记得来喝酒啊。",
	"yukari": "好啦好啦，境界拨回去就是了。真是个不懂风雅的巫女呢。",
	"okina": "好，跳得漂亮！境界我来拨回去，紫就让她接着睡吧。",
}

const TALKS := {
	"remilia": {"lines": [
		["boss", "哎呀，是红白。夜这么长，正适合来喝杯茶。"],
		["reimu", "上次是放雾，这次是停月亮？你还真闲。"],
		["boss", "夜晚变长，对我来说只有好处。可惜，不是我干的。"],
		["reimu", "那你拦着我做什么。"],
		["boss", "命运说，今晚的你会走到很远的地方。我想亲眼看看，是不是真的。"]],
	 "choices": [
		{"text": "「看完就把路让开。」", "op": "bomb", "reply": "口气不小。那就别让我失望。"},
		{"text": "「先喝茶，再打。」", "op": "heal", "reply": "咲夜，上茶。……放心，今天的是红茶，不是别的。"}]},	"rumia": {"lines": [
		["boss", "是那样吗～？今晚的月亮好像格外好吃呢。"],
		["reimu", "月亮不能吃。还有，挡路的家伙也不能吃。"],
		["boss", "那，巫女能吃吗？"]],
	 "choices": [
		{"text": "「吃坏肚子我可不管。」", "op": "bomb", "reply": "那就试试看～！"},
		{"text": "「给你个饭团，让开吧。」", "op": "money", "n": 15, "reply": "饭团！……不对，吃完还是要打的！拿去，这是谢礼。"}]},
	"daiyousei": {"lines": [
		["boss", "请、请回去吧！琪露诺她今晚有点……"],
		["reimu", "有点什么？"],
		["boss", "有点得意忘形……我不能让你过去！"]],
	 "choices": [
		{"text": "「我就是来让她冷静一下的。」", "op": "bomb", "reply": "那……那至少先打赢我！"},
		{"text": "「别勉强，我会手下留情。」", "op": "heal", "reply": "……谢谢。不过，我也会全力以赴的！"}]},
	"meiling": {"lines": [
		["boss", "站住！这里是红魔馆，闲杂人等不得入内！"],
		["reimu", "你刚才是不是在打瞌睡？"],
		["boss", "才、才没有！门番怎么可能在值班时睡觉！"]],
	 "choices": [
		{"text": "「那就让我看看你醒着的本事。」", "op": "bomb", "reply": "求之不得！看招！"},
		{"text": "「我不告诉咲夜，你放我过去？」", "op": "money", "n": 25, "reply": "……这、这是封口费！但门还是不能让！"}]},
	"patchouli": {"lines": [
		["boss", "……吵死了。图书馆里禁止喧哗。"],
		["reimu", "外面的妖精吵得更厉害。你没注意到月亮不对劲吗？"],
		["boss", "注意到了。正在查资料。……你在妨碍我。"]],
	 "choices": [
		{"text": "「查到什么了？」", "op": "bomb", "reply": "查到了一种对付闯入者的魔法。正好试试。"},
		{"text": "「我帮你查，打完就走。」", "op": "heal", "reply": "……成交。不过先让我确认你有没有资格进书库。"}]},
	"tewi": {"lines": [
		["boss", "哎呀，迷路的巫女。要不要我带你出竹林呀？"],
		["reimu", "上次你带的路，绕了三个时辰。"],
		["boss", "那是你运气不好嘛。这次收费哦。"]],
	 "choices": [
		{"text": "「我自己走。」", "op": "bomb", "reply": "嘿嘿，那可就别怪我捣乱啦！"},
		{"text": "「运气不好的话，给点好运吧。」", "op": "money", "n": 30, "reply": "拿着，幸运的赛钱！……打完要还的哦。"}]},
	"reisen": {"lines": [
		["boss", "到此为止了，人类。师匠吩咐过，今晚谁也不许进永远亭。"],
		["reimu", "我不是谁，我是来解决异变的。"],
		["boss", "那就请看着我的眼睛——你分得清哪边是真的吗？"]],
	 "choices": [
		{"text": "「我只看子弹。」", "op": "bomb", "reply": "……有意思。那就别眨眼。"},
		{"text": "「你也没睡好吧？眼睛好红。」", "op": "heal", "reply": "这是天生的！……真是失礼的巫女。"}]},
	"suika": {"lines": [
		["boss", "唷，灵梦。这么晚还在干活？来，喝！"],
		["reimu", "你在别人的缝隙里开宴会？"],
		["boss", "人是我一点点「萃」过来的。可惜只来了妖怪。"],
		["reimu", "……所以路上才这么挤啊。"]],
	 "choices": [
		{"text": "「散场了，都给我回去。」", "op": "bomb", "reply": "想让鬼散场，得用力气说话！"},
		{"text": "「就喝一口。」", "op": "heal", "reply": "这才对嘛！喝完再打！"}]},
	"ran": {"lines": [
		["boss", "在这里止步吧，博丽的巫女。"],
		["reimu", "又是式神。你家主人呢？"],
		["boss", "紫大人正在休息。打扰她之前，请先过我这一关。"]],
	 "choices": [
		{"text": "「那就快点，我困了。」", "op": "bomb", "reply": "那就让你清醒一点。"},
		{"text": "「给你带了油豆腐。」", "op": "heal", "reply": "……！咳。心意我收下了，但职责不能让。"}]},
	"yukari": {"lines": [
		["boss", "哎呀，居然真的找到这里来了。把碎片一片一片捡起来，辛苦你了。"],
		["reimu", "果然是你。月亮是你动的手脚？"],
		["boss", "只是把夜晚和白天的境界稍微挪了一下。夜长一点，不是正适合赏月吗。"],
		["reimu", "托你的福，妖精、女仆、兔子全都乱了套。"],
		["boss", "那么，就请博丽的巫女亲手把它拨回去吧——如果你做得到的话。"]],
	 "choices": [
		{"text": "「做不到的话，我就不会来了。」", "op": "bomb", "reply": "呵呵，这才像话。来吧，让我看看这一夜你长进了多少。"},
		{"text": "「打完请我喝酒，就当没发生过。」", "op": "heal", "reply": "成交。不过酒钱嘛，就从你的赛钱箱里出好了。"}]},
	"okina": {"lines": [
		["boss", "来得正好，博丽的巫女。我是后户之神，摩多罗隐岐奈。"],
		["reimu", "怎么是你？紫呢？"],
		["boss", "她把昼夜的境界挪开以后，自己先困了，正在我背后的门里睡觉。"],
		["reimu", "……把别人的夜晚弄成这样，自己去睡了？"],
		["boss", "所以今晚的舞台由我接手。想把境界拨回去，就先让我看看你的本事。"]],
	 "choices": [
		{"text": "「把你和她一起揍醒。」", "op": "bomb", "reply": "好！就该这样。门已经开了，跳给我看吧！"},
		{"text": "「我也困了，快点结束吧。」", "op": "heal", "reply": "呵呵，那就分你一点精神。可别在舞台上打瞌睡。"}]},
	"letty": {"lines": [
		["boss", "夜晚停住的话，冬天是不是也不会过去了？"],
		["me", "现在是秋天。"],
		["boss", "夜里这么凉，我就当它是冬天了。难得醒着，不想被人赶回去睡。"]],
	 "choices": [
		{"text": "「春天到了再来找你。」", "op": "bomb", "reply": "那可不行，我现在就想玩。"},
		{"text": "「借我凉快一下。」", "op": "heal", "reply": "呵呵，别着凉。……好，凉快够了吧？"}]},
	"koakuma": {"lines": [
		["boss", "巫、巫女！图书馆今天闭馆，不对，今晚闭馆，不对……到底算今天还是明天？"],
		["me", "我不借书，我找你们管事的。"],
		["boss", "找管事的要先预约！预约本……被书压在最底下了！"]],
	 "choices": [
		{"text": "「那就不预约了。」", "op": "bomb", "reply": "强行闯入的话，我、我也是恶魔哦！"},
		{"text": "「我帮你扶书架，扶完让我过去。」", "op": "money", "n": 20, "reply": "谢谢！书里夹着的零钱都给您！……可是放您过去的话，我会被骂的！"}]},
	"kagerou": {"lines": [
		["boss", "别过来！我现在的样子……不能给人看！"],
		["me", "月亮一直圆着，所以毛一直退不下去？"],
		["boss", "你、你怎么知道！都怪这个月亮，我已经三天没出过门了！"]],
	 "choices": [
		{"text": "「我正要去修月亮，让开。」", "op": "bomb", "reply": "修好之前先让我发泄一下！"},
		{"text": "「毛茸茸的，挺可爱啊。」", "op": "heal", "reply": "可、可爱？！……谢谢。但是还是要打！"}]},
	"seiran": {"lines": [
		["boss", "欢迎光临！刚捣好的团子……啊，是巫女！"],
		["me", "大半夜在竹林里卖团子？"],
		["boss", "月亮一直圆着，赏月团子就能一直卖。你要是把月亮修好了，我可就亏大了！"]],
	 "choices": [
		{"text": "「我非修不可。」", "op": "bomb", "reply": "那就没办法了，尝尝我的子弹！"},
		{"text": "「先来一串。」", "op": "heal", "reply": "好嘞！……吃完还是要打的哦？"}]},
	"koishi": {"lines": [
		["boss", "你好呀。你刚才从我身边走过去三次了。"],
		["me", "……完全没发现。你什么时候在的？"],
		["boss", "一直都在哦。这里好多眼睛，可是没有一只看得见我。"]],
	 "choices": [
		{"text": "「现在看见了，然后呢？」", "op": "bomb", "reply": "然后就可以一起玩啦！"},
		{"text": "「一个人不无聊吗？」", "op": "heal", "reply": "不无聊。不过你问我了，我好高兴。"}]},
	"iku": {"lines": [
		["boss", "打扰了。我是龙宫的使者，永江衣玖。"],
		["me", "地震预报？现在没空听。"],
		["boss", "不，云海停住了，我也就停在这里了。看气氛，这时候我应该拦你一下。"]],
	 "choices": [
		{"text": "「你读气氛的本事有问题。」", "op": "bomb", "reply": "是吗？可是您已经举起御币了。"},
		{"text": "「那能不能读读，我很累。」", "op": "heal", "reply": "失礼了。请先歇一口气。"}]},
	"wakasagi": {"lines": [
		["boss", "别、别过来！今晚的水面一直不动，月亮掉在湖里，怎么捞都捞不走……"],
		["me", "那是倒影。"],
		["boss", "可是它一直盯着我看！盯了好几个晚上！我都睡不好觉了！"],
		["me", "睡不好就拿我撒气？"],
		["boss", "……对不起！但是我现在真的很烦躁！"]],
	 "choices": [
		{"text": "「知道了，陪你活动一下。」", "op": "bomb", "reply": "谢、谢谢你！我会轻一点的……大概！"},
		{"text": "「给我唱首歌，我就绕路。」", "op": "heal", "reply": "（歌声很好听。）……但是，还是不能绕路！"}]},
	"cirno": {"lines": [
		["boss", "站住！这片湖是本大爷的地盘！"],
		["reimu", "又是你啊。今晚雾这么大，是你搞的鬼？"],
		["boss", "不知道！但是只要打赢你，大家就会承认我是最强的了！"],
		["reimu", "……算了，问你也是白问。"]],
	 "choices": [
		{"text": "「那就速战速决。」", "op": "bomb", "reply": "哼，可别哭着回去哦！"},
		{"text": "「输了的话，湖边的赛钱归我。」", "op": "money", "n": 30, "reply": "赛、赛钱？！那是我攒了好久的……才不会输！"}]},
	"sakuya": {"lines": [
		["boss", "欢迎光临红魔馆。很遗憾，大小姐今晚不见客。"],
		["reimu", "我不是来做客的。馆里的妖精发了疯似的往外冲，怎么回事？"],
		["boss", "那是……馆内的事务。请回吧，地毯才刚打扫过。"],
		["reimu", "那可不行。月亮变成那个样子，总得有人负责。"],
		["boss", "那么，请容我用飞刀送客。"]],
	 "choices": [
		{"text": "「我赶时间，快点。」", "op": "bomb", "reply": "时间吗。在这座馆里，那是我说了算的东西。"},
		{"text": "「打完记得上茶。」", "op": "heal", "reply": "……茶已经备好了。不过，要等您站得起来再说。"}]},
	"eirin": {"lines": [
		["boss", "欢迎光临永远亭。急诊请走左边，闹事请走右边。"],
		["reimu", "我是来解决异变的。"],
		["boss", "那就是右边了。月亮停住的事，我们也很困扰。"],
		["reimu", "不是你们干的？上次把月亮藏起来的，可就是你。"],
		["boss", "所以这次更要先确认一下，来的是不是合适的人。"]],
	 "choices": [
		{"text": "「随你确认。快点就行。」", "op": "bomb", "reply": "那么，体检开始。"},
		{"text": "「……先给我点提神的药。」", "op": "heal", "reply": "熬夜的巫女真不少见呢。喝了它，苦的。"}]},
	"kaguya": {"lines": [
		["boss", "哎呀，这么晚了还有客人。永琳，是你叫的外卖吗？"],
		["reimu", "谁是外卖啊。竹林里的兔子到处乱窜，是你们干的吧。"],
		["boss", "今晚的月亮有些奇怪，她们只是坐不住罢了。"],
		["reimu", "月亮……果然，一路上的异变都和它有关。"],
		["boss", "想知道的话，就先解开我的难题吧。放心，今晚只出三道。"]],
	 "choices": [
		{"text": "「三道就三道。」", "op": "bomb", "reply": "真干脆。上一个这么说的人，现在还在竹林里迷路呢。"},
		{"text": "「解开了有奖品吗？」", "op": "money", "n": 40, "reply": "呵呵，先付你一点定金好了。剩下的，赢了再说。"}]},
}

## 第三章的 Boss 是永琳时的普通结局（没去成终章）
## Extra 关：打败终章的 Boss 之后开放。竹林深处的一波小怪 → 慧音 → 真正的对手（妹红自己来的话，对手是辉夜）
const EXTRA := [
	{"id": "", "ch": 2, "kind": "battle", "bg": "bamboo", "name": "竹林深处的妖怪", "pic": "p_tewi", "tex": "c_rabbit", "mobs": ["rabbit", "bamboo", "bigghost", "ghost"], "mobs2": ["mochi", "shoot", "bigmochi", "firefly"], "mobs3": ["pill", "syringe", "mortar", "moonfly"]},
	{"id": "keine_ex", "ch": 2, "kind": "boss", "bg": "bamboo"},
	{"id": "mokou_ex", "ch": 3, "kind": "boss", "bg": "bamboo", "talk": true},
]
const EXTRA_END := {
	"reimu": "「下次再来，就当是试胆大会吧。」「谁会特地来被火烧啊。」灵梦拍掉袖子上的火星，天已经亮了。",
	"marisa": "魔理沙的帽檐烧焦了一圈。「这火不错，借我拿去炼丹炉用用？」「……你不会真的打算还吧。」",
	"remilia": "「不会死的人类啊。要不要来红魔馆当厨师？火候一定很好。」「我只会烤鸡肉串。」「那就烤鸡肉串。」",
	"mokou": "两个人并排躺在烧秃了一片的竹林里。「今晚算我赢。」「嗯，今晚算你赢。明天再来吧。」",
	"renko": "「梅莉，你看，她真的又站起来了！」「莲子，这时候应该先道歉吧……」妹红笑了一声，送她们走出了竹林。",
}
## 第二个 Extra 关：走过月都、又打败过终章的 Boss 之后开放
const EXTRA2 := [
	{"id": "", "ch": 2, "kind": "battle", "bg": "hell", "name": "从地狱来的妖精", "pic": "p_clownpiece", "tex": "c_fairy_red", "anim": true, "mobs": ["fairy_red", "candle", "bigskull", "wisp"], "mobs2": ["moonflag", "probe", "mooncannon", "robe"], "mobs3": ["fairy", "hanabi", "bigfairy", "wisp"]},
	{"id": "clownpiece_ex", "ch": 2, "kind": "boss", "bg": "hell"},
	{"id": "hecatia_ex", "ch": 3, "kind": "boss", "bg": "hell", "talk": true},
]
const EXTRA2_END := {
	"reimu": "「玩够了就回去。地狱没有人看着，不要紧吗？」「不要紧，我有三个身体呢。」灵梦想了想自己一个人扫的院子，忽然觉得很羡慕。",
	"marisa": "「三个身体，一个看家，一个做实验，一个睡觉……这魔法我也要学！」「你一个就够吵了。」皮丝在旁边用力点头。",
	"remilia": "「你的品位实在糟糕。」「哎呀，你的帽子也不差。」两个人互相打量了很久，最后各自觉得是自己赢了。",
	"mokou": "「地狱欢迎你，随时。」「我去不了，你知道的。」「所以才欢迎呀。」妹红愣了一下，笑出了声。",
	"renko": "「梅莉，我买到纪念品了！」「莲子，那件衣服你打算在哪里穿？」「……社团活动的时候？」",
}
const EXTRA2_TALKS := {
	"reimu": {"lines": [
		["boss", "哎呀，就是你把我家的妖精弄哭了？"],
		["me", "是她先放火的。你是谁？……那件衣服是怎么回事？"],
		["boss", "地狱的女神，赫卡提亚。衣服怎么了？很贵的哦。"],
		["me", "没什么。只是忽然觉得，紫的审美也还可以。"],
		["boss", "很好。异界的我、地球的我、月亮的我，刚才一致同意要揍你。"]],
	 "choices": [
		{"text": "「三个一起来，省得我跑三趟。」", "op": "bomb", "reply": "口气真大！我喜欢！"},
		{"text": "「……我道歉，衣服很好看。」", "op": "heal", "reply": "真的？！那给你留半条命好了。"}]},
	"marisa": {"lines": [
		["me", "喂，你头上顶着的那个，是真的月亮吗？"],
		["boss", "是真的哦。那边那颗也是真的地球。"],
		["me", "那我现在站在哪里？"],
		["boss", "好问题。答得出来的人，都已经在我这边了。"]],
	 "choices": [
		{"text": "「那就打到你答出来为止！」", "op": "bomb", "reply": "哈哈，人类果然有趣。来！"},
		{"text": "「卖不卖？小的那颗就行。」", "op": "money", "n": 60, "reply": "不卖。给你点零钱，去买个地球仪吧。"}]},
	"remilia": {"lines": [
		["boss", "哦，恶魔。按规矩，你该叫我一声大人。"],
		["me", "我家在湖边，不归地狱管。……再说，谁会对那种衣服低头。"],
		["boss", "「欢迎来到地狱」，写得多亲切呀。你家门口写的是什么？"],
		["me", "什么都没有写。门番在睡觉。"]],
	 "choices": [
		{"text": "「跪下的会是你，三个一起。」", "op": "bomb", "reply": "好大的派头。那我可要认真了。"},
		{"text": "「……给我也做一件，要红的。」", "op": "heal", "reply": "眼光不错嘛！先量一下尺寸。"}]},
	"mokou": {"lines": [
		["boss", "你就是那个，名单上永远不会来的人。"],
		["me", "名单？"],
		["boss", "死者的名单呀。你和你那位邻居的名字后面，都画着叉。"],
		["me", "那真是给你们添麻烦了。"],
		["boss", "所以我亲自来看看，烧不死的人，用地狱的火能不能烧热。"]],
	 "choices": [
		{"text": "「正好，我也想比比火候。」", "op": "bomb", "reply": "皮丝，看好了，这才叫玩火。"},
		{"text": "「有酒吗？坐下来烤火也行。」", "op": "heal", "reply": "有哦。先喝一口，再烤你。"}]},
	"renko": {"lines": [
		["me", "梅莉，快看，那个人头上顶着三颗星球！质量是怎么算的？"],
		["boss", "用不着算，它们很听话。你们两个，是从没有我的那个世界来的吧？"],
		["me", "没有你？"],
		["boss", "在你们那边，已经没有人相信地狱了。真寂寞呀。"]],
	 "choices": [
		{"text": "「那就让我们亲眼见识一下！」", "op": "bomb", "reply": "好！回去记得告诉大家，要写得可怕一点！"},
		{"text": "「我们信。衣服上写着呢。」", "op": "heal", "reply": "……我决定了，这两个孩子我要好好招待。"}]},
}
## Extra 关开打前的对话
const EXTRA_TALKS := {
	"reimu": {"lines": [
		["boss", "这么晚还在竹林里转，迷路了？要出去的话我送你。"],
		["me", "不是迷路。永远亭的公主说，竹林里有个很会玩火的，要我来看看。"],
		["boss", "辉夜叫你来的？……哦，又是来杀我的啊。"],
		["me", "谁要杀你了。我只是来确认会不会烧到神社。"],
		["boss", "那你最好亲自确认一下。先说好，我可是死不了的。"]],
	 "choices": [
		{"text": "「那我就不用留手了。」", "op": "bomb", "reply": "好久没人这么说了。来吧！"},
		{"text": "「有没有茶喝？」", "op": "heal", "reply": "打完再说……算了，先喝一口。"}]},
	"marisa": {"lines": [
		["me", "找到了！竹林里半夜冒火光的，就是你吧。"],
		["boss", "黑白的。你也是辉夜派来的？"],
		["me", "没人派我。我就是想看看，不死鸟的羽毛能不能当燃料。"],
		["boss", "能是能，就怕你的炉子先烧穿。"]],
	 "choices": [
		{"text": "「火力可是我的强项。」", "op": "bomb", "reply": "哈，那就比比看谁的火大。"},
		{"text": "「先借我一根，死了还你。」", "op": "money", "n": 60, "reply": "哪有人这样借东西的……给你点钱，去买炭吧。"}]},
	"remilia": {"lines": [
		["me", "一股烧焦的味道。竹林的待客之道真特别。"],
		["boss", "吸血鬼？永远亭今晚的客人越来越怪了。"],
		["me", "那边的公主说，这里有一个喝了不老药的人类。我来尝尝，不会死的血是什么味道。"],
		["boss", "尝倒是可以。烫嘴别怪我。"]],
	 "choices": [
		{"text": "「我的命运里没有「烫伤」两个字。」", "op": "bomb", "reply": "那就让你今晚认识一下！"},
		{"text": "「在那之前，献上贡品吧。」", "op": "money", "n": 60, "reply": "……就当打发小孩。拿去。"}]},
	"mokou": {"lines": [
		["boss", "竹林烧得真亮。我还以为天亮了呢。"],
		["me", "辉夜。难得你自己走出来。"],
		["boss", "异变都结束了，我们的事可还没完。今晚我不出题，也不放水。"],
		["me", "正好。我也一千年没用过全力了。"]],
	 "choices": [
		{"text": "「今晚死几次算输？」", "op": "bomb", "reply": "谁先说「够了」谁输。来吧，妹红。"},
		{"text": "「打完去吃夜宵，你请。」", "op": "money", "n": 60, "reply": "呵呵，钱先放你那儿。反正输的人是你。"}]},
	"renko": {"lines": [
		["me", "梅莉说得没错，境界的裂缝真的通到竹林里……咦，有人？"],
		["boss", "两个人类。这里到了晚上可不是散步的地方。"],
		["me", "你、你刚才是不是着火了？！不疼吗？"],
		["boss", "习惯了。看来送你们出去之前，得先让你们知道什么叫危险。"]],
	 "choices": [
		{"text": "「秘封俱乐部，开始活动！」", "op": "bomb", "reply": "名字倒是挺响亮。接好了！"},
		{"text": "「请问可以采访一下吗？」", "op": "heal", "reply": "……你们胆子真大。先坐下歇口气吧。"}]},
}

## 终章对上隐岐奈时的结局
const END_OKINA := {
	"reimu": "隐岐奈把境界拨回原位，合上了背后的门。紫睡到第二天中午才醒，听完经过，只问了一句：「谁付的酒钱？」",
	"marisa": "隐岐奈拨回了境界。魔理沙回到森林，对着镜子看了半天自己的后背，最后往上面贴了一张「谢绝开门」。",
	"remilia": "天终于要亮了。蕾米莉亚回到馆里，吩咐咲夜把王座垫高三寸：「不能输给那把椅子。」",
	"mokou": "月亮落下去了。慧音趴在桌上打瞌睡，头上的角不见了。妹红添了一把火，觉得后背比平时暖和一点。",
	"renko": "推开那扇门，外面是京都的早晨，表针又开始走了。两人回头去看，身后只有一面普通的墙。「呐，梅莉，今晚再来一次？」",
}

const END_EIRIN := {
	"reimu": "永琳收起了弓，说她也在找停住月亮的人。可月亮还是有点不对劲。",
	"marisa": "药没拿成，倒是拿到了一张「健康诊断书」。可天还是没亮，好像还有个更大的家伙躲在后面。",
	"remilia": "月之头脑也说不出答案，月亮还是停在那里。真正动手的人，藏在命运的缝隙后面。",
	"mokou": "和永琳打完一场，心情没有变好，月亮也没有动。看来这次真不是永远亭干的。",
	"renko": "那位医生替两人量了体温，说「梦还没到醒的时候」。抬头看星星，还是两点三十分。",
}

## 事件。ops: ["money",n] ["heal",n] ["hurt",n] ["bomb"] ["relic",最低稀有度] ["upgrade"] ["maxhp",n]
##   ["mod"] 随机改造 / ["weapon"] 随机新符札 / ["power"] 伤害永久+10% / ["shield",n] 护身结界 / ["doll"] 替身人偶 / ["rebranch"] 一张 Lv3 攻符重选分支 / ["slot"] 秘符栏位+1 / ["shard"] 境界碎片
## ch: 只在这些章节出现（不写 = 任何章节）
## cost: 需要花的钱；alt: 50% 概率改为执行 alt
## 第三章的线索事件（集碎片用，不进普通事件池）
## 委托（见 quest.gd）。键是委托人的立绘名；need 写成数组时按章取
const QUEST_COND := {
	"nohit": "无伤打赢 %d 场战斗", "graze": "擦弹合计 %d 次", "nobomb": "不放符卡打赢 %d 场精英或 Boss", "kill": "击破 %d 个敌人",
	"fast": "%d 场普通战斗在 50 秒内打赢", "cap": "收取 %d 张符卡", "hold": "同时持有 %d 钱", "nodes": "经过 %d 个不用战斗的地方（事件、商店、神社、宝箱）",
	"combo": "擦弹连击达到 %d", "hits": "从现在起到打赢这一章的 Boss，被弹不超过 %d 次", "bomb": "放 %d 次符卡", "wx": "打赢 %d 场有天气的战斗",
	"sweep": "放一次符卡抹掉 %d 发敌弹", "lv": "攻符的等级合计提高 %d（拿到新攻符也算）",
}
const QUESTS := {
	"aya": {"type": "nohit", "need": 2, "ask": "「毫发无伤」的头条还空着呢！只要被我拍到，明天的号外就是你。", "ok": "拍到了，拍到了！这是稿费，下次也拜托了哦。", "ops": [["relic", 0], ["money", 20]]},
	"nitori": {"type": "graze", "need": [100, 140, 180], "ask": "盟友，帮我试试这台擦弹计数器！挂在身上就行，保证不会爆炸。", "ok": "数据真漂亮！计数器爆炸了也没关系，这个改造零件送你。", "ops": [["mod"]]},
	"patchouli": {"type": "nobomb", "need": 1, "ask": "……我在写论文。题目是「不放符卡能否战胜强敌」，还缺一个实例。", "ok": "论点成立。……这几页批注给你，比书上写的有用。", "ops": [["upgrade"]]},
	"rinnosuke": {"type": "kill", "need": [90, 200, 280], "ask": "夜里的妖精太吵，客人都不敢来香霖堂了。能请你清静清静吗？", "ok": "安静多了。虽然还是没有客人。这是一点心意。", "ops": [["money", 80]]},
	"keine": {"type": "fast", "need": 2, "ask": "外面打得太久，孩子们都睡不着。麻烦你收场收得快一点。", "ok": "都睡熟了，辛苦你。来，吃点热的再走。", "ops": [["heal", 2], ["bomb"]]},
	"sanae": {"type": "cap", "need": 2, "ask": "是时候让大家见识信仰的力量了！请漂漂亮亮地收取符卡吧！", "ok": "看到了吗，这就是奇迹！守矢神社的宝物，请收下！", "ops": [["relic", 1]]},
	"tewi": {"type": "hold", "need": [130, 200, 260], "ask": "嘿嘿，我会看相哦。攒得住钱的人，才有资格分到我的好运。", "ok": "看吧，运气跟着钱走。放心，你的钱我一文都没拿。……真的。", "ops": [["relic", 0]]},
	"komachi": {"type": "nodes", "need": 3, "ask": "走那么急干嘛。路边的茶摊、神社，都去坐坐再说嘛。", "ok": "脸色好多了吧？偷懒也是一门学问。这是船钱，找给你的。", "ops": [["heal", 1], ["money", 40]]},
	"youmu": {"type": "combo", "need": [20, 24, 28], "ask": "我想看看，心无杂念的人能贴着弹幕走多远。请让我见识一下。", "ok": "受教了。这是我练剑时记下的心得，请务必收下。", "ops": [["mod"]]},
	"reisen": {"type": "hits", "need": 3, "ask": "师父要我记录服药后的反应。放心，只是让人少挨几下的药。", "ok": "疗效很好！师父说，剩下的药也一起给你。", "ops": [["maxhp", 1], ["heal", 1]]},
	"suika": {"type": "bomb", "need": 4, "ask": "今晚太冷清了！把存着的符卡都放出来，给我热闹热闹！", "ok": "痛快！这壶酒借你挡一挡，喝完记得还我。", "ops": [["shield", 2]]},
	"mystia": {"type": "wx", "need": 1, "ask": "天气越怪，出来吃夜宵的客人越多。去那种地方帮我招揽招揽吧。", "ok": "今晚全卖光啦！剩下这串烤八目鳗请你吃。", "ops": [["heal", 1], ["money", 40]]},
	"sakuya": {"type": "sweep", "need": [90, 120, 150], "skip": ["remilia"], "ask": "院子里落得到处都是弹幕。可以的话，请一次打扫干净。", "ok": "一尘不染。大小姐也很满意，这是给你的谢礼。", "ops": [["shield", 1], ["money", 40]]},
	"ran": {"type": "lv", "need": 3, "ask": "我在验算你的成长曲线。攻符再精进几级，就能得出结论了。", "ok": "和计算结果完全一致。这是多出来的预算，拿去用吧。", "ops": [["money", 70]]},
}

const CLUE_EVENT := {"title": "竹林里的纸人", "art": "ev_clue",
	"talk": [["旁白", "一张纸人飘到你面前，上面用工整的字写着一行问题。"], ["纸人", "主人的式神出题：『紫大人此刻正在做什么？』答对的人，可以拿走境界的碎片。"]],
	"choices": [
		{"text": "在修补博丽大结界", "say": "纸人：「……很遗憾。」它化作一阵风消失了。", "ops": [["money", 10]]},
		{"text": "在睡觉", "say": "纸人：「正确。紫大人一年里有大半时间在睡觉。请收下吧。」", "ops": [["shard"]]},
		{"text": "在吃油豆腐", "say": "纸人：「那是出题的人喜欢的东西。」它化作一阵风消失了。", "ops": [["money", 10]]}]}

## 第二章的隙间节点
const GAP_EVENT := {"title": "隙间", "art": "ev_gap",
	"talk": [["旁白", "空间裂开了一道缝，无数只眼睛在里面眨着。"], ["蓝", "能一路擦着弹幕走到这里，看来你的胆子不小。"], ["蓝", "这是紫大人的意思——拿着它，然后继续往前走吧。"]],
	"choices": [
		{"text": "收下碎片", "say": "（碎片微微发烫。隙间合上了。）", "ops": [["shard"]]}]}

const EVENTS := [
	{"title": "路边的小神社", "art": "ev_shrine", "text": "参道旁有一座没人打理的小神社，赛钱箱里空空如也。",
	 "talk": [["旁白", "参道旁有一座没人打理的小神社，赛钱箱里空空如也。"], ["灵梦", "……同行啊。看着怪心酸的。"]],
	 "choices": [
		{"text": "投入20钱（回2心）", "cost": 20, "say": "（清脆的一声，心里踏实了不少。）", "ops": [["heal", 2]]},
		{"text": "只是拜一拜（符卡槽充满）", "ops": [["bomb"]]},
		{"text": "离开", "ops": []}]},
	{"title": "河童的摊位", "art": "ev_kappa", "text": "荷取在路边兜售一些看起来很可疑的发明。",
	 "talk": [["荷取", "哟，盟友！来看看河童的最新发明吧，童叟无欺！"], ["灵梦", "上次你卖我的自动扫帚，把神社的屋顶扫飞了。"], ["荷取", "那、那是旧型号！这次的绝对没问题！"]],
	 "choices": [
		{"text": "花40钱买一件（随机宝具）", "cost": 40, "say": "荷取：「谢谢惠顾！坏了不退哦！」", "ops": [["relic", 0]]},
		{"text": "帮忙试用（一半概率强化符札，一半概率受伤）", "ops": [["upgrade"]], "alt": [["hurt", 1]]},
		{"text": "离开", "ops": []}]},
	{"title": "三月精的恶作剧", "art": "ev_fairies", "text": "回过神来，钱包已经被光之三妖精摸走了。",
	 "talk": [["桑尼", "嘿嘿，得手啦！巫女的钱包好轻哦！"], ["露娜", "嘘——！她看过来了！"], ["灵梦", "……你们三个，给我站住。"]],
	 "choices": [
		{"text": "追上去（失去1心，夺回并多拿50钱）", "say": "斯塔：「呜哇，她真的追上来了——！」", "ops": [["hurt", 1], ["money", 50]]},
		{"text": "算了（失去15钱）", "ops": [["money", -15]]}]},
	{"title": "湖边的茶会", "art": "ev_tea", "text": "雾气里摆着一张小桌，一壶红茶还冒着热气，四下无人。",
	 "talk": [["旁白", "雾气里摆着一张小桌，一壶红茶还冒着热气，四下无人。"], ["灵梦", "这个香味……是红魔馆的茶叶。谁落在这儿的？"]],
	 "choices": [
		{"text": "坐下喝一杯（回1心）", "say": "（很好喝。身体暖和起来了。）", "ops": [["heal", 1]]},
		{"text": "顺走茶叶（获得30钱）", "ops": [["money", 30]]}]},
	{"title": "毛玉的大群", "art": "ev_kedama", "text": "数不清的毛玉堵住了去路，在空中滚来滚去。",
	 "talk": [["旁白", "数不清的毛玉堵住了去路，在空中滚来滚去。"], ["灵梦", "啧，偏偏在这种时候。"]],
	 "choices": [
		{"text": "强行突破（失去1心，强化一张符札）", "say": "（弄得一身毛，不过手感练出来了。）", "ops": [["hurt", 1], ["upgrade"]]},
		{"text": "绕路走", "ops": []}]},
	{"title": "香霖的委托", "art": "ev_kourin", "text": "森近霖之助拿出一件来历不明的古道具，想请你试用。",
	 "talk": [["霖之助", "你来得正好。这件道具是今早在无缘冢捡到的。"], ["灵梦", "又是来历不明的东西。它有什么用？"], ["霖之助", "名字是知道的，用途嘛……所以才想请你试试。"]],
	 "choices": [
		{"text": "接受（心的上限-1，获得稀有宝具）", "say": "霖之助：「果然很有意思。记得告诉我使用感想。」", "ops": [["maxhp", -1], ["relic", 1]]},
		{"text": "婉拒（获得15钱）", "ops": [["money", 15]]}]},
	{"title": "迷路的妖精", "art": "ev_road", "ch": [1, 2],
	 "talk": [["旁白", "一只小妖精蹲在路边抹眼泪，她找不到回湖的路了。"], ["灵梦", "……真麻烦。湖在那边，顺着雾走。"]],
	 "choices": [
		{"text": "送她一程（符卡槽充满）", "say": "小妖精：「谢谢巫女姐姐！这个送给你！」（是一团暖暖的灵力。）", "ops": [["bomb"]]},
		{"text": "指个方向就走（捡到她掉的 20 钱）", "say": "（她跑远了，地上留下几枚亮晶晶的东西。）", "ops": [["money", 20]]}]},
	{"title": "赛钱箱上的猫", "art": "ev_shrine",
	 "talk": [["旁白", "一只黑猫蹲在赛钱箱上，尾巴有两条。"], ["灵梦", "……是那个地狱的猫吧。别在别人家神社偷懒。"]],
	 "choices": [
		{"text": "摸摸它（回 1 心）", "say": "（猫咪咕噜咕噜地蹭了蹭你。）", "ops": [["heal", 1]]},
		{"text": "喂它小鱼干（花 10 钱，获得一个符札改造）", "cost": 10, "say": "（猫叼来了一张写满奇怪符文的纸条。）", "ops": [["mod"]]},
		{"text": "把它赶走", "say": "（猫不情不愿地跳走了。）", "ops": []}]},
	{"title": "魔法使的箩筐", "art": "ev_road",
	 "talk": [["旁白", "路边放着一个没人看管的箩筐，里面是五颜六色的蘑菇。"], ["灵梦", "这个丢三落四的作风……肯定是魔理沙的。"]],
	 "choices": [
		{"text": "吃红色的（可能回 2 心，也可能失去 1 心）", "say": "（味道……很刺激。）", "ops": [["heal", 2]], "alt": [["hurt", 1]]},
		{"text": "吃蓝色的（符卡槽充满）", "say": "（浑身的灵力都在往外冒。）", "ops": [["bomb"]]},
		{"text": "不吃来路不明的东西", "say": "（明智的选择。大概。）", "ops": []}]},
	{"title": "废弃的符札堆", "art": "ev_road",
	 "talk": [["旁白", "草丛里散落着一堆写废的符札，墨迹还没干透。"]],
	 "choices": [
		{"text": "翻找还能用的（获得一个符札改造）", "say": "（有一张的写法很有意思，可以学一学。）", "ops": [["mod"]]},
		{"text": "捆起来卖废纸（获得 35 钱）", "say": "（香霖堂居然真的收。）", "ops": [["money", 35]]}]},
	{"title": "河童的赌局", "art": "ev_kappa",
	 "talk": [["荷取", "盟友，来玩一把吧！猜这枚硬币是正是反，猜中翻倍还多！"], ["灵梦", "你的硬币不会两面都是正面吧。"], ["荷取", "怎、怎么会呢！"]],
	 "choices": [
		{"text": "押 30 钱（一半概率赢回 80）", "cost": 30, "say": "荷取：「开——！」", "ops": [["money", 80]], "alt": []},
		{"text": "不赌", "say": "荷取：「真没劲。」", "ops": []}]},
	{"title": "流星", "art": "ev_shrine",
	 "talk": [["旁白", "一颗流星拖着长长的尾巴划过夜空。"], ["灵梦", "许个愿吧。虽然神社的巫女对着星星许愿有点奇怪。"]],
	 "choices": [
		{"text": "想变强（强化一张符札）", "say": "（手里的符札微微发亮。）", "ops": [["upgrade"]]},
		{"text": "想发财（获得 40 钱）", "say": "（脚边叮当一声。……真的假的。）", "ops": [["money", 40]]},
		{"text": "想平安（花 40 钱供奉，心的上限 +1）", "cost": 40, "say": "（心里踏实了许多。）", "ops": [["maxhp", 1], ["heal", 1]]}]},
	{"title": "人里的茶摊", "art": "ev_tea",
	 "talk": [["旁白", "这么晚了，人里外头的茶摊还亮着灯。"], ["摊主", "巫女大人！今晚的月亮怪吓人的，喝口茶压压惊吧。"]],
	 "choices": [
		{"text": "买团子（花 25 钱，回 2 心）", "cost": 25, "say": "（软糯香甜。）", "ops": [["heal", 2]]},
		{"text": "买茶叶（花 40 钱，获得一件宝具）", "cost": 40, "say": "摊主：「这可是压箱底的好东西。」", "ops": [["relic", 0]]},
		{"text": "听听闲话", "say": "摊主：「听说啊，敢贴着弹幕走的人，会在红魔馆一带看见奇怪的缝隙。还有，竹林里有会出题的纸人……」", "ops": []}]},
	{"title": "结界的裂缝", "art": "ev_gap",
	 "talk": [["旁白", "半空中裂开了一道口子，里面黑漆漆的，好像有东西在发光。"]],
	 "choices": [
		{"text": "伸手进去摸（可能摸到稀有宝具，也可能被咬）", "say": "（指尖碰到了什么……）", "ops": [["relic", 1]], "alt": [["hurt", 1]]},
		{"text": "把它封印起来（符卡槽充满，获得 20 钱谢礼）", "say": "（封印完成。裂缝里掉出了几枚硬币。）", "ops": [["bomb"], ["money", 20]]}]},
	{"title": "图书馆的禁书", "art": "ev_library", "ch": [2],
	 "talk": [["帕秋莉", "……那一架是禁书。别碰。"], ["灵梦", "你越说别碰，我越想看。"]],
	 "choices": [
		{"text": "翻开（失去 1 心，获得一个改造并强化一张符札）", "say": "（书页里窜出一道魔力，烫得你一缩手——但内容记住了。）", "ops": [["hurt", 1], ["mod"], ["upgrade"]]},
		{"text": "顺走一本（获得一件宝具，赔偿 20 钱）", "say": "帕秋莉：「……借书证。还有押金。」", "ops": [["relic", 0], ["money", -20]]},
		{"text": "放回去", "say": "帕秋莉：「难得你听话。」", "ops": []}]},
	{"title": "女仆的茶歇", "art": "ev_tea", "ch": [2],
	 "talk": [["旁白", "走廊拐角，几个妖精女仆围着茶壶偷懒。"], ["妖精女仆", "嘘——！别告诉女仆长！分你一杯！"]],
	 "choices": [
		{"text": "一起偷懒（回 2 心）", "say": "（红魔馆的红茶果然名不虚传。）", "ops": [["heal", 2]]},
		{"text": "收封口费（获得 40 钱）", "say": "妖精女仆：「呜……这个月的零花钱……」", "ops": [["money", 40]]}]},
	{"title": "红魔馆的酒窖", "art": "ev_kourin", "ch": [2],
	 "talk": [["旁白", "误打误撞走进了酒窖。架子上的酒瓶标着五百年前的年份。"]],
	 "choices": [
		{"text": "喝一杯（失去 1 心，伤害永久 +10%）", "say": "（一股热流从喉咙烧到指尖。）", "ops": [["hurt", 1], ["power"]]},
		{"text": "带走一瓶卖钱（获得 45 钱）", "say": "（咲夜应该不会数吧。）", "ops": [["money", 45]]},
		{"text": "原路退出去", "say": "（什么都没看见。）", "ops": []}]},
	{"title": "捣药的兔子", "art": "ev_bamboo", "ch": [3],
	 "talk": [["妖怪兔", "嘿哟、嘿哟……啊，是巫女。师匠的药还没捣完呢。"], ["帝", "要不要帮忙呀？有报酬哦～"]],
	 "choices": [
		{"text": "帮忙捣药（回 1 心，获得 1 层护身结界）", "say": "妖怪兔：「谢谢！这是试作品，拿去用吧！」", "ops": [["heal", 1], ["shield", 1]]},
		{"text": "买成品（花 50 钱，心的上限 +1）", "cost": 50, "say": "帝：「永琳特制，童叟无欺～」", "ops": [["maxhp", 1], ["heal", 1]]},
		{"text": "没空", "say": "帝：「真无趣。」", "ops": []}]},
	{"title": "竹林的陷阱", "art": "ev_bamboo", "ch": [3],
	 "talk": [["旁白", "前面的落叶铺得太整齐了，一看就是陷阱。坑的另一边放着一个钱袋。"], ["灵梦", "……那只兔子。"]],
	 "choices": [
		{"text": "跳过去拿（一半概率拿到 60 钱，一半概率掉坑失去 1 心）", "say": "（深吸一口气——）", "ops": [["money", 60]], "alt": [["hurt", 1]]},
		{"text": "绕路", "say": "（远处传来一声失望的咂嘴声。）", "ops": []}]},
	{"title": "竹简的残页", "art": "ev_clue", "ch": [3],
	 "talk": [["旁白", "竹枝上挂着一卷残破的竹简，写的是很久以前某位公主的故事。"]],
	 "choices": [
		{"text": "读一读（强化一张符札）", "say": "（故事里的五件宝物，给了你一点启发。）", "ops": [["upgrade"]]},
		{"text": "拿来生火取暖（回 1 心）", "say": "（暖和多了。希望那位公主不要知道。）", "ops": [["heal", 1]]}]},
	{"title": "无名的墓", "art": "ev_road", "ch": [2, 3, 4],
	 "talk": [["旁白", "路边有一座没有名字的小墓，前面放着枯掉的花。"]],
	 "choices": [
		{"text": "供奉 40 钱（获得稀有宝具）", "cost": 40, "say": "（一阵凉风拂过，墓前多了一样东西。）", "ops": [["relic", 1]]},
		{"text": "合掌（符卡槽充满）", "say": "（心静下来了。）", "ops": [["bomb"]]}]},
	{"title": "镜中的自己", "art": "ev_gap", "ch": [3, 4],
	 "talk": [["旁白", "缝隙里映出了另一个你，她做着和你相反的动作。"], ["镜中的灵梦", "……"]],
	 "choices": [
		{"text": "和她对视（失去 1 心，获得一个改造和一张新符札）", "say": "（她笑了一下，把什么东西递了过来。）", "ops": [["hurt", 1], ["mod"], ["weapon"]]},
		{"text": "打碎它（获得 30 钱）", "say": "（碎片落在地上，变成了硬币。）", "ops": [["money", 30]]}]},
	{"title": "式神的考验", "art": "ev_gap", "ch": [4],
	 "talk": [["纸人", "来者止步。答对问题，方可得到赏赐：『八云蓝有几条尾巴？』"]],
	 "choices": [
		{"text": "九条", "say": "纸人：「正确。」", "ops": [["relic", 1]]},
		{"text": "七条", "say": "纸人：「错误。」（纸人炸开了。）", "ops": [["hurt", 1]]},
		{"text": "两条", "say": "纸人：「那是猫。」", "ops": []}]},
	# ---- 角色专属事件（who：只有这个角色会遇到；["skill"] = 随机一张专属秘符）
	{"title": "天狗的采访", "art": "ev_tengu",
	 "talk": [["文", "号外号外——啊，正好！能说说今晚的异变吗？一句就好！"], ["灵梦", "你的报纸拿来垫锅底正合适。"], ["文", "至少说明您家每天都订着呢！"]],
	 "choices": [
		{"text": "认真回答（获得 30 钱稿费，符卡槽充满）", "say": "文：「标题就叫『夜行者的独白』！」", "ops": [["money", 30], ["bomb"]]},
		{"text": "拿独家照片交换（失去 1 心，获得一件宝具）", "say": "文：「再贴近弹幕一点！对，就是这个表情！」", "ops": [["hurt", 1], ["relic", 0]]},
		{"text": "无可奉告", "say": "文：「那我就自由发挥了哦？」", "ops": []}]},
	{"title": "骚灵的排练", "art": "ev_prism", "ch": [1, 2, 3],
	 "talk": [["旁白", "没有人的空地上，三件乐器自己演奏着。小号、提琴、键盘各拉各的调。"], ["灵梦", "是骚灵三姐妹啊。大半夜的排练，扰民。"]],
	 "choices": [
		{"text": "跟着躁动的小号（强化一张符札，失去 1 心）", "say": "（血一下子热了起来，手停不下来。）", "ops": [["upgrade"], ["hurt", 1]]},
		{"text": "听沉静的提琴（回 1 心，符卡槽充满）", "say": "（呼吸慢慢平稳下来。）", "ops": [["heal", 1], ["bomb"]]}]},
	{"title": "忘记主人的雨伞", "art": "ev_umbrella", "ch": [1, 2],
	 "talk": [["旁白", "一把紫色的旧伞靠在鸟居上。你走近时，它悄悄眨了一下眼。"], ["灵梦", "……看见了哦。你是付丧神吧。"]],
	 "choices": [
		{"text": "假装被吓到（获得 2 层护身结界）", "say": "旧伞：「成功啦！这份谢礼请收下！」", "ops": [["shield", 2]]},
		{"text": "拿去香霖堂问价（获得 45 钱）", "say": "（霖之助付了钱，第二天伞自己走回来了。）", "ops": [["money", 45]]}]},
	{"title": "写到一半的符", "art": "ev_script",
	 "talk": [["旁白", "石桌上摊着一张写到一半的符，旁边的笔还是湿的。"], ["灵梦", "这个写法……好像可以换一条路子。"]],
	 "choices": [
		{"text": "把自己的符重写一遍（一张 Lv3 攻符重新选择分支）", "say": "（擦掉最后几笔，从岔路口重新开始。）", "ops": [["rebranch"]]},
		{"text": "照着抄完（获得一个符札改造）", "say": "（抄着抄着，明白了一点。）", "ops": [["mod"]]}]},
	{"title": "永远亭的夜诊", "art": "ev_clinic", "ch": [3],
	 "talk": [["永琳", "这么晚还有客人。脸色不太好呢，要看诊吗？"], ["灵梦", "先说清楚，药里有没有奇怪的东西？"], ["永琳", "所有的药，都是奇怪的东西哦。"]],
	 "choices": [
		{"text": "正经看诊（花 30 钱，心回满）", "cost": 30, "say": "永琳：「按时睡觉。这句不收钱。」", "ops": [["heal", 9]]},
		{"text": "试新药（失去 2 心，伤害永久 +10%，秘符栏位 +1）", "say": "（舌头麻了很久，眼睛却格外清楚。）", "ops": [["hurt", 2], ["power"], ["slot"]]},
		{"text": "我还是忍着吧", "say": "永琳：「那么，路上小心。」", "ops": []}]},
	{"title": "停在半路的月兔", "art": "ev_moonrabbit", "ch": [3],
	 "talk": [["旁白", "一只兔子坐在竹根上发呆，耳朵朝着月亮的方向。"], ["妖怪兔", "月亮一直不走，耳朵里吵得睡不着……"]],
	 "choices": [
		{"text": "陪它坐一会儿（回 2 心）", "say": "（竹叶沙沙地响。谁也没有说话。）", "ops": [["heal", 2]]},
		{"text": "教它吵架（获得一张新符札）", "say": "妖怪兔：「原来如此，先下手为强！这个给你！」", "ops": [["weapon"]]}]},
	{"title": "忘在缝隙里的东西", "art": "ev_lost", "ch": [4],
	 "talk": [["旁白", "路牌、电车的吊环、一只左脚的鞋。缝隙里漂着从各处掉进来的东西。"], ["灵梦", "哪边掉的都有。……收拾的人一定很头疼。"]],
	 "choices": [
		{"text": "翻找有用的（获得一件稀有宝具，失去 1 心）", "say": "（被什么东西的尖角划了一下，值得。）", "ops": [["hurt", 1], ["relic", 1]]},
		{"text": "捡一个和自己很像的人偶（获得替身人偶）", "say": "（它的表情，好像比你更想回家。）", "ops": [["doll"]]}]},
	{"title": "打瞌睡的式神的式神", "art": "ev_nap", "ch": [4],
	 "talk": [["旁白", "橙抱着尾巴蜷在缝隙的角落里，睡得正香。身边放着一只小包袱。"], ["灵梦", "……看门的睡着了。要叫醒吗？"]],
	 "choices": [
		{"text": "给她盖上外衣（心回满）", "say": "蓝：「……这份人情我记下了。喝碗热汤再走吧。」", "ops": [["heal", 9]]},
		{"text": "轻手轻脚打开包袱（获得 60 钱，强化一张符札）", "say": "（里面是零花钱，和一本写满算式的练习簿。）", "ops": [["money", 60], ["upgrade"]]}]},
	{"title": "忘在路上的茶叶", "art": "ev_tea", "who": "reimu", "ch": [1, 2],
	 "talk": [["旁白", "路边的石头上放着一罐茶叶，罐子上写着「灵梦收」。"], ["灵梦", "……这字迹，是紫的吧。准没好事。"]],
	 "choices": [
		{"text": "泡来喝（回 2 心）", "say": "（居然是正经的好茶。）", "ops": [["heal", 2]]},
		{"text": "拿去卖掉（获得 45 钱）", "say": "（赛钱箱总算有点响声了。）", "ops": [["money", 45]]},
		{"text": "倒出来检查（一半概率找到宝具）", "say": "（罐底好像还有什么东西……）", "ops": [["relic", 0]], "alt": [["money", 15]]}]},
	{"title": "坏掉的八卦炉", "art": "ev_kourin", "who": "marisa", "ch": [1, 2],
	 "talk": [["霖之助", "你的八卦炉又冒黑烟了。放下，我看看。"], ["魔理沙", "上次你看了一个星期！今晚我等不了那么久。"]],
	 "choices": [
		{"text": "让他简单修修（花 30 钱，强化一张符札）", "cost": 30, "say": "霖之助：「只换了零件。下次请早点来。」", "ops": [["upgrade"]]},
		{"text": "自己拆开改（失去 1 心，获得一张专属秘符）", "say": "（轰的一声。脸黑了，但想到了新点子。）", "ops": [["hurt", 1], ["skill"]]},
		{"text": "借点零件就走（获得 25 钱）", "say": "霖之助：「……那不叫借。」", "ops": [["money", 25]]}]},
	{"title": "人偶的迷路", "art": "ev_forest", "who": "marisa", "ch": [1],
	 "talk": [["旁白", "一只小人偶抱着树枝发抖，它的线断了。"], ["魔理沙", "爱丽丝家的吧。喂，别抖了，我又不吃人偶。"]],
	 "choices": [
		{"text": "把它带上（获得 1 个替身人偶）", "say": "（它爬上了你的帽檐，坐得稳稳的。）", "ops": [["doll"]]},
		{"text": "给它指路（符卡槽充满）", "say": "（它鞠了一躬，塞给你一小瓶魔力。）", "ops": [["bomb"]]}]},
	{"title": "咲夜的便当", "art": "ev_garden", "who": "remilia", "ch": [1, 2],
	 "talk": [["咲夜", "大小姐，您忘了带夜宵。"], ["蕾米莉亚", "我才不是忘了，是故意让你送来的。"]],
	 "choices": [
		{"text": "当场吃掉（回 2 心）", "say": "（番茄酱一样红的三明治。是不是番茄酱，咲夜没说。）", "ops": [["heal", 2]]},
		{"text": "分咲夜一半（回 1 心，获得一张专属秘符）", "say": "咲夜：「……承蒙大小姐关照。」", "ops": [["heal", 1], ["skill"]]}]},
	{"title": "地下室的玩偶", "art": "ev_cellar", "who": "remilia", "ch": [2],
	 "talk": [["芙兰", "姐姐，它们都坏掉了。你会修吗？"], ["蕾米莉亚", "……针线拿来。别告诉咲夜我会缝东西。"]],
	 "choices": [
		{"text": "认真缝好（失去 1 心，获得稀有宝具）", "say": "（扎了好几次手。芙兰把最喜欢的一只塞给了你。）", "ops": [["hurt", 1], ["relic", 1]]},
		{"text": "陪她玩一会儿（伤害永久 +10%，失去 1 心）", "say": "芙兰：「再来一次！」", "ops": [["hurt", 1], ["power"]]},
		{"text": "答应下次再来（符卡槽充满）", "say": "芙兰：「说好了哦。说好了哦？」", "ops": [["bomb"]]}]},
	{"title": "掷骰子的命运", "art": "ev_clue", "who": "remilia", "ch": [1, 2, 3],
	 "talk": [["旁白", "路边的石桌上放着两颗骰子，还没有人掷。"], ["蕾米莉亚", "结果我已经看见了。……大概。"]],
	 "choices": [
		{"text": "掷下去（一半概率得 90 钱，一半概率失去 20 钱）", "say": "（骰子转了很久，很久。）", "ops": [["money", 90]], "alt": [["money", -20]]},
		{"text": "把骰子捏碎（强化一张符札）", "say": "（命运就该由自己决定。）", "ops": [["upgrade"]]}]},
	{"title": "寺子屋的夜课", "art": "ev_village", "who": "mokou", "ch": [1],
	 "talk": [["旁白", "寺子屋还亮着灯，几个孩子因为天不亮，一直没回家。"], ["孩子", "妹红姐姐！慧音老师说她今晚不舒服，不来上课了。"], ["妹红", "……知道了。都坐好，我讲个一千年前的故事。"]],
	 "choices": [
		{"text": "讲到孩子们睡着（回 1 心，获得一张专属秘符）", "say": "（讲着讲着，自己也想起了一些快忘掉的事。）", "ops": [["heal", 1], ["skill"]]},
		{"text": "给大家烤红薯（花 15 钱，心的上限 +1）", "cost": 15, "say": "孩子：「好甜！」（你也吃了一个。）", "ops": [["maxhp", 1], ["heal", 1]]},
		{"text": "送他们回家（获得 40 钱）", "say": "（家长硬塞了谢礼。）", "ops": [["money", 40]]}]},
	{"title": "樱树下的亡灵", "art": "ev_haku", "who": "mokou", "ch": [2],
	 "talk": [["幽幽子", "那棵樱树不会开花哦。底下睡着一个人。"], ["妹红", "……死得掉的人，也挺让人羡慕的。"], ["幽幽子", "是吗？我倒觉得，会烤东西的人比较让人羡慕。"]],
	 "choices": [
		{"text": "给她烤一串（花 20 钱，获得稀有宝具）", "cost": 20, "say": "幽幽子：「作为回礼，这个给你。别弄丢了。」", "ops": [["relic", 1]]},
		{"text": "在树下坐一会儿（多 1 次重生）", "say": "（花瓣落在火上，没有烧起来。）", "ops": [["rebirth"]]},
		{"text": "走了", "say": "幽幽子：「永远在这里等你～」", "ops": []}]},
	{"title": "竹林的小屋", "art": "ev_bamboo", "who": "mokou", "ch": [3],
	 "talk": [["旁白", "这是你自己的小屋。门口放着一篮药，没有署名。"], ["妹红", "……永远亭的篮子。那家伙，就不能直接说吗。"]],
	 "choices": [
		{"text": "把药吃了（回 2 心）", "say": "（苦得要命。她一定是故意的。）", "ops": [["heal", 2]]},
		{"text": "放火烧掉（伤害永久 +10%）", "say": "（火光很高。心里舒服多了。）", "ops": [["power"]]}]},
	{"title": "墓前的约定", "art": "ev_grave", "who": "renko", "ch": [1],
	 "talk": [["梅莉", "莲子，这块墓石转四分之一圈的话，境界就会打开……大概。"], ["莲子", "现在是两点三十分整。要试的话，就是现在。"]],
	 "choices": [
		{"text": "转动墓石（获得一张专属秘符）", "say": "（眼前闪过一整片樱花，又消失了。）", "ops": [["skill"]]},
		{"text": "让梅莉先看看（一半概率稀有宝具，一半概率失去 1 心）", "say": "梅莉：「我看见了……啊，等等，别碰那个！」", "ops": [["relic", 1]], "alt": [["hurt", 1]]},
		{"text": "先吃带来的饭团（回 2 心）", "say": "（合成米的饭团，在这里吃起来格外香。）", "ops": [["heal", 2]]}]},
	{"title": "外面世界的话题", "art": "ev_moriya", "who": "renko", "ch": [2],
	 "talk": [["早苗", "请、请问！现在的手机，还有挂饰吗？"], ["莲子", "……手机这个词，我只在历史课上听过。"]],
	 "choices": [
		{"text": "陪她聊天（回 1 心，符卡槽充满）", "say": "早苗：「原来如此……唔，听不懂，但是好开心！」", "ops": [["heal", 1], ["bomb"]]},
		{"text": "买个护身符（花 45 钱，获得 2 层护身结界）", "cost": 45, "say": "早苗：「守矢神社的护身符，绝对灵验！」", "ops": [["shield", 2]]},
		{"text": "用笔记换情报（强化一张符札）", "say": "（两个人各抄了一页对方的笔记。）", "ops": [["upgrade"]]}]},
	{"title": "梅莉的梦话", "art": "ev_gap", "who": "renko", "ch": [3, 4],
	 "talk": [["梅莉", "莲子……我好像来过这里。在梦里。"], ["莲子", "我们现在，不就在梦里吗？"]],
	 "choices": [
		{"text": "让她带路（获得一个改造和 30 钱）", "say": "（她闭着眼睛，一步也没有走错。）", "ops": [["mod"], ["money", 30]]},
		{"text": "握紧她的手（回 1 心，获得 1 层护身结界）", "say": "梅莉：「……嗯。这样就不会走散了。」", "ops": [["heal", 1], ["shield", 1]]}]},
	# 每个角色的专属事件，第二批（v0.57）：保证每一章都有自己的
	{"title": "湖面上的冰雕", "art": "ev_icestatue", "who": "reimu", "ch": [1],
	 "talk": [["琪露诺", "看！最强的雕刻家刻的，这是你！"], ["灵梦", "……为什么只有蝴蝶结像我。"], ["琪露诺", "因为别的地方太难了！"]],
	 "choices": [
		{"text": "夸她几句（获得 1 层护身结界）", "say": "琪露诺：「哼哼！那我再给你加一层冰！」", "ops": [["shield", 1]]},
		{"text": "在底座上刻「赛钱箱」（获得 45 钱）", "say": "（妖精们排着队往里面投了钱。）", "ops": [["money", 45]]},
		{"text": "敲一块带走（一半概率找到宝具，一半概率失去 1 心）", "say": "琪露诺：「啊——！我的杰作！」", "ops": [["relic", 0]], "alt": [["hurt", 1]]}]},
	{"title": "睡着的门番", "art": "ev_gate", "who": "reimu", "ch": [2],
	 "talk": [["旁白", "红魔馆的大门前，门番站得笔直，呼吸很均匀。"], ["灵梦", "站着都能睡，这也是一种功夫吧。"], ["美铃", "……呼……欢迎光临……呼……"]],
	 "choices": [
		{"text": "轻手轻脚地过去（符卡槽充满）", "say": "（省下的力气，留给里面的人。）", "ops": [["bomb"]]},
		{"text": "叫醒她过两招（失去 1 心，强化一张符札）", "say": "美铃：「我没睡！……好，接招！」", "ops": [["hurt", 1], ["upgrade"]]},
		{"text": "在旁边坐一会儿（回 2 心）", "say": "（门番的呼噜声，意外地让人安心。）", "ops": [["heal", 2]]}]},
	{"title": "竹林里的酒壶", "art": "ev_sake", "who": "reimu", "ch": [3],
	 "talk": [["萃香", "嗝……今晚这么长，酒都不够喝了。"], ["灵梦", "你手上那壶，是我藏在神社屋顶的吧。"], ["萃香", "藏得太好了，我找了整整一分钟呢。"]],
	 "choices": [
		{"text": "陪她喝一杯（心的上限 +1，失去 1 心）", "say": "（有点晕。不过，胆子大了一点。）", "ops": [["maxhp", 1], ["hurt", 1]]},
		{"text": "让她帮你热身（失去 2 心，伤害永久 +10%）", "say": "萃香：「那我只用一根手指！」", "ops": [["hurt", 2], ["power"]]},
		{"text": "把酒没收，转手卖掉（获得 60 钱）", "say": "萃香：「鬼！你才是鬼！」", "ops": [["money", 60]]}]},
	{"title": "缝隙里的赛钱箱", "art": "ev_lost", "who": "reimu", "ch": [4],
	 "talk": [["旁白", "一只很眼熟的木箱卡在缝隙里，上面写着「素敌的赛钱箱」。"], ["灵梦", "难怪最近听不见响声……钱全掉到这里来了！"]],
	 "choices": [
		{"text": "全部倒出来（获得 80 钱）", "say": "（一共有四个月的份。）", "ops": [["money", 80]]},
		{"text": "看看箱底压着什么（获得一张专属秘符）", "say": "（是写废的符。现在再看，写得还不错。）", "ops": [["skill"]]},
		{"text": "自己投一枚，拜一拜（花 10 钱，回 2 心，符卡槽充满）", "cost": 10, "say": "（……保佑我早点下班。）", "ops": [["heal", 2], ["bomb"]]}]},
	{"title": "逾期未还", "art": "ev_overdue", "who": "marisa", "ch": [2],
	 "talk": [["小恶魔", "魔理沙小姐，这是逾期的清单。……一共四张纸。"], ["魔理沙", "我说过了，死了以后会还的。"], ["小恶魔", "帕秋莉大人说，她是活得比较久的那一边。"]],
	 "choices": [
		{"text": "交一点逾期费（花 35 钱，获得一张专属秘符）", "cost": 35, "say": "（她高兴得让你多看了一本禁书。）", "ops": [["skill"]]},
		{"text": "当场再借一本（失去 1 心，强化一张符札）", "say": "（捕鼠夹是真的装了。）", "ops": [["hurt", 1], ["upgrade"]]},
		{"text": "帮她整理一架书（回 2 心）", "say": "小恶魔：「太好了，今晚可以早点睡了。……如果会天亮的话。」", "ops": [["heal", 2]]}]},
	{"title": "竹子根下的蘑菇", "art": "ev_mushroom", "who": "marisa", "ch": [3],
	 "talk": [["旁白", "竹子根下长着一圈发光的蘑菇，颜色每数三下就变一次。"], ["魔理沙", "没见过的品种！……先采样，再逃命，这是基本。"]],
	 "choices": [
		{"text": "尝一小口（一半概率心的上限 +1，一半概率失去 1 心）", "say": "（舌头先麻了一下……）", "ops": [["maxhp", 1]], "alt": [["hurt", 1]]},
		{"text": "炼成燃料（改造一张符札）", "say": "（冒出来的烟是星星形状的。）", "ops": [["mod"]]},
		{"text": "装满一帽子（获得 55 钱）", "say": "（爱丽丝会买的。大概。）", "ops": [["money", 55]]}]},
	{"title": "被收走的收藏品", "art": "ev_stolen", "who": "marisa", "ch": [4],
	 "talk": [["旁白", "缝隙里堆着一座小山，全是你家里找不到的东西。"], ["魔理沙", "我就说不是我弄丢的！……这本是帕秋莉的。这本也是。这本还是。"]],
	 "choices": [
		{"text": "往最底下翻（失去 1 心，获得稀有宝具）", "say": "（山塌了一次，不过值得。）", "ops": [["hurt", 1], ["relic", 1]]},
		{"text": "找出以前的笔记（强化一张符札）", "say": "（原来那时候就想到了，只是忘了。）", "ops": [["upgrade"]]},
		{"text": "靠着书堆睡一觉（回 3 心）", "say": "（跟在家里一样乱，所以睡得很好。）", "ops": [["heal", 3]]}]},
	{"title": "时间停住的茶会", "art": "ev_bambootea", "who": "remilia", "ch": [3],
	 "talk": [["旁白", "一眨眼，竹林中央多了一张铺着白布的桌子。红茶的温度正好。"], ["咲夜", "大小姐，休息的时间到了。"], ["蕾米莉亚", "时机不错。……你刚才停了几次时间？"], ["咲夜", "只停到茶泡好为止。"]],
	 "choices": [
		{"text": "慢慢喝完（回 3 心）", "say": "（加了一点你喜欢的红色。）", "ops": [["heal", 3]]},
		{"text": "让咲夜把点心包起来（获得 1 层护身结界和 20 钱）", "say": "咲夜：「餐巾里包着飞刀，请小心取用。」", "ops": [["shield", 1], ["money", 20]]},
		{"text": "谈谈今晚的安排（获得一张专属秘符）", "say": "蕾米莉亚：「天亮之前，把月亮修好。就这样。」", "ops": [["skill"]]}]},
	{"title": "看不见的明天", "art": "ev_gap", "who": "remilia", "ch": [4],
	 "talk": [["旁白", "你试着看了一眼命运。所有的线，都在同一个地方断掉了。"], ["蕾米莉亚", "把明天剪掉藏起来？……哼，那就由我来接上。"]],
	 "choices": [
		{"text": "接起最红的那一根（失去 1 心，伤害永久 +10%）", "say": "（手指被割破了。线变得更红了。）", "ops": [["hurt", 1], ["power"]]},
		{"text": "挑一根最长的（心的上限 +1）", "say": "（五百年的份，还绰绰有余。）", "ops": [["maxhp", 1]]},
		{"text": "闭上眼睛，不看了（回 2 心，符卡槽充满）", "say": "蕾米莉亚：「看不见也好。这样才有意思。」", "ops": [["heal", 2], ["bomb"]]}]},
	{"title": "没有寄出的信", "art": "ev_letter", "who": "mokou", "ch": [4],
	 "talk": [["旁白", "缝隙里飘着一封信。纸已经黄了，字是你自己的，很早以前的。"], ["妹红", "……收信人的名字，居然还认得出来。"]],
	 "choices": [
		{"text": "烧掉（多 1 次浴火重生）", "say": "（火很安静。像是替谁点的。）", "ops": [["rebirth"]]},
		{"text": "读完（心的上限 +1）", "say": "（写得真差。不过，每一句都是真的。）", "ops": [["maxhp", 1]]},
		{"text": "把夹在里面的古钱拿走（获得 75 钱）", "say": "（那时候的钱，香霖堂会要的。）", "ops": [["money", 75]]}]},
	{"title": "月面旅行的传单", "art": "ev_moonrabbit", "who": "renko", "ch": [3],
	 "talk": [["铃仙", "你、你们那边的人类，已经可以去月亮上观光了？！"], ["莲子", "票太贵，学生买不起。所以我和梅莉打算用别的办法去。"], ["铃仙", "……请不要去。那边的人很可怕的。"]],
	 "choices": [
		{"text": "用传单换一包药（回 2 心）", "say": "（她把传单折了三折，藏进了袖子里。）", "ops": [["heal", 2]]},
		{"text": "请教真正的月之都（花 25 钱，获得一张专属秘符）", "cost": 25, "say": "铃仙：「……我只说一遍，你可别写进论文里。」", "ops": [["skill"]]},
		{"text": "把传单留给她（获得宝具）", "say": "铃仙：「那、那我用这个跟你换。」", "ops": [["relic", 0]]}]},
	{"title": "没有时刻表的站台", "art": "ev_station", "who": "renko", "ch": [4],
	 "talk": [["旁白", "缝隙里停着一列空车，车窗里没有映出你们的脸。"], ["梅莉", "莲子，这班车是往哪边开的？"], ["莲子", "站牌上只写着「昨天」。……看来坐过站了。"]],
	 "choices": [
		{"text": "上车睡一会儿（回 3 心）", "say": "（醒来的时候，车没有动，头发却被编成了辫子。）", "ops": [["heal", 3]]},
		{"text": "捡起座位上的行李（失去 1 心，获得稀有宝具）", "say": "梅莉：「莲子，行李牌上写的是你的名字。」", "ops": [["hurt", 1], ["relic", 1]]},
		{"text": "把车次记下来（花 60 钱，秘符栏位 +1）", "cost": 60, "say": "（笔记本多了一页。那一页摸起来是温的。）", "ops": [["slot"]]}]},
	{"title": "付丧神的打铁铺", "art": "ev_smith", "ch": [2, 3, 4],
	 "talk": [["小伞", "欢迎光临！吓人不行，打铁可是我的拿手好戏！"], ["灵梦", "雨伞还会打铁？"]],
	 "choices": [
		{"text": "请她觉醒一张攻符（花 120 钱，Lv3 攻符伤害 +60%）", "cost": 120, "say": "小伞：「呼——打好了！怎么样，有没有吓一跳？」", "ops": [["awake"]]},
		{"text": "把一张攻符回炉重造（换成别的攻符，等级不变）", "say": "小伞：「放进去的是什么来着……算了，反正更好用了！」", "ops": [["reforge"]]},
		{"text": "只看看", "say": "小伞：「哼，下次一定吓到你！」", "ops": []}]},
	{"title": "寻宝的小老鼠", "art": "ev_dowser",
	 "talk": [["娜兹玲", "寻龙尺有反应了。……别出声，会把部下吓跑。"], ["灵梦", "别在神社附近挖洞。"]],
	 "choices": [
		{"text": "请她找宝具（花 45 钱，获得一件宝具）", "cost": 45, "say": "娜兹玲：「果然在这里。说好的，费用不退。」", "ops": [["relic", 0]]},
		{"text": "请她找符札（花 25 钱，获得一张新攻符）", "cost": 25, "say": "娜兹玲：「纸片也算宝物？……算吧。」", "ops": [["weapon"]]},
		{"text": "跟着小老鼠自己挖（一半概率挖到 50 钱）", "say": "（挖了半天，手上全是泥。）", "ops": [["money", 50]], "alt": []}]},
	{"title": "天邪鬼的买卖", "art": "ev_seija", "ch": [2, 3, 4],
	 "talk": [["正邪", "放心，我从来不骗人！这绝对是亏本买卖，千万别买！"], ["灵梦", "听着就不对劲。"]],
	 "choices": [
		{"text": "把强弱颠倒（失去 2 心，伤害永久 +10%，获得稀有宝具）", "say": "正邪：「弱小的家伙变强，强大的家伙变弱！这才有意思！」", "ops": [["hurt", 2], ["power"], ["relic", 1]]},
		{"text": "把秘符颠倒（失去一张秘符，换来一张更稀有的）", "say": "正邪：「拿走，拿走！我才不想看到你高兴的样子！」", "ops": [["trade"]]},
		{"text": "反着听，转身就走（获得 25 钱）", "say": "正邪：「喂！钱……钱袋怎么掉了！」", "ops": [["money", 25]]}]},
	{"title": "戴斗笠的地藏", "art": "ev_jizo", "ch": [1, 2, 3],
	 "talk": [["旁白", "一排石地藏立在路边，头上都戴着斗笠，只有最后一尊没有。天上飘着小雪。"]],
	 "choices": [
		{"text": "买一顶斗笠给它戴上（花 30 钱，获得 2 层护身结界）", "cost": 30, "say": "（走出很远之后，背后传来石头落地的脚步声。回头一看，什么也没有。）", "ops": [["shield", 2]]},
		{"text": "把自己的围巾给它（失去 1 心，心的上限 +1）", "say": "（有点冷。但是心里很暖和。）", "ops": [["maxhp", 1], ["hurt", 1]]},
		{"text": "合掌（符卡槽充满）", "say": "（雪停了一小会儿。）", "ops": [["bomb"]]}]},
	{"title": "稗田家的书房", "art": "ev_script", "ch": [1, 2],
	 "talk": [["阿求", "来得正好，《幻想乡缘起》正在写新的一章。今晚的事，能说给我听吗？"], ["灵梦", "又要写我的坏话？"]],
	 "choices": [
		{"text": "讲讲路上的见闻（获得 45 钱）", "say": "阿求：「真精彩。这是取材费。」", "ops": [["money", 45]]},
		{"text": "借阅妖怪的弱点（花 30 钱，强化一张攻符）", "cost": 30, "say": "阿求：「请不要折页。」", "ops": [["upgrade"]]},
		{"text": "抄一段对自己有用的（获得一个符札改造）", "cost": 35, "say": "阿求：「字很好看呢。」", "ops": [["mod"]]}]},
	{"title": "铃瑚的团子摊", "art": "ev_moonrabbit", "ch": [3, 4],
	 "talk": [["铃瑚", "团子～刚捣好的月见团子～越吃越强，绝不骗人！"], ["灵梦", "月亮上的团子？会不会吃出问题。"]],
	 "choices": [
		{"text": "吃到饱（花 70 钱，伤害永久 +10%，回 1 心）", "cost": 70, "say": "铃瑚：「客人真能吃！」", "ops": [["power"], ["heal", 1]]},
		{"text": "来一串（花 20 钱，回 2 心）", "cost": 20, "say": "（软软的，带着一点月光的味道。）", "ops": [["heal", 2]]},
		{"text": "闻闻味道就走", "say": "铃瑚：「闻味道也要——算了，今晚月色好。」", "ops": []}]},
	{"title": "天狗的悬赏", "art": "ev_tengu",
	 "talk": [["文", "独家企划！下一场战斗里能被弹不超过 1 次的话，就送您压箱底的好东西！"], ["灵梦", "又想拿我当头条。"]],
	 "choices": [
		{"text": "接下悬赏（下一场战斗被弹不超过 1 次，获得稀有宝具）", "say": "文：「快门已经准备好了！」", "ops": [["bet"]]},
		{"text": "先收采访费（获得 30 钱）", "say": "文：「哎呀，真现实。」", "ops": [["money", 30]]}]},
	{"title": "缝隙里的自动贩卖机", "art": "ev_lost", "ch": [4],
	 "talk": [["旁白", "缝隙深处亮着一台外面世界的自动贩卖机。标签全是看不懂的字，投币口倒是认得幻想乡的钱。"]],
	 "choices": [
		{"text": "按红色的（花 15 钱，回 2 心，也可能是辣的）", "cost": 15, "say": "（咕咚。）", "ops": [["heal", 2]], "alt": [["hurt", 1], ["bomb"]]},
		{"text": "按蓝色的（花 15 钱，充满符卡槽）", "cost": 15, "say": "（冰得脑袋一紧。）", "ops": [["bomb"]]},
		{"text": "踢一脚（一半概率掉出 40 钱，一半概率被夹到）", "say": "（哐当！）", "ops": [["money", 40]], "alt": [["hurt", 1]]}]},
	{"title": "挂满短册的竹子", "art": "ev_tanzaku", "ch": [3],
	 "talk": [["旁白", "竹林深处有一根竹子，枝头挂满了写着愿望的短册。七夕早就过了，它们却没有被风吹掉。"], ["灵梦", "「想变强」「想多睡一会儿」……大家都写得很直接嘛。"]],
	 "choices": [
		{"text": "写「想变强」（心的上限 -1，伤害永久 +10%）", "say": "（短册刚挂上去，手心就热了起来。）", "ops": [["maxhp", -1], ["power"]]},
		{"text": "写「平安回家」（花 25 钱，获得 2 层护身结界）", "cost": 25, "say": "（风铃一样的声音跟了你一路。）", "ops": [["shield", 2]]},
		{"text": "把掉在地上的短册重新挂好（回 1 心）", "say": "（有一张上面写着：谢谢你。）", "ops": [["heal", 1]]}]},
	{"title": "兔子们的赌局", "art": "ev_moonrabbit", "ch": [3],
	 "talk": [["旁白", "一群兔子围坐在一起，中间扣着两只碗。"], ["兔子", "猜猜胡萝卜在哪一只碗里！猜错了可不退哦！"], ["灵梦", "两只碗底下都没有吧。"], ["兔子", "……你、你怎么知道！"]],
	 "choices": [
		{"text": "押 40 钱（一半概率拿走 110 钱）", "cost": 40, "say": "（碗慢慢掀开了……）", "ops": [["money", 110]], "alt": []},
		{"text": "押一颗心（一半概率获得稀有宝具，一半概率受伤）", "say": "（兔子们一下子安静下来。）", "ops": [["relic", 1]], "alt": [["hurt", 1]]},
		{"text": "把两只碗都掀开（获得 20 钱）", "say": "兔子：「呜哇，快跑！钱都掉了！」", "ops": [["money", 20]]}]},
	{"title": "月光下的药圃", "art": "ev_clinic", "ch": [3],
	 "talk": [["旁白", "永远亭后面的药圃。月亮一直没有落下去，药草长得比人还高。"], ["铃仙", "再这样下去，就要长过屋顶了……能帮忙割一点吗？"], ["灵梦", "割下来的归我吗？"]],
	 "choices": [
		{"text": "帮忙割草（受伤 1 心，强化一张攻符）", "say": "铃仙：「啊，那一棵会咬人！……说晚了。」", "ops": [["hurt", 1], ["upgrade"]]},
		{"text": "尝一片叶子（一半概率回 2 心，一半概率符卡槽充满）", "say": "（苦得眼泪都出来了。）", "ops": [["heal", 2]], "alt": [["bomb"]]},
		{"text": "把药草带去卖（获得 35 钱）", "say": "铃仙：「不、不要告诉师父！」", "ops": [["money", 35]]}]},
	{"title": "没有尽头的走廊", "art": "ev_corridor", "ch": [4],
	 "talk": [["旁白", "两排门一直排到看不见的地方。每一扇的后面，都传来不一样的声音。"], ["灵梦", "……挑一扇吧。总不能一直站在这儿。"]],
	 "choices": [
		{"text": "有风声的门（一张 Lv3 攻符重选分支）", "say": "（风从很远的地方吹来，把写好的字吹乱了。）", "ops": [["rebranch"]]},
		{"text": "有笑声的门（随机改造一张攻符，受伤 1 心）", "say": "（门后面没有人。只有一把剪刀在自己剪纸。）", "ops": [["mod"], ["hurt", 1]]},
		{"text": "没有声音的门（回 2 心）", "say": "（里面只有一张铺好的被子。躺了一小会儿。）", "ops": [["heal", 2]]}]},
	{"title": "两位童子的排练", "art": "ev_doors", "ch": [4],
	 "talk": [["舞", "里乃，这里要转三圈啦！"], ["里乃", "转两圈就好了。师父大人是这么说的。"], ["舞", "啊，有观众！你来说，三圈还是两圈？"], ["灵梦", "……我只是路过的。"]],
	 "choices": [
		{"text": "「三圈。」（符卡槽充满，下一场战斗被弹不超过 1 次就得稀有宝具）", "say": "舞：「听见没有！那你也来跳一段吧！」", "ops": [["bomb"], ["bet"]]},
		{"text": "「两圈。」（回 1 心，获得 1 层护身结界）", "say": "里乃：「很有眼光呢。这是给你的谢礼。」", "ops": [["heal", 1], ["shield", 1]]},
		{"text": "「让她们自己吵。」（获得 30 钱）", "say": "（吵着吵着，两个人的荷包都掉了。）", "ops": [["money", 30]]}]},
	{"title": "另一个自己的字条", "art": "ev_script", "ch": [4],
	 "talk": [["旁白", "地上有一张字条，是你自己的笔迹。可你不记得写过它。"], ["旁白", "「再往前走，就是最后一场了。你手里的东西，真的够用吗？」"], ["灵梦", "……多管闲事。"]],
	 "choices": [
		{"text": "照她说的，换一张（一张攻符变成别的，等级不变）", "say": "（字条背面还有一行：「就知道你会选这个。」）", "ops": [["reforge"]]},
		{"text": "照她说的，再练一练（花 60 钱，强化一张攻符）", "cost": 60, "say": "（按字条上画的图练了一遍。确实顺手多了。）", "ops": [["upgrade"]]},
		{"text": "折成纸人带走（心的上限 -1，获得 1 个替身人偶）", "say": "（纸人冲你点了点头，钻进了袖子里。）", "ops": [["maxhp", -1], ["doll"]]}]},
	{"title": "眼睛们的目光", "art": "ev_gap", "ch": [4],
	 "talk": [["旁白", "缝隙里所有的眼睛一齐转过来，盯着你。"], ["灵梦", "看什么看。没见过吗？"]],
	 "choices": [
		{"text": "瞪回去（一半概率获得宝具，一半概率受伤）", "say": "（僵持了很久。总算有一方先眨了眼。）", "ops": [["relic", 0]], "alt": [["hurt", 1]]},
		{"text": "闭上眼睛走过去（获得 1 层护身结界）", "say": "（看不见它们，它们好像也就看不见你了。）", "ops": [["shield", 1]]},
		{"text": "给它们讲个故事（一半概率获得 50 钱）", "say": "（有几只眼睛听得流了眼泪，掉下来的时候变成了铜钱。）", "ops": [["money", 50]], "alt": []}]},
	{"title": "夜雀的屋台", "art": "ev_road",
	 "talk": [["旁白", "路边的小摊飘来烤八目鳗的香味，摊主哼着跑调的歌。"], ["夜雀", "欢迎光临～夜里看不清路的话，吃这个最好啦！"]],
	 "choices": [
		{"text": "来一串（花 20 钱，回 1 心并充满符卡槽）", "cost": 20, "say": "（外焦里嫩。眼睛好像也亮了一点。）", "ops": [["heal", 1], ["bomb"]]},
		{"text": "只听歌（一半概率获得 1 层护身结界）", "say": "夜雀：「～♪」", "ops": [["shield", 1]], "alt": []},
		{"text": "路过", "say": "夜雀：「下次再来哦～」", "ops": []}]},
	# 月都（第三章的另一条路）
	# 命莲寺（第一章的另一条路）
	{"title": "四扇门", "art": "ev_fourdoors", "ch": [4], "way": "back",
	 "talk": [["旁白", "四扇门并排立着，门缝里分别漏出花瓣、蝉声、落叶和雪。"], ["旁白", "门上挂着牌子：「每人限开一扇」。"]],
	 "choices": [
		{"text": "推开春天的门（回 2 心）", "say": "（花落了一肩。在树底下躺了一会儿，谁也没来催。）", "ops": [["heal", 2]]},
		{"text": "推开夏天的门（伤害永久 +10%，失去 1 心）", "say": "（热得要命。但是浑身都是劲。）", "ops": [["power"], ["hurt", 1]]},
		{"text": "推开秋天的门（获得 80 钱）", "say": "（满地都是金色的叶子。有几片捡起来，真的是金的。）", "ops": [["money", 80]]},
		{"text": "推开冬天的门（强化一张攻符）", "say": "（冷到骨头里。手里的符反而更清楚了。）", "ops": [["upgrade"]]}]},
	{"title": "空着的能舞台", "art": "ev_nohstage", "ch": [4], "way": "back",
	 "talk": [["旁白", "舞台上没有人，鼓却在响。地板上画着两个脚印，正等着谁站上去。"]],
	 "choices": [
		{"text": "站上去跳一段（一半机会获得一件宝具，一半机会失去 1 心）", "say": "（鼓停了。黑暗里响起了掌声。）", "ops": [["relic", 1]], "alt": [["hurt", 1]]},
		{"text": "坐在台下看（回 1 心，符卡槽充满）", "say": "（什么也没看见。不过，是一出好戏。）", "ops": [["heal", 1], ["bomb"]]},
		{"text": "把鼓搬走（获得 60 钱）", "say": "（走出十步，回头一看，鼓又在原来的地方响了。口袋里多了六十文。）", "ops": [["money", 60]]}]},
	{"title": "自己的背影", "art": "ev_backview", "ch": [4], "way": "back",
	 "talk": [["旁白", "门后面还是门。最里面站着一个人，背对着你，穿着和你一样的衣服。"]],
	 "choices": [
		{"text": "拍拍那个人的肩（伤害永久 +10%，失去 1 心）", "say": "（自己的肩膀也被拍了一下。吓了一大跳。）", "ops": [["power"], ["hurt", 1]]},
		{"text": "跟着做同样的动作（获得一张秘符）", "say": "（练了一会儿，那个人先累了。）", "ops": [["skill"]]},
		{"text": "把门关上（回 1 心）", "say": "（背后传来一声「谢谢」。）", "ops": [["heal", 1]]}]},
	{"title": "山姥的厨房", "art": "ev_whetstone", "ch": [4], "way": "back",
	 "talk": [["旁白", "一间小木屋连同半座山，端端正正地摆在黑暗里。墙上挂着一排菜刀。"], ["旁白", "灶上留着火，桌上压着字条：「吃了要洗碗」。"]],
	 "choices": [
		{"text": "吃饱，然后洗碗（回 3 心）", "say": "（山菜锅，很烫，很香。碗洗得干干净净。）", "ops": [["heal", 3]]},
		{"text": "借磨刀石用用（强化一张攻符）", "say": "（磨着磨着，发现磨的是自己的符。居然也变利了。）", "ops": [["upgrade"]]},
		{"text": "捡一把用旧的菜刀去卖（获得 70 钱）", "say": "（刀柄上刻着名字。买的人说，这是名家的手艺。）", "ops": [["money", 70]]}]},
	{"title": "两只石狗", "art": "ev_komagate", "ch": [4], "way": "back",
	 "talk": [["旁白", "参道两边各蹲着一只狛犬。左边的张着嘴，右边的闭着嘴，眼睛都在看你。"]],
	 "choices": [
		{"text": "往张着嘴的那只嘴里放钱（失去 40 钱，心的上限 +1）", "cost": 40, "say": "（咔嚓，咽下去了。它看上去很满意。）", "ops": [["maxhp", 1]]},
		{"text": "摸摸闭着嘴的那只（回 1 心，获得 20 钱）", "say": "（石头是暖的。它把藏在嘴里的二十文给了你。）", "ops": [["heal", 1], ["money", 20]]},
		{"text": "对着它们喊一声「阿」（符卡槽充满）", "say": "右边的那只：「吽。」", "ops": [["bomb"]]}]},
	{"title": "神社的储藏室", "art": "ev_fourdoors", "who": "reimu", "ch": [4], "way": "back",
	 "talk": [["旁白", "推开一扇小门，里面堆着扫帚、旧神乐铃，还有一箱去年的干柿子。"], ["灵梦", "……还真是我家的储藏室。"]],
	 "choices": [
		{"text": "吃掉干柿子（回 3 心）", "say": "（少了三个。原来不是老鼠，是从这边拿的。）", "ops": [["heal", 3]]},
		{"text": "带上神乐铃（获得一张专属秘符）", "say": "（叮铃。背后好像有谁跟着应了一声。）", "ops": [["skill"]]},
		{"text": "贴张封条（获得 60 钱）", "say": "（门那边递出来六十文：「房租。」）", "ops": [["money", 60]]}]},
	{"title": "帽子的背面", "art": "ev_backview", "who": "marisa", "ch": [4], "way": "back",
	 "talk": [["旁白", "帽子被风吹掉了。翻过来一看，帽子里面有一扇巴掌大的门。"], ["魔理沙", "怪不得老觉得装进去的东西会变少！"]],
	 "choices": [
		{"text": "把手伸进去掏（获得一件宝具，失去 1 心）", "say": "（被咬了一口。不过，抓到了一样好东西。）", "ops": [["relic", 1], ["hurt", 1]]},
		{"text": "往里面喊话（获得一张专属秘符）", "say": "（里面回了一张字条，字写得像蘑菇。）", "ops": [["skill"]]},
		{"text": "塞住它（获得 50 钱）", "say": "（拿旧书一堵，那头退回来五十文：「多谢惠顾」。）", "ops": [["money", 50]]}]},
	{"title": "没有客人的王座", "art": "ev_nohstage", "who": "remilia", "ch": [4], "way": "back",
	 "talk": [["旁白", "舞台正中摆着一把高背椅，椅背后面刻着一扇小小的门。"], ["蕾米莉亚", "比我的高了三寸。……不能忍。"]],
	 "choices": [
		{"text": "坐上去（伤害永久 +10%，失去 1 心）", "say": "（脚够不到地。但是，视野非常好。）", "ops": [["power"], ["hurt", 1]]},
		{"text": "锯短三寸（获得一张专属秘符）", "say": "（木屑里掉出一张符。这下一样高了。）", "ops": [["skill"]]},
		{"text": "命令椅子行礼（符卡槽充满）", "say": "（椅子真的弯了一下腰。它很懂礼貌。）", "ops": [["bomb"]]}]},
	{"title": "烧不掉的影子", "art": "ev_backview", "who": "mokou", "ch": [4], "way": "back",
	 "talk": [["旁白", "火光照过去，墙上的影子有一千多个，一个挨一个，都是你。"], ["妹红", "……人还真不少。"]],
	 "choices": [
		{"text": "和最前面那个碰个杯（回 3 心）", "say": "（影子也举起了杯。难得，今晚有人陪。）", "ops": [["heal", 3]]},
		{"text": "把火烧旺一点（获得一张专属秘符）", "say": "（影子都往后退了一步，让出一条路来。）", "ops": [["skill"]]},
		{"text": "一个一个数过去（心的上限 +1，失去 1 心）", "say": "（数到一半，忘了数到哪里。没关系，明天再数。）", "ops": [["maxhp", 1], ["hurt", 1]]}]},
	{"title": "通往教室的门", "art": "ev_fourdoors", "who": "renko", "ch": [4], "way": "back",
	 "talk": [["旁白", "夏天那扇门的后面，是大学的阶梯教室。黑板上写着：「期末考试，明早九点」。"], ["莲子", "梅莉，我们看不见这扇门，对吧？"]],
	 "choices": [
		{"text": "进去翻翻考卷（获得一张专属秘符，失去 1 心）", "say": "（第三题正好问「夜晚有多长」。心口有点疼。）", "ops": [["skill"], ["hurt", 1]]},
		{"text": "带走讲台上的点心（回 2 心）", "say": "（教授，对不起。）", "ops": [["heal", 2]]},
		{"text": "把黑板上的「九点」擦掉（获得 60 钱）", "say": "（后排不知道是谁，丢过来六十文以示感谢。）", "ops": [["money", 60]]}]},
	{"title": "敲不到早上的钟", "art": "ev_templebell", "ch": [1], "way": "temple",
	 "talk": [["旁白", "看钟的小妖怪抱着撞木，眼睛已经睁不开了。"], ["小妖怪", "一百零七……一百零八……又、又要从一开始数了……"]],
	 "choices": [
		{"text": "替他敲一会儿（失去 1 心，伤害永久 +10%）", "say": "（手震麻了。不过，好像有什么东西跟着钟声一起醒了。）", "ops": [["hurt", 1], ["power"]]},
		{"text": "坐下来听（回 1 心，符卡槽充满）", "say": "（嗡——声音一圈一圈地散开，心跳也慢了下来。）", "ops": [["heal", 1], ["bomb"]]},
		{"text": "让他去睡，你帮他数（获得 25 钱）", "say": "小妖怪：「谢谢施主……这是大家凑的香油钱……呼……」", "ops": [["money", 25]]}]},
	{"title": "莲池边的功课", "art": "ev_lotuspond", "ch": [1], "way": "temple",
	 "talk": [["旁白", "池子里的莲花全都闭着。花苞在等太阳，太阳没有来。"], ["响子", "施主好——！要一起做功课吗——！"]],
	 "choices": [
		{"text": "静坐（回 2 心）", "say": "（坐着坐着睡着了。没有人叫醒你，大概是默许了。）", "ops": [["heal", 2]]},
		{"text": "抄一页经（强化一张攻符，失去 20 钱）", "cost": 20, "say": "（笔墨费。字写歪了三个，心里却清楚了不少。）", "ops": [["upgrade"]]},
		{"text": "一起大声念（获得 1 层护身结界）", "say": "响子：「南——无——三——！」（整座山都念了一遍。）", "ops": [["shield", 1]]}]},
	{"title": "圣辇船的甲板", "art": "ev_deck", "ch": [1], "way": "temple",
	 "talk": [["旁白", "寺庙的后院就是船头。栏杆外面，云一直铺到看不见的地方。"], ["村纱", "想不想开一圈？就一圈！"]],
	 "choices": [
		{"text": "「开快一点！」（符卡槽充满，获得 45 钱，失去 1 心）", "say": "（帽子差点飞掉。船底捞上来一箱沉过的铜钱。）", "ops": [["bomb"], ["hurt", 1], ["money", 45]]},
		{"text": "帮忙擦甲板（心的上限 +1，失去 30 钱）", "cost": 30, "say": "村纱：「肥皂钱你出！」……擦完之后，力气好像变大了。", "ops": [["maxhp", 1]]},
		{"text": "靠着栏杆吹风（回 1 心）", "say": "（没有晕船。因为船根本没有动。）", "ops": [["heal", 1]]}]},
	{"title": "宝物库的失物招领", "art": "ev_treasury", "ch": [1], "way": "temple",
	 "talk": [["寅丸星", "能不能帮我找一样东西？……请先答应我，不要告诉娜兹玲。"], ["旁白", "架子上，宝塔好好地放着。她找的是钥匙。"]],
	 "choices": [
		{"text": "「在你的袖子里。」（一半机会获得一件宝具，一半机会获得 15 钱）", "say": "寅丸星：「啊……」（她把两只袖子都翻了过来。）", "ops": [["relic", 0]], "alt": [["money", 15]]},
		{"text": "把箱子一只一只搬开（获得 40 钱，失去 1 心）", "say": "（被一只箱子砸到了脚。钥匙在最后一只的底下。）", "ops": [["money", 40], ["hurt", 1]]},
		{"text": "去叫娜兹玲（获得一张新攻符）", "say": "娜兹玲：「……又来了。这张符给你，当作封口费的封口费。」", "ops": [["weapon"]]}]},
	{"title": "半夜的斋饭", "art": "ev_temple", "ch": [1], "way": "temple",
	 "talk": [["旁白", "厨房亮着灯。云山蹲在灶台前面，正在很认真地吹火。"], ["一轮", "晚饭吃过三次了，早饭还没到时候。要不要来一碗？"]],
	 "choices": [
		{"text": "吃一碗素面（回 2 心，失去 15 钱）", "cost": 15, "say": "（清清淡淡的。汤里飘着一小朵云。）", "ops": [["heal", 2]]},
		{"text": "偷偷加一块肉（一半机会回 3 心，一半机会失去 1 心）", "say": "一轮：「……我什么都没看见。」（云山看见了。）", "ops": [["heal", 3]], "alt": [["hurt", 1]]},
		{"text": "帮忙生火（一张攻符强化，失去 1 心）", "say": "（被火星烫了一下。云山竖起了大拇指，有门板那么大。）", "ops": [["upgrade"], ["hurt", 1]]}]},
	{"title": "别人家的赛钱箱", "art": "ev_temple", "who": "reimu", "ch": [1], "way": "temple",
	 "talk": [["旁白", "正殿前面摆着一只功德箱。沉甸甸的，快要满了。"], ["灵梦", "……大半夜的，怎么会有这么多人来。"]],
	 "choices": [
		{"text": "盯着它看（符卡槽充满）", "say": "（不甘心的力量，也是力量。）", "ops": [["bomb"]]},
		{"text": "请教经营的诀窍（获得一张专属秘符）", "say": "寅丸星：「大概是……每天都开门？」", "ops": [["skill"]]},
		{"text": "投一枚进去（失去 5 钱，回 2 心）", "cost": 5, "say": "（同行之间，要讲礼貌。）", "ops": [["heal", 2]]}]},
	{"title": "魔界带回来的书", "art": "ev_treasury", "who": "marisa", "ch": [1], "way": "temple",
	 "talk": [["旁白", "最里面的架子上有一本没有字的书。手放上去，字才一个一个浮出来。"], ["魔理沙", "圣在魔界写的？这可比图书馆的稀罕多了！"]],
	 "choices": [
		{"text": "当场读完（获得一张专属秘符，失去 1 心）", "say": "（最后一页写着：偷看的人会流鼻血。真准。）", "ops": [["skill"], ["hurt", 1]]},
		{"text": "只抄一段（强化一张攻符）", "say": "（抄在帽子的里子上了。）", "ops": [["upgrade"]]},
		{"text": "放回去，写张借条（获得 30 钱）", "say": "（借条压在书底下。书底下还压着三十文，看来有人也这么干过。）", "ops": [["money", 30]]}]},
	{"title": "没有镜子的正殿", "art": "ev_temple", "who": "remilia", "ch": [1], "way": "temple",
	 "talk": [["旁白", "殿里坐着一尊大佛，低着头，像是在看你。"], ["蕾米莉亚", "……好大。红魔馆的大厅，也该放一个我的。"]],
	 "choices": [
		{"text": "飞上去，和它一样高（伤害永久 +10%，失去 1 心）", "say": "（头撞到了横梁。但是，它的眼睛很温柔。）", "ops": [["power"], ["hurt", 1]]},
		{"text": "坐在莲花座旁边（心的上限 +1，失去 30 钱）", "cost": 30, "say": "（香油钱。坐垫比王座软。回去要让咲夜换。）", "ops": [["maxhp", 1]]},
		{"text": "问它明天的命运（获得一张专属秘符）", "say": "（它没有回答。这也是一种回答。）", "ops": [["skill"]]}]},
	{"title": "认识的名字", "art": "ev_lotuspond", "who": "mokou", "ch": [1], "way": "temple",
	 "talk": [["旁白", "池子后面有一排旧石碑，字都快磨平了。"], ["妹红", "……这个人我认识。欠我两坛酒。"]],
	 "choices": [
		{"text": "把碑擦干净（回 2 心）", "say": "（那两坛就算了。）", "ops": [["heal", 2]]},
		{"text": "陪他们坐一会儿（获得一张专属秘符）", "say": "（没说什么话。火一直亮到石头都暖了。）", "ops": [["skill"]]},
		{"text": "挖出碑底下的酒坛（获得 55 钱）", "say": "（里面是钱，和一张字条：「还你」。……晚了八百年。）", "ops": [["money", 55]]}]},
	{"title": "会飞的木头", "art": "ev_deck", "who": "renko", "ch": [1], "way": "temple",
	 "talk": [["旁白", "甲板上掉着一小块木片。它没有落地，停在离地一寸的地方。"], ["莲子", "没有磁场，没有支撑……梅莉，拿尺子来！"]],
	 "choices": [
		{"text": "站上去试试（一半机会获得一件宝具，一半机会失去 1 心）", "say": "（它往上升了三寸，然后想起来自己是块木头。）", "ops": [["relic", 0]], "alt": [["hurt", 1]]},
		{"text": "记下数据（获得一张专属秘符）", "say": "（结论：它「愿意」飞。备注：教授不会接受这个结论。）", "ops": [["skill"]]},
		{"text": "交给村纱（获得 40 钱）", "say": "村纱：「船舷上缺的那一块！谢啦，这是修理费！」", "ops": [["money", 40]]}]},
	{"title": "旧都的酒宴", "art": "ev_oldcity", "ch": [2], "way": "under",
	 "talk": [["旁白", "满街都是喝酒的鬼。有人把一只比脸还大的酒盏推到你面前。"], ["鬼", "地上来的？先喝三杯，再说话！"]],
	 "choices": [
		{"text": "一口气喝干（失去 1 心，伤害永久 +10%）", "say": "鬼：「好！够痛快！」整条街都鼓起掌来。", "ops": [["hurt", 1], ["power"]]},
		{"text": "只喝一小口（回 1 心，获得 20 钱）", "say": "鬼：「哈哈，脸红了！来，菜钱算我的！」", "ops": [["heal", 1], ["money", 20]]},
		{"text": "请大家喝一轮（花 50 钱，获得一件宝具）", "cost": 50, "say": "鬼：「恩人！这个你拿着，祖上传下来的……大概。」", "ops": [["relic", 0]]}]},
	{"title": "地底的温泉", "art": "ev_onsen", "ch": [2], "way": "under",
	 "talk": [["旁白", "石头围着一池热水，旁边的牌子上写着：「水温由乌鸦负责，烫了请喊」。"]],
	 "choices": [
		{"text": "好好泡一会儿（回 3 心，失去 25 钱）", "cost": 25, "say": "（肩膀以下全部化掉了。）", "ops": [["heal", 3]]},
		{"text": "只泡脚（回 1 心）", "say": "（池底有什么东西蹭了一下脚。是猫。）", "ops": [["heal", 1]]},
		{"text": "大喊「太烫了」（符卡槽充满）", "say": "远处有人回答：「好——我再加一点！」手里的符也跟着发烫。", "ops": [["bomb"]]}]},
	{"title": "掷骰子的摊子", "art": "ev_oldcity", "ch": [2], "way": "under",
	 "talk": [["旁白", "桌子后面的鬼把骰盅扣下，冲你咧嘴一笑。"], ["鬼", "猜大小。鬼从不骗人，输了赢了都算数。"]],
	 "choices": [
		{"text": "押 40 钱（一半机会获得 100 钱）", "cost": 40, "say": "鬼：「开！」", "ops": [["money", 100]], "alt": []},
		{"text": "不赌，看别人赌（获得 15 钱）", "say": "鬼：「你站在这儿，我手气特别好！分你一点！」", "ops": [["money", 15]]},
		{"text": "教他们记账（一张攻符强化）", "say": "鬼：「原来我去年就输光了！」他把压箱底的符给你看了一眼。", "ops": [["upgrade"]]}]},
	{"title": "炉子边的安全检查", "art": "ev_furnace", "ch": [2], "way": "under",
	 "talk": [["旁白", "岩浆池边立着一块三角牌，上面画着一个感叹号。牌子已经烤弯了。"], ["阿空", "今天的检查员是你吗？快说「没有问题」！"]],
	 "choices": [
		{"text": "「没有问题。」（获得 60 钱，失去 1 心）", "say": "阿空：「太好了！」——身后轰的一声。", "ops": [["money", 60], ["hurt", 1]]},
		{"text": "「先把火关小。」（心的上限 +1，失去 30 钱）", "cost": 30, "say": "阿空：「关小要叫河童来，出诊费你付！」空气一下子好了很多。", "ops": [["maxhp", 1]]},
		{"text": "拿一块还在烧的炭（强化一张攻符，失去 1 心）", "say": "（烫、烫、烫！不过很好用。）", "ops": [["upgrade"], ["hurt", 1]]}]},
	{"title": "地灵殿的猫", "art": "ev_palace", "ch": [2], "way": "under",
	 "talk": [["旁白", "大厅里没有人。黑猫趴在彩色玻璃的影子里，抬起眼皮看了你一眼。"], ["觉", "……你在想：能不能摸。它说可以，三下以内。"]],
	 "choices": [
		{"text": "摸三下（回 2 心）", "say": "（第四下的时候，手被按住了。）", "ops": [["heal", 2]]},
		{"text": "心里想着「我是来找东西的」（获得一件宝具，失去 1 心）", "say": "觉：「在左边第二个花盆底下。……被刺扎到的话，不要怪花。」", "ops": [["relic", 0], ["hurt", 1]]},
		{"text": "什么都不想（符卡槽充满）", "say": "觉：「……真的什么都没想。好安静，谢谢你。」", "ops": [["bomb"]]}]},
	{"title": "井底的赛钱箱", "art": "ev_well", "who": "reimu", "ch": [2], "way": "under",
	 "talk": [["旁白", "竖井的底下，孤零零地摆着一只赛钱箱。箱子上写着「博丽神社·地底分社」。"], ["灵梦", "……我怎么不知道有这个？"]],
	 "choices": [
		{"text": "打开看看（获得 70 钱）", "say": "（里面全是酒资的零头。谢谢，地底的各位。）", "ops": [["money", 70]]},
		{"text": "认真打扫一遍（获得一张专属秘符）", "say": "（打扫完，有人在箱子后面放了一张符。）", "ops": [["skill"]]},
		{"text": "往上面贴一张新符（回 2 心）", "say": "（不管在哪里，神社就是神社。）", "ops": [["heal", 2]]}]},
	{"title": "炉子里的蘑菇", "art": "ev_furnace", "who": "marisa", "ch": [2], "way": "under",
	 "talk": [["旁白", "岩浆边上长着一排发光的红蘑菇，正在滋滋冒烟。"], ["魔理沙", "在这种地方都能长？这可是大发现！"]],
	 "choices": [
		{"text": "当场尝一口（失去 1 心，伤害永久 +10%）", "say": "（嘴里冒出了一小团火。好味道！）", "ops": [["hurt", 1], ["power"]]},
		{"text": "采一篮子带走（获得一张专属秘符）", "say": "（八卦炉闻了闻，烧得更旺了。）", "ops": [["skill"]]},
		{"text": "卖给路过的鬼下酒（获得 65 钱）", "say": "鬼：「够辣！再来一篮！」", "ops": [["money", 65]]}]},
	{"title": "空着的王座", "art": "ev_palace", "who": "remilia", "ch": [2], "way": "under",
	 "talk": [["旁白", "大厅的尽头有一把很高的椅子，上面落了一层灰。"], ["蕾米莉亚", "擦干净。……啊，咲夜不在。"]],
	 "choices": [
		{"text": "自己擦，然后坐上去（心的上限 +1，失去 1 心）", "say": "（擦椅子的时候夹到了手。坐着的感觉很不错。）", "ops": [["maxhp", 1], ["hurt", 1]]},
		{"text": "给妹妹带一朵蔷薇（回 2 心）", "say": "（芙兰会把它捏坏的。但是她会很高兴。）", "ops": [["heal", 2]]},
		{"text": "在扶手上签名（获得一张专属秘符）", "say": "（总有一天会有人认出这个名字。）", "ops": [["skill"]]}]},
	{"title": "无名的酒友", "art": "ev_oldcity", "who": "mokou", "ch": [2], "way": "under",
	 "talk": [["旁白", "角落里的老鬼抬起头，盯着你看了很久。"], ["老鬼", "……你一点都没变。三百年前你欠我一顿酒。"], ["妹红", "……你居然还活着。"]],
	 "choices": [
		{"text": "今晚还上（花 45 钱，回 3 心）", "cost": 45, "say": "老鬼：「下一顿，三百年以后。」", "ops": [["heal", 3]]},
		{"text": "划拳，赢了就免单（强化一张攻符，失去 1 心）", "say": "老鬼：「你出拳的习惯也没变！」", "ops": [["upgrade"], ["hurt", 1]]},
		{"text": "听他讲从前的事（获得一张专属秘符）", "say": "（好多名字，自己都快忘了。）", "ops": [["skill"]]}]},
	{"title": "地底的星星", "art": "ev_well", "who": "renko", "ch": [2], "way": "under",
	 "talk": [["旁白", "洞顶上有一点一点的光。梅莉说，那不是星星，是虫子。"], ["莲子", "那我就没办法看时间了……等等，它们闪的频率是一样的。"]],
	 "choices": [
		{"text": "用虫子的光算时间（获得一张专属秘符）", "say": "（算出来是两点三十分。地底也一样。）", "ops": [["skill"]]},
		{"text": "和梅莉一起躺下来看（回 2 心）", "say": "梅莉：「给它们也起个星座的名字吧。」", "ops": [["heal", 2]]},
		{"text": "记进秘封俱乐部的报告（获得 60 钱）", "say": "（路过的天狗当场买下了稿子。）", "ops": [["money", 60]]}]},
	{"title": "插在月面上的旗子", "art": "ev_moonsea", "ch": [3], "way": "moon",
	 "talk": [["旁白", "灰色的沙地上插着一面旗子，旁边有一排很大的脚印。旗子一动不动，因为这里没有风。"]],
	 "choices": [
		{"text": "顺着脚印找一找（获得一件宝具）", "say": "（脚印的尽头，有人忘了一只箱子。）", "ops": [["relic", 0]]},
		{"text": "把旗子拔走卖掉（获得 60 钱，失去 1 心）", "say": "（比看起来沉得多，扭到了腰。）", "ops": [["money", 60], ["hurt", 1]]},
		{"text": "坐下来看一会儿地球（回 2 心）", "say": "（蓝色的，圆圆的。你家就在那上面。）", "ops": [["heal", 2]]}]},
	{"title": "月都的桃林", "art": "ev_peach", "ch": [3], "way": "moon",
	 "talk": [["旁白", "整片桃林都结了果。树下立着一块牌子：「请勿采摘」。"], ["灵梦", "没有人看着，就等于没有写。"]],
	 "choices": [
		{"text": "摘最大的那只（心的上限 +1，失去 1 心）", "say": "（甜得让人忘了自己在生气。）", "ops": [["maxhp", 1], ["hurt", 1]]},
		{"text": "捡地上的吃（回 2 心）", "say": "（掉下来的，不算采摘。）", "ops": [["heal", 2]]},
		{"text": "放下 60 钱，正大光明地摘（心的上限 +1）", "cost": 60, "say": "（树后面传来一声很小的「欢迎再来」。）", "ops": [["maxhp", 1]]}]},
	{"title": "玉兔的训练场", "art": "ev_moonsea", "ch": [3], "way": "moon",
	 "talk": [["玉兔", "站住！口令！"], ["灵梦", "……「天亮了」？"], ["玉兔", "错！不过比上一个人猜得近。要不要一起练？我们缺一个扮演敌人的。"]],
	 "choices": [
		{"text": "陪她们练一轮（失去 1 心，强化一张攻符）", "say": "玉兔：「好厉害！您以后每天都来当敌人吧！」", "ops": [["hurt", 1], ["upgrade"]]},
		{"text": "教她们怎么偷懒（回 1 心，获得 20 钱）", "say": "玉兔：「这才是我们想学的！」", "ops": [["heal", 1], ["money", 20]]},
		{"text": "借用她们的弹药库（符卡槽充满）", "say": "玉兔：「用完要登记——啊，已经走了。」", "ops": [["bomb"]]}]},
	{"title": "别人的梦", "art": "ev_dream", "ch": [3], "way": "moon",
	 "talk": [["旁白", "通道的墙上挂着一格一格的梦。有人在梦里飞，有人在梦里考试迟到。"], ["哆来咪", "看可以，请不要伸手。梦是有主人的。"]],
	 "choices": [
		{"text": "伸手（一半概率获得稀有宝具，一半概率失去 1 心）", "say": "（指尖碰到了软软的东西……）", "ops": [["relic", 1]], "alt": [["hurt", 1]]},
		{"text": "请她把今晚的噩梦吃掉（花 35 钱，心回满）", "cost": 35, "say": "哆来咪：「味道很浓呢。多谢款待。」", "ops": [["heal", 9]]},
		{"text": "把自己的一个梦留在这里（心的上限 -1，伤害永久 +10%）", "say": "哆来咪：「我会替你保管。想起来的时候，再来取。」", "ops": [["maxhp", -1], ["power"]]}]},
	{"title": "妖精们的烟火", "art": "ev_torch", "ch": [3], "way": "moon",
	 "talk": [["旁白", "静海边上闹成一团。一群妖精举着火把，正在给一颗星星点火。"], ["妖精", "地狱来的大姐姐说，今晚想烧什么都可以！"]],
	 "choices": [
		{"text": "也要一支火把（获得一张新符札）", "say": "妖精：「拿好！会烫手！」", "ops": [["weapon"]]},
		{"text": "帮她们把火灭掉（失去 1 心，获得 2 层护身结界）", "say": "（没有空气，火却烧得正旺。月面的道理和地上不一样。）", "ops": [["hurt", 1], ["shield", 2]]},
		{"text": "站远一点看（回 1 心）", "say": "（没有声音的烟火，也很好看。）", "ops": [["heal", 1]]}]},
	{"title": "没有字的公文", "art": "ev_dream", "ch": [3], "way": "moon",
	 "talk": [["旁白", "长桌上摆着一份公文，盖着月都的印章，内容却是一片空白。旁边的便条写着：「重要的事不能写出来，写出来就会反过来。」"]],
	 "choices": [
		{"text": "写「我会输」（伤害永久 +10%，失去 1 心）", "say": "（墨迹还没干，就自己变淡了。）", "ops": [["power"], ["hurt", 1]]},
		{"text": "写「我没有钱」（获得 45 钱）", "say": "（口袋忽然沉了一下。）", "ops": [["money", 45]]},
		{"text": "写「我不想改造符札」（获得一个符札改造）", "say": "（符札自己抖了抖。）", "ops": [["mod"]]}]},
	# 月都里每个角色专属的事件
	{"title": "请神用的高台", "art": "ev_moonaltar", "who": "reimu", "ch": [3], "way": "moon",
	 "talk": [["旁白", "空荡荡的广场中央有一座高台。上一次来月都，你在这里替人请了好多天的神。"], ["玉兔", "是那位巫女！今天也表演吗？"], ["灵梦", "那叫请神，不叫表演。……上次的钱还没有给我呢。"]],
	 "choices": [
		{"text": "再请一次（获得一张专属秘符）", "say": "（来的是一位没见过的神明，打着哈欠。）", "ops": [["skill"]]},
		{"text": "把上次的钱要回来（获得 70 钱）", "say": "玉兔们凑了半天，凑出一只沉甸甸的袋子。", "ops": [["money", 70]]},
		{"text": "请一位能打的（失去 1 心，伤害永久 +10%）", "say": "（肩膀好沉。不过，手里的符也好沉。）", "ops": [["hurt", 1], ["power"]]}]},
	{"title": "坠毁的火箭", "art": "ev_rocket", "who": "marisa", "ch": [3], "way": "moon",
	 "talk": [["旁白", "沙地上斜插着一枚木头火箭，舱门上还留着你刻的星星。"], ["魔理沙", "居然还在！当初可是挤了一屋子人，飞了好多天。"], ["魔理沙", "……三个住吉神都回家了，剩下的零件就是我的了吧？"]],
	 "choices": [
		{"text": "拆发动机（改造一张符札）", "say": "（拆出来的是一捆符。帕秋莉写的，字很漂亮。）", "ops": [["mod"]]},
		{"text": "翻一翻储物柜（回 2 心，获得 20 钱）", "say": "（咲夜留下的饼干，一点也没有坏。）", "ops": [["heal", 2], ["money", 20]]},
		{"text": "点一次火试试（失去 1 心，强化一张符札）", "say": "（轰！……原来还剩一点燃料。）", "ops": [["hurt", 1], ["upgrade"]]}]},
	{"title": "没有波浪的海滩", "art": "ev_moonbeach", "who": "remilia", "ch": [3], "way": "moon",
	 "talk": [["旁白", "海边立着一把很大的遮阳伞。伞下有躺椅，躺椅旁边有红茶。"], ["咲夜", "大小姐，按您上次的吩咐，海边的位子留好了。"], ["蕾米莉亚", "很好。没有流动的水，也没有太阳。吸血鬼的海滩，就该是这样。"]],
	 "choices": [
		{"text": "躺下来度假（回 3 心）", "say": "（地球很亮，不过晒不伤人。）", "ops": [["heal", 3]]},
		{"text": "堆一座红魔馆（获得 2 层护身结界，花 30 钱）", "cost": 30, "say": "咲夜：「插在塔顶的小旗子，请付给玉兔们三十钱。」", "ops": [["shield", 2]]},
		{"text": "宣布这里归红魔馆所有（失去 1 心，获得宝具）", "say": "（玉兔们抗议了一阵，最后送来一份「见面礼」。）", "ops": [["hurt", 1], ["relic", 0]]}]},
	{"title": "公主从前的房间", "art": "ev_moonroom", "who": "mokou", "ch": [3], "way": "moon",
	 "talk": [["旁白", "门没有锁。房间一尘不染，窗边放着一张小小的书桌，墙上刻着一道一道的记号。"], ["妹红", "……这是那家伙住过的地方？"], ["妹红", "刻的是天数啊。刻到后来，连歪都懒得歪了。"]],
	 "choices": [
		{"text": "在旁边也刻一道（心的上限 +1，失去 1 心）", "say": "（刻得太用力，划到了手。下次吵架的时候再告诉她。）", "ops": [["maxhp", 1], ["hurt", 1]]},
		{"text": "点一盏灯再走（多 1 次浴火重生）", "say": "（窗户亮了。从竹林那边，说不定看得见。）", "ops": [["rebirth"]]},
		{"text": "把她藏的零花钱带回去（获得 60 钱）", "say": "（抽屉夹层里，藏法和现在一模一样。）", "ops": [["money", 60]]}]},
	{"title": "教科书上的登月舱", "art": "ev_lander", "who": "renko", "ch": [3], "way": "moon",
	 "talk": [["莲子", "梅莉！是真的登月舱！跟照片上一模一样！"], ["梅莉", "可是莲子，它的旁边就是宫殿哦。教科书上没有写宫殿。"], ["莲子", "所以才说，眼睛看到的不一定是全部嘛。……你别眨眼，我要拍照。"]],
	 "choices": [
		{"text": "拍下来当证据（获得一张专属秘符）", "say": "（照片上只有沙子。宫殿的位置，是一片空白。）", "ops": [["skill"]]},
		{"text": "借一块金色的隔热膜（获得 1 层护身结界和 30 钱）", "say": "梅莉：「莲子，这算不算偷文物？」", "ops": [["shield", 1], ["money", 30]]},
		{"text": "在旁边踩上自己的脚印（心的上限 +1，失去 1 心）", "say": "（跳得太高，落地花了好久。）", "ops": [["maxhp", 1], ["hurt", 1]]}]},
]
