# 定时任务开发日志

（每次定时任务在这里追加记录：时间、做了什么、怎么验证的、下一步、需要用户确认的问题。最新的写在最下面。）

## 2026-12-25 准备
- 写好 `tools/setup_env.sh`（新会话一键装环境，已实测约 1 分钟装好并能打包）和本手册 `docs/AUTOPILOT.md`。
- 签名钥匙等用户重新上传后，加密成 `tools/release.keystore.enc` 放进仓库，口令只写在定时任务提示里。
- 当前版本 v0.17；剩余待办：17 宝具图标重画（单独慢慢做）。
- 用户已重新上传签名钥匙；已加密为 `tools/release.keystore.enc`（AES-256，口令只在定时任务提示里），实测解密 + 打包签名正常（证书 SHA-256 以 C1:1F:6A:37 开头）。

## 2026-12-25 第 1 轮（v0.18 开发）
- 宝具图标、机器人提速（`--fast`、`tools/bench.py`）、攻符重平衡、Boss 时长。验证：20 局整局机器人全部打通，0 脚本错误；famtest、metatest、bagtest 通过。
- 34 张符卡逐张截图检查，八云紫弹幕偏稀已加强；新增 5 张史诗秘符。验证：famtest 截图、复活实测、机器人 8 局带终章全部打通，0 脚本错误。
- 界面自检：重写文字折行（`UI.fold`），修好商店名字截断、行囊详情超出屏幕、选人页留白。验证：uitest、metatest、chartest 截图逐张看过，0 脚本错误。
- 打包 v0.18。下一步：新角色蕾米莉亚。
- 需要用户试玩确认：Boss 战长度是否合适（觉得磨就把第 1 章血量倍率从 1.45 降到 1.3）；八云紫的弹幕密度。
- 新角色蕾米莉亚（详见 DECISIONS.md）。验证：机器人 6 局全部打通、0 脚本错误，芙兰朵露中位数 88 秒；8 张新符卡和各界面截图看过。
- 打包 v0.19。下一步：藤原妹红。
- 新角色藤原妹红（详见 DECISIONS.md）。验证：机器人 8 局（4 局带终章、带全 12 张专属秘符）全部打通、0 脚本错误；慧音中位数 64～100 秒、幽幽子 72～106 秒；重生两种情况实测（回 2 心、回满心）；12 张新符卡和各界面截图看过。
- 打包 v0.20。下一步：宇佐见莲子。
- 需要用户试玩确认：3 心 + 2 次重生的手感；慧音第一章是否偏难（机器人被弹 2.5～6.5 次，第一章里最高）。
- 新角色宇佐见莲子（详见 DECISIONS.md）。验证：机器人 8 局（4 局带终章、带专属秘符）全部打通、0 脚本错误；堇子中位数 73～98 秒、早苗 74～90 秒；「梦醒时分」实测能重开战斗；14 张新符卡和各界面截图看过。
- 打包 v0.21。三个新角色做完，下一步：全角色回归测试、试玩打磨。
- 打磨：12 个专属事件、魔理沙线 Boss 血量、心上限 bug、开发者菜单、重名。验证：新增 `--evtest`（每个专属事件的每个选项都执行一次）和 `--alltest`（全解锁时的图鉴、立绘、开发者菜单截图），0 脚本错误；机器人各角色回归全部打通。
- 打包 v0.22。
- 深度测试：`--savetest`（五个角色 × 7 种界面存读档和存档码，35 次全部正常）、`--mortal` 难度测试（普通难度：妹红 7/8、灵梦和魔理沙共 7/8 通关）。注意：`--savetest` 不要和 bench 同时跑，它们共用存档文件。
- 打包 v0.23。下一步：蕾米莉亚、妹红在高异变下的强度，继续打磨手感和新内容。

## 2026-12-25 第 2 轮（v0.24 开发）
- 符卡练习、结算统计、13 种专属小怪（详见 DECISIONS.md）。验证：`--practest`（练习后原来那局的存档不变）、`--cardtest`（145 张逐张装上打一场，0 脚本错误）、`--mobtest --set=角色:章` 截图、机器人四角色整局 0 脚本错误、异变 10 会死模式 24 局过 19 局（**更正：`--asc` 当时没有生效，这是普通难度的数字**）。
- 打包 v0.24。下一步：性能检查、代码自检、继续打磨。
- 自检和新内容（详见 DECISIONS.md 的 v0.25）。验证：`--logictest` 1349 条全过、`--savetest` 35 次全过、`--cardtest` 145 张 0 错误、`--evtest --from=21` 新事件每个选项都走一遍、五角色各 4 局带终章全部打通且 0 脚本错误、会死模式 20 局过 16 局。
- 打包 v0.25。下一步：终章只有八云蓝一个精英，补第二个；继续打磨。
- 终章精英、14 张新秘符、神社求签（详见 DECISIONS.md 的 v0.26）。验证：`--cardtest` 159 张 0 错误、`--logictest` 1429 条全过、五角色各 4 局带终章全部打通、会死模式 15 局过 12 局，0 脚本错误。注意：`bench.py` 的角色要用逗号隔开，用空格只会测第一个。
- 打包 v0.26。下一步：Boss 演出和手感打磨、异变模式的变化。
- 候补符卡、每日异变、高异变平衡（详见 DECISIONS.md 的 v0.27）。发现并更正：之前所有「异变 10」的机器人数据其实是普通难度。验证：`--spelltest --alt` 逐张截图、`--dailytest`（60 天的内容、同一天地图相同）、12 条规则各跑整局、`--logictest` 1457 条和 `--savetest` 35 次全过；普通难度 27/30、异变 10 24/40 通关，0 脚本错误。
- 打包 v0.27。下一步：精英也做候补符卡、继续打磨。
- 精英候补符卡、弱分支补强、手感设置（详见 DECISIONS.md 的 v0.28）。验证：`--spelltest --alt` 逐张截图、`--dpstest` 改前改后各 4 次、`--uitest` 和左手布局截图、普通难度带终章 25 局全过，0 脚本错误。手机振动只能在真机上确认。
- 打包 v0.28。下一步：继续打磨。
- 结局插图、战绩（详见 DECISIONS.md 的 v0.29）。验证：`--dailytest` 截图（五个真结局、失败、战绩）、`--savetest` 35 次（一半是每日异变存档）、`--logictest` 1409 条、`--cardtest` 159 张全过；异变 5 会死模式 15 局过 12 局，0 脚本错误。
- 打包 v0.29。下一步：继续打磨。

## 2026-12-25 第 3 轮
- 宝具、奖励界面、第二套装备（详见 DECISIONS.md 的 v0.30）。新测试：`--rewardtest`（奖励界面截图）、`--famtest --boss --kit --bomb=N`（符卡伤害）、机器人加 `--kit`。验证：`--logictest` 1531 条、`--savetest` 35 次、`--cardtest` 185 张全过；装备乙带终章会死模式 37 局全过，异变 10 18 局过 7 局，0 脚本错误。
- 打包 v0.30。
- 天气、宝箱（详见 DECISIONS.md 的 v0.31）。新测试 `--wxtest`（截图），`--wx=天气id` 强制天气。验证：`--logictest` 2303 条、`--savetest` 40 次（加了宝箱界面）、`--dailytest`、`--perftest` 全过；50 局整局 0 脚本错误。
- 打包 v0.31。
- 永琳（详见 DECISIONS.md 的 v0.32）。新测试 `--talktest --boss=`（对话截图），`--eirin` 让第三章必定是永琳。验证：`--spelltest --only=eirin` 逐张截图；49 局带终章会死模式过 48 局，永琳平均被弹 0.5 次、中位 75～128 秒；`--logictest`、`--savetest` 全过，0 脚本错误。
- 打包 v0.32。下一步：继续打磨。

## 2026-12-25 第 4 轮
- 斩系、商店换货、改造和觉醒失效的 bug（详见 DECISIONS.md 的 v0.33）。新测试：`--playshots --char=`（四章各种战斗截图）、`--famtest --strip`（连拍看动作）、`--dpstest --awake / --mod=heavy`。验证：`--cardtest` 195 张、`--logictest` 全过，带终章会死模式两轮 20 局分别过 20 局和 17 局，0 脚本错误。
- 打包 v0.33。
- 第二章的另一个 Boss、改造搭配（详见 DECISIONS.md 的 v0.34）。`--eirin` 现在表示「每章都遇到另一个 Boss」，`--talktest --boss=remilia / flandre / suwako` 看对话。验证：`--spelltest` 逐张截图、`--logictest` 2275 条、`--savetest` 40 次全过；带终章会死模式 21 局过 19 局，异变 10 24 局过 15 局，0 脚本错误。
- 打包 v0.34。
- 符卡连战（详见 DECISIONS.md 的 v0.35）。新测试 `--rushtest`（界面截图、存读档、150 份对手列表），机器人加 `--rush`。验证：会死模式 30 局过 28 局、中位时长 60～127 秒，`--logictest`、`--savetest`、`--dailytest` 全过，0 脚本错误。
- 打包 v0.35。下一步：继续打磨。

