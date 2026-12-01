# HandoffX — Release History

记录各版本的关键变化。最新版本在最上面。

## v4.7.0 — 2026-12-01

- 写入规范拆小：每次交接都要加载的 `handoffx-write.md` 从 29.4KB 降到 8.1KB，只保留常用路径；验证细则、重复检测、Decision/Gotcha 模板、待办审查、排错、首次使用、旧布局升级原样移到 `handoffx-write-more.md`，主流程指到哪一节才读哪一节。打包检查限制主文件不超过 10KB。命令名、技能名、脚本名和 finalize 行为都不变。
- 交接日志记下是哪台电脑、哪个客户端、哪次会话：`hx.sh now --meta` 在原有时间之外给出 `machine`（与跨电脑备份目录同一取法）、`client`（claude-code / codex / opencode / gemini-cli / antigravity）、`session`，新日志的 frontmatter 照抄；判断不出写 `unknown`。不带 `--meta` 的输出不变，旧日志不受影响，lint 只在字段出现时校验格式。
- 待办里有已勾选却没移出的条目时，交接确认末尾多一句"待办里有 N 条已勾选，方便时 /handoffx-tidy 清理"，召回也给出 `pending_checked_items`；只提示，不提问、不打断交接。

---

## v4.6.2 — 2026-11-24

- 项目根为文件系统根 `/` 时（四件套直接放在 `/`），交接收尾不再恒败：交叉引用检查从日志文件往上找项目根时，一走到 `/` 就停、从不检查 `/` 本身，于是每条日志都对着 `//Handoffx_Logs` 找 `GOTCHAS.md`，所有 Gotcha 引用都报"找不到"。现在先检查再判断是否到顶（来自外部使用反馈）。v4.4.2 修过同类问题，当时只覆盖了召回与定位。

---

## v4.6.1 — 2026-11-23

- 凭证表没有"过期"列时，交接收尾不再失败：轮换检查原来固定把表的第 3 列当到期日，"服务 | 位置 | 状态"这样的表每次都会报"日期无法解析"，finalize 因此恒败。现在按表头找过期列，没有就跳过。
- 召回脚本跑不起来时（例如宿主没给 shell 权限）只报告失败和原因，不再由模型改用读文件、搜索自己拼出一份召回（Gemini CLI 默认审批模式下实测出现过）。
- 跨电脑会话清单加入本项目的 Codex 与 OpenCode 会话（只记 ID 与起止时间，不含标题和内容；OpenCode 需要本机有 `sqlite3`，没有就跳过）。
- `install.sh` 发现 Claude Code 已通过插件装了 handoffx 时提醒二选一，避免命令出现两份。

---

## v4.6.0 — 2026-11-23

- 支持 Gemini CLI 与 Antigravity CLI（agy）：`install.sh --gemini` / `--antigravity` 安装到 `~/.gemini/skills/`（两家共用一份；agy 也读这个目录，分开装会出现两份），Gemini 另装 5 个 `/handoffx*` 命令（`~/.gemini/commands/*.toml`，由现有命令说明生成），agy 用同目录的别名技能提供 `/handoffx-recall` 等。只在显式指定时安装，自动检测不变。运行时的安装绑定此前不认这两个客户端名，召回会被拒绝，已修。agy 下 init、写交接（含 Decision 与 Gotcha 分流、跨电脑备份）、召回、按条数召回、tidy、memory 已逐项实测。
- 安装与发布的小修：`--template` 生成的文件按 umask 建（原来是 0600）；`--help` 放在任意位置都只打印帮助；INSTALL 不再把无作用的 `--force` 写成"覆盖"；`.skill` 带上 LICENSE；发布包里的 CHANGELOG 他人可读；`emit-sbom.sh` 在 bash 3.2 下遇到空发布目录不再崩溃。
- tidy 判定"当前状态"章节与召回一致（标题须以 Current State 结尾），原来会出现 tidy 说结构干净、召回却失败的情况。规范写明日志重号期间召回与收尾都会拒绝，应先运行 `/handoffx-tidy`。
- 测试补强：三处不可能失败的断言改为能失败（单字符匹配、文件缺失判通过、注释掉的 CI 步骤仍判通过）；发布包检查新增 CHANGELOG 权限与跨电脑备份目录。

---

## v4.5.0 — 2026-11-22

- 跨电脑记忆备份（默认开启）：每次交接收尾自动把本机 Claude Code 记忆和本项目的会话清单导出到 `.agent-sessions-sync-hx/machines/<机器名>/`。每台电脑只写自己的子目录，项目文件夹在几台电脑间同步时不会互相覆盖；会话清单只记客户端、会话 ID、开始和结束时间，不含对话内容。发布前照旧暂存并扫描凭证；备份失败只警告一行，交接照常完成。`/handoffx-memory off` 关闭。
- 召回读取其他电脑的备份：日志之后追加只读的跨机段，写明每台电脑最近一次在本项目工作的时间，并带入本机没有或内容不同的记忆。该段在日志摘要之后才分配预算（≤4096 字节，放不下依次降级为只列名字、每台一行、一句延后说明），不读本机自己的备份，也不导入 `~/.claude`。
- 旧版 `./memory/`（带 `.sync-enabled` 标志的）自动迁入本机子目录，同名不同内容另存 `*.legacy.md`；没有标志的 `./memory/` 不碰。新目录不进发布包。

---

## v4.4.2 — 2026-11-22

- 日志总目录 `Handoffx_Logs/INDEX.md`：每条交接一行（编号、日期、标题、"本次改变"、文件路径，含年归档），由 `hx.sh regen` 自动生成。召回只读最近几条、有字节预算，更早的交接一条不少地留在各自文件里，但没有总目录就只能靠文件名翻找；召回规范写明需要旧记录时先查这张表再读对应那一条。
- 项目根为文件系统根 `/` 时 recall/finalize 恒失败（解析出 `//`，与期望根 `/` 比较不等），现在开头多余的斜杠会被合并（来自外部使用反馈）。

---

## v4.4.1 — 2026-11-20

- 锚点行尾统一：`hx.sh` 与 tidy 对"锚点后只多了空白或 CR"的行改为报损坏、不写入，与召回一致——原先 tidy/lint 报结构干净、写入成功，到 finalize 才失败；CRLF 文件上 tidy 每跑一次多补一对锚点。CRLF 的代码围栏闭合行现在能正常闭合。
- 只解压 `.skill`（发布说明的 Option B）装出的技能没有安装绑定，会被拒绝；报错现在直接说明用同版 `install.sh` 重装即可，单独解压 `.skill` 不够。
- 安装结束时打印的 `--restore` 还原命令，在删掉下载目录后也能用（只需 `install.sh` 本身）；单独的 `install.sh --uninstall` 会说明需要完整包目录。
- 测试：`assert_eq` 移入公共库——`test_quiet_output_contract.sh` 此前调用未定义的函数，5 条断言从未执行仍判通过。

---

## v4.4.0 — 2026-11-20

- 召回尾部顺序改为「上次停在哪里 → 当前TODO → 下一步」：下一步只有几行，原顺序把它夹在停点与长 TODO 清单之间，读完停点要跳过长清单才看到要做什么（D0038）；「结束即结束回复」的约束随之移到最后一节。
- 小修复批次（先写后查、锚点围栏、退出码、WSL 路径等）：tidy 的锚点检查提前到任何写入之前（原先拒绝时已写过 `.bak`），节外受管锚点直接拒绝；`hx.sh block` 忽略代码围栏里的锚点示例、下游提前关闭管道不再误报"cannot read"；升级器打印的复制命令改用绝对脚本路径（相对调用后换目录粘贴即 127）；WSL 安装改写到 `%USERPROFILE%\.claude`（Claude Code CLI 读这个，不是 Claude Desktop 的 AppData），候选用户目录不唯一时不再乱猜，本地 `~/.claude` 不清扫只警告。
- 文档与测试门禁：切版前三条 Gotcha #37 探针进套件（缺 `Release/` 显示 ➖ 而非通过）；套件数扫描认得「N 个套件」；references 不再写死章节数（11 vs 17 静默过期）；旧名守卫覆盖派生名，放行表可按行（第四列 ERE）且死行报错；`linux-container.sh --keep-log` 保留完整容器日志；`tools/` 与 `test_review_loop.sh` 只从公开镜像排除，源码包保留。
- 定期待办审查：新增只读 `handoff-runtime.sh review-due --log <本轮日志>`，本轮日志编号为6的倍数且pending≥3072字节时提示审查；写入流程在finalize前由AI有界列出疑似已完成/不再需要的候选，用户批准具体范围后先在本轮日志围栏存档原文再移出pending。pending只增不减曾使召回逼近预算上限。

---

## v4.3.0 — 2026-11-18

- 审查修复（2026-11-18，wip/reviews/2026-11-18-codex-delivery-review.md 1–10）：总预算24576小于各分区上限之和，带摘要的交接一多默认召回即硬失败——改为日志摘要从新到旧占用剩余预算，放不下的显式标 `summary_deferred_budget`（方向区/状态/TODO超限仍非零、stdout为空）；finalize召回预检移到regen之前，失败不再先写后报。全局安装下升级器与tidy文档的postflight补 `--expect-root`（原被新写入门禁拒绝并误报迁移器失败）。`- [P0]`/`- [security]` 等标签列表不再判为歧义任务（`[]`/`[-]` 等单符号仍拒绝）；tidy默认目标改物理cwd；声明比对只取日志 `**验证**` 段。带SKILL.md的未绑定技能副本写入须 `--expect-root`，旧 `~/.codex/skills` 提示重装；宿主目录为dotfiles符号链接时按物理路径核对全局同伴。runtime单进程内复用上下文校验；`--expect-root` 解析与awk代码围栏判定各收敛为一处定义。

- 写入收尾集中到 `handoff-runtime.sh finalize`：逐次根校验、最新日志/声明一致性、索引、召回预检、postflight及固定短确认；正常成功单行，警告不吞，失败不发成功确认，不承诺回滚。Bash3.2父子解释器一致。
- pending整块原文保留：独立已勾选项也可能含持续授权/风险/未决事项，不能据checkbox过滤；仅显式done默认不读。recent与pending带明确来源标题，新增标题仍计入既有总预算。
- 写入临时recent文件固定在项目 `wip/tmp/`，唯一命名并仅清理该文件；定位命令独立调用，避免系统临时目录权限拒绝和无法证明的复合调用。
- 验收驱动增加精确入口注入、可审计宿主初始化、进程级只读保护三种独立模式；不改全局MCP配置，不排除宿主目录。context严格校验路径/参数，recall中间普通进度不再漏检，原生配置通知与工具执行分开留证。
- 三端驱动拒绝后台ACK、检查后继续调用工具、最终确认扩写、错误主文件postflight及模糊rc证明。全回归与真实模型遵循分开记录，不为追求全绿放宽门槛。

- 可信写入：新增verification声明渲染/校验，区分来源、命令、结果、实际事件时间及其依据；未提供时间保留unknown，绝不以交接时钟补齐。格式合法不认证声明真实，旧散文明确未结构化。
- 项目定位：安装器生成物理项目/技能根绑定；runtime、hx写入及postflight拒绝错cwd、外部写入目标、搬动安装及global/local混用。旧手工安装缺少绑定时须用安装器重装；源码工具明确source_unbound。绑定不是签名/权限边界，不阻止绕过工具直接写文件。
- 定位边界补强：扫描祖先目录的本地安装，识别自身物理路径别名；忽略调用方CDPATH对路径解析的干扰；Bash3.2解析绑定文件不再创建隐式临时文件，适配只读沙箱。安装绑定/shim渲染失败显式阻断并纳入事务恢复。
- 召回语义：有效决策必须实际传达选择、原因、出处；测试驱动结果必须注明来源、本次未重跑和未知执行时间。新增三端真实往返驱动，原始事件、写入快照、独立session及全程字数分别留证；机械通过不冒充语义通过。

- 默认召回保留项目方向、当前接手状态与最近6条有界摘要，不再默认输出完整GOTCHAS、历史done及可选背景；旧长日志明确降级为元数据，原文保留。
- Project Overview内唯一hx:continuity权威方向区≤4096 UTF-8字节，保留总目标/受益者与问题、成功标准、范围/非目标、关键约束/授权门控及有效决策原因/出处；块原文返回为explicit_unverified。无块旧Overview≤4096字节全文保留为legacy_unverified，更大则非零且stdout为空，绝不整段延后。两种状态仅说明结构提取，不证明语义齐全；重复、错位、未闭合/损坏标记拒绝，围栏示例不算真实标记；空块/仅空白块拒绝，非空不齐仍须报告语义缺口。块外字节计数仅披露未加载背景，不证明语义覆盖。
- recent记录阶段目标/验收、工作定位/未完成改动、验证命令/日期/范围、当前阻塞与未知；不新增状态快照或重复可变事实，schema 2不变。当前有效关键信息不得仅在延后资料中。缺失/冲突逐项报告，不猜方向、不按最新时间戳静默裁决，方向缺失/冲突时改变目标或不可逆操作前确认。
- stdout总预算24576 UTF-8字节、当前状态12288字节、单摘要2048字节；必需资料超限或摘要损坏时非零且无部分输出，不静默截断TODO、不自动全文补读。
- 新交接日志增加可选摘要块；当前pending保持唯一TODO事实源，保留更早任务、负责人、依赖、阻塞与暂缓，写后增加召回预检（不代表事务回滚）。
- 召回回复最后固定「从这里继续」：上次停在哪里→下一步→当前TODO，其后不追加总结或来源章节。模板、写入/初始化/整理规范及说明同步。
- 兼容性提示：主文件其他章节散落未完成/疑似任务时拒绝并给出首个位置，须经授权归整；不猜测旧复选项是否过时。Current State锚点外说明保留，pending的已勾选父项、独立完成项、缩进说明/链接/子任务全部保留；兼容省略计数固定为0。无hx:recall字样的旧日志若代码围栏未闭合，显式警告并仅给元数据；含摘要字样的歧义围栏继续拒绝。
- 保持只读、参数与时间降级契约；加强列表格式、围栏及损坏标记负控。尚未发布，也不代表已升级任何全局安装。

