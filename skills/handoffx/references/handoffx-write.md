# `/handoffx` — 写入规范（v2 多文件布局）

启动时仅提示「🚀启动handoffX项目交接流程.」一次；宿主已显示则不重复。执行中的异常、警告、阻断和必要确认应及时正常提醒，不受常规字数或单次回复限制，不必等到结束或用户要求详情；需要确认时暂停相应操作。不得泄露凭证，普通进度不输出。

本文件是每次交接都走的主流程。少见分支在 `handoffx-write-more.md`（下称"补充"），只在下文指到时读对应那一节，不整篇预读。

## 静默执行与定位

只发启动句和最终确认，不播报"已读取/正在/接下来"；异常及时报告。技能根为本 SKILL.md 所在目录。读写只用当前项目的原生文件工具，不用其他项目绑定的 filesystem MCP；禁止 `ls -R`、递归 find。

**先定位，后读写**：在用户/宿主明确指定的项目目录，独立调用 `bash <skill-path>/scripts/handoff-runtime.sh context --root "<项目绝对路径>" --skill-root "<当前技能根绝对路径>"`（填实际绝对路径，不加变量或前后缀）。绑定不匹配、技能被移动、local/global 混用时立即停止，不找另一份技能绕过。之后每个写操作都带 `--expect-root "<已确认项目绝对路径>"`。

**事实归因**：用户报告的测试写"用户报告，未在本次重跑"；未提供的覆盖率、上线状态留"未知/待确认"；建议只写"建议核查"。无证据不新增 Gotcha、不编造下一步；保留原 pending，不自行推断完成。文档里的命令不等于已执行。

空项目先一次 `bash <skill-path>/scripts/handoff-runtime.sh --expect-root "<已确认项目绝对路径>" init` 再继续（不递归调用 /handoffx）。发现旧布局时先按 `<skill-path>/references/layout-gate.md` 处理，未确认不迁移（细节见补充第 10 节）。

## 采集

机械步骤都调 `bash <skill-path>/scripts/hx.sh --expect-root "<已确认项目绝对路径>" <子命令>`（下文简写 `hx.sh`）。路径与 `bash` 分开传参；检查命令单独调用，保留真实退出码。不读 git。

- `hx.sh now --meta`：一次给出 `human=`（正文标题）、`fm=`（frontmatter `date:`）、`fn=`（文件名）、`epoch=`、`machine=`、`client=`、`session=`。这是交接**记录**时间，不是开发/测试发生时间。
- `hx.sh dup-check --files <本次改动文件,逗号分隔>`：exit 0 直接写；exit 3（疑似重复）或 exit 2（无法判定）按补充第 3 节处理。

## 验证声明

本轮有新的测试/验证结果时用渲染工具生成声明，不手写：

```bash
bash <skill-path>/scripts/handoff-runtime.sh verification \
  --source runner_report --command "<原验证命令>" --result "<所报告结果>" \
  --evidence "<已提供证据路径；未提供可省略>"
```

`source` 按事实取 `agent_observed`/`user_report`/`runner_report`/`historical_record`/`unknown`。**执行时间未提供就保留 unknown**，绝不用 `hx.sh now`、日志 date/epoch 或文件时间反推。同一份声明原样放进 recent 和新日志的 `**验证**` 段；本轮没有新验证就沿用旧声明并注明"沿用历史验证，本轮未重跑"。数量分清"本轮新增 N 项"和"回归共 M 项"。细则见补充第 2 节。

## 写 Dev Log

编号 `hx.sh next-number logs`（失败不自编），slug `hx.sh slug "<title>"`，文件名 `Handoffx_Logs/<NNNN>-<fn>-<slug>.md`。取号与重号细则见补充第 4 节。

```markdown
---
schema: 2
type: dev-log
date: <fm>
epoch: <epoch>
number: <NNNN>
title: <一句话标题>
machine: <machine>
client: <client>
session: <session>
---

### <human> — <一句话标题>

<!-- hx:recall -->
- 本次改变：<有证据的改变>
- 验证边界：<已验证 / 未验证；用户报告须注明>
- 本次结束停点：<本轮完成后的状态，不是本轮开始前的旧停点>
- 下一步：<既定安排；没有写未记录，建议另标>
- 相关任务：<仅任务标识；TODO 以 pending 为准>
<!-- /hx:recall -->

**触发**: <为什么做>

**改动**:
- `<文件>` — <变化>
- 走过的弯路: <一句话 + 为什么不行>（有才写）

**验证**:
<本轮声明；没有新验证写未执行>

**关联**: <Gotcha #N / Decision <文件 stem> | 无>
```