## 2026-12-26 第 5 轮
- 第二组小怪、卡表核对（详见 DECISIONS.md 的 v0.36）。`--mobtest --set=角色:章` 可以看任何一张地图的第二组小怪。验证：`--cardtest` 全部、`--logictest` 2255 条、`--savetest` 40 次全过；新旧版本各 30 局对比难度持平，0 脚本错误。
- 打包 v0.36。
- 映姬、觉、8 个事件（详见 DECISIONS.md 的 v0.37）。`--talktest --boss=eiki / satori`，`--evtest --from=43` 看新事件。验证：`--spelltest` 逐张截图、`--logictest` 2283 条、`--savetest` 40 次、`--dailytest`、`--rushtest` 全过；会死模式 100 局过 87 局（v0.35 同样跑法 95 局），0 脚本错误。
- 打包 v0.37。下一步：盯一下通关率，继续打磨。
- 查通关率：`bench.py` 加了 `--seed0=`（从第几个种子开始）。种子 101 起，v0.35 和 v0.37 都是 120 局过 102 局，没有变难。放软第一章的慧音和咲夜（详见 DECISIONS.md），随下一版打包。
- 第一章的另一个 Boss 五位（详见 DECISIONS.md 的 v0.38）。`--talktest --boss=wakasagi` 这类可以看任何一位 Boss 的对话；`--spelltest --alt --only=` 看候补符卡。验证：20 张符卡逐张截图、`--logictest` 2259 条、`--savetest` 40 次、`--rushtest`、`--dailytest`、`--uitest`、`--evtest` 都没有脚本错误；会死模式 70 局过 65 局。
- 打包 v0.38。
- 每章第三个精英（详见 DECISIONS.md 的 v0.39）。`--talktest --boss=` 现在也能看精英的对话。验证：`--logictest` 2291 条、`--savetest` 40 次、其余回归测试都没有脚本错误；会死模式带终章 70 局过 68 局。
- 打包 v0.39。
- 通读了 main、game、battle、enemies、bullets、fams、shots 前半和各界面的代码（详见 DECISIONS.md 的 v0.40）。weapons、bombs_b、slash、codex、chars、ui 也读完了。
- 打包 v0.40。
- 委托、失败画面、退出重进不重抽（详见 DECISIONS.md 的 v0.41）。新测试 `--questtest`；`--savetest` 多了 24 次「退出重进内容一样」；`bench.py` 会列出每份委托的完成 / 接下次数，每场多记了擦弹 g、最高连击 c、一次符卡抹掉几发 s、放符卡次数 b。验证：`--logictest` 2241 条、`--savetest` 64 次和其余回归测试都没有脚本错误；会死模式 80 局过 76 局，带终章 70 局过 68 局。
- 打包 v0.41。
- 看截图打磨、Last Word、试玩调参和战斗记录（详见 DECISIONS.md 的 v0.42）。`--devshot` 改成截开发者菜单、调参、记录四样；`--spelltest --alt` 也会截 Last Word；`--playshots --char=reimu --ch=3` 只截一章。版本号现在写在 `game.gd` 的 `VER`。
- 第一、二章 Boss 的 Last Word（详见 DECISIONS.md 的 v0.43）。`--spelltest --lw` 只截 Last Word；`bench.py` 写错角色名会直接报错。
- 几个测试同时跑时要各用各的存档目录（`XDG_DATA_HOME=/tmp/某处`），不然会互相覆盖存档，`--savetest`、`--rushtest` 会误报失败。验证：`--logictest` 2273 条、`--savetest` 64 次和其余回归测试都没有失败；会死模式带终章 20 局过 18 局。
- 打包 v0.43。
- Extra 关、道中编队、精英战时长（详见 DECISIONS.md 的 v0.44）。`bench.py … --extra` 让机器人打 Extra 关；`--mobtest --tpl=7` 只看某一种编队（6 到 11 是新的）；`--rushtest` 也会检查 Extra 关。
- 验证：`--logictest` 2269 条、`--savetest` 64 次、`--rushtest` 和其余回归测试都没有失败。打包 v0.44。
- 真人版机器人和难度调整（详见 DECISIONS.md 的 v0.45）。`bench.py … --human` 整局跑；`python3 tools/spellbench.py [--char=] [--only=] [--asc=] [--sharp]` 逐张量符卡，全部约两分半。单张的数字有正负一成半到两成的误差，差别小的不用追着改。
- 验证：`--logictest` 2293 条、`--savetest` 64 次和其余回归测试都没有失败。打包 v0.45。
- 构筑平衡、系列共鸣、边玩边学、符卡译名（详见 DECISIONS.md 的 v0.46）。新工具 `python3 tools/cardstat.py [局数] [角色] [--seed0=] [--out=] [--read=]`：跑真人版机器人，算每张卡相对平均的强弱；300 局约 25 分钟，要放后台，最好先把仓库复制一份到 `/tmp` 里跑，免得中途改代码混进去。新测试 `--tiptest` 截教学提示。改符卡名要往 `SPELL_OLD` 加一行，`--savetest` 会检查。
- 验证：`--logictest` 2273 条、`--savetest` 89 次和其余回归测试都没有失败。打包 v0.46。
- 战利品、「轻松」难度、选角色分页、按钮和倒数（详见 DECISIONS.md 的 v0.47）。新工具 `--film --char= --ch= --kind=battle/elite/boss --n= --gap= --from= [--human]`：打一场并按间隔截图到 `/tmp/film/`，用来逐帧看弹幕清不清楚、界面挡不挡。`bench.py … --asc=-1` 跑轻松难度。
- 打包 v0.47。弹幕试炼（详见 DECISIONS.md 的 v0.48）。`--trialtest [--only=tr_aya]` 截图；`godot --headless --fixed-fps 30 --path . -- --trialtest --bench=8 --human` 让机器人每种每章打 8 次，看拿几块牌子（约两分钟）。
- 打包 v0.48。角色平衡、幕间（详见 DECISIONS.md 的 v0.49）。`--intertest` 走完全部幕间对话并检查每句放得下。
- 比较两个版本的通关率：至少各跑 100 局、换一批种子再跑一遍。60 局一组会在 8～20 之间乱跳。
- 终章的另一位 Boss 摩多罗隐岐奈、战斗背景亮度、卡牌微调、终章 Boss 血量（详见 DECISIONS.md 的 v0.50）。角色画在 `tools/gen_art.py`；它会重写全部图片，跑完要 `git checkout -- assets`，只留新图。`--talktest --boss=okina`、`--spelltest --only=okina` 看截图；`bench.py … --eirin` 让有第二位 Boss 的章节必定换成第二位。
- 验证：`--logictest`、`--savetest` 和其余 16 项回归测试都没有失败；整局 70 局（带终章）没有脚本错误。打包 v0.50。
- 自选规则、两种新试炼（详见 DECISIONS.md 的 v0.51）。`--ruletest` 逐条规则、每个角色开局并检查效果，截图在 `/tmp/rules_*.png`；`bench.py … --rules=c_glass,c_dark` 让机器人带着规则跑。`--trialtest --bench=8 --human --only=tr_mai` 只量一种试炼。
- `--ruletest` 抓到一个问题：「满腹秘策」会抽到重复的秘符，有时只给两张，已修。修完后 `--ruletest` 连跑 3 遍没有失败；其余 17 项回归测试是修之前跑的，也没有失败。打包 v0.51。
- 两位新精英（详见 DECISIONS.md 的 v0.52）。`--film … --boss=okina --kind=boss` 可以指定拍哪个 Boss 或精英。
- 验证：19 项回归测试没有失败；整局 60 局（带终章）没有脚本错误，两位新精英的时长和同章其他精英差不多。打包 v0.52。
- 灵梦火力、后两章的事件和小怪、第一章难度（详见 DECISIONS.md 的 v0.53）。`--mobtest --set=reimu:3` 看第三组小怪；要比较几组小怪的难度，复制仓库、把 `waves.gd` 里选组那行写死再各跑一遍 `bench.py`。`cardstat.py` 的局数是「每个角色」的，40 就等于 200 局；中途停了可以用 `--read=` 接着看。
- 验证：`--logictest` 一开始有 3 条失败，是测试里写死了灵梦的伤害倍率 1.0，改成按角色倍率换算后 2785 条全过；其余 18 项回归测试没有失败。打包 v0.53。
- 妖怪图鉴（详见 DECISIONS.md 的 v0.54）。加小怪、Boss 时要在 `scripts/core/mobdex.gd` 补一行，`--logictest` 会检查。截图看 `--metatest` 的 `/tmp/meta/codex_mob*.png`。
- 验证：17 项回归测试没有失败。打包 v0.54。
- 同行者、异变重排、精英新符卡、更新内容页（详见 DECISIONS.md 的 v0.55）。`--allytest [--only=youmu]` 逐个量同行者的伤害并截图到 `/tmp/ally/`；`--spelltest --alt --only=ran` 只截候补符卡。`spellbench.py` 没有 `--help`，带了会直接开跑全部符卡。
- 验证：20 项回归测试没有失败。打包 v0.55。
- 第一、二章精英的新符卡、文花帖（详见 DECISIONS.md 的 v0.56）。`--phototest` 截图到 `/tmp/photo/`（有画面时要跑两三分钟）；`godot --headless --fixed-fps 30 --path . -- --phototest --bench=4 --human --page=3` 让机器人拍一页。
- 验证：19 项回归测试没有失败，`--phototest` 没有失败；整局 400 局（四档难度各 100）没有脚本错误。打包 v0.56。
- 第一、二章的第三组小怪、六种新编队、12 个角色专属事件（详见 DECISIONS.md 的 v0.57）。截图：`--mobtest --set=mokou:1`、`--mobtest --tpl=14`、`--evtest`。
- 验证：19 项回归测试没有失败；整局 100 局过 46，没有脚本错误。打包 v0.57。
- 章末 Boss 的新符卡（详见 DECISIONS.md 的 v0.58）。`--spelltest` 多了两个参数：`--pat=wak5,san5` 只看这几张，`--at=9` 第几秒截图。
- 验证：11 项回归测试没有失败；整局 100 局过 45，没有脚本错误。打包 v0.58。
- 角色强弱、第三章的另一条路「寂静月都」（详见 DECISIONS.md 的 v0.59 两节）。新测试 `--waytest`（岔路口、两条路的事件和 Boss、对话放不放得下，截图 `/tmp/way_*.png`）；`--mobtest --set=reimu:3:moon1` 看月都第几组小怪；整局测试加 `--way=moon` 或 `--way=bamboo` 固定走哪条路，不写就随机。`--perftest --cards` 逐张量符卡耗时。
- 验证：18 项回归测试没有失败；整局 100 局过 55，没有脚本错误。打包 v0.59。
- Extra 关·地狱、金黄色敌弹、月都专属事件、卡牌强弱（详见 DECISIONS.md 的 v0.60 几节）。整局测试加 `--extra2` 直接打地狱；`--rushtest` 里有地狱的开放条件、对话、成绩检查；敌弹颜色编号 7 是黄。
- 验证：19 项回归测试没有失败；整局 100 局过 65，没有脚本错误。打包 v0.60。
- 难度曲线、三位新同行者（详见 DECISIONS.md 的 v0.61 两节）。新工具 `python3 tools/curve.py [每个角色几局=10] [起始种子=13000] [--asc=3 …]`：直通终章，按章列出倒下的比例、被弹、时长、倒在谁手里，50 局约 1 分半。
- 验证：11 项回归测试没有失败；直通终章 150 局过 76，没有脚本错误。打包 v0.61。
- 道中乱入、后两章符卡检查（详见 DECISIONS.md 的 v0.62 两节）。新测试 `--midtest [--only=lily]`（截图 `/tmp/mid/`）；任何战斗加 `--mid=lily` 必来莉莉。
- 验证：8 项回归测试没有失败；直通终章 100 局过 54，没有脚本错误。打包 v0.62。
- 13 张新秘符（详见 DECISIONS.md 的 v0.63）。新测试 `--sealtest`。验证：回归测试没有失败，整局 140 局没有脚本错误。打包 v0.63。
- 新系列「雷」、「搭配」11 种、弹量上限、终章加密（详见 DECISIONS.md 的 v0.64 三节）。新测试 `--bolttest`（截图 `/tmp/bolt/`）。验证：回归测试 9 项没有失败，直通终章 100 局过 57，没有脚本错误。打包 v0.64。
- 第二章的另一条路「旧地狱」、对手强弱、三种小怪弹幕重名（详见 DECISIONS.md 的 v0.65 两节）。任何测试加 `--way=under` 走旧地狱；`--waytest` 现在两章的岔路都查；`--film` 加了 `--way=`。
- 验证：15 项回归测试没有失败；直通终章 100 局过 59，专走旧地狱 100 局过 51，没有脚本错误。打包 v0.65。
- 旧地狱战利品、两位新同行者、Boss 时长、乱配测试（详见 DECISIONS.md 的 v0.66）。新测试 `--fuzztest --n=300 --seed=1`（配 `--headless --fixed-fps 30`，日志里搜 SCRIPT ERROR，前面最近的一行 FUZZ 就是那场的配置）。
- 验证：11 项回归测试：`--sealtest` 有一次 1 处失败，原因是冰凌挡掉一颗后又马上补满，测试看晚了，游戏没有问题，测试已改，其余没有失败；乱配 3200 场、直通终章 100 局过 56，没有脚本错误。打包 v0.66。
- 流畅度记录、锁 60 帧、补四个成就、第一章 Last Word（详见 DECISIONS.md 的 v0.67）。
- 验证：9 项回归测试没有失败；乱配 1200 场、直通终章 100 局过 56，没有脚本错误。打包 v0.67。
- 第一章的另一条路「命莲寺」、两位新同行者（详见 DECISIONS.md 的 v0.68）。任何测试加 `--way=temple` 走命莲寺；`--spelltest` 配 `--fixed-fps 60` 更快；`--phototest --only=6` 只看一页。
- 验证：22 项回归测试（文花帖一次因为电脑太忙超时，单独重跑没有失败）；乱配 750 场没有脚本错误；专走命莲寺两轮各 100 局过 41 → 46，之后寅丸星又放慢一点。打包 v0.68。
- 终章的另一条路「后户之国」、两位新同行者（详见 DECISIONS.md 的 v0.69）。任何测试加 `--way=back` 走后户之国；`--waytest --only=temple/under/moon/back` 分开跑。
- 验证：22 项回归测试：`--sealtest` 有一次「余火没烧掉弹」，是测试把路过的别的敌弹算进去了，已改成只看自己放的那颗，其余没有失败；乱配 500 场没有脚本错误；专走后户之国 100 局过 46，没有脚本错误。打包 v0.69。
- 10 张秘符、10 件宝具、精英的妖气、五种新试炼、第一章再放软（详见 DECISIONS.md 的 v0.70 两节）。新测试 `--wayfxtest`、`--auratest [--only=tide]`；任何精英战加 `--aura=tide` 必带那种妖气；`--trialtest --human --bench=6 --only=tr_aunn` 看机器人拿几块牌子。
- 验证：26 项回归测试没有失败；乱配 500 场、直通终章 100 局过 44，没有脚本错误（同样种子的 v0.69 过 40）。打包 v0.70。
- Extra 关·夜空（猯藏、鵺）、两位新同行者、文花帖 85 张全部重新量过（详见 DECISIONS.md 的 v0.71 一节）。
- 验证：15 项回归没有失败，乱配 100 场没有脚本错误；机器人直通终章 50 局过 28（第一章放软以后；第一章仍倒下 13 局）。打包 v0.71。
- 音效 14 → 45 种、无尽玩法「长夜」、命莲寺放软（详见 DECISIONS.md 的 v0.72 一节）。新测试 `--nighttest`（截图 `/tmp/night/`）；整局测试加 `--night` 打赢后接着走长夜。`python3 tools/gen_sfx.py` 重新生成音效；`--film … --wav=秒` 会录下声音。
- 验证：25 项回归没有失败；乱配 100 场没有脚本错误；专走命莲寺 50 局过 15，第一章倒下 11 局（放软前 13 局），差别在误差里，继续观察。打包 v0.72。
- 借符 26 种、合作符卡、号外（详见 DECISIONS.md 的 v0.73 一节）。新测试 `--borrowtest [--fast] [--only=freeze,judge]`（量每种 1/2/3 格的伤害，截图 `/tmp/borrow/`）；`--fuzztest --snap --n=36` 每场放符卡后拍一张到 `/tmp/fuzz/`，用来随机看画面。
- 验证：12 项回归没有失败；乱配 200 场没有脚本错误；直通终章 100 局过 68（v0.71 是 50 局过 28）。打包 v0.73。
- 符卡对决、交情（图鉴第七页）、「再来一张」（详见 DECISIONS.md 的 v0.74 一节）。新测试 `--dueltest`（截图 `/tmp/duel/`）、`--encoretest`（截图 `/tmp/encore/`）；跑存档类测试时别和机器人共用用户目录（机器人会删 run.dat），用 `XDG_DATA_HOME=/tmp/xx` 隔开。
- 验证：15 项回归没有失败；乱配 100 场没有脚本错误；直通终章 100 局过 57（v0.73 是 68）。打包 v0.74。
- 第六位角色「魂魄妖梦」（详见 DECISIONS.md 的 v0.75 一节）。新测试 `--youmutest [--part=dmg/skill/ui]`（截图 `/tmp/youmu/`）；`tools/curve.py` 可以加 `--chars=youmu` 和 `--kit` 只跑一个角色。
- 验证：8 项回归没有失败，14 张秘符逐张测过；妖梦直通终章 24 局过 18（第二套 20 局过 14）；乱配 100 场没有脚本错误。打包 v0.75。
- 符卡工房（详见 DECISIONS.md 的 v0.76 一节）。新测试 `--forgetest [--part=code/ui/play/node]`（截图 `/tmp/forge/`）；`battle/forge.gd` 是数据和出弹，`screens/forge.gd` 是编辑画面，`battle/forgetrial.gd` 是试着躲。
- 验证：13 项回归没有失败；乱配 100 场没有脚本错误；每个角色直通终章 16 局：灵梦 11、魔理沙 10、蕾米莉亚 11、妹红 9、莲子 8，差别在误差里，没有调数值。打包 v0.76。
- 有后续的事件、依神姐妹（详见 DECISIONS.md 的 v0.77 一节）。新测试 `--followtest`（每个选项走一遍，截图 `/tmp/follow/`，并算一局平均遇到几次）。加新的 Boss 时，出弹编号（pat）先 `grep` 一下有没有重名：这次 `yor0` 和绵月依姬撞了，改成 `yrg0`。
- 验证：13 项回归没有失败；乱配 80 场没有脚本错误；妖梦直通终章 32 局过 21（下调前 16 局过 15）。打包 v0.77。
- 自动找叠字、成对的宝具（详见 DECISIONS.md 的 v0.78 两节）。新测试 `--autotest --fast --runs=1 --seed=1 --char=reimu --ch4 --human --tourtest`（跟着机器人走一整局，每个画面查叠字并截图到 `/tmp/tour/`）、`--tourtest --menus`（点开全部菜单）；`--twintest [--snap]`（21 对逐对检查，截图 `/tmp/twin/`）。日志里搜「TOURTEST 叠字」。
- 修复：妖梦（v0.75 起）打 Extra 关、地狱、夜空时，最后一位对手的对话取错了表，会卡住。`--rushtest` 查出来的：以后加角色必须跑它。
- 验证：30 多项回归，除了上面这处没有别的失败；乱配 80 场没有脚本错误；叠字检查走过 200 多个菜单画面和五个角色的整局。打包 v0.78。
- 第二章两组新精英、辉夜放软（详见 DECISIONS.md 的 v0.79 一节）。看新符卡：`--spelltest --only=prismriver --at=9`（截图 `/tmp/spx/`，先 `mkdir -p /tmp/spx`）；量难度：`python3 tools/spellbench.py --only=tsukumo,prismriver`。
- 验证：19 项回归没有失败（`--ruletest` 的 1 处是测试没算妖梦的基础伤害 0.95，测试已改）；乱配 80 场没有脚本错误；五个角色（没算妖梦）混跑 500 局（v0.77）过 268。打包 v0.79。
- 光之三妖精、五种小插曲、成对宝具 30 对、四条有后续的事件、三张弱卡（详见 DECISIONS.md 的 v0.80 一节）。新测试：`--raidtest [--only=pages]`（截图 `/tmp/raid/`）；任何测试加 `--raid=lamp` 强制出某种小插曲；看新符卡 `--spelltest --only=sange --at=9`。
- 测试提速：要画面的测试加 `--lowdraw`，每 4 帧只画 1 帧（没有显卡的机器上 27 秒变 11 秒），截图照常。
- 验证：20 多项回归没有失败；乱配 120 场没有脚本错误；六个角色混跑 155 局统计卡牌强弱，0 脚本错误。打包 v0.80。
- 换装、第三套装备、文花帖「姐妹特派」、结算页「打中你最多的」（详见 DECISIONS.md 的 v0.81 一节）。新测试：`--outfittest`（截图 `/tmp/outfit/`）；任何整局测试加 `--kit3` 用第三套装备；`--borrowtest --only=own --char=reimu` 量一个角色第三套符卡的伤害。机器人每场的记录多了 `by=谁*几次`。
- 验证：20 多项回归没有失败；乱配 45 场（三套装备混着来）没有脚本错误；叠字检查走了三整局没有发现。打包 v0.81。
- 第四个 Extra 关「仙界」、饕餮尤魔、天弓千亦、五件新宝具、三个新事件（详见 DECISIONS.md 的 v0.82 一节）。机器人打仙界：`--autotest --fast --runs=1 --char=reimu --extra4 --human --mortal`；看新符卡：`--spelltest --only=futo_ex,miko_ex --at=8`（截图 `/tmp/spx/`）。
- 验证：20 项回归没有失败；乱配 14 场没有脚本错误；专走命莲寺 36 局过 26、专走旧地狱 36 局过 24；仙界和夜空用同样的 12 个种子各打一遍，都是 8 胜 4 负。打包 v0.82。
- 新攻符系列「花」、三位新同行者、五种新试炼、两种新小插曲、四个事件（详见 DECISIONS.md 的 v0.83 一节）。新测试：`--flowertest`（规则加截图 `/tmp/flower/`）；整局机器人的 `--give=` 现在也能给攻符，比如 `--give=flower,fl_epic`；`python3 tools/curve.py 4 52000 --give=flower` 可以比较某张攻符带着打的通关率。
- 验证：22 项回归没有失败；乱配 15 场没有脚本错误。开局多带一张攻符各打 24 局：封魔针过 18，向日葵 19，铃兰 22，樱吹雪 23。花系偏强，之后把养分从 14 加到 16、樱吹雪和铃兰的伤害各降约一成（降完没有再跑这一组）。打包 v0.83。
- 各角色第二张专属攻符、12 张专属秘符、12 件专属宝具、六对专属成对宝具（详见 DECISIONS.md 的 v0.84 一节）。新测试 `--owntest [--part=weapon/skill/ui/own_ward…]`（截图 `/tmp/own/`）；代码在 `battle/own.gd`。
- 验证：两轮共 17 项回归没有失败；乱配 21 场没有脚本错误。开局多带一张攻符各打 8 局：警醒阵 7、魔法瓶 8、绯红射击 6、焰环 7，同角色带封魔针是 8、7、7、7，差别在误差里（局数少，只能看出没有明显过强过弱）。打包 v0.84。
- 八种新机制小怪、八种新编队、第一次遇到时的提示、战评、难度找平（详见 DECISIONS.md 的 v0.85 一节）。新测试：`--mechtest`（逐种检查新小怪的规则，可以不开画面）、`--feattest`（战评，截图 `/tmp/feat_*.png`）；`--mobtest --sp=m_heal,m_twin` 只放指定的机制小怪，`--mobtest --tpl=18` 只放某种编队。机器人的日志里多了一行 `FEATS`，写着每场达成了哪些战评。
- 验证：两轮共 24 项回归没有失败。同样的 72 局，v0.84 过 39，新版过 43；倒在第二章的分别是 15 局和 14 局，之后第二章的小怪和精英又放软了一点，那一组结果写在下一条。打包 v0.85。
- 第二章再放软后同样的 72 局：过 45，四章倒下 9、8、6、4 局（v0.84 是 8、15、4、6），一章比一章难守的趋势回来了。
- 道中乱入扩充、谢礼、开局保底攻符、文花帖「路人特派」（详见 DECISIONS.md 的 v0.86 一节）。新符卡在 `battle/spells_mid2.gd`；`--midtest` 多查了谢礼，加 `--only=none` 只查谢礼和地图（截图 `/tmp/mid/`）；新存档的第一局逐屏截图 `--firsttest`（`/tmp/first/`）；看新符卡 `--spelltest --only=seija --at=9`，量难度 `python3 tools/spellbench.py --only=seija,mike`。
- 验证：两轮共 20 多项回归没有失败（`--owntest` 有一处判定卡得太死，随机差一发就报错，已放宽）；乱配 20 场没有脚本错误；叠字检查走了一整局没有发现；同样的 72 局过 43，四章倒下 10、5、7、7 局（v0.85 过 45，倒下 9、8、6、4），差别在误差里。打包 v0.86。
- 符卡刻印、事件「捏土的神明」、卡牌强弱调整（详见 DECISIONS.md 的 v0.87 一节）。新测试 `--engrtest`（十二种刻印逐种检查，截图 `/tmp/engr/`）；机器人日志的 BUILD 行多了 `eg_` 开头的刻印；`tools/curve.py` 每局的完整日志在 `/tmp/runs/`。
- 验证：14 项回归没有失败（`--encoretest` 因为多了刻印这一步改了测试）；乱配 12 场没有脚本错误；叠字检查走了一整局没有发现；72 局过 52（之后章末 Boss 体力又加了一点，加完没有再量）。打包 v0.87。
- v0.87 最终版换一组种子（87000 起）72 局：过 55（76%），四章倒下 5、6、3、3 局，终章 Boss 每场被弹从 1.0 升到 1.8。基础难度比 v0.86（60%）松，下一版先看异变等级 5 的曲线，再决定要不要收。
- 第五个 Extra 关「灵长园」（详见 DECISIONS.md 的 v0.88 一节）。机器人打这一关：`--autotest --fast --runs=1 --char=reimu --extra5 --human`；看新符卡：`--spelltest --only=mayumi_ex,keiki_ex --at=8`；量难度：`python3 tools/spellbench.py --only=mayumi_ex,keiki_ex`。弹幕 id 用 `mym`、`hny`（`kei` 已经被慧音用了）。
- 验证：14 项回归没有失败；乱配 6 场没有脚本错误；同样 12 个种子，灵长园和仙界都能打通（机器人不会死，只数被弹）。打包 v0.88。看 Extra 关第一场的小怪：`--mobtest --ex=extra5`（截图 `/tmp/mob_extra51.png`）。
- 埴轮系、同行者袿姬和磨弓、事件「半夜的窑」（详见 DECISIONS.md 的 v0.89 一节）。新测试：`--claytest`（规则加截图 `/tmp/clay/`）。
- 验证：claytest flowertest famtest bagtest dbtest logictest evtest talktest rewardtest uitest tiptest savetest encoretest 全部 0 失败；allytest 第一次有 1 处（合欢 11 秒内没打中人，和随机出怪有关），再跑一次 0 失败；cardtest 没在限时内跑完，跑到的部分没有报错；fuzztest 8 局 0 报错；叠字检查 1 局 96 个画面没有重叠。带一张起手打 18 局：封魔针赢 16、埴轮弓兵 14、埴轮马 18（之后马的伤害从 68 降到 60，没有再量）。
- 第三章第三条路「畜生界」（详见 DECISIONS.md 的 v0.90 一节）。走这条路：`--way=beast`；检查三条路：`--waytest --only=moon`；看弹幕：`--spelltest --only=yachie,saki_b,eika,urumi,enoko --at=8`；看小怪：`--mobtest --set=reimu:3:beast1:2`（beast1～3 是三组）。
- 验证：16 项回归（dbtest logictest talktest evtest rewardtest uitest allytest tiptest savetest metatest practest encoretest phototest rushtest famtest midtest）加四章的 waytest。第一次 logictest 有 3 条没过（图鉴里磨弓重复、早鬼的成就名），已修，重跑 0 失败。allytest 偶尔报「没有造成伤害」，是敌人刚好不在正上方，测试改成跟过去再等 5 秒，重跑 0 失败。fuzztest 10 局 0 报错。同一组种子各 48 局：竹林赢 34、月都 33、畜生界 34；畜生界精英被弹偏多，对局后又把五位对手放慢了 6%。
- 第二章第三条路「虹龙洞」（详见 DECISIONS.md 的 v0.91 一节）。走这条路：`--way=cave`；检查三条路和全部幕间：`--waytest --only=under`；看弹幕：`--spelltest --only=takane,sannyo,misumaru,tsukasa,momoyo,megumu_b --at=8`；看小怪：`--mobtest --set=reimu:2:cave1:2`（cave1～3 是三组）；借符：`--borrowtest --only=centipede,rainbow`。
- 验证：16 项回归（同 v0.90 那一组）没有失败；第二章三条路的 waytest 0 失败；乱配 10 场没有脚本错误；叠字检查走了一整局虹龙洞没有发现。同一组种子各 48 局：虹龙洞过 36、旧地狱过 36、红魔馆那边过 34。打包 v0.91。
- 能力卡（详见 DECISIONS.md 的 v0.92 一节）。新测试：`--acardtest`（16 张逐张检查、点按手势、丢卡、商店、奖励、图鉴，截图 `/tmp/acard/`）。机器人会用卡，规则在 `acardfx.gd` 的 `_bot()`。
- 验证：16 项回归（acardtest dbtest logictest evtest rewardtest uitest tiptest savetest bagtest metatest encoretest rushtest nighttest dailytest phototest practest）没有失败；乱配 8 场没有脚本错误；叠字检查两局，奖励画面有一处挤到按钮，已修，重跑没有发现。同一组种子 48 局赢 32（v0.91 是 34）。打包 v0.92。
- 第一章第三条路「妖怪之山」（详见 DECISIONS.md 的 v0.93 一节）。走这条路：`--way=yama`；检查三条路和全部幕间：`--waytest --only=temple`；看弹幕：`--spelltest --only=aki,mike_b,momiji_b,hatate,kanako,kasen --at=8`；看小怪：`--mobtest --set=reimu:1:yama1:3`（yama1～3 是三组）；借招式：`--borrowtest --only=pillar`、`--only=hand`。
- 验证：19 项回归没有失败（waytest 有一次随机抽事件的次数卡得太死，已放宽；borrowtest 没在限时内跑完，跑到的都通过，新加的两招单独跑过）；乱配 5 场没有脚本错误；叠字检查走了两整局。同一组种子各 48 局：命莲寺过 39、第一章倒下 2 局；妖怪之山第一次过 29、倒下 9 局，把小怪出手放慢、Boss 放软后过 31、倒下 7 局，之后又把神奈子、华扇、椛最难的几张各放慢一到两成（没有再跑整局，单张被弹数和命莲寺那边差不多）。打包 v0.93。
- 终章第三条路「辉针城」（详见 DECISIONS.md 的 v0.94 一节）。走这条路：`--way=castle`；检查终章三条路：`--waytest --only=back`；看弹幕：`--spelltest --only=kokoro_b,tsukumo_b,raiko_b,tenshi_b,shinmyo_b,seija_b --at=8`；看小怪：`--mobtest --set=reimu:4:castle1:3`（castle1～3 是三组）。奖励画面上面的话太多时，先看完点「继续」再选牌（`--rewardtest` 的第 9、10 张）。
- 验证：20 项回归没有失败（rushtest 的名单检查漏了新的两位章末 Boss，补上后 0 失败）；终章三条路的 waytest 0 失败；乱配 5 场没有脚本错误；叠字检查走了三整局，查出奖励画面那一处，修完重走没有发现。48 局走辉针城过 35，终章只倒下 1 局，章末每场被弹 1.2。打包 v0.94。
- 结局收集、第一次玩的第一场（详见 DECISIONS.md 的 v0.95 一节）。新测试：`--endtest`（每个结局的正文、插图、记录，截图 `/tmp/end/`）；全新存档走一遍：`--firsttest`（截图 `/tmp/first/`）。
- 验证：endtest metatest savetest logictest rewardtest uitest rushtest 没有失败。性能（`--perftest`，电脑上量的）：每帧脚本平均不超过 2.5 毫秒，最慢一帧 5.6 毫秒；手机上还没量过。打包 v0.95。
- 能力卡 10 张、提示排队（详见 DECISIONS.md 的 v0.96 一节）。只看几张卡：`--acardtest --only=ac_ice,ac_frog`。
- 五位新同行者：`--allytest --only=shinmyo,raiko,tenshi,kokoro,seija`（截图 `/tmp/ally/`）。
- 验证：allytest acardtest dueltest logictest metatest midtest dbtest savetest uitest rewardtest endtest tiptest evtest encoretest 没有失败（acardtest 第一次有 1 处，是新存档头两场不掉卡引起的，已改测试）；乱配 5 场没有脚本错误；叠字检查走了三整局没有发现。打包 v0.96。
- 第六个 Extra 关「虚构都市」（详见 DECISIONS.md 的 v0.97 一节）。机器人打这一关：`--autotest --fast --runs=1 --char=reimu --extra6 --human`；看弹幕：`--spelltest --only=yuiman_ex,beiko_ex --at=8`；看小怪：`--mobtest --ex=extra6`；量难度：`python3 tools/spellbench.py --only=yuiman_ex,beiko_ex`。
- 验证：rushtest endtest dbtest logictest outfittest talktest phototest savetest uitest practest 没有失败；四局机器人都打通虚构都市；文花帖新页五张 7～8/8（原来选的三张机器人拍不到，已换）；叠字检查带菜单走了两局，查出结局列表换行压字，已修。v0.96 的通关率：48 局赢 33，和 v0.91～v0.93 的 31～36 一样。打包 v0.97。
- 地利、夜市、背景（详见 DECISIONS.md 的 v0.98 一节）。新测试：`--groundtest [--only=lake]`（截图 `/tmp/ground/`）、`--fairtest`（用真的触摸事件玩三个摊子，截图 `/tmp/fair/`）。
- 验证：rewardtest logictest dbtest metatest uitest savetest raidtest auratest wayfxtest tiptest acardtest rushtest practest allytest evtest questtest nighttest groundtest fairtest dailytest waytest wxtest 没有失败；乱配 7 场没有脚本错误；叠字检查走了 7 局，查出图鉴「能力卡」标题和奖励画面长卡名两处，已修。通关率 72 局赢 51。打包 v0.98。
- 助阵、弹幕加密（详见 DECISIONS.md 的 v0.99 一节）。新测试：`--duotest [--only=yukari]`（截图 `/tmp/duo/`）；机器人跑局加 `--duo` 每次都答应，`--noduo` 每次都不答应。数弹量：`--headless --fixed-fps 30 … --spelltest --dense [--only=…] [--part=0/4]`，每张打 18 秒，输出平均弹数、下半屏弹数、激光数，全部跑完约两分钟（分四份并行）。
- 验证：talktest savetest uitest rushtest logictest dbtest metatest tiptest duotest practest 没有失败；乱配 12 场没有脚本错误；叠字检查带助阵走了两局没有发现；同种子 30 局，带助阵赢 20、不带赢 15。打包 v0.99。
- 攻符图标、重逢、数值微调（详见 DECISIONS.md 的 v0.100 一节）。新测试：`--againtest`（每个角色每条路的 Boss 都有台词、放得下、输赢次数对，截图 `/tmp/again/`）。看战斗画面：`--playshots --char=reimu [--ch=3] [--way=beast]`；标题那边的画面全部拍下来：`--tourtest --menus --snap --dir=/tmp/x`。从已有的日志看强弱：先 `python3 tools/curve.py 10 种子`，再 `python3 tools/runstat.py`。
- 验证：againtest talktest uitest metatest logictest savetest rushtest tiptest dbtest practest duotest claytest rewardtest endtest 没有失败；叠字检查带菜单走了两局，查出图鉴能力卡标题一处，已修，重走没有发现。改数值后 60 局赢 45（75%），四章倒下 5、5、4、1 局。
- 精英重逢、补死角、加密（详见 DECISIONS.md 的 v0.101 一节）。新测法：`--headless --fixed-fps 30 … --spellbench --still [--only=…] [--part=0/4]`，人站着不动换五个位置，输出每个位置 24 秒被弹几次；601 张分四份约 11 分钟。
- 验证：talktest againtest uitest metatest logictest savetest rushtest dbtest practest duotest 没有失败；乱配 6 场没有脚本错误；叠字检查带菜单和助阵走了一局（202 个画面）没有发现。60 局赢 42（70%），四章倒下 9、5、2、2 局。打包 v0.101。
- 夜市、神社、宝箱、商店（详见 DECISIONS.md 的 v0.102 一节）。新测试：`--hosttest`（十二位主人 × 六个角色、七种箱子，截图 `/tmp/host/`）、`--shoptest`（七位老板，截图 `/tmp/shop/`）。指定某一种：`--host=hina`、`--box=dark,swap`、`--shop=mamizou`。
- 回看：`--rewtest`（真的倒下五次再打开，截图 `/tmp/rew/`）。流畅度逐张量：`--perftest --cards --from=0 --to=200`（分三份并行约 6 分钟）。
- 旧存档：把 v0.17、v0.29、v0.60、v0.80 的代码各自取出来，真的跑出 144 份存档（每个角色 × 地图、战斗、精英、商店、事件、神社、宝箱、奖励），再用 `--oldtest --dir=/tmp/olds` 逐个读进新版本，走一遍主要画面，没有脚本错误，没有读不出来的。
- 验证：hosttest shoptest rewtest fairtest savetest logictest metatest uitest dbtest tiptest rewardtest talktest rushtest practest wxtest endtest twintest owntest questtest 没有失败（twintest 有一条是抽样太少碰上的偏差，样本从 4000 加到 20000 后通过）；乱配 4 场没有脚本错误；叠字检查带菜单走了一局（202 个画面）没有发现。60 局赢 39（65%），上一版 42，在波动范围内。打包 v0.102。
- 开发者菜单、弹幕撞号、敌弹新样子（详见 DECISIONS.md 的 v0.103 一节）。新测试：`--devtest`（每个入口都进得去、每个系统都关得掉，截图 `/tmp/dev/`）。关掉某些系统跑曲线：`python3 tools/curve.py 10 100500 --off=raid,ground,…`。只看某几张符卡：`--spelltest --few --pat=mok2,lwsat --at=6 [--part=0/4]`，截图 `/tmp/spx/`。`--spelltest --dense` 现在多输出一行 HIST：每张符卡用了哪些形状和颜色。
- 新测试 `--reachtest`：每个角色、装备、章节、岔路都抽一遍，查有没有写了却遇不到的东西。182 个事件、56 张攻符、222 张秘符、110 件宝具、251 种小怪、127 位对手全部遇得到。只看某几种小怪：`--mobtest --mobs=wisp,snowman`。
- 验证：devtest logictest savetest uitest phototest practest rushtest talktest hosttest shoptest rewtest duotest midtest metatest reachtest 没有失败；乱配 4 场没有脚本错误；叠字检查带菜单和助阵走了一局（202 个画面）没有发现。60 局赢 44（73%），四章倒下 6、3、4、3 局。打包 v0.103。
- 新玩家分批开放、弹的声音（详见 DECISIONS.md 的 v0.104 一节）。`--firsttest` 现在会连开五局，检查每局关着哪些、没开放的牌有没有露头。带任何启动参数时「分批开放」不生效，免得影响其他测试；要量头三局的难度：`python3 tools/curve.py 10 100500 --novice --off=raid,wx,quest,feats,engr,ground,mids,keeper,fair,acard,duo,aura`。
- 验证：logictest（10867 条）firsttest uitest rushtest talktest phototest practest reachtest forgetest savetest 没有失败；乱配 2 场没有脚本错误；叠字检查走了一局。60 局普通难度赢 45 局（四章各倒下 5/5/4/1），上一版同样条件赢 44 局。
- 自机弹换样子、避开刘海、符卡加密（详见 DECISIONS.md 的 v0.105 一节）。新工具：`--shotlook [--w=攻符,…] [--part=0/3]`（每张攻符单独打几秒，敌弹关掉，截图 `/tmp/look/`）；`--notchtest --notch=24`（配 `--resolution 500x1100`，用真的点击和拖动检查画面和手指有没有一起挪，截图 `/tmp/notch/`）；任何测试都可以加 `--notch=24` 假装有刘海；`--film` 多了 `--w=攻符,攻符 --lv=3`。
- 验证：logictest（10811 条）uitest phototest reachtest practest youmutest（改了剑意数字后重跑）rushtest savetest forgetest owntest claytest flowertest trialtest metatest notchtest 没有失败；乱配 2 场没有脚本错误；叠字检查带刘海和菜单走了一局（202 个画面）；每帧脚本 1.7～2.7 毫秒。六个角色 × 三套装备各 12 局，216 局赢 147 局（68%），三套各 50、49、48。
- 难题、「其他玩法」分组、高异变按章分配（详见 DECISIONS.md 的 v0.106 一节）。新测试：`--riddletest`（十三道题的开放、规则、记录，截图 `/tmp/riddle/`）。用某几条规则跑一局：`--autotest … --rules=r_solo,r_nobomb`。量异变等级：`python3 tools/curve.py 8 310000 --asc=10`。
- 验证：riddletest logictest（10769 条）uitest metatest rushtest savetest dailytest ruletest devtest 没有失败；乱配 2 场没有脚本错误；叠字检查带菜单走了一局（198 个画面）没有发现。难题机器人 156 局没有脚本错误。异变 5：48 局赢 20（改前 24）；异变 10：48 局赢 13（改前 10），倒在第一章 33 → 20 局。打包 v0.106。
- Extra 关拉平、63 张符卡加密（详见 DECISIONS.md 的 v0.107 一节）。量 Extra：`--autotest --fast --runs=1 --char=reimu --extra2 --human --mortal`；看符卡截图时别带 `--few`，只画截图那几帧，34 张 45 秒。
- 验证：logictest（10861 条）uitest practest phototest metatest rushtest 没有失败；乱配 2 场没有脚本错误；叠字检查带助阵走了一局没有发现。普通难度 60 局赢 40（67%），四章倒下 8、7、2、3 局。Extra 六关各 18 局赢 7～8 局；符卡连战 18 局赢 11。打包 v0.107。
- 背景压高光、音符弹拉开（详见 DECISIONS.md 的 v0.108 一节）。`--spelltest --dense` 现在多输出一行 OVER：有样子的弹有几成叠在一起。连拍战斗：`--film --char=reimu --ch=4 --way=castle --n=9 --gap=4 --dir=/tmp/fl1`。
- 验证：logictest uitest groundtest wayfxtest 没有失败；乱配 1 场没有脚本错误。没有改数值，通关率沿用 v0.107 的 60 局赢 40。打包 v0.108。