---

## v4.2.3 — 2026-11-15

- 修复召回过短：启动提示统一为“🚀启动handoffX项目交接流程.”；正常写入保持短确认，recall正文取消120/200字上限，完整保留项目背景、上次完成、全部待办、下一步与风险。异常和必要确认正常提醒，宿主工具卡片不受技能控制。
- 新增交接时间：根据最新编号日志的epoch与运行时时钟显示明确UTC时间及距今天/小时/分钟；缺失、异常、未来时间或运行时不可用时明确降级，不用文件mtime或猜测补齐，也不把记录时间当作已验证的完成时间。
- 加强事实边界：待办保留阻塞、暂缓、负责人和依赖，未勾选不代表未开始；旧“今日”归属原记录日期，新建议与已有安排分开；权限拒绝不通过其他工具或子代理绕过。
- 安装升级：多个同类型自举包明确拒绝，不按文件名猜选；文档改用同构建标准安装器升级，防止嵌套目录、旧alias与残留模板。补充安装验证失败回滚测试。
- 验证：41套/2494静态断言点；本轮macOS动态4210通过、Linux非root/mawk动态4187通过，均0失败，Linux仅1项平台专用跳过。候选分发新装/旧版升级共27个载荷检查一致；Codex、GLM 5.3和DeepSeek V4样例验证完整报告与交接间隔。新增显式联网E2E工具，修正子进程cwd与PWD不一致导致的错项目假成功。
- 已知限制：Claude本机仍存在全局入口/hook干扰及无依据附加推断；模型可能补写未记录细节，交互TUI的原生命令展开与工具卡片未获得全面验证。不宣称全部模型/宿主100%通过；不关闭安全hook绕过问题。

---

## v4.2.2 — 2026-11-15

- 高频命令降噪：`/handoffx`、`/handoffx-recall` 默认只回复简短结果，规范要求可见说明合计不超过200字；新增单行回复草稿检查，不回贴代码或逐项检查日志。宿主工具卡片不受技能控制，长度检查不是模型最终输出的硬拦截。
- 运行链路：新增确定性只读 recall 与参数解析、一次补缺初始化；修复 Bash 3.2 只读沙箱运行、模板占位引用及安装路径绑定，Codex recall alias 直达执行规范。
- 检查可靠性：canonical v2 postflight 自动检查主文件、GOTCHAS 与已存在的 Decision 索引，显式日志/Decision 追加去重；拒绝缺失、链接、FIFO、不可读目标及无效CSV，阻断时不归档。不是自动发现全部改动或扫描全部历史。
- 数据保护：修复归档冲突覆盖、memory复制失败、重号元数据、frontmatter边界、引用解析、权限保留与轮换严重度；减少重复检查和解析开销，新增基础doctor诊断。
- 回归：扩展至41套测试；发布前候选实现已在macOS Bash 3.2得到4081通过/0失败/0跳过，在Linux非root、mawk、无Python环境得到4058通过/0失败/1项预期平台跳过。该记录不等于最终版本完整模型矩阵通过，发布门禁另行重跑。
- 分发边界：模型评测提示与夹具保留在源码仓，`.skill`和源码分发包不携带`evals/`；避免评测用工作记忆文件名触发发布隐私门禁。
- 已知边界：分层recall输入预算、整次写入事务/崩溃恢复、结构化改动清单与完整doctor增强留待后续；真实模型仍有补写未给定细节的反例，GLM/DeepSeek补充复审超时未完成，不宣称整轮22项全部闭环。

---

## v4.2.1 — 2026-11-12
- 修正：`.gitignore` 里 gitx 发布标记那行注释不再出现私有代码托管平台的名字。Why：公开镜像的脱敏只改写 `.md` 文件、非 `.md` 文件命中一律拒绝——这一行让 v4.2.0 在往 GitHub 发布时于 Phase 4 被拦下；照 v3.0.0 → v3.0.1 的先例，不改写已推送的 `v4.2.0` 标签，另切本补丁版。功能与 v4.2.0 完全相同。
- 门禁：`tests/test_release_publish_gates.sh` 新增一段——用切版同一个打包器（`scripts/scrub-tarball.sh`，即 `git archive HEAD`）打出源码包，解开后跑真实的 `scripts/release-sanitize-public.sh`，必须 rc 0。Why：gitx 的脱敏与公开镜像的脱敏是两套规则，以前后者只在往 GitHub 发布时才第一次跑；现在切版前的 `run_all` 就会红。

---

## v4.2.0 — 2026-11-03
- 文档：recall 参考表默认行改为 6（v4.1.1 已改默认值、表漏改）。
- 文档：INSTALL.md 新增「支持矩阵」（OS / 调用 shell / CLI / 项目形态），README 两语加指针；HANDOFFX / README 的容器验证陈述更新为 v4.1.1 事实。
- **凭证表头启发式**（Task 2）：`scan-credentials.sh` 对表头含 password / token / secret / 密码 / 口令 / 密钥 / 令牌等列的 markdown 表，把该列里非占位、无空白、≥ 6 字符、全 ASCII 且含字母的值报为明文（exit 1）。Why：现场报告里一张机器清单表的密码列绕过了所有供应商前缀正则；"全 ASCII 且含字母"是为了不把本仓 token 用量表（`0（命中才花修）`）这类计数误报。CRLF 表格与 LF 同判。
- **validate 降噪**（Task 3）：缺失的 RECOMMENDED 章节合并为一行 `RECOMMENDED missing (N): … — /handoffx-tidy`；v2 文件 Current State 无 `hx:` 锚点时给一行 ℹ️。Why：成熟项目每次 postflight 五条警告全是噪音，真问题被淹没。
- **`hx.sh` 单一入口**（Task 4）：`scripts/hx.sh now / next-number / slug / regen`，写入流程的机械步骤只调它；`acquire_next_number` 取锁每一步（打开锁文件、`flock`、mkdir 锁、目录可写）失败都不给号、退出码透传。Why：AI 在 zsh 工具 shell 里 `source` lib 静默失败，现场每台机器都中过；没拿到锁照样给号会让两次写入撞号。
- **Current State 锚点块**（Task 5）：模板与 tidy 给 Current State 加 `<!-- hx:recent -->` / `hx:done` / `hx:pending` 锚点，`hx.sh block get|set` 只替换锚点之间的内容（零锚点 exit 2，锚点重复 / 半对 / 顺序错 / 载荷自带锚点 exit 4，任何失败目标字节不变）。Why：AI 精确编辑二十行的整节经常失败或误伤相邻内容。
- **`hx.sh dup-check`**（Task 6）：重复检测成为一个可计算谓词——10 分钟内、上一条 `**改动**` 段反引号路径集合与本次 `--files` 完全相等才 exit 3；读不了 / 日期不合规 / 时间在未来 exit 2「无法判定」，绝不当 `ok`。SKILL / shim / 模板末尾注释改为只调 `hx.sh`。Why：原先四个手工步骤，现场普遍被跳过。
- **tidy 日期规整**（Task 7）：Dev Log frontmatter `date: …THHMM` 原地改写为 `THH:MM`（只认第 1 行 `---` 且闭合的 frontmatter；CRLF / 符号链接 / 读不了的候选与不可读的日志目录记失败，tidy exit 1）。Why：v1 迁移遗留的文件名格式让 lint 拒绝每一条老条目。
- **`handoffx-upgrade.sh --scan-home`**（Task 8）：只读检查本机 `~/.claude` / `~/.codex` / `~/.agents/skills` / `~/.config/opencode` 里仍引用旧名的规则、命令与仍会被加载的旧名 skill；读不了的根、悬空 / 循环链接、枚举数 ≠ 扫描数 → exit 2「扫描不完整」；本 skill 自身与 install.sh 装的 shim 跳过；✅ 行写明扫描深度。Why：skill 升级了，周围的规则和命令没跟着改，CLI 继续加载旧名副本。
- **入口瘦身**（Task 10）：`SKILL.md` 从 134 行压到 29 行、体积约为原来的四分之一（一句「开始执行」+ 命令→规范对照表 + 步骤 0 升级块 + 硬约束摘要），五个命令 shim 各 ≤ 13 行；九处升级指令块同文压短、内容不减；被删的执行细节（postflight 位置参必须是文件、表格凭证列规则、dup-check 其它非零）补进 `references/handoffx-write.md`。Why：`/handoffx` 是日常命令，每次调用都把 11 千字节 说明书展开进上下文是纯 token 浪费——完整规范本来就在 references/，入口只需指过去。

### 从 v4.1.1 升级的可见变化
- `/handoffx-tidy` 首次运行会给 Current State 加 `hx:` 锚点行（总会有 `hx:recent`，可为空块；只有其它块时只补空 `hx:recent`），主文件因此写出 `HANDOFFX.md.bak`；`.bak` 写不了即 exit 1、主文件不动；锚点损坏（半对 / 重复 / 闭在开前）→ exit 1、不写。
- `hx.sh regen` 与 lib 的两个 regenerate 函数拒绝符号链接形式的主文件 / `INDEX.md`（原先会把链接换成普通文件）。
- tidy 的日期规整**原地改写** Dev Log 文件、**不备份**（回退靠 git）；改号拿不到编号锁即 exit 1 停止。
- validate 的 RECOMMENDED 缺失从多行警告变为一行。
- 凭证扫描的表头启发式扫全树：密码 / token 列里的明文会让 postflight 变红（exit 1）。
- `hx.sh dup-check` 只认反引号里的路径，且要求上一条 `date:` 是 `YYYY-MM-DDTHH:MM`；否则 exit 2 无法判定。Dev Log 条目模板改为 `` - `<文件:行号>` — <变化> ``。
- `hx.sh regen` 遇无 v2 marker 的主文件 exit 2；某个 Decision 读不了时不再写出空索引行，旧 `INDEX.md` 保留、非零退出。
- 凭证扫描读 stdin 时经临时文件（`TMPDIR` 不可用 → exit 2）。
- 新增 `handoffx-upgrade.sh --scan-home` 模式（不接受 `--root` / `--no-backup` / `--quick` / `--sync-paused`）。

---

## v4.1.1 — 2026-11-02
- `/handoffx-recall` 默认读最近 **6** 条 Dev Log（原 5）；shim / 规范 / 模板 / 迁移器尾注同步。Why：Boss 2026-11-03 指定。
v4.1.1 热修（三份现场报告 + 安全复审）：
- **H1** 残留超过管道缓冲时 `| head` 让写端吃 SIGPIPE，`handoffx-upgrade.sh` 在 Linux 上连成功迁移也 exit 141、清单都没打印——改为不会提前退出的读端；pipefail 下其余 `| head` 一并审计换掉。
- **H2** GNU `stat -f` 是"文件系统状态"（带实时计数、rc 1），旧的 `stat -f %m || stat -c %Y` 链让 mtime 守卫永远判"被别的进程改过"，Linux 上 postflight 永久红——新 `hx_mtime` 先试 GNU、只收纯数字。
- **H3** 承诺"v3 原地改名靠 git 回退"，非 git 项目（如 Syncthing）却毫无退路——非 git 时 `--apply` 先打包旧四件套到 `.handoffx-pre-upgrade-<时间>.tar.gz` 并逐项校验，建不成 / 校验不过 exit 2、零迁移；`--no-backup` 显式跳过。
- **U1/U2** 残留清单 306 处只列 50 行、不报总数，备份件 / 同步冲突 / 会话日志淹没真问题——默认剪枝（`HANDOFFX_SCAN_PRUNE` 可追加）、每行截 120 字、按文件聚合计数、最多 50 个文件、完整清单落 `.handoffx-upgrade-residuals.txt`；扫描前报文件数，`--quick` 跳过扫描。
- **U3** 改名后四件套里仍写旧斜杠命令，接手人照敲找不到——迁移 sweep 一并改写（脚本路径、skill 目录不动）。
- **U4** 升级后没有 `Handoffx_Decisions/INDEX.md`，要等第一次写入——apply 末尾就生成并刷新指针。
- **U5** sweep 改了文件却不说——逐文件打印"改写 N 行"。
- **U6** 升级无痕——主文件头加一次 `<!-- handoffx-upgraded: <日期> by handoffx/<版本> -->`。
- **U7** 未填模板占位符迁移后才被 xref-lint 报——`migrate-to-v2.sh --dry-run` 先列出来。
- **L1** slug 硬切在词中（`-reminde`）——退到最近的词界。**L2** `acquire_next_number` 补换行。**L3** recall shim 指向真实的按年归档目录。**L4** postflight 编号改成执行顺序（1–6，原显示 1 2 3 4 6 5）。
- **X1** `--files=` 相对路径曾按 cwd 解析，换目录就报"写入目标不存在"——改按项目根。**X2** 平摊发布目录里 install 说"未找到源码目录"又把该目录当 Source——源码树正向识别并点名，自举时说明原因、Source 指向归档。**X3** dry-run 先对旧语料跑 lint 预检。**X4** GOTCHAS 历史原文被 sweep 改名属设计，输出与清单明说。**X5** `--journal-only` 加图例与"无动作"根（走 stderr，stdout 仍是纯 op 行）。**X6** 发布说明与 INSTALL §6.4 写明进 `handoffx-vX.Y.Z/` 再校验、完整包自身那行 `FAILED open or read` 属预期。
- **X7/X8** 残留清单与升级标记 / sweep 临时文件曾按固定名写，预置的符号链接可把写入引到项目外——改为 mktemp + rename，残留清单名处是链接或非普通文件则拒写。

