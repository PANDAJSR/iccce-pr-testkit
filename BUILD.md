# 如何自行构建 PR #740 测试包

测试包本身可以直接使用；这份说明用于核对来源或重新构建。

## 固定提交

| 仓库 | 提交 | 说明 |
| --- | --- | --- |
| `InkCanvasForClass/community` | `db17bfa2` | PR #740 head，基于已包含 #737 生命周期接口的 net10 |
| `PANDAJSR/ICC-CE-ENBX` | `3560225` | 配套 ENBX 插件 |
| `PANDAJSR/WebEasiNote` | `13b5658` | ENBX Web 播放器 |

## 目录要求

构建脚本默认要求插件与 `iccce`、`WebEasiNote` 是同级目录。测试包使用以下布局：

```text
D:\Code\
  iccce-external-annotation-pr\      # 宿主 PR 分支
  ICC-CE-ENBX-pr740\                 # 插件
  WebEasiNote\                       # Web 播放器
```

如果不是这个布局，需要应用 `build/patches/0001-build-with-external-host.patch`，让插件项目通过 `IccCeRoot` 指向任意宿主目录，并移除构建脚本的同级目录限制。

## 命令

```powershell
# 1. 宿主
git clone https://github.com/PANDAJSR/iccce.git iccce-external-annotation-pr
git -C iccce-external-annotation-pr checkout db17bfa2

# 2. 插件
git clone https://github.com/PANDAJSR/ICC-CE-ENBX.git ICC-CE-ENBX-pr740
git -C ICC-CE-ENBX-pr740 checkout 3560225
git -C ICC-CE-ENBX-pr740 apply D:\Code\iccce-pr-testkit\build\patches\0001-build-with-external-host.patch

# 3. Web 播放器，保持与插件同级
git clone https://github.com/PANDAJSR/WebEasiNote.git WebEasiNote
git -C WebEasiNote checkout 13b5658
pnpm --dir WebEasiNote install
pnpm --dir WebEasiNote build

# 4. 插件 .env
@"
ICC_CE_PATH=D:/Code/iccce-external-annotation-pr
WEB_EASINOTE_PATH=D:/Code/WebEasiNote
BUILD_CONFIGURATION=Release
HOST_ARGS=--show
"@ | Set-Content D:\Code\ICC-CE-ENBX-pr740\.env

# 5. 生成自包含测试包
cd D:\Code\ICC-CE-ENBX-pr740
pnpm build:bundle win-x64
```

产物在 `release/ICC-CE-ENBX-win-x64-<时间>.zip`。解压后运行 `启动 ICC-CE.cmd`，插件已预置到 `Plugins/`。

## 自动验证

在宿主 PR 工作区：

```powershell
dotnet run --project tests/InputCapture/InputCapture.csproj -c Release
```

预期：

```text
PASS: 36 checks; baseline reproduced; unrelated button, popup and touch captures preserved; owned captures released
```

用真实 WebView2 跑插件批注链路（需要一个 ENBX 文件）：

```powershell
cd D:\Code\ICC-CE-ENBX-pr740
dotnet run --project tests/Annotation/Annotation.csproj -c Release `
  -p:IccCeRoot=D:/Code/iccce-external-annotation-pr `
  -- D:/Code/iccce-pr-testkit/pr740/annotation-smoke.enbx
```

预期：

```text
PASS: real WebView2 + plugin entry: ink/history/freeze, rectangular highlighter, three-layer laser and expiry
```

自动测试不能替代真实触摸/手写笔、真实宿主工具栏和旧演示插件的人工验证。

## 构建说明

- 宿主使用 `dotnet publish` 自包含 x64，单文件，所以测试者不需要安装 .NET。
- 测试包仍需要 WebView2 Runtime。
- 测试包不修改系统安装，配置和日志都在解压目录内。
- 为减少干扰，测试包没有集成 #716、#731、#738、#747 等其他未合并 PR。
- `bundle-info.json` 中的 `modified: true` 表示构建时工作区有生成文件或构建补丁。以本文件和提交号为准：

  - CI 发布包：宿主和 WebEasiNote 为干净提交；插件因应用上面的构建路径补丁显示 `modified: true`。
  - 本地手工构建：如果复用已有工作区，宿主可能仅多出 `Ink Canvas/packages.lock.json` 的还原更新，WebEasiNote 可能带上与本 PR 无关的本地改动。要得到和 CI 一致的包，请使用上面的干净 checkout。