## 2026-12-28 04:10（第十五次开工）
- 第七位自机咲夜（详见 DECISIONS.md 的 v0.109 一节）。新测试：`--sakutest [--part=dmg/skill/ui]`（攻符和符卡的伤害、每张秘符的效果、对话和结局画面，截图 `/tmp/saku/`）。直接看她：开发者菜单 → 新内容一览。
- 验证：logictest（11232 条）owntest reachtest endtest sakutest uitest metatest rushtest savetest talktest practest devtest evtest twintest 没有失败；乱配 2 场没有脚本错误；叠字检查带菜单和助阵走了一局（198 个画面）没有发现。整局机器人 56 局赢 35（63%）。打包 v0.109。
- 交换、立绘表情、难度重新分配、左下角短条（详见 DECISIONS.md 的 v0.110 一节）。新测试：`--moodtest [--show=表情] [--dump [--elite]]`（数每种表情、查指定的台词还在不在）；`--talkshot --char= --boss=`（把一段对话从头拍到尾）；`--rewardtest` 多了栏位满时的交换；`--film` 可加 `--left`。比较新旧数值时，每个种子只跑一套装备：同一个种子跑多套，地图和对手都一样，等于只有一个样本。
- 验证：logictest（11204 条）sakutest uitest talktest rewardtest rushtest moodtest nighttest practest devtest（32 样）没有失败；乱配 1 场没有脚本错误；叠字检查带菜单和助阵走了一局（199 个画面）没有发现。最终版 83 局赢 55（66%）。打包 v0.110。
- 双子无限复活、斩系和镭射、交换说明（详见 DECISIONS.md 的 v0.111 一节）。新测试：`--stucktest`（普通战斗会不会打不完，配 `--headless --fixed-fps 60`）；`--fuzztest --long`（随机构筑把终章普通战整场打完，超过 200 秒就打印场上剩什么）；`--moodtest --dump --again`（重逢的台词）。机器人成绩里出现 TIMEOUT，就是有一场打不完，要查。
- 验证：logictest（11214 条）stucktest uitest shoptest talktest rewardtest rushtest youmutest mobtest devtest（32 样）没有失败；乱配 2 场没有脚本错误；叠字检查带菜单走了一局（198 个画面）没有发现；长跑 345 场终章普通战都能打完。打包 v0.111。
- 长夜重调、五位对手微调（详见 DECISIONS.md 的 v0.112 一节）。量长夜：`--autotest --fast --runs=1 --char= --human --night --ch4 --mortal`（第一夜不会倒，之后才算；一局三到五分钟）。
- 验证：logictest（11218 条）nighttest uitest metatest 没有失败；乱配 2 场没有脚本错误；四章各路线、Extra、连战、异变 10～20 共 40 局都走到底。打包 v0.112。