v4.1.1 热修第二波（第四份现场报告：macOS、Bash 工具跑在 zsh、非 git、Syncthing 同步）：
- **Z1** zsh 下 `BASH_SOURCE` 为空，`handoff-v2.sh` 找不到 schema 库却不中止，`HX_*` 全空、函数照样可调，会把统计与 INDEX 写到项目根——现在非 bash 的 shell 一律拒绝加载（见下方修复轮 F4），常量为空也拒绝加载，写入函数再各自复查；SKILL.md / 写入规范 / `/handoffx` shim 统一给出 bash 加载的一行命令。
- **Z2** 同步运行中改名会被同步回来成混合树——`handoffx-upgrade.sh` 从项目根往上找 `.stfolder` / `.dropbox(.cache)` / iCloud 路径并点名，`--apply` 无 `--sync-paused` 即 exit 2、零写入；改名期间持有与写入共用的项目锁（`hx_take_lock`，约 5 秒拿不到即点名锁目录退出）；清单先列「暂停同步」「各机装 v4」再给 apply 命令，非 git 项目不再叫人 git commit；升级顺序随 skill 发布为 `references/migration-order.md`（与 MIGRATION_GUIDE §5.6 同文），并建议把锁目录加进 `.stignore`。
- **Z3** 成功安装曾删掉备份、没有退路——非空备份保留，末尾打印一行 `install.sh --restore <bak>`，`--purge-backups` 删更早的；改名的旧 skill 副本（SKILL.md 仍是旧名）点名警告、不删；末尾提示已打开的会话；`--dry-run` 改为 `--journal-only` 的别名，自举提示走 stderr，预览的 stdout 只有 op 行；检测到 gemini 配置时说明它不是安装目标。
- **Z4** sweep 只改带 `/` 的旧目录名，同一句里新旧混杂——三个旧名一律按词边界改写，旧命令也认连字符写法；残留扫描新增旧命令名与旧 skill 路径，规则文件（CLAUDE.md / AGENTS.md / .claude / CI）排最前，跳过 `config-backups/`、`*.bak`、`.claude-md-bak-*`；`.claude/settings*.json` 里指向旧 skill 路径的权限条目单列 🔐 块并给前缀规则建议，从不改写设置文件。

v4.1.1 热修第三波（第五份现场报告：Codex、macOS、私有 Git 服务分发）：
- **W1** 凭证扫描原先只认供应商前缀，粘进交接文件的 `Authorization: token <40 位 hex>` 与 `<服务>_TOKEN=<40 位 hex>` 都会 exit 0，「扫描通过」对我们自己的分发方式什么也不说明。现在新增三条按上下文判定的规则；`$VAR` / `${VAR}` / `<占位符>` / `vault://` / xxx 占位与裸 commit SHA 不误报（不设裸 40 位 hex 规则）。`--help` 写明覆盖边界：只识别列出的模式。脱敏器与两个发布脚本的凭证列表原先只在注释里声称与扫描器「逐条对齐」，现在由测试逐条比对。
- **W2** 扁平下载目录（只有 install.sh + .skill）安装成功却在 stderr 打 `VERSION: No such file`：输入重定向在 `2>/dev/null` 生效前就已失败。现在先判可读再读取。`--dry-run` / `--journal-only` 以「preview complete — 未安装」收尾；`--force` 在用法与运行时都写明不改变任何行为（重装总是覆盖）。
- **W3** 已安装的 SKILL.md 曾引用不随包分发的 `MIGRATION_GUIDE_v2.md` §5.6 与 README，Agent 按相对路径去读会 ENOENT。现在改指随包的 `references/migration-order.md`；仓库级文档只出现在标注「（完整发行包）」的行，并由门禁守住包内引用必须可解析。
- **W4** v4.1.0 的完整包有一半成员是 macOS AppleDouble `._*`（52/104，源码包 194 个）：gitx 用系统 tar 重打包时调用者环境里没有 `COPYFILE_DISABLE=1`。现在 `release.sh` / `scrub-tarball.sh` 自己 export 该变量，INSTALL §6.1 的切版命令也带上它，产物门禁见到 `._*` / `__MACOSX/` 即失败（macOS 的 `tar tzf` 会藏起这些成员，改用 `--options '!mac-ext'` 列出）。九处升级指令块新增第 5 条：用户本轮已明确要求升级时不再重复询问。

v4.1.1 修复轮（整支复审 + Codex 复审）：
- **F1** 非 git 的 v3 项目用相对 `--root`（如 `work/proj`）跑 `--apply` 必定 exit 2，还归咎于「项目根不可写」：备份路径被拼了两次。现在解析参数后立刻把根转成绝对路径，进不去即 exit 2。
- **F2** 迁移器拒绝（如 v1 项目已有 `GOTCHAS.md`）时升级脚本也 exit 1，与「已迁移、后置检查未过、不要重试」撞码。现在迁移器拒绝 = **exit 3**（未迁移，按输出处理后重跑）；schema-upgrade 自己的 3（已改名、旧件没删掉）归入 1。九处指令块、`migration-order.md` 与 MIGRATION_GUIDE §5.6 同步。
- **F3** 凭证规则：以 `x` 开头的真 token 被当成 `xxxx` 占位放过；JSON 形态 `"<服务>_TOKEN": "<40 位 hex>"`（键带引号）也漏。现在只有整个值都是 x / X / . / _ / - 才算占位，键允许带引号；四处规则列表仍逐条一致。脱敏器另在替换**之前**先对原始树跑一遍凭证规则：替换会改掉服务名，按服务名判定的那条规则替换后就认不出了。
- **F4** 文档说共享库在 zsh 下「拒绝加载」，实际只查常量就继续；zsh 不把 `exec 200>` 当重定向，Linux 上 `acquire_next_number` 会在没拿到锁的情况下照样给号。现在库开头判断不是 bash 就报 ❌ 并 `return 1`，一个函数都不定义。
- **F5** 升级 `--apply` 只拿 mkdir 锁，Linux 上用 `flock` 的写入看不见它——现在有 `flock` 时同时对 `<logs>/.lock` 加 `flock -n`，任一把被占即 exit 2。不加锁的旧版写入方与别的机器仍靠「先停同步、各处先装 v4」排除（Z2 说的「共用项目锁」只对这两种原语成立）。同步标记的向上查找同时走逻辑路径与真实路径（经符号链接进入的根不再漏掉上级标记）。临时目录建不成时：备份 → exit 2、零迁移；lint 预检与残留扫描 → 说明「未执行」，退出码不受影响（原先经 `set -e` 变成 exit 1）。新增 `--scan-only`：任何布局（含已升级的 v4）只读跑残留扫描，`--quick` 之后的补看用它（dry-run 在新布局上只会说无需升级）。git 项目的提交步骤提醒先删残留清单文件。
- **F6** `install.sh`：`--restore` 与 `--dry-run` / `--journal-only` 同用会真的还原——现在直接 exit 2、零改动。部分失败的 `--restore` 重试会把第一次已移回的原物当「本次新建」删掉——现在每完成一步就记进备份目录的 `.restore-done`，重试跳过；重放前逐行预检，备份内容缺失或 journal 行与给定的备份目录写法对不上即 exit 2、零改动。安装成功但 journal 移不进非空备份时，曾把备份当空目录一起删掉——现在两者都保留并点名路径。
- **F7** 产物门禁的 AppleDouble 检查在归档列不出来（损坏、缺失）时会静默判 ✅——现在报「无法列出归档」并判失败。

---

## v4.1.0 — 2026-11-02
- **引导式升级**：`/handoffx`、`/handoffx-recall`、`/handoffx-tidy`、`/handoffx-init` 遇旧布局时先跑 `scripts/handoffx-upgrade.sh --dry-run` 给用户看清单并询问，确认后 `--apply`。Why：过去命令只停下并让用户自己复制迁移命令；Boss 要求命令本身发起升级。
- `handoffx-upgrade.sh` 是唯一的标准流程：按内容判定 v1 → `migrate-to-v2.sh`、旧四件套 → `tidy-handoff.sh schema-upgrade`，新旧并存 / 无法判定拒绝且不写文件；apply 后跑 validate --readiness + postflight，并列出项目其它文件里仍引用旧名的位置。不交互、不调 git。
- `MIGRATION_GUIDE_v2.md` §5.6 写明多机 / 多 CLI 项目的固定升级顺序（停同步 → 各处重装 v4 skill → dry-run → apply → 处理残留并提交 → 发布链规则 → 恢复同步）。

---

## v4.0.0 — 2026-11-01
- **破坏性改名**：工具叫 `handoffx`，产出文件跟着改名——`HANDOFF.md` → `HANDOFFX.md`、`Handoff_Logs/` → `Handoffx_Logs/`、`Handoff_Decisions/` → `Handoffx_Decisions/`；`GOTCHAS.md` 不变。模板资产同步为 `assets/HANDOFFX.template.md`；命令名与脚本基名不改。
- 升级由用户显式触发，不自动改名：旧四件套跑 `/handoffx-tidy schema-upgrade --dry-run`，确认后 `--apply`（原子、失败回滚、拒绝新旧并存的混合树、支持 `--root DIR`）。
- v1 单文件一步到 v4：`migrate-to-v2.sh` 直接产出新名四件套；避免 v1 用户先迁 v2 再改名两次。成功后保留 `HANDOFF.md.pre-v2-backup` 与 `HANDOFF.archive.md.pre-v2-backup`，打印的 Restore 行可重建出与原 v1 一致的目录。
- 不迁移会怎样：tidy / validate / postflight 遇旧布局 exit 2 并点名该跑的命令；`install.sh` 只警告并继续；`install.sh --template` 拒绝旧布局目标。Why：静默在旧布局上新建新名文件会造成两套并存。
- 源码包改由 `git archive` 经 `scripts/scrub-tarball.sh` + 根锚定 `.gitattributes` 生成，只含 git 跟踪内容；Why：目录打包会把本地私有/临时文件带进发布物。
- P2.2 一次性改名守卫退役，换成常驻的 legacy-names 守卫（旧名不得回流进被跟踪文件）。

---

## v3.0.1 — 2026-10-31
- 公开镜像脱敏修正：P2.2a 改名守卫的盘点脚本带着私有 org 字面量、`.gitignore` 注释提到私有 git 服务，`release-sanitize-public.sh` 对 v3.0.0 源码树判不过（真 publish 之前用 Phase 1–5 预演抓到）；源头改写，不放宽脱敏规则。
- `handoff-xref-lint.sh` 补 `usage` 注释（gitx 审计）。
- 工具行为无变化。

---

## v3.0.0 — 2026-10-31
- 注册标识符与安装路径统一为 `handoffx`：skill 目录 `skills/handoffx/`、SKILL `name: handoffx`、slash 命令 `/handoffx*`、Codex `$handoffx*`、command shims 与 references `handoffx-*.md`、安装目标 `…/skills/handoffx/`。
- `/handoffx-tidy` 吸收 P2.1 的 schema-upgrade 子命令（`schema-upgrade --dry-run|--apply`，显式调用，不自动触发）。
- `install.sh` 改为事务式（journal + 备份 + 任一步失败即按 journal 回滚），并删除旧 `handoff` 注册；产物与 `Release/` 布局自本版起为 `handoffx-<ver>`；publisher/backfill 按版本门限（v3.0.0）读旧布局。

---

## v2.2.2 — 2026-05-14

**Theme: SOP toolchain polish — 7 个实战修订沉淀进 SOP v4。**

不影响 `.skill` 内容（与 v2.2.1 字节一致）；仅 publish toolchain 改进。

### Changed

- `scripts/release-publish-github.sh` / `release-publish-github-backfill.sh`：inline staged-diff scan 排除 `scripts/release-*`（脚本 self-reference 引入的 false positive）。
- `scripts/release-publish-github.sh` Phase 6：`--force-with-lease` → `--force`（fresh worktree 报 stale info 必失败）+ **token-in-URL** 推送（gh CLI 的 GH_TOKEN 仅 gh 命令认，git push 不识别）；trap 还原 URL 防 .git/config 落盘。
- `docs/GITHUB_RELEASE_SOP.md`：v1 → v4 回填 7 个实战修订（v2.2.0 首推触发 4 项 / v2.2.1 发版触发 3 项），每条含 why；附录 C backlog 关掉 2 项 ✅。

### Verification

- 26/26 测试套件 + Deep Audit PASS。
- v2.2.1 已实推 GitHub `tkxlab-ai/HandoffX`（Release v2.2.1 latest，3 资产）。

---

## v2.2.1 — 2026-05-14

**Theme: GitHub publish mirror SOP — `tkxlab-ai/HandoffX` 上线（Decision 0018）+ gitx-release v1.6.0 重发。**

### Added

