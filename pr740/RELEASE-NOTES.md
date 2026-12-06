# PR #740 测试包（`db17bfa2`）

用于验证 [feat(presentation): 支持演示源接管批注输入与历史](https://github.com/InkCanvasForClass/community/pull/740)。独立构建，不包含 #716、#731、#738、#747 等其他未合并 PR。

## 下载

- `ICC-CE-ENBX-win-x64-pr740-db17bfa2.zip`（约 214 MB，自包含 x64）
- SHA256：见 Release 附带的 `SHA256SUMS.txt`

> 测试包由 GitHub Actions 从下列固定提交重新构建，不依赖构建者本机环境。首次发布或 PR head 更新后，以 Release 页面显示的时间和附件校验值为准。

## 10 分钟最短路径

1. 先退出正在运行的 ICC-CE（单实例，已有实例时测试包会直接退出）。
2. 完整解压到单独目录，双击 `启动 ICC-CE.cmd`。SmartScreen 选择“更多信息 → 仍要运行”。
3. 工具 → 打开 → `TESTING\annotation-smoke.enbx`。
4. 按 [测试清单](https://github.com/PANDAJSR/iccce-pr-testkit/blob/main/pr740/CHECKLIST.md) 做 A–D 组。
5. 失败项用 `TESTING\collect-diagnostics.ps1` 收集日志，附复现步骤反馈。

不需要 .NET，不需要希沃账号。E 组需要触摸屏/手写笔，F 组需要 PPT 或旧演示插件；没有对应环境可以标 N/A。

## 验证重点

- 外部批注源是否接管输入、墨迹、撤销/重做、清空和冻结。
- 宿主白板、PPT 批注、工具栏、菜单、拖窗是否被回归影响。
- 每 50 ms 状态轮询触碰橡皮覆盖层时，是否还会清掉其他窗口的鼠标/触摸捕获。

## 构建来源

| 项目 | 提交 |
| --- | --- |
| ICC-CE 宿主 | `db17bfa25014a75655765f1a0c0e214c97f25759` |
| ICC-CE ENBX 插件 | `356022548abe69d599454efea6a7d6ffa9094f73` + [构建路径补丁](https://github.com/PANDAJSR/iccce-pr-testkit/blob/main/build/patches/0001-build-with-external-host.patch) |
| WebEasiNote | `13b565838c03fcb478900a5f642632782f03ae96` |

自动检查：`tests/InputCapture` 36 项通过；真实 WebView2 + 插件入口的墨迹/历史/冻结/矩形荧光/三层激光通过；GitHub PR 检查 Lint、Build & Package x64/x86、PPT Regression 全部通过（2026-12-03）。

## 边界

- 自动测试不注入真实鼠标、手写笔或触摸硬件。
- 真实 CE 窗口中的触控穿透、白板往返、退出恢复、旧演示插件仍需人工确认。
- ENBX 墨迹回写尚未实现。
- 非官方测试构建，不提供担保；请勿在公开课、录播、会议等不可中断的场合使用。