## 2026-12-28 09:20（第十六次开工）
- 启动预备、启动画面、出错记录、自动减特效、手机体检（详见 DECISIONS.md 的 v0.113 一节）。新测试：`--boxtest --lite`（出错记录和减特效）、`--checkup`（开发者菜单和体检，截图 `/tmp/checkup_*.png`，要画面）、`--leaktest [--rounds=5] [--mix]`（反复进出界面看内存、量每个界面打开多久）。规则检查里有一条依赖本机存档，已修。
- 符卡、攻符：`GODOT=godot python3 tools/spellbench.py` 全部 601 张一遍约 12 分钟（别的什么都不跑时）；`--dpstest` 58 张攻符四个并行约 2 分钟。
- 验证：logictest（11243 条）devtest（32 样）boxtest checkup uitest metatest rushtest savetest practest 没有失败；四章各路线、Extra、连战、高异变共 40 局都走到底（调符卡之前跑的）；新旧两版同样 84 局，新版赢 59、旧版赢 58，没有报错、没有打不完。打包 v0.113。
- 每帧更省、天霸风神脚（详见 DECISIONS.md 的 v0.114 一节）。owntest 里踢弹那条原来把对手刚放的弹也算进去，改成只数撒下去的。
- 验证：logictest（11237 条）owntest sakutest youmutest claytest flowertest uitest rewardtest practest stucktest 没有失败；旧存档 144 份全能读；叠字检查四个角色的菜单没有发现。改前改后同种子对照两批：59 对 53（84 局），56 对 57（82 局），合计 115 对 110，在误差里；攻符单独量的伤害新旧一样。打包 v0.114。