- `docs/GITHUB_RELEASE_SOP.md` — 8-Phase SOP + 4 场景回滚 + AI 执行清单（接入 GitHub publish 流水）。
- `scripts/release-publish-github.sh` / `release-publish-github-backfill.sh` / `release-sanitize-public.sh` — publish pipeline w/ identity 隔离 + 三层凭证扫描 + private Git host/host/path 脱敏 + dev-only 文件 / `.github/workflows/` / `tests/fixtures/` 删除。
- `SECURITY.md` / `CODE_OF_CONDUCT.md` / `.github/{ISSUE_TEMPLATE/,PULL_REQUEST_TEMPLATE.md}` — 公开仓元文件（contact: `dev@tkxlab.ai`；不接受 PR）。
- `Handoff_Decisions/0018-*-github-publish-mode-b-per-release-source-snapshot.md` — 决策记录。

### Changed

- `tests/test_doc_freshness.sh`：删除 `Mac Project Transfer.md` 的版本一致性断言（文件已删）。
- `tests/test_encode_cc_path.sh`：fixture `<dev-home>/` → `/Users/example/`（电脑转移残留清理）。
- `tests/test_scripts_sync.sh`：加 DEV_ONLY 白名单（3 个 publish 脚本不进 .skill bundle）。
- `.sanitize-ignore`：删除 stale 引用 + 加 v2.2.1+ 公开仓元文件白名单 + `.github-publish-wt/`。
- `.gitignore`：加 `.github-publish-wt/`。

### Removed

- `HANDOFF.md.pre-v2-backup` / `Mac Project Transfer.md` / `NEXT_SESSION_NOTES.md` — 电脑转移残留，私仓也清。

### Verification

- 26/26 测试套件 + Deep Audit 200/0/1 PASS。
- GitHub publish dry-run 8 commit chain 验证 0 leaks 跨 8 patterns + 全 file types。
- 实推 v2.2.0：tkxlab-ai/HandoffX 8 commit + 8 tag + 8 release（latest=v2.2.0）+ 0 CI run。

### Not in v2.2.1

- README 双语化（v2.2.2+ backlog）。
- publish 流程提到 gitx-release skill（待第 2 个 consumer 稳定，v2.3+ backlog）。

---

## v2.2.0 — 2026-05-11

**Adopts the TKX unified install standard from gitx-release v1.5.0.** handoff was the schema reference for the standard's 8-section INSTALL.md (extracted in gitx-release v1.5.0 from handoff v2.1.4); v2.2.0 closes the loop by adopting the matching runtime banner via the vendored `install-output-style.sh` helper.

### Added

- **`scripts/lib/install-output-style.sh`**: vendored byte-identical from `Git_Release_Skill/scripts/lib/`. Same banner / checkpoint / summary visual as gitx-release v1.5.0 / mac-release v0.2.0. Graceful degradation: when bootstrap-mode extracts an older (pre-v2.2.0) `.skill` bundle, install.sh falls back to legacy echo stubs so the install completes — next install upgrades to the unified banner.

### Changed

- **`install.sh`** surgical refactor: preserves all v2.1.5 multi-CLI logic (`--claude` / `--opencode` / `--codex` / `--project` / `--template` / `--uninstall`) and the bootstrap-from-.skill path; wraps output with `install_banner_top` + per-phase `install_checkpoint` markers + `install_banner_bottom` + `install_cli_table` + `install_next_block`. Same visual structure as the other 4 TKX skills.
- **`INSTALL.md`** rewritten from ZH to EN, preserving the 8-section schema (handoff was the original of this schema).

### Verification

- `bash tests/run_all.sh` → all suites green.
- `bash install.sh --dry-run` renders unified banner with `(dry-run)` suffix on banner_bottom.
- `bash install.sh --claude` renders top banner + per-phase checkpoints + bottom banner + CLI table identical in structure to gitx-release v1.5.0.
- Visual parity confirmed against gitx-release v1.5.0 and mac-release v0.2.0 banners.
- `.skill` bootstrap mode tested with older v2.1.5 bundle → graceful fallback to legacy echo style; new install succeeds with full unified banner.

---

## v2.1.5 — 2026-05-11

**Theme: 11 轮 superpowers code-review 循环 auditing — 5 Critical + 16 Important + 2 structural drift guards 沉淀。**

### Why

v2.1.4 hot-fix 后 Boss 要求"调 superpowers 的 code reviewer 对项目进行整体循环 auditing。需要连续三轮 auditing 的 review 没有出现任何 bug 才可以停止"。每轮派独立 subagent context（不见我作者侧思路），找 bug 修，重审，直到 3 连续 0-bug。最终 11 轮收口。

### 11 轮 audit 摘要

| Round | Subagent | 发现 | Counter |
|-------|----------|------|---------|
| 1 | `af7ada24` | 3 Critical + 5 Important (`INSTALL/HANDOFF/README/CONTRIBUTING` `commands/` 旧路径 drift；v2.1.4 `Edit replace_all` 实际未替换；K4 test 在 fresh-clone 漏；Decision 0017 落地未回填 Outcome；CHANGELOG 三 copy 漂移；install.sh both-exist 边角；HANDOFF.md ASCII tree) | 0 |
| 2 | `a4a8b2dc` | 1 Critical + 3 Important (`test_doc_freshness.sh:97` **silent-pass on dead path**；TEST-SCENARIOS 7 个 suite 漏 + count drift；Mac Project Transfer 单数 OpenCode) | 0 |
| 3 | `aa618201` | 1 Important + **+Test 15 structural drift guard** (跨 5 doc `<N> 套件` 一致性) | 0 |
| 4 | `af34841e` | 2 Important (`doc-freshness 14/0` per-suite enum + `v2.1.5` 错引版本号 — sed copy-paste 错位) | 0 |
| 5 | `a21d5664` | 1 Important (Round 1 sed `commands/→command-shims/` over-applied，HANDOFF.md:77 自指 tautological `command-shims/→command-shims/`) | 0 |
| 6 | `a48cba4e` | **0-bug** ✅ | **1** |
| 7 | `a098ad91` | 1 Critical + 3 Important (Round 3 Test 15 scope 漏 README.md；3 处 `<N>/<N> ✅` stale；`+Test 16` X/Y 平台 guard) | 0 |
| 8 | `ad37f24a` | 1 Important (per-suite enum 15→16 recurrence — 同 Round 4 一类) | 0 |
| 9 | `af5c37b7` | **0-bug** ✅ | 1 |
| 10 | `aae2fde0` | **0-bug** ✅ | 2 |
| 11 | `a37a1651` | **0-bug** ✅ | **3 → STOP** |

### Key changes（全部 docs + 2 structural test，0 production code）

- **Round 1-2-3-4-5-7-8 docs drift fixes**：累计 ~30 处 stale path / count / version / arrow / per-suite enum 全部 forward-fix 到 current state
- **+Test 15** (`tests/test_doc_freshness.sh` Round 3)：跨 6 canonical doc 扫 `<N> 套件` claim，与 `ls tests/test_*.sh | wc -l` 一致；`^[1-9][0-9]*` 正则排除 `0 套件` delta 描述。Round 7 把 README.md 加进 scope（Round 1 漏盲点）
- **+Test 16** (`tests/test_doc_freshness.sh` Round 7)：扫 `<N>/<N> ✅` 平台兼容声称，X==Y 时必须等于实际 suite count；HANDOFF + Mac Project Transfer 覆盖
- **`Handoff_Decisions/0017-...md` Outcome 段** (Round 1 I2)：plan-vs-actual drift 完整回填表 + 3 条 Outcome 教训 + 落地段加 ⚠️ 反向 cross-ref
- **`install.sh:156-161` bootstrap-rename both-exist cleanup** (Round 1 I4)：v2.1.3 `commands/→command-shims/` rename 的 backward-compat shim 加 silent-corruption 边角处理
- **`tests/test_doc_freshness_k4_chicken_egg.sh:17,24,28` fresh-clone CREATED_LINK flag** (Round 1 I1)：trap restore 处理 `Release/latest` 不存在的边角，防 stale-v0.0.1 poison

### 关键沉淀（reviewer 跨轮观察）

1. **"每个 fix layer 揭露下一层 drift"** (Round 4-5 reviewer 提出，每轮验证)：Round 1 content drift → Round 2 dead-path drift → Round 3 aggregate count drift → Round 4 per-suite enum drift → Round 5 sed-collateral drift → Round 7 test-scope 漏 README → Round 8 per-suite enum recurrence。**Structural test > 反复修同一类**
2. **同 context authoring/review 看不见盲点**：v2.1.4 hot-fix 我自报"INSTALL.md / README.md / CONTRIBUTING.md grep `skills/handoff/commands/` → 0 命中"，实际 INSTALL.md 还有 6 处（Edit replace_all 报 success 但 0 替换）。Round 1 reviewer 5 分钟用 grep 就抓到——这是 CLAUDE.md §4 authoring/review 必须分离的第二次实证
3. **Recursive drift 需要 structural fix**：Test 15+16 是模式 fix，比"再批量修一遍" 长期 ROI 高出一个数量级。**v2.2.0 backlog** 新增 3 项：
   - per-suite enum auto-guard（Round 4+8 同一 bug 类重复出现，证明需要 mechanical 守护）
   - rename-arrow guard（Round 5 sed-collateral 类）
   - Release/CHANGELOG.md ↔ root CHANGELOG.md sync gate（Round 1 + Round 10 都触及）

### Backward compatibility

100% 兼容：纯 docs + structural tests，0 行 production code 改动，0 套件断言移除（+2 added: Test 15 + 16）。macOS bash 3.2 26/26 ✅ + Ubuntu 22.04 mawk 26/26 ✅ 双绿基线保持。

### Audit trail

由 **`superpowers:requesting-code-review`** skill 11 次独立 subagent context（每轮 fresh `general-purpose` Task tool，独立 ~150-300K tokens）触发；review 完整 findings 表（subagent IDs / Strengths / Critical / Important / Minor / Recommendations）记录于 Dev Log 0045。

### Not in v2.1.5（保持推延 v2.2.0）

- per-suite enum auto-guard（Round 4 + Round 8 同一类 bug 重复发生证据）
- rename-arrow guard（Round 5 sed collateral 类）
- Release/CHANGELOG.md ↔ root sync gate
- Decision Outcome 模板必填字段（Round 1 Recommendation）
- release.sh upstream-recalibration check
- .skill artifact content sanity test
- race-free migration / pointer regen via flock（Decision 0013 继续推延）

---

## v2.1.4 — 2026-05-11

**Theme: v2.1.3 docs drift hot-fix — superpowers code-reviewer subagent 独立 review 触发的 1 Critical + 4 Important plan-vs-actual 一致性修复。**

### Why

按 CLAUDE.md §4「authoring/review 必须分离」，v2.1.3 release 后调 `superpowers:requesting-code-review` subagent 跑独立 review（独立 context、未见我作者侧思路）。reviewer 报 `With fixes` verdict，发现：

- **Critical**：INSTALL.md / README.md / CONTRIBUTING.md 共 ~10 处仍引用 `skills/handoff/commands/`（v2.1.3 已改名 `command-shims/`），用户手动 `unzip + cp` v2.1.3 .skill 包会撞 `No such file or directory`
- **Important**：v2.1.3 两次 release-gate 反转（B2 `agents/` 移动被 audit 拒 + C `when_to_use` 字段被 validator 拒）的"plan-vs-actual drift"在 `HANDOFF.md:36 项目阶段` / `Decision 0017 落地` / `CHANGELOG.md v2.1.3 §Key changes` 三处仍按原始计划写，没有 honest 回填 Outcome——破坏 handoff 系统"Decision 是 why 真相源"的契约

### Key changes（全部 docs-only，零 code 改动）

- **`INSTALL.md` + `README.md`**: 4 处 `skills/handoff/commands/` → `skills/handoff/command-shims/` 手动 install 路径修正；`README.md` 引用版本号 `v2.1.3` → `v2.1.4`
- **`CONTRIBUTING.md:76`**: contributor checklist 命令定义路径同步
- **`HANDOFF.md`**: `项目阶段` 行 v2.1.3 描述去掉错误的 `frontmatter when_to_use 扩展` 字样，改为 `SKILL.md description 双语扩展`；版本 `当前版本` 升 v2.1.4
- **`CHANGELOG.md v2.1.3 §Why`**: 原 "3 项 Skill spec 偏离" 段重写为"初版怀疑 3 项里 2 项 release-gate 反转"，每项标 ✅/❌ outcome
- **`CHANGELOG.md v2.1.3 §目录改名`**: B2 `agents/codex-commands.txt → assets/` 加 ❌ **撤回** 标记 + 引用 release-audit.sh 路径
- **`Handoff_Decisions/0017-...md`**: 加 `Outcome（v2.1.4 hot-fix 时回填）` 表格段落，逐项 ✅/❌/🔶 标记 plan-vs-actual + 3 条 Outcome 教训（grep 内部依赖 / validator 验 / Decision Outcome 模板）
- **`tests/test_doc_freshness_k4_chicken_egg.sh:25`**: trap SIGKILL 边界注释（acceptable as-is，仅记录限制）

### Why hot-fix not feature

review 一次发现 5 处 docs drift 都源于：**3 个 patch 同 context 自审 + plan 改动 + release-gate 反转**这个组合 → "Decision/Doc 段写的是计划，实际交付有 drift"。**这条 v2.1.3 release process 缺陷**已沉淀进 Decision 0017 Outcome 段 + Gotcha #16 教训"Decision 文档必须有 Outcome 回填"。v2.2.0 的 backlog 应增"Decision template 加 Outcome 必填字段"。

### Backward compatibility

100% 兼容：纯 docs 修订，0 行 code 改动，0 套件断言变化，0 行 install.sh 改动。macOS 26/26 ✅ 保持。

