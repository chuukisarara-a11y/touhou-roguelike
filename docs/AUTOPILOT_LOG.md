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