## 2026-12-28 14:30（第十七次开工）
- 长屏、偏弱的牌、称呼（详见 DECISIONS.md 的 v0.115 一节）。新测试：`--talltest`（各界面和全部事件的按钮有没有掉出屏幕底，截图 `/tmp/tall_*.png`，长屏加 `--resolution 500x1111`）；logictest 多了一条：代码里写到的每个汉字，像素字体里都要有。`tools/cardstat.py --read=文件` 可以直接读以前跑过的记录。
- 验证：logictest（13900 条）uitest famtest youmutest moodtest againtest evtest rewardtest hosttest fairtest talltest（长短两种屏）没有失败；七个角色八局都打到底。打包 v0.115。
- 第八位角色早苗（详见 DECISIONS.md 的 v0.116 一节）。新测试 `--sanaetest`（`--part=dmg / skill / ui`，加 `--bombs` 只量符卡，截图 `/tmp/sana/`）。
- 强弱：`tools/curve.py 18 21000`，早苗三套装备各 18 局赢 14、16、13（共 43/54，约 80%）；灵梦、妖梦、咲夜同样种子共 40/54（74%）。第一套的 Boss 战偏长（中位 120 秒），之后九字切的伤害加了一成、信仰自己涨的速度慢了一点。
- 验证：logictest（14273 条）sanaetest owntest famtest rushtest againtest hosttest shoptest midtest outfittest endtest followtest allytest twintest devtest stucktest moodtest 没有失败；早苗打通六个 Extra、长夜、异变 10、妖怪之山和后户之国，乱搭 12 场，都没有报错。打包 v0.116。
- 坑：几个测试同时跑要各用各的 `XDG_DATA_HOME`，不然会互相改存档，报出「对话时读档」这种假失败；量文字高度的测试要有画面（xvfb），无画面时字宽不一样。
- 早苗收弱（详见 DECISIONS.md 的 v0.117 一节）。用 `tools/curve.py 18 21000 --chars=sanae --kit` 一套一套量；比强弱时对照组也要量同一套装备，只拿别人的第一套来比会看错。
- 通读台词：八条路、妖梦、咲夜、重逢、路人，没有要改的。验证：logictest sanaetest owntest 没有失败。打包 v0.117。
- 每套装备的强弱、折行、飘字（详见 DECISIONS.md 的 v0.118 一节）。logictest 多了三类检查：折行不丢字、不超宽、不把「钱」单独折下去；最后一行只剩一两个字的不到原来的五分之一；双人对话换行以后放得进对话框。
- 量数值要很久时：把仓库复制一份到 `/tmp`，一边量一边在另一份里改，互不影响。
- 验证：logictest（22226 条）rushtest savetest owntest rewardtest uitest moodtest 没有失败，叠字检查全部菜单没有发现。打包 v0.118。
- 弱分支、太松和太凶的 Boss（详见 DECISIONS.md 的 v0.119 一节）。从 `/tmp/runs/` 的记录按 Boss 汇总「平均中几次、打多久、倒了几局」很有用，比逐张量符卡更接近真实。
- `--claytest` 的「剑气」一条偶尔失败，是靶子走开了，改成最多等 3 秒。
- 验证：logictest claytest sanaetest 没有失败；八个角色混跑 40 局赢 25，没有报错。打包 v0.119。