### Audit trail

由 **`superpowers:requesting-code-review`** subagent (`general-purpose` Task tool) 独立 review 触发；review 完整 5-section findings（Strengths / Critical / Important / Minor / Recommendations）记录于 Dev Log 0044。

---

## v2.1.3 — 2026-05-11

**Theme: Skill spec compliance polish + OpenCode dir convention drift fix.**

### Why

实战观察期连发两个 patch（v2.1.1 K4 + v2.1.2 Linux）后，Boss 让对照官方 Skill 文档检查 handoff 架构合规性。fetch `code.claude.com/docs/en/skills` + `github.com/anthropics/skills` + `opencode.ai/docs/commands` 后发现两条独立痛点：

1. **OpenCode dir convention drift**（functional）：Gotcha #9（2026-05-06，v1.2.6 era）记录的"OpenCode 用单数 `command/`"在 v1.14.41 已过时——官方文档只提复数 `commands/`。OpenCode v1.14+ 双路径都读但**不去重**，install.sh 沿用过时 Gotcha 结论 = 用户报"commands/ 目录为空"。
2. **初版怀疑的 Skill spec 偏离累积**（cosmetic，**3 项原始怀疑里 2 项 release-gate 反转**）：
   - `skills/handoff/commands/` 命名误导（spec 明文"commands/ 在 skill 内不是 Claude Code 读取路径"，install.sh 必须剥离，Gotcha #5）→ ✅ **实际改名**为 `command-shims/`
   - `agents/codex-commands.txt` 怀疑误用（Claude Code agent 路径不在 skill 内）→ ❌ **release-gate 反转**：gitx-release 项目内部硬要求此路径作 Codex \$ selector manifest（Gotcha #16 case #4）
   - SKILL.md frontmatter 仅设 description，docs 列 `when_to_use` 等 ~12 字段为合法 → ❌ **release-gate 反转**：skill-creator validator 只认 6 字段子集（Gotcha #16 case #3）

两条根因同：**项目对照官方现行规范缺乏周期性校准**。Gotcha #16 沉淀这条规律。

### Key changes

- **install.sh + dual-source**：
  - OpenCode `target_commands`: `command/` → `commands/`（全局 line 481 + 项目级 line 424）跟随官方文档
  - 双路径残留清理：install-time 清掉**单数 `command/`** AND **复数 `commands/`**（防 5+5=10 palette 重复，OpenCode v1.14+ 不去重）
  - `SKILL_SRC/commands/` → `SKILL_SRC/command-shims/`（5 处引用）
  - Bootstrap-time `commands → command-shims` rename（line 141-148）：让 v2.1.2 及更早的 .skill 包仍可被 v2.1.3 install.sh 自举
- **目录改名（实际交付）**:
  - ✅ `git mv skills/handoff/commands skills/handoff/command-shims`（命名澄清——shim 源镜像而非 Claude Code 读取路径）
  - ❌ **撤回**：`agents/codex-commands.txt → assets/codex-commands.txt` 在 release-gate 时被 `gitx-release release-audit.sh:561,614` 拒（要求此路径作 Codex \$ selector manifest），revert 保留原位。详见下方 Gotcha #16 case study #4
- **`skills/handoff/SKILL.md` frontmatter**:
  - `description` 适度扩展（≤160 chars 项目 budget；≤1024 chars skill-creator validator cap）+ 中英双语关键词；trigger 信息压进 description，**未加 `when_to_use`**——理由见下方"跨工具分发约束"
- **关键发现 — Claude Code docs vs skill-creator validator 互相矛盾**:
  - `code.claude.com/docs/en/skills` 列 `when_to_use`/`argument-hint`/`disable-model-invocation`/`paths` 等 ~12 字段为合法 frontmatter
  - `gitx-release` 调的 Anthropic 官方 `skill-creator` validator（`~/.claude/plugins/cache/claude-plugins-official/skill-creator/.../scripts/package_skill.py`）只认 6 字段：`name / description / license / allowed-tools / metadata / compatibility`
  - **结论**：docs 描述 Claude Code 运行时（loader）支持的最大集合；skill-creator 实现分发标准（很可能 `agentskills.io` 开放标准）的最小集合。**跨工具分发的 skill 必须按 6 字段子集约束**（详见 Gotcha #16 case study #3）
- **测试同步**:
  - `tests/test_install.sh` C3 OpenCode shim 断言改 `commands/`（复数）；反向 residue 检查改单数；C4 SKILL_SRC 改 `command-shims/`；C10 .skill bootstrap 因 install.sh 已加 commands→command-shims 自动 rename 而通过
  - `tests/test_bundle_sync.sh` BUNDLE_CMDS 改 `command-shims/`
  - `release.sh` dry-run-audit 路径引用同步
- **知识资产**:
  - `GOTCHAS.md` Gotcha #9 加 **OBSOLETE since v2.1.3** 标记 + 引用 #16
  - +Gotcha #16（对照官方现行规范定期校准 + 跨 CLI 双路径迁移模板 + skill spec compliance 模板 + 5 个 release-cycle 发现的"上游 drift" 历史）
  - +Decision 0017（拒 B 仅文档 / C 不动，选 D 全套 polish 推理）
- `HANDOFF.md` Milestones / Current State / pointer counters 同步

### Backward compatibility

100% 兼容：
- 旧 .skill 包（v2.1.2-）bootstrap 自动 commands → command-shims rename，安装行为不变
- 旧版 OpenCode 安装残留双路径清理（install.sh + uninstall）
- macOS bash 3.2 26/26 ✅ + Ubuntu 22.04 mawk 26/26 ✅ 双绿基线保持

### Not in v2.1.3（保持推延 v2.2.0）

- race-free migration / pointer regen via flock — 维持 Decision 0013 推延

---

## v2.1.2 — 2026-05-11

**Theme: Linux compatibility — mawk regex POSIX 化 + chmod-on-root skip；Ubuntu 22.04 容器实测 26/26 ✅。**

### Why

HANDOFF.md 一直声明"Linux 兼容（靠 fallback 代码 + 理论推断）"。实战观察期一旦真在 Ubuntu 22.04 容器跑 `tests/run_all.sh`，**38 个断言挂**（5 个 suite：archive-devlog / handoff-lint / migrate-to-v2 / tidy-handoff / validate-handoff）。理论推断错了。

定位单一根因：**Ubuntu 默认 awk 是 mawk，不支持 regex interval `{N}` quantifier**（macOS BSD awk 支持）。脚本里 14 处 `/^### [0-9]{4}-[0-9]{2}-[0-9]{2}/` 在 mawk 下不匹配 → 计数 / 检测 / 迁移全失效。另有 1 处测试设计问题：`test_migrate_to_v2.sh` B7-a 用 `chmod 555` 模拟"目录不可写"，但 Linux 容器默认 root，CAP_DAC_OVERRIDE 绕开 chmod，root 仍能写。

### Key changes

- **`scripts/archive-devlog.sh` + 双副本**：6 处 awk 内部 regex `{4}-{2}-{2}` / `{4}-` POSIX 化（`[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]` / `[0-9][0-9][0-9][0-9]-`）
- **`scripts/handoff-lint.sh` + 双副本**：3 处 awk regex `{4}-{2}-{2}` / `{2}:{2}` POSIX 化
- **`scripts/migrate-to-v2.sh` + 双副本**：2 处 awk regex `{4}-{2}-{2}` POSIX 化
- **`scripts/tidy-handoff.sh` + 双副本**：3 处 awk regex `{4}-{2}-{2}` / `{2}:{2}` POSIX 化
- **`tests/test_migrate_to_v2.sh`**：B7-a 加 `[ "$EUID" -eq 0 ]` 检测，root 时 SKIPPED 并标注理由（B7-b 已用路径冲突机制覆盖 rollback contract，对 root 免疫——所以 B7-a skip 不损失测试覆盖）
- **`GOTCHAS.md`**：+Gotcha #15（mawk regex interval 限制 + Linux deps 清单）
- **`Handoff_Decisions/0016-...md`**：拒 A（仅文档化）/ B（部分修）/ 选 C（全修发版）推理
- **`HANDOFF.md`** 目标平台 / 构建状态 / Milestones / Pointer counters 全更新

### Linux runtime deps（容器/原生都要装）

| 包 | 用于 | 缺则报 |
|---|---|---|
| `shellcheck` | tests/test_shellcheck.sh | suite 报 "shellcheck 未安装" |
| `ruby` | test_install.sh C4 YAML 验证 | exit 127 / "ruby: not found" |
| `unzip` | test_install.sh C10 `.skill` bootstrap | C10 安装失败 |
| `rsync` | release.sh staging | release dry-run audit exit 127 |
| `locales` + `LANG=C.UTF-8` | UTF-8 处理（中文字段名 / token budget） | wc -m 错计 / 字段检测漏 |

macOS 默认全装/兼容，无需操作。

### Backward compatibility

100% 兼容：所有 awk regex 改写为 POSIX `[0-9][0-9][0-9][0-9]` 形式，在 BSD awk / gawk / mawk 三家都一致匹配。macOS 行为字节不变（已跑 run_all 26/26 ✅）。

### Not in v2.1.2（保持推延 v2.2.0）

- race-free migration / pointer regen via flock — 维持 Decision 0013 推延

---

## v2.1.1 — 2026-05-11

**Theme: K4 chicken-egg root-cause fix — `test_doc_freshness` no longer pins doc references to `Release/latest`.**

### Why

v2.1.0 release（Dev Log 0039）和过往 v2.0.0 release（Dev Log 0031）都撞过同一个鸡蛋问题：`tests/test_doc_freshness.sh` 把"README + HANDOFF 引用的版本"与 `readlink Release/latest` 比对。但 release pipeline 的时间线是：(1) bump root VERSION + docs → v-next；(2) run_all 包含 doc-freshness 检查；(3) release.sh 平摊文档进 tarball；(4) 最后才原子翻转 `Release/latest`。第 2 步 doc-freshness 必然把 v-next vs v-prev 的差异判 stale，强迫 K4 workaround：暂时 revert root docs 回 v-prev → 跑 release → 升回 v-next → re-commit。结果 release tarball 内部锁死 v-prev 的 doc snapshot，gitx-release audit §3_sync 立刻发现 root README ≠ flattened README。这是设计层鸡蛋问题，不是 release 操作错。

### Key changes

- **`tests/test_doc_freshness.sh`**：版本真相源从 `readlink Release/latest` 切换到 root `VERSION` 文件（语义：README/HANDOFF 描述自己所在版本的发版状态，不是描述当前 deployed 状态）。`get_latest_release_version()` → `get_project_version()`；`$LATEST_VERSION` → `$PROJECT_VERSION`；标签更新为"README.md Release/latest 引用与 root VERSION 一致"
- **`tests/test_doc_freshness_k4_chicken_egg.sh`（新增）**：TDD RED→GREEN guard——临时把 `Release/latest` repoint 到 `handoff-v0.0.1-stale`，断言 `test_doc_freshness.sh` 仍全 14/0 绿。RED 阶段未修前真 fail（README + HANDOFF 各 1 fail），GREEN 阶段修后 1/0 绿。trap 保证恢复原 symlink。这条 guard 让 K4 不会回归——任何把版本源切回 `Release/latest` 的改动直接 fail
- **`GOTCHAS.md`**：+Gotcha #14（K4 chicken-egg 完整诊断 + 修法 + 教训"任何 pre-release gate 的真相源必须是项目当前状态，不是 release pipeline 末端的产物状态"）
- **`Handoff_Decisions/0015-2026-05-11-v2-1-1-k4-doc-freshness-source-from-version-not-release-latest.md`**：完整决策推理——选 B（改测试真相源）的理由 + 拒绝 A（移除版本断言）和 C（procedural workflow）的理由
- **`HANDOFF.md`** Pointer stats：Gotcha 13 → 14；Decision 14 → 15

### Backward compatibility

100% 兼容：稳态下（VERSION == Release/latest symlink target）行为不变；只在 release pipeline window 期改善（doc 引用 v-next + Release/latest 仍 v-prev 不再 fail）。

### Not in v2.1.1（保持推延 v2.2.0）

- race-free migration via flock — 维持 v2.1.0 推延决策（Decision 0013）
- race-free pointer regen via flock — 同上

---

## v2.1.0 — 2026-05-11

**Theme: UX polish — let users write Dev Logs more naturally + ship a single-command postflight.**

### Why

v2.0.0 强制 Dev Log body 字段用中文 `**触发**`/`**改动**`/`**验证**`/`**关联**`。手写时易 typo（`**Tigger**:` 等），英文母语用户也不顺手。lint 直接 fail，体感僵硬。

K5 真机验证也暴露了"Chinese-only enforcement"和实际多语场景的张力——本质上 4 个字段名是语义标识，没必要绑定单一语言。

### Key changes