`machine`/`client`/`session` 照抄 `hx.sh now --meta`，取不到就是 `unknown`，不要猜。路径写在反引号里（重复检测靠它）。填不出写 `—`。`hx:recall` 摘要 ≤2048 字节，停点必须与更新后的 recent 一致。

**本轮有显式权衡**（"考虑了 A 和 B，选 A 因为…"）→ 另写 Decision，见补充第 5 节。**本轮踩到新坑** → 追加 Gotcha，见补充第 6 节。

## 更新主 HANDOFFX.md

- **recent**：在项目内 `wip/tmp/` 用 `mktemp wip/tmp/handoff-recent.XXXXXX` 建临时文件写新内容，`hx.sh block set recent --from <该文件>` 替换锚点之间，然后只删这一个临时文件。写清阶段目标与验收、停点与工作定位、未完成改动、既定下一步、验证声明、阻塞/风险/未知。没有 `hx:recent` 锚点、要改方向区（`hx:continuity`）或其他情况，见补充第 7 节。**永不**整节覆盖。
- **pending**（唯一当前 TODO）：完整保留旧任务及其阻塞/门控；用户明确提出才新增；用户在对话里明确说做完了才勾选；**只有用户批准具体范围才移出**。部分完成不整项勾选。
- 三组 pointer stat、`Handoffx_Decisions/INDEX.md`、日志总目录 `Handoffx_Logs/INDEX.md` 由 finalize 里的 `hx.sh regen` 自动重写，不要手编。不要直接source库调用regenerate函数绕过入口；调试也先用`hx.sh regen`保留本次根检查。

## 定期待办审查判定

日志与 recent 写完后、finalize 之前，独立调用：

```bash
bash <skill-path>/scripts/handoff-runtime.sh --expect-root "<已确认项目绝对路径>" review-due --log Handoffx_Logs/<刚写的NNNN文件>
```

`pending_review_due=0` 静默继续；`=1` 按补充第 8 节做审查（必要确认，不受字数限制）；非 0 退出则报告原因，不发成功确认。

## 受控收尾（唯一正常完成路径）

所有写入完成后，**独立工具调用一条命令**（实际绝对路径，不用变量、管道、重定向或尾随命令）。不要再自行串接regen/recall/postflight/reply：

```bash
bash <skill-path>/scripts/handoff-runtime.sh --expect-root "<已确认项目绝对路径>" finalize --log Handoffx_Logs/<刚写的NNNN文件>
```

本轮还改了 Decision 或其它非稳定文件时追加 `--files=Handoffx_Decisions/<NNNN文件>,<其它文件>`（细则见补充第 9 节）。finalize 依次做根校验、声明比对、召回预检、`hx.sh regen`、后置检查、跨电脑备份，成功 stdout 只有最终确认，**原样作为最终回复**；待办里有已勾选条目时确认末尾会多一句清理提示，同样原样转发，不追问。退出非0即没有成功确认：报告已写文件与失败阶段，不回滚、不删 TODO 绕过预算。跨电脑备份失败只在 stderr 给一行警告，交接照常成功，如实转告即可。

## 默认回显（不超过200字）

启动提示逐字使用「🚀启动handoffX项目交接流程.」。除启动提示和最终确认外不输出普通进度。无异常时所有用户可见说明合计不超过200字；待办审查的候选清单属必要确认例外。**不贴代码、命令、entry片段、规则或逐项检查清单**。最终确认不声称开发测试通过。

失败示例：
> 日志0090已写入，但凭证检查未通过，未执行归档。请移除明文凭证后重试；需要时可展开详情。

只有用户明确说"详细/展开"才展示路径、验证证据和错误详情；不回显凭证原文。

`handoffx` / `/交接` 一律按 `/handoffx` 执行，不质疑拼法。

最终正常确认必须逐字使用 `finalize` 成功输出；不要在验证字数后重新润色、扩写或追加结束语。异常仍及时如实报告。
