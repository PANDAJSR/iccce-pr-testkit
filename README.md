# ICC-CE PR 测试包

这里存放 ICC-CE 未合并 PR 的独立测试包和验证清单，目的是让维护者不需要配置开发环境、不需要安装希沃账号，也能在 10 分钟内判断一个 PR 是否可合入。

这些包是非官方测试构建，只用于验证，不代替正式发行版。

## 当前测试包

| PR | 内容 | 宿主提交 | 测试包 |
| --- | --- | --- | --- |
| [#740](https://github.com/InkCanvasForClass/community/pull/740) | 演示源接管批注输入与历史 | `db17bfa2` | [下载](https://github.com/PANDAJSR/iccce-pr-testkit/releases/tag/pr740-db17bfa2) |

每个测试包都由 GitHub Actions 从固定提交重新构建，构建记录在 Release 的 Workflow run 链接中。

## 测试包包含什么

以 #740 为例：

- 从 PR head 构建的 ICC-CE 宿主，Release、自包含、x64，不需要另装 .NET。
- 与 PR 配套的 ENBX 插件，已预置到 `Plugins/com.pandajsr.icc-ce-enbx` 并预先信任。
- 一个 64 KB 的精简 ENBX 测试课件，不需要登录希沃账号。
- 测试清单、诊断收集脚本和报告模板。
- `bundle-info.json` 记录宿主、插件、WebEasiNote 的源码提交。

不额外叠加其他未合并 PR（例如 #716、#731、#738、#747）。如果当前 PR 依赖的提交已经在上游基线中（例如 #740 基于已包含 #737 的 net10），会直接使用该基线并在说明中注明，不重复携带依赖提交。

## 使用方式

1. 先退出正在运行的 ICC-CE。测试包是单实例程序，已有实例时新进程会直接退出。
2. 从 Release 下载 zip，完整解压到单独目录，不要覆盖现有 ICC-CE。
3. 双击 `启动 ICC-CE.cmd`。首次运行如遇 SmartScreen，选择“更多信息 → 仍要运行”。
4. 按 [PR #740 测试清单](pr740/CHECKLIST.md) 逐项勾选。
5. 有失败项时运行 `collect-diagnostics.ps1`，把生成的 zip 和复现步骤一起反馈。
6. 也可以在 PR 下直接评论结果；不需要写很长的报告，按清单编号写“通过/失败 + 现象”即可。

## 环境要求

- Windows 10 19041 或更高版本，x64。
- Microsoft Edge WebView2 Runtime（Win10/11 通常已安装）。
- 测试 #740 的写画、橡皮和历史不需要希沃账号；云课件相关功能不在本 PR 范围内。

## 反馈时请附上

- Windows 版本和 OS build。
- 是鼠标、触摸屏还是手写笔；设备型号（如果方便）。
- 失败项编号、实际现象、是否稳定复现。
- `收集诊断.ps1` 生成的 zip（提交前请先检查其中是否包含不想公开的路径）。
- 如有条件，附 30 秒录屏，演示“操作 → 预期 → 实际”。

## 构建来源与可复现性

测试包不是从正式发行版改的，而是从 PR 分支单独构建：

```text
宿主:        InkCanvasForClass/community @ db17bfa2（PR #740 head）
插件:        PANDAJSR/ICC-CE-ENBX @ 3560225 + 构建路径参数补丁
WebEasiNote: PANDAJSR/WebEasiNote @ 13b5658
```

构建使用插件仓库的 `pnpm build:bundle win-x64`，生成自包含宿主并把插件预置到 `Plugins/`。`bundle-info.json` 会随包提供，便于核对。

如果你更愿意自己构建，见 [构建说明](BUILD.md)。

## 免责声明

测试包按现状提供，不提供任何担保。请勿在公开课、录播、会议等不可中断的场合使用测试版。
