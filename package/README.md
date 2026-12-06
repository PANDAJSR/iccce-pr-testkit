# PR #740 测试包（包内说明）

这是一个独立的 ICC-CE 测试构建，用于验证 [PR #740](https://github.com/InkCanvasForClass/community/pull/740)：演示源接管批注输入与历史。

## 快速开始

1. 先退出正在运行的 ICC-CE。测试包是单实例程序，已有实例时新进程会直接退出。
2. 完整解压本目录到单独位置，不要覆盖现有 ICC-CE。
3. 双击 `启动 ICC-CE.cmd`。首次运行如遇 SmartScreen，选择“更多信息 → 仍要运行”。
4. 工具 → 打开 → 选择 `TESTING\annotation-smoke.enbx`。
5. 按 `TESTING\CHECKLIST.md` 做 A–D 组（约 10 分钟）。
6. 有失败项时运行 `TESTING\collect-diagnostics.ps1`，把生成的 zip 和复现步骤一起反馈。

不需要登录希沃账号。云课件、WPS、手机传图等功能不在本 PR 验证范围。

## 这个包验证什么

- PR 声明的外部批注能力是否真的接管了输入、墨迹、撤销/重做、清空和冻结。
- 宿主白板、PPT 批注、工具栏按钮、菜单、窗口拖动是否被回归影响。
- 状态轮询每 50 ms 触碰橡皮覆盖层时，是否还会清掉其他窗口的鼠标/触摸捕获。

## 构建来源

```text
宿主:        InkCanvasForClass/community @ db17bfa2
插件:        PANDAJSR/ICC-CE-ENBX @ 3560225 + 构建路径补丁
WebEasiNote: PANDAJSR/WebEasiNote @ 13b5658
```

详见 `bundle-info.json`。这是非官方测试构建，不提供担保，请勿在公开课、录播、会议等不可中断的场合使用。

## 反馈

可以直接在 PR 下按清单编号评论，或到测试包仓库开 Issue。附上系统版本、输入设备、失败项编号和诊断 zip；提交前请检查日志是否包含不想公开的路径。