- **`scripts/handoff-lint.sh` + 双副本**：Dev Log body 字段接受同义词字典——`触发≡Trigger` / `改动≡Changes` / `验证≡Verification` / `关联≡Related`。错误消息双语提示（"missing body field: **触发** (or **Trigger**)"），自我文档化
- **`scripts/tidy-handoff.sh` + 双副本**：tidy 的 awk 缺字段检测同步同义词字典，与 lint 在锁步状态——避免"lint 通过但 tidy 报缺字段"的矛盾 UX
- **`skills/handoff/references/handoff-write.md`**：新增字段别名说明段落（让 AI agents 知道两种写法都合法）
- **`skills/handoff/references/handoff-tidy.md`**：补 stub 时维持原条目语言风格（避免 split-personality）
- **`tests/test_handoff_lint.sh`**：+ 3 RED→GREEN 测试（C-v2-en-aliases-ok / C-v2-mixed-aliases-ok / C-v2-typo-rejected）；总计 43/0
- **`scripts/tidy-handoff.sh` + 双副本**：新增 `--apply` CLI flag（GNU 风格，任意位置）作为非交互 migrate 的 first-class 触发点；旧 `HANDOFF_TIDY_AUTO_MIGRATE=1` env var 保留 100% 向后兼容；warning 消息和 `--help` 同步更新——CLI 自我文档化
- **`tests/test_tidy_handoff.sh`**：+ Case 17a-e（flag/file 位置、ENV+flag 共存、help/warning 自文档化）；总计 53/0
- **`MIGRATION_GUIDE_v2.md` / `skills/handoff/references/handoff-tidy.md` / `Mac Project Transfer.md`**：四份用户文档同步说明 `--apply` 为推荐路径；关闭原"`HANDOFF_TIDY_AUTO_MIGRATE` 没出现在用户文档"的 backlog 项
- **`scripts/handoff-postflight.sh` + 双副本（新增脚本）**：一行聚合 5 个后置检查（scan / validate / lint / rotation / archive），统一 PASS/FAIL 汇总 + GNU 风格 `--quiet` flag + `--help` 自我文档化。**交付实为 5-check 超集**（原 backlog 写 4 连；新增的 handoff-lint 是 v2 新检查，聚合时一并纳入）。命名采用 `handoff-` 前缀符合项目 hyphenated 惯例
- **`tests/test_handoff_postflight.sh`**：+ 8 test groups / 20 assertions（exists+x / -h 含 5 检查名 / missing-file 退出 2 / 全过 / `--quiet` 仅出汇总 / 位置自由 / unknown flag 退出 2 / 失败 case 退出 1 + 报名）；TRUE TDD（19 RED → 20 GREEN）
- **5 处用户文档同步**：`SKILL.md` §写入 §整理 / `handoff-write.md` 后置 5 连节 / `handoff-tidy.md` 步骤 3 / `Mac Project Transfer.md` §7.5 — 都改为 `handoff-postflight.sh` 推荐 + 5 脚本 fallback 调试入口
- **`.sanitize-ignore` 加 v2 layout 豁免**：v2 多文件布局的 6 类文件（`Handoff_Logs/*`、`Handoff_Decisions/*`、`GOTCHAS.md`、`HANDOFF.md.pre-v2-backup`、`NEXT_SESSION_NOTES.md`、`Mac Project Transfer.md`）有意嵌入 dev-time 绝对路径作为历史/迁移叙事，加入项目级 `.sanitize-ignore` 白名单，干掉 K4 release 时手动 mv 文件的 workaround
- **关键设计反转**：原 backlog 写"给上游 gitx-release skill 提 patch"，调研发现 gitx-release 已经有 `.sanitize-ignore` 项目级 escape hatch——**不动全局工具，加 6 行项目本地配置**（Decision 0014）。0 跨项目副作用 + 0 上游耦合
- **`Mac Project Transfer.md` §10 收口**：加 SSH 端口 <private-port> 故障排查行（`nc -z host 22` false-negative；reachability 用 `ssh -T` 或 `nc -z host <private-port>`），§11 backlog item 关闭

### Backward compatibility

100% 兼容：所有现有 Dev Log 条目继续 lint 通过（`grep -qF "**触发**"` 仍匹配中文条目）。同义词是纯加性扩展，没有移除任何已接受的写法。

### Not in v2.1.0（明确推延 v2.2.0）

- race-free migration via flock（Codex Round 3 #8）—— race 极不可能触发，当前 `assert_dest_clear` 已把 TOCTOU 缩到 rename(2) syscall
- race-free pointer regen via flock（Codex Round 4 #12）—— mtime check 已把 silent-loss 变成 deterministic refuse
- 理由：v2.1.0 主题是用户感知顺手度；race 修复用户感知 = 0，放进 v2.2.0 robustness release

---

## v2.0.0 — 2026-05-08

**Breaking change: 多文件架构（HANDOFF.md + GOTCHAS.md + Handoff_Logs/ + Handoff_Decisions/）**

### Why

v1 单文件 HANDOFF.md 在大型项目实测涨到 121K+，吃掉 47% LLM 上下文窗口（256K 模型下）。Dev Log 占主文件 64% 体积且持续增长。recall 默认全文件读 → 几百条 Dev Log 噪音淹没最近活动 + 单次烧 30K tokens。

v2 把内容按"设计 vs 知识库 vs 事件流 vs 决策"四个语义类切到四个文件 / 目录：

| 内容 | v1 | v2 | 大小 |
|---|---|---|---:|
| 设计 + 状态（Project Overview / Current State / 11 章节） | 主文件 | 主文件 | ~28K |
| Known Gotchas（知识库） | 主文件章节 | `GOTCHAS.md` 单文件 sibling | ~16K |
| Dev Log（事件流） | 主文件 inline | `Handoff_Logs/<NNNN>-<timestamp>-<slug>.md` per-file | ~2-3K each |
| Decision Log（权衡） | 主文件 inline | `Handoff_Decisions/<NNNN>-<date>-<slug>.md` per-file | ~1-2K each |

主文件压缩 **78%**；recall 默认 ~7 文件 / 5-7K tokens（v1 全读约 30K）。

### Key changes