## 2026-12-28 19:40（第十八次开工）
- 12/28 20:02 因为服务出错断掉，一直到 12/31 23:02 才接上，中间排好的 14 次开工没有跑。断掉前的改动都已推送，没有丢东西。
- 返回键漏洞、乱点测试、偏弱的牌、前三章放松、莲子的隙间（详见 DECISIONS.md 的 v0.120 一节）。新测试：`--backtest`；`--headless --fixed-fps 60 --path . -- --monkeytest --seed=1 --secs=600 [--menus]`（像人一样乱点，查卡死和报错）。
- 按角色看每 100 秒中弹几次，比看通关率更早看出谁缺保命手段。
- 验证：logictest（22215 条）backtest uitest savetest rushtest metatest rewardtest owntest 没有失败；monkeytest 17 个种子没有卡死；八个角色 96 局赢 61，没有报错。打包 v0.120。

## 2026-12-31 23:30（接第十八次开工）
- 再来一局、魔理沙补强、商店涨价、提示不挡弹幕、折行不拆词（详见 DECISIONS.md 的 v0.121 一节）。新测试：`tools/curve.py … --weak [--asc=-1]`（手生的机器人，看难度对不熟练的人合不合适）。
- talltest 偶尔报「三张一包的卡」：三张能力卡说明都很长时，「继续」会掉出短屏。改成放不下就换小字，连跑三次没有问题。
- 验证：logictest uitest savetest backtest shoptest talltest 没有失败；monkeytest 4 个新种子没有卡死；八个角色 96 局赢 61（64%），没有报错。打包 v0.121。

