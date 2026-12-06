# PR #740 测试包

- PR: https://github.com/InkCanvasForClass/community/pull/740
- 宿主提交: `db17bfa25014a75655765f1a0c0e214c97f25759`
- 插件提交: `356022548abe69d599454efea6a7d6ffa9094f73` + 构建路径补丁
- WebEasiNote: `13b565838c03fcb478900a5f642632782f03ae96`
- 下载: [Release `pr740-db17bfa2`](https://github.com/PANDAJSR/iccce-pr-testkit/releases/tag/pr740-db17bfa2)
- SHA256: 以 Release 附带的 `SHA256SUMS.txt` 为准

## 包里有什么

- 自包含 x64 ICC-CE 宿主（PR head）。
- 预置并预先信任的 ENBX 插件。
- 64 KB 精简 ENBX 课件 `annotation-smoke.enbx`。
- `CHECKLIST.md`、`REPORT-TEMPLATE.md`、`collect-diagnostics.ps1`。

## 最短验证路径

1. 退出正在运行的 ICC-CE。
2. 解压，双击 `启动 ICC-CE.cmd`。
3. 工具 → 打开 → `TESTING\annotation-smoke.enbx`。
4. 按清单 A–D 组操作（约 10 分钟）。
5. 按编号在 PR 下评论，或在本仓库开 Issue。

不需要希沃账号。E 组需要触摸屏/手写笔，F 组需要旧演示插件或 PPT，做不到可以标 N/A。

## 已知边界

- 自动测试覆盖 SDK/WebView2 消息链路和输入捕获，但不注入真实手写笔/触摸硬件。
- 真实 CE 窗口中的触控穿透、白板往返、退出恢复、旧演示插件仍需人工确认。
- ENBX 墨迹回写尚未实现。
- 测试包没有额外叠加其他未合并 PR；#740 基于已包含 #737 生命周期接口的 net10，不重复携带 #737 提交。