- 🆕 `scripts/lib/handoff-v2.sh` — 共享 helpers：`slugify` / `acquire_next_number`（flock + mkdir spin-lock 双兜底） / `verify_v2_layout` / `regenerate_pointers` / `HANDOFF_V2_MARKER` 常量
- 🆕 `scripts/migrate-to-v2.sh` — 原子迁移工具：`--dry-run` 预览，`--apply` 执行；`.partial` 暂存 + 单个 atomic mv 串接 + EXIT trap 自动回滚（任何失败都还原到验证过的备份）
- 🆕 `assets/GOTCHAS.template.md` — 知识库骨架
- 🆕 `MIGRATION_GUIDE_v2.md`（顶层用户指南）
- 🆕 `tests/test_handoff_v2_schema.sh`（19 cases：slugify / acquire_next_number / verify_v2_layout / regenerate_pointers）
- 🆕 `tests/test_migrate_to_v2.sh`（58 cases：dry-run / per-file write / 主文件原子重写 / rollback 三种触发场景）
- 🆕 `tests/test_handoff_recall_v2.sh`（9 cases：四源读取 contract + frontmatter 验证）
- 🆕 `tests/fixtures/handoff-v1-sample.md`（v1 fixture）
- 🔄 `scripts/tidy-handoff.sh` — 检测到 v1 layout 自动触发 migrate（TTY 提示 / `HANDOFF_TIDY_AUTO_MIGRATE=1` 非交互 / 默认非交互不静默迁移）；新增 `detect_dup_numbers` 函数自动 renumber Syncthing race 留下的同号文件
- 🔄 `scripts/scan-credentials.sh` — directory mode：扫 HANDOFF.md + GOTCHAS.md + Handoff_Logs/* + Handoff_Decisions/*
- 🔄 `scripts/rotation-reminder.sh` — directory mode（resolve `<dir>/HANDOFF.md`）
- 🔄 `scripts/validate-handoff.sh` — directory mode + v2 marker integrity check（pointer stat 行存在性，软警告不阻断）
- 🔄 `scripts/archive-devlog.sh` — v2 directory mode 改为按年归档：`Handoff_Logs/<NNNN>-<YYYY>-*` 当 YYYY < 当前年-1 时移到 `Handoff_Logs.archive/<YYYY>/`；v1 单文件模式（>50 阈值）保留向后兼容
- 🔄 `install.sh` — 当 PWD 有 v1 HANDOFF.md 时打印 warning 引导用户跑 `/handoff-tidy`（非阻断；`HANDOFF_INSTALL_SKIP_V2_GATE=1` 静默）
- 🔄 `assets/HANDOFF.template.md` — 顶部加 `<!-- HANDOFF v2 schema -->` marker；Known Gotchas / Decision Log / Development Log 三段改为 pointer 块（`共 0 条；最新：(none)`）
- 📝 `references/handoff-write.md` 全面重写：per-file 写入 + frontmatter + regenerate_pointers 自动 stat
- 📝 `references/handoff-recall.md` 全面重写：HANDOFF.md + GOTCHAS.md + Handoff_Logs/ 最近 N 文件四源读取
- 📝 `references/handoff-init.md` 全面重写：四件套创建（HANDOFF + GOTCHAS + 两个空目录）

### Backward compatibility

- 旧脚本调用方式（`scan-credentials.sh HANDOFF.md`）仍工作——四个安全脚本自动 detect file vs directory
- v1 HANDOFF.md 在新 install 下仍能被读，只是新写入操作（`/handoff`）会拒绝写入并提示先跑 `/handoff-tidy` 迁移
- frontmatter `schema: 2` 字段为未来 v3 留扩展点

### 升级

```bash
cd <plugin-checkout> && bash install.sh   # 升级 skill 本体到 v2.0.0
cd <project> && /handoff-tidy             # 触发自动迁移
```

详见 `MIGRATION_GUIDE_v2.md`。

Artifacts: `Release/handoff-v2.0.0/`（待 K4 gitx-release 生成）

---

## v1.2.10 — 2026-05-06

**install.sh Codex install bug — `cleanup_codex_legacy_mirrors` set -e abort fix**

跨机安装 v1.2.9 时发现 install.sh 在本机 fresh Codex 配置上 abort 在 Codex 段。诊断结论：`cleanup_codex_legacy_mirrors` 函数末尾用 `[ "$removed" -gt 0 ] && echo "..."` 作通知输出条件，当 `removed=0`（无 legacy mirror 要清）时整个 `[ -gt ]` 测试返回 1，函数以非零退出码返回，`set -e` 在调用方触发整脚本 abort。这正是 HANDOFF.md Gotcha #6（"`cmd; ec=$?` + set -e" 陷阱）的孪生模式。

**触发条件**：用户装过 Codex CLI（`~/.codex/skills/` 已被其他 skill 创建）但**没装过旧版 handoff**（无 `handoff*` 子目录）→ removed=0 → set -e abort。任何 fresh Codex 用户首次装 handoff 都会踩。Pre-existing bug，从初始版本就在，本会话之前没真机跑过 `--codex` 才漏掉。

修复：

- 🔴 `install.sh`：`cleanup_codex_legacy_mirrors` 末尾改 `if [ ... ]; then; fi` 形式 + 显式 `return 0`
- ✅ `tests/test_install.sh` Case 4b：mock `~/.codex/skills/` 存在但无 legacy mirror 场景，断言 install 仍能 exit 0 完成；TDD 先红后绿（3 断言）
- 📝 `HANDOFF.md` Gotcha #13：cleanup 函数末尾"条件输出"是 set -e 隐式陷阱（与 Gotcha #6 同根，函数级触发面）

Artifacts: `Release/handoff-v1.2.10/`

---

## v1.2.9 — 2026-05-06

**Codex adversarial review round 3 — 项目树预 flight 闸门修补**

v1.2.8 跑第三轮 codex adversarial review，verdict needs-attention。**新发现 1 条 high**——架构层面：v1.2.7 引入的 `tests/test_release_artifact_content.sh` 的 "VERSION ≠ Release/latest 时 skip" 机制让该测试**永远在 release pipeline 的 preflight 阶段被跳过**——

```
preflight 时: VERSION=v1.2.X (新), Release/latest=v1.2.X-1 (旧)  → skip
release 完成: Release/latest 更新到 v1.2.X
下次跑测试: 此时已发版，事后兜底
```

结果是本会话三次发版（v1.2.6/v1.2.7/v1.2.8），artifact-content 测试**从未真正在 release pipeline 里检过 about-to-be-released 的 tarball**——靠运气没事，不是靠闸门。

修复：

- ✅ 新增 `tests/test_project_tree_forbidden.sh`：preflight 阶段扫**项目根**是否含 `Handoff_OldBackup_*` / `Handoff_planning_*` / `docs/superpowers/` 等"该被移出去的"路径。无 skip 逻辑，任何时候跑都有意义；TDD 双向验证（clean 绿 / 临时 symlink 红）
- 📝 设计哲学：source 闸门（项目树脏不让 release）+ post-build 兜底（artifact-content）双层；前者抵 99%，后者抓打包过程异常引入的边缘情况
- 📝 `HANDOFF.md` Gotcha #12：preflight 闸门必须基于"对当前可观测状态可断言"的事实，而不是"等 release 完成后回头看"——否则 skip 逻辑会把闸门倒空
- 修了一个 test 实现 bug：bash 字面路径展开不查存在性（无 glob 字符时即使路径不存在也返回字符串），加 `[ -e ]` 二次过滤

Artifacts: `Release/handoff-v1.2.9/`

---

## v1.2.8 — 2026-05-06

**Codex adversarial review round 2 — Codex 项目路径 + 内部规划文档泄漏**

v1.2.7 跑第二轮 codex adversarial review，确认前两条 high 已修，但**新发现 2 条 high**：

1. **Codex 项目路径假设错**：v1.2.7 shim wording 用 `<project>/.<cli>/skills/handoff/` placeholder，对 Claude (`.claude/`) 和 OpenCode (`.opencode/`) 正确，但 Codex 项目级实际是 `<project>/.agents/skills/handoff/`（`install.sh:405`），不是 `.codex/`。Codex 项目模式下 AI 会找空目录
2. **`docs/superpowers/{plans,specs}/` 仍在 release source tarball 里**：48 处 dev-time 绝对路径（开发者本地文件系统下的 Desktop 目录）泄漏。`.sanitize-ignore` 把这两目录加白名单只让扫描器豁免，**没阻止打包**；v1.2.7 新增的 artifact-content 测试只查路径名不查内容，没抓住

修复：

- 🟠 5 个 shim wording：删除通用 `<cli>` placeholder，显式枚举三家项目级路径（`.claude/`、`.opencode/`、`.agents/`）
- 🔧 `mv docs/superpowers ../Handoff_planning_0506/` —— 内部规划文档移出项目树（与 `Handoff_OldBackup_0504` 同手势），不丢数据但脱离打包作用域
- ✅ `tests/test_release_artifact_content.sh` 扩 forbidden 路径：`Handoff_planning_` / `(^|/)docs/superpowers/`，作为兜底（万一文档被重新拉回，测试会拒绝）
- 📝 `HANDOFF.md` Gotcha #11：跨 CLI 的项目级路径**必须显式枚举**而非 placeholder；`.sanitize-ignore` 与 release staging exclude 是**两件事**，前者只豁免扫描，后者才阻打包

Artifacts: `Release/handoff-v1.2.8/`

---

## v1.2.7 — 2026-05-06

**Codex adversarial review fixes — shim 文本 portable 化 + tarball 内容兜底闸门**

v1.2.6 发版后跑 codex adversarial review，揭示**两条 high-severity 残留 bug**：

1. **OpenCode shim 文本仍是 Claude-only**：5 个 shim 都硬编码 `~/.claude/skills/handoff/references/handoff-XXX.md` 或 `<project>/.claude/...` 作为执行参考，OpenCode 用户的 AI 读到这文本会被指向不存在的路径。v1.2.6 只修了**安装路径**没修**内容引用**。
2. **release source tarball 泄漏 `HANDOFF.md.bak.tidy-*`**：gitx-release wrapper 的 rsync exclude 用 `'HANDOFF.md.bak'`（无星号），匹配不到带后缀的 tidy 备份。v1.2.5 / v1.2.6 source tarball 都漏了这个 4 月底的旧 tidy 备份（含项目内部开发上下文）。

修复：

- 🟠 5 个 shim 文本 `~/.claude/skills/handoff/references/...` 改成 portable wording：枚举 Claude Code / OpenCode / Codex 三家路径 + 项目级 `<project>/.<cli>/skills/handoff/`，让 AI 不依赖单一 CLI 路径
- 🔧 删除 `HANDOFF.md.bak.tidy-20260430-2322`（4 月底旧 tidy 备份，已无引用）
- ✅ 新增 `tests/test_release_artifact_content.sh`：扫 `Release/latest/*-{source,full}.tar.gz` 内容，禁路径含 HANDOFF.md / HANDOFF.md.bak* / HANDOFF.archive* / memory/ / .tmp/ / .DS_Store / Handoff_OldBackup_*；TDD 先红后绿
- 📝 `HANDOFF.md` Gotcha #10：tarball staging 兜底闸门——不要全靠上游 wrapper 的 exclude pattern，本项目应有 artifact-content 测试

Artifacts: `Release/handoff-v1.2.7/`

---

## v1.2.6 — 2026-05-06

**OpenCode install path fix — `commands/`（复数）→ `command/`（单数） + 主命令 shim**

跨机验证 v1.2.5 安装时发现 OpenCode 用户报告 `/handoff` 等命令完全不出现。诊断结论：

- OpenCode 读 `~/.config/opencode/command/`（**单数**）；install.sh 写到 `commands/`（**复数**）—— 完全错位
- OpenCode 不像 Claude Code 那样从 SKILL.md `name:` 字段自动注册主命令——必须显式 shim `handoff.md`
- v1.2.5 及之前的 OpenCode 安装会留下 0 个有效 handoff 命令

修复：

- 🔧 `install.sh`：OpenCode 路径全 `commands/` → `command/`（全局 / 项目级 / uninstall 三处）
- 🔧 `install.sh`：`install_to_dir()` 对 `OpenCode` cli_name 例外，拷 `handoff.md` 到 commands；其他 CLI 仍按 Claude Code 规则跳过（避免 Gotcha #5 palette 重复）
- 🔧 `install.sh`：升级路径——清理 v1.2.5 误装到 `commands/`（复数）的残留 shim
- ✅ `tests/test_install.sh` Case 3：6 条断言改 `command/`（单数），新增 `handoff.md` 必须存在断言，旧 `commands/` 无残留断言；TDD 先红后绿
- 📝 `HANDOFF.md` Gotcha #9：OpenCode 命令注册的差异（与 #5 互为镜像）
- 📝 `HANDOFF.md` / `README.md` 顺手追平 v1.2.4 → v1.2.5 → v1.2.6 的双重漂移

Artifacts: `Release/handoff-v1.2.6/`

---

## v1.2.5 — 2026-05-05

**CodeRabbit Round 5 review fixes — 14 findings 全修 + 文档漂移补丁**

- 🔴 `tests/test_shellcheck.sh`：shellcheck 缺失分支补 `exit 1`，避免 summary 后继续执行 Test 2 引发崩溃；scripts glob 用 `nullglob` + 数组检测，防 `*.sh` 字面传给 shellcheck
- 🟠 `scripts/emit-sbom.sh` + bundle：新增 `json_escape()`（bash 参数展开实现，bash 3.2+ 兼容），对 `SKILL_NAME` / `VERSION` / artifact 名全量 JSON 转义（`\\ \" \b \f \n \r \t`），消除 SBOM heredoc 注入风险
- 🟡 `install.sh`：`--project` / `--template` 拒绝空值或 `-*` 开头参数，避免误吞下个 flag
- 🟡 `scripts/emit-token-usage.sh` + bundle：`basename` → `${f#"$SKILL_DIR/"}` 保留嵌套子目录路径
- 🟡 `tests/test_release_dry_run_audit.sh`：awk 改用 brace-depth 计数器，函数体提取在嵌套 `{}` 上不再断
- 🟡 `tests/test_bundle_sync.sh`：注释 "4 shims" → "5 shims"（与循环实际项数对齐）
- 🟡 `tests/fixtures/placeholder.md`：`AWS_SECRET` → `AWS_ACCESS_KEY_ID` + `AWS_SECRET_ACCESS_KEY`（贴近真实部署变量名）
- 🟡 `skills/handoff/SKILL.md`：License badge 改用 shields.io 图片 URL（之前是网页链接渲染坏的）
- 📝 文档漂移修复：HANDOFF.md / TEST-SCENARIOS.md 三端测试计数对齐到 19 套件 / 352 断言；`docs/superpowers/plans/2026-05-01-issue-resolution.md` 硬编码绝对路径 → `./.sanitize-ignore`
- 📝 v1.2.3 → v1.2.4 文档漂移补丁：HANDOFF.md / README.md 当前版本字段、Release/latest 引用、.skill 文件名全部对齐到 v1.2.4（v1.2.4 artifacts 已存在但无 CHANGELOG 条目，本版借此整体收口）
- ✅ 测试套件：19 suites / 352 passed / 0 failed；bundle parity 字节一致

Artifacts: `Release/handoff-v1.2.5/`

---

## v1.2.4 — 2026-05-04

**Documentation alignment — 把根 CHANGELOG / README / HANDOFF 引用追平 v1.2.3**

- 📚 根 `CHANGELOG.md`：补 v1.2.2 + v1.2.3 真实条目（之前 gitx-release 流程只写 `Release/CHANGELOG.md`，根 CHANGELOG 自 v1.2.0/v1.2.1 后未跟进）
- 🔧 `README.md`：Release 树形图 `latest → handoff-v1.2.3`，artifact 文件名同步更新
- 🔧 `HANDOFF.md`：Project Overview 当前版本 + Maintenance 阶段标注更新到 v1.2.3
- ✅ `test_doc_freshness.sh` 五个版本号检查全绿（README + HANDOFF 与 `Release/latest` 对齐）
- 📦 `.skill` / source tarball 现在包含完整版本历史，分发给同事拿到的就是最新文档

无功能性代码改动，所有脚本与 v1.2.3 二进制一致。

> 注：v1.2.4 走完了 release.sh 全流程并产生 `Release/handoff-v1.2.4/` 完整产物，但根 CHANGELOG.md 当时未同步入库——本条 entry 由 v1.2.5 回补登记。原始记录见 `Release/CHANGELOG.md`。

Artifacts: `Release/handoff-v1.2.4/`

---

## v1.2.3 — 2026-05-04

**Round 4 review fixes — 防御性修复 + 工具链兼容**

- 🐛 `scripts/archive-devlog.sh`：源 anchor 缺失时，`skip_until_anchor` 模式遇下一 `## ` 章节标题退出 skip 并 re-emit；防止 Dev Log 之后的章节被静默吞掉
- 🔧 `release.sh`：删除从未赋值的 `$SKILL_SRC` 死引用，简化 SKILL.md 拷贝路径（4 行 → 2 行）
- ✅ 测试套件：Case 8（3 断言）覆盖 archive-devlog 防御路径；总断言 349 → 352
- 🛠 `.sanitize-ignore`：白名单 `TEST-SCENARIOS.md`（Scenario 4.1/4.2 含 sanitizer 行为示例需要命中模式）
- 📦 `skills/handoff/scripts/archive-devlog.sh`：bundle 镜像同步保持 byte-identical

Artifacts: `Release/handoff-v1.2.3/`

---

## v1.2.2 — 2026-05-01

**测试套件完整化 + 文档审计 + 3 轮独立 review**

- ✅ 测试套件：解锁本地 shellcheck 套件（3 断言），全量 346 → **349 全绿**（19 套件）
- ✅ TDD 迭代：`test_tidy_handoff.sh` Case 14 短锚点幂等（14A/14B/14C）；`test_scan_credentials.sh` GitHub PAT label 收紧；`test_doc_freshness.sh` Test 13/14 对称漂移守卫（"8 种 → 11 种密钥前缀"）
- 📚 文档审计：14 处漂移修复（CHANGELOG 缺失、断言数过时、命令清单不全、路径写法统一）
- 🛠 `.sanitize-ignore`：白名单 `docs/superpowers/plans|specs`（内部规划文件含 dev-time 绝对路径，按设计豁免）
- 🔒 `release.sh`：`SKILL_STAGE` 初始化提前；EXIT trap 统一清理防内存泄漏
- 🔧 `tidy-handoff.sh` + bundle 镜像：awk 锚点检测 `/Development Log/` → `/Development Log[[:space:]]*$/` 防复合标题误匹配
- 🤝 3 轮独立 code review：Round 1 修复非对称守卫，Round 2/3 直接 Approved

Artifacts: `Release/handoff-v1.2.2/`

---

## v1.2.0 / v1.2.1 — 2026-04-30

**命令扩充 + 安全加固 + Codex 路径修正**

- ✨ `/handoff-init` 新命令：一键从模板初始化 `HANDOFF.md`，适用于首次接手项目
- 🧪 `/handoff-memory` 新命令（experimental）：opt-in 把 CC auto-memory 经验条目同步到项目 `./memory/`；默认关闭，`on` 后每次 `/handoff` 自动同步；双护栏（`.gitignore` 提示 + 凭证扫描）
- 🔒 Slash command 单源注册：`/handoff` 只经 `SKILL.md` name 注册，消除三源重复注册风险
- 🔒 Release sanitizer 强制门：不可通过 `FORCE=1` 绕过，含敏感信息的 release 直接中止
- 🔒 `validate-handoff.sh --readiness`：新增 recall-readiness 校验模式，供 `/handoff-recall` 前置检查使用
- 🔧 Codex 官方路径修正：安装目标从 `~/.codex/skills` 迁至 `~/.agents/skills`；legacy 路径自动清理
- ✨ Codex `$` aliases：`$handoff` / `$handoff-recall` / `$handoff-tidy` / `$handoff-init` / `$handoff-memory` 全套支持
- ✨ Release manifest：每次发版生成含 SHA-256 清单的 `RELEASE_MANIFEST.txt`
- ✨ 文档漂移防护：`test_doc_freshness.sh` 检测 README / HANDOFF 版本号是否跟随 `Release/latest`

Artifacts: `Release/handoff-v1.2.0/` / `Release/handoff-v1.2.1/`

---

## v1.1 — 2026-04-22

**多 CLI 适配 + 跨平台支持（macOS / Linux / Windows WSL）**

- ✨ `install.sh` 重写：自动检测并安装到 Claude Code / OpenCode / Codex CLI 三个 AI CLI
- ✨ `install.sh` 新增 `--claude` / `--opencode` / `--codex` 参数，支持选择性安装
- ✨ `install.sh` 自动平台检测（macOS / Linux / WSL / Git Bash）
- ✨ `install.sh` WSL 桥接：自动定位 Windows `%AppData%/Claude/` 路径
- ✨ `install.sh` 项目级安装 + `--uninstall` 同步清理三个 CLI

Artifacts: `Release/v1.1/`

---

## v1.0 — 2026-04-22

**正式版 v1.0 — Bug #13-#15 修复 + 安装体验全面提升**

- 🔧 Bug #13 修复：`release.sh` rsync 排除 `HANDOFF.md` / `HANDOFF.archive.md`
- 🔧 Bug #14 修复：`install.sh` `cleanup_legacy` 补上 `handoff-tidy.md`
- 🔧 Bug #15 修复：`release-audit.sh` §5 `workspace` 检查 pattern 精确匹配
- ✨ `install.sh` 安装后显示版本 + 自动验证关键文件
- ✨ `install.sh --uninstall` 清理完毕后提示检查项目级残留

Artifacts: `Release/v1.0/`

---

## v0.9.9 — 2026-04-21

**Audit 大幅加固：开源合规 + skill bundle 内容质量（129 checks）**

- ✨ `release-audit.sh` §2b/§6b/§11 新增 85 项：README/LICENSE/CONTRIBUTING/RELEASE_NOTES 内容质量 + skill bundle 结构检查 + 开源合规整体检查
- 🔧 audit 总 checks 从 47 → 129

Artifacts: `Release/v0.9.9/`

---

## v0.9.8 — 2026-04-21

**Audit 大幅加固：开源合规 + skill bundle 内容质量检查**

- ✨ `release-audit.sh` §2b/§6b/§11 三个新 audit 节
- ✨ skill bundle SKILL.md 结构、scripts 权限、references 标题全覆盖

Artifacts: `Release/v0.9.8/`

---

## v0.9.7 — 2026-04-21

**Release pipeline Round 2 验证 — 连续第二轮无新 bug**

- ✅ Round 1（v0.9.6）：47/47 PASS，原子回审全部通过
- ✅ 三脚本静态分析：语法全 OK，所有历史修复完整保留

Artifacts: `Release/v0.9.7/`

---

## v0.9.6 — 2026-04-21

**Release pipeline Round 1 验证**

- ✅ 三脚本静态分析：语法全 OK，修复（Bug #1-#12）完整保留
- ✅ audit 47 checks 覆盖范围确认

Artifacts: `Release/v0.9.6/`

---

## v0.9.5 — 2026-04-21

**文档修复：方式 B 安装缺少 slash commands 步骤**

- 🔧 Bug #12 修复：`INSTALL.md` 方式 B 补上 slash commands 复制步骤
- 🔧 `release-audit.sh` §10 新增：skill 有 `commands/` 时检查 RELEASE_NOTES 方式 B

Artifacts: `Release/v0.9.5/`

---

## v0.9.4 — 2026-04-21

**Release pipeline Round 2 验证 — 连续第二轮无新 bug**

- ✅ Round 1（v0.9.3）：46/46 PASS
- ✅ 三脚本静态分析：无新 bug，修复（Bug #7-#11）完整保留

Artifacts: `Release/v0.9.4/`

---

## v0.9.3 — 2026-04-21

**Slash commands 自包含 + release pipeline 系统性加固**

- 🔧 Bug #10 修复：slash command shims 迁入 `skills/handoff/commands/`，skill bundle 自包含
- 🔧 Bug #11 修复：rsync `--exclude='/commands'` 根目录锁定
- 🔧 `release-audit.sh` §5/§6/§8 新增检查项

Artifacts: `Release/v0.9.3/`

---

## v0.9.2 — 2026-04-21

**5 个脚本 UX 统一 — 无参数默认扫 `./HANDOFF.md`**（patch — 纯 DX 改进，无破坏变更）

- 🎨 `validate-handoff.sh` / `tidy-handoff.sh` / `rotation-reminder.sh` / `archive-devlog.sh` / `scan-credentials.sh` 五份脚本统一：
  - 无参数自动默认 `./HANDOFF.md`（之前会抛 bash `${1:?}` 难看的 `line 6: 1: Usage:` 错误）
  - 新增 `-h/--help` 输出清爽的 `Usage: $0 [file]` + `Exit: ...`
  - 文件不存在的错误消息统一为 `❌ file not found: <path>` + usage hint
- 🔧 `scan-credentials.sh` 保留 stdin pipe 分支，新增无参无 stdin 时回落到 `./HANDOFF.md`
- 🔧 同名脚本双副本（根 `scripts/` + `skills/handoff/scripts/`）byte-identical 同步——符合 v2.2 policy §4 #11（silent ghost release 护城河）

**背景**：v0.9.1 发布后用户在项目根跑 `./scripts/validate-handoff.sh` 直接碰到 bash 参数展开的原始错误格式，不符合"CLI 工具该有的体感"。

**测试**：`bash tests/run_all.sh` → All suites passed ✅（31/31）

Artifacts: `Release/v0.9.2/`

---

## v0.9.1 — 2026-04-21

**5-Expert Review 选择性修复 + validator 误警 bug 消除**（patch release — 全 bug 修复 + 测试补强 / 无新功能 / 无破坏变更）

- 🐛 `validate-handoff.sh` / `tidy-handoff.sh` `has_section` regex 右端锚定修复 — 复合标题 `## 📚 References & Docs Map` / `## 🗺 Milestones & Roadmap` / `## ✨ Features & Modules — 已交付全景` / `## 🧪 Testing — 详细测试状况` 不再被误判为 missing；同时保持 `Architecture Notes` 不会假匹配 `Architecture`。**影响**：template 自身从 3 条 RECOMMENDED 误警 → 0 warning
- 🔧 `SKILL.md`：脚本数 "四个" → "五个"（随 v0.8 加入 `tidy-handoff.sh` 后未同步）
- 🔧 `SKILL.md` ↔ `README.md` 9 条核心约束对齐 — 两文档之前清单分歧（一个含"时间戳 date 命令"、一个含"Token 成本节制"）已统一为 README 版；时间戳规则降级为「执行流程」操作步骤
- 🔧 `CHANGELOG.md`：v0.9 条目对 `TKX_Git_Release_policy_and_process.md` 的引用补注"仅源码仓库保留，`.skill` 分发包不含"
- 🔧 `CONTRIBUTING.md`：目录结构表重写，标注 canonical template path 为 `skills/handoff/assets/`；根目录 `templates/` 明确为 legacy 镜像
- ✨ `skills/handoff/references/handoff-write.md`：Dev Log 模板加入 "走过的弯路" 可选指引（捕获被放弃方案的默会知识）
- 🧪 `tests/test_tidy_handoff.sh` +Case 10 — **I9 invariant（tidy 只动结构不动内容）内容保全测试**：构造含中英混排 / 引号 / 代码块 / emoji 的脏样本，验证 tidy 后"非空非锚点行"字节级相等。最关键不变量从 0 测试 → 有回归
- 🧪 `tests/test_validate_handoff.sh` +2 用例 — 复合标题正向识别 + "Architecture Notes" 反向拒绝
- 📝 `HANDOFF.md` Dev Log & Decision Log：记录 5-Expert Review 选择性接受原则（成本 × 收益 × 不修代价三维筛选，4 条 P0/P1 显式拒绝）
- 📝 `HANDOFF.md`：redact 两处泄漏的绝对用户路径（归一为 `~/...` / `<sibling-project>/...` 形式）

**测试**：`bash tests/run_all.sh` → All suites passed ✅（tidy 10→12、validator 29→31，净增 4 用例）

Artifacts: `Release/v0.9.1/`

---

## v0.9 — 2026-04-21

**Tidy 命令正式随版发布 + 发布门禁强化 + 文档体系完整化**

- ✨ `/handoff-tidy` 命令随 v0.9 正式打包（v0.8 开发、v0.9 出货）：结构整理 + 最新 template 对齐 + 后置四连检查；只动结构不动内容；幂等
- ✨ `/handoff-recall` / `/handoff-tidy` 新增独立 slash shim（`commands/*.md`）避免被 fuzzy 匹配成 `/handoff`
- ✨ `release.sh` 引入 sanity gate：发布前双重扫描敏感信息（source staging + 解压 `.skill` 内容），任一失败即 abort
- ✨ 新增 `scripts/release-sanitize.sh`：阻断 6 类敏感信息（凭证 / 绝对用户路径 / 真实邮箱 / 公网 IP / MAC / SSH/GPG 指纹），含合理豁免白名单
- ✨ `release.sh` 把根目录核心文档（README/INSTALL/CHANGELOG/TEST-SCENARIOS/LICENSE/CONTRIBUTING）+ SKILL.md **平摊**到 `Release/<版本>/` 顶层，用户不解压即可浏览
- ✨ per-version 文件从错误的 `README.md` 重名改为 `RELEASE_NOTES.md`，不再和主 README 冲突
- ✨ 新建 `TEST-SCENARIOS.md`：Happy / 边界 / 错误 / 安全 / 幂等 五维验证场景手册（每场景 Setup/Action/Expected/Verify 四字段）
- ✨ 新建 `TKX_Git_Release_policy_and_process.md`：跨项目通用的发版政策与流程标准（10 章 + 约 25 条低级错误防呆清单）。*注：该文件只在源码仓库保留，`.skill` 分发包不包含。*
- ✨ README.md 重写为完整技能说明书：Philosophy（Norman / Dijkstra / Nonaka）/ Logical Model / 工作原理 / 核心约束
- ✨ INSTALL.md 重写为完整操作手册：安装 4 种方式 / 升级（含单文件升级 + 项目内 HANDOFF.md 同步）/ 卸载 / 验证 / 维护 / 排错
- ✨ SKILL.md 末尾追加 License section（MIT + TKXLAB.AI 版权 + 集成回链建议）
- 🔧 source tarball 排除 dev-only 目录（`skills/handoff-workspace/`、`commands/`）
- 📝 记录新规则：用户说 "release" 时自动决定下一个版本号并启动发布流程（不再每次问版本号）

Artifacts: `Release/v0.9/`

---

## v0.8 — 2026-04-20

**初代 Tidy 命令 + 单文件分发就绪**（注：v0.8 的 tidy 实现为 v0.9 的前身）

- ✨ 新增 `/handoff-tidy` 命令——对已有 HANDOFF.md 做结构整理与升级
  - 自动：压缩多余空行、补齐 Dev Log 锚点（真有改动才备份到 `.bak`）
  - 诊断：缺失章节、Dev Log 乱序、缺字段、> 50 条提示归档
  - AI 按严格规则修复：**只动结构不动内容**（不合并、不摘要、不改原文）
  - 跑 scan / validate / rotation / archive 后置四连检查
  - 幂等：连跑两次结果一致
- ✨ 新增 `release.sh` + `Release/` 目录，每个版本产出 `.skill` 和 source tarball
- ✨ 重写 `install.sh` 适配 skill 格式（v0.4 时代旧 commands/ 残留会被自动清理）
- ✨ 新增 `INSTALL.md` 完整分发指南（4 种安装方式 + 排错 + 文件位置速查）

Artifacts: `Release/v0.8/`

---

## v0.7 — 2026-04-20（合并进 v0.8，未单独打包）

**三专家审查修复**（Don Norman + Dijkstra + Nonaka 的 Philosophy / Logic / Tacit Knowledge 审查）

- 🔴 P0: `archive-devlog.sh` 原子性 + dedup——archive 先写再 mv、main 后 mv，避免 TOCTOU；dedup 保证重试幂等
- 🔴 P0: 反馈三态诚信——`rotation-reminder` 发现时 exit 1；`handoff-write.md` 回显区分 `✅ 通过 / ⚠️ 发现 / ➖ 跳过（脚本未找到）`
- 🟠 P1: 重复检测去 LLM 依赖——改为"改动文件集合精确相等 + 10 分钟窗口"可计算谓词
- 🟠 P1: Stakeholder 硬提问——5 个具体问题（谁批准架构 / 谁是隐性专家 / 最后深度贡献者 / 未来接手人 / 外部依赖联系）
- 🟠 P1: 新增 `## 🔍 Open Questions / Mysteries` 章节——承接未解的 tacit 知识
- 🟡 P2: 新增 `## 💬 Reader Notes` 章节——把文档从广播变对话（Nonaka Ba）
- 🟡 P2: Quick Start 命令表加"写入模式"列（Dev Log 追加 vs Current State 覆盖）
- 🔧 P3: `validate-handoff.sh` 正则右端锚定，拒绝 `Architecture Notes` 伪通过

---

## v0.6 — 2026-04-20（合并进 v0.8）

**长期可用性**

- ✨ `archive-devlog.sh`：Dev Log > 50 条自动移到 `HANDOFF.archive.md`
- ✨ Recall 改为"精华章节 + 最近 N 条 Dev Log"（默认 5），支持 `/handoff-recall 10` 覆盖
- ✨ 写入前重复检测：10 分钟内改动文件集合相等时询问用户

---

## v0.5 — 2026-04-20（合并进 v0.8）

**去 git 化**

- 💥 移除所有 git 相关功能——handoff 是用户级工作记忆，不依赖版本管理
- 🗑️ 删除 `install-hook.sh` / `uninstall-hook.sh` / `tests/test_install_hook.sh`
- 📝 `/handoff-recall` 不再读 git 状态、不做漂移检测

---

## v0.4 — 2026-04-18

**5-persona 审查补足**

- ✨ 凭证扫描（scan-credentials.sh）8 种前缀
- ✨ 凭证轮换提醒（rotation-reminder.sh）三级
- ✨ 结构校验（validate-handoff.sh）REQUIRED / RECOMMENDED
- ✨ 模板扩展至 15 章节（Goals / Non-Goals / Milestones / Features / Testing / References）
- ✨ Decision Log 独立章节

---

## v0.3 — 2026-04-18

**哲学审查后减法**

- 🗑️ 从 v0.2 膨胀版砍回实用主义

---

## v0.2 — 2026-04-18

**自动化 + 锚点追加**

- ✨ `date` 命令采集时间戳
- ✨ 锚点精确定位 Dev Log 追加位置

---

## v0.1 — 2026-04-18

**初版融合**

- ✨ 从两个内部项目抽取共同模式
- ✨ 两条 slash 命令：`/handoff` + `/handoff-recall`