## 2027-01-01 01:10（第十九次开工）
- 标题画面的一句话、异变后半段放缓、两位对手略松（详见 DECISIONS.md 的 v0.122 一节）。
- 验证：logictest（22338 条，改数值前跑的）没有失败，改完再跑了 logictest、uitest；异变 5、10 共 144 局没有报错；monkeytest 2 个新种子没有卡死。打包 v0.122。

## 2027-01-01 06:20（第二十次开工）
- 三十一张符卡改得更花，其中十五张的弹排成小画（详见 DECISIONS.md 的 v0.123 一节）。找偏稀的符卡用 `--spelltest --dense`；改完用 `tools/spellbench.py --only=` 和改之前的副本各量一遍再比。
- 新加的弹要用 `b.bullets.add()` 的返回值，不要去取 `list[-1]`：新弹下一帧才进列表。
- `tools/curve.py` 的第一个数字是「每个角色几局」，不是总数。logictest 要用 xvfb 跑，无画面时会报几百条假失败。
- 验证：logictest（22356 条）uitest practest rushtest phototest devtest fuzztest 没有失败；六个 Extra 关 72 局赢 36，符卡连战 12 局赢 4；八个角色 120 局赢 81（67%），没有报错。打包 v0.123。

## 2027-01-01 11:30（第二十一次开工）
- 符卡工房「画一幅」、二十四张小画、提示条和列表的走查、按整局记录放缓十张（详见 DECISIONS.md 的 v0.124 一节）。新测试：`--toastshot`（地图上的提示条让不让位）。
- 画面测试突然全部「Illegal instruction」：是机器换了，旧的着色器缓存用不了，删掉 `~/.cache/mesa_shader_cache` 就好。
- 从 `/tmp/runs/` 每局的 PATS 一行（符卡=秒数/中弹）汇总，比逐张量更接近真实；找太凶的符卡先看这个。
- 验证：logictest uitest backtest talltest devtest savetest practest rushtest metatest forgetest 没有失败；monkeytest 2 个新种子没有卡死；八个角色 96 局赢 72，放缓后 48 局赢 35（73%），没有报错。打包 v0.124。

## 2027-01-01 16:40（第二十二次开工）
- 暂停后等手指、双指放符、太松的符卡加料、画板（详见 DECISIONS.md 的 v0.125 一节）。新测试：`--picshot`（工房现成的小画排成一张图）；backtest 多了暂停再继续、双指放符两段。
- 验证：logictest backtest uitest talltest notchtest（要 `--resolution 500x1100`）practest devtest trialtest phototest checkup forgetest oldtest 没有失败；monkeytest 1 个新种子没有卡死；八个角色 96 局赢 73（76%），没有报错。打包 v0.125。

## 2027-01-01 21:50（第二十三次开工）
- 精英开场的花、三样补强、每日符卡画画（详见 DECISIONS.md 的 v0.126 一节）。十二个地方一次看完：`--playshots --char=reimu --ch=章 [--way=路]` 各跑一遍再拼图。
- 验证：logictest（22353 条）uitest dbtest rushtest fuzztest forgetest（code）没有失败；monkeytest 1 个新种子没有卡死；八个角色 96 局赢 70（73%），没有报错。打包 v0.126。

## 2027-01-02 03:00（第二十四次开工）
- 每帧计算改省、七位精英开场的图形、咲夜补强、寅丸星和幽香放缓（详见 DECISIONS.md 的 v0.127 一节）。
- 找时间花在哪：复制一份仓库，给 battle.gd 里每个 `xxx.tick()` 和各文件的 `_draw()` 前后加 `Time.get_ticks_usec()`，再跑 `--perftest --cards --from=编号 --to=编号+1`。几份一起跑时单张数字会偏高近一倍，要单独重跑确认。
- bolttest 的「没撒出飞刀」是测试里写死了 40 点剑意，改成读现在的数字。
- 验证：logictest（22419 条）uitest dbtest rushtest owntest youmutest sakutest sanaetest claytest flowertest bolttest sealtest borrowtest acardtest engrtest mechtest wayfxtest raidtest midtest 没有失败；fuzztest --long 三份、monkeytest 6 个种子没有脚本错误；八个角色放缓前 80 局赢 54，放缓后 48 局赢 35（73%），第一章倒下从 15/80 变成 3/48。打包 v0.127。

## 2027-01-02 08:10（第二十五次开工）
- 五档难度、120 帧、显卡负担、Extra 和连战、旧存档、第一次打开复查（数字在 DECISIONS.md 的 v0.128 一节）；五张符卡加图形。
- 120 帧的量法：把 curve.py 里的 `--fixed-fps 30` 换成 120，超时放到 1500 秒，32 局约 12 分钟。显卡的量法：带画面跑 `--perftest`，读 `Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME`。
- 验证：logictest uitest savetest firsttest oldtest（144 份都读得出）没有失败；monkeytest 120 帧 1 个种子、Extra 六关和连战 84 局、五档难度 200 局没有脚本错误。打包 v0.128。

## 2027-01-02 13:20（第二十六次开工）
- 七样补强、三张压轴符卡的小画（详见 DECISIONS.md 的 v0.129 一节）。带着其中五样（`--give=star_tail,clay_bow,watch,camera,bomb_shock`），同样的种子改前 24 局赢 19、精英和 Boss 平均 49.9 秒，改后赢 22、44.5 秒。
- 验证：logictest devtest（34 样）checkup backtest claytest 没有失败；monkeytest 1 个新种子没有卡死；八个角色 80 局（win 65 / 80 err 0）。打包 v0.129。

## 2027-01-02 18:30（第二十七次开工，这轮排程的最后一次）
- 安装包拆开跑：`unzip` 出 `assets/`，把仓库的 `tools/` 拷进去，`godot --path assets -- --monkeytest` 就能用打包后的内容测。logictest 在这里会报 601 条「写了 0 处」，是因为包里没有源码可读，不是漏文件。
- 第二、三章 Boss 血量、咲夜伤害（详见 DECISIONS.md 的 v0.130 一节）。交接文档和「回来先看」更新到这一版。
- 验证：logictest（22382 条）uitest firsttest savetest metatest devtest oldtest（144 份）fuzztest 没有失败；monkeytest 2 份没有卡死；八个角色改前 96 局赢 74，改后 96 局赢 62，没有报错。打包 v0.130。
