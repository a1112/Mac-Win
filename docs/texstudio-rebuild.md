# TeXstudio 4.9.5 兼容规则重建

本次试点交付一份可提交给 CompatForge Application Service 的 [应用定义](../migration/rebuild/texstudio.application.json)，用于在独立的 Bottle 中从固定安装器重建 x64 版 TeXstudio。

## 迁移依据

- 本机现有 Mac-Win Bottle 的已安装入口包含 TeXstudio。2026-07-02 的安装任务记录为 `succeeded`、退出码 `0`，另有三条 2026-07-02 至 07-03 的实际启动记录，均使用 `--no-session -platform windows:fontengine=freetype`。这些启动记录的退出码为 `15`，仅用于确认启动配置曾被使用。参数也可在 [Mac-Win 兼容配置](../MacWinManager/Sources/MacWinCore/ApplicationCompatibilityProfile.swift) 中复核。
- 冻结基线记录了安装器文件名、SHA-256 和静默安装参数 `/S`。当前源码的 `941eca8` 更正了目录大小写，本机实际安装目录也为小写 `texstudio`。CompatForge 入口按其 `drive_c` 相对路径填写 `Program Files/texstudio/texstudio.exe`。见 [冻结资产索引](../migration/assets/catalog.json)和[当前 TeXstudio 配方](../MacWinManager/Sources/MacWinManagerApp/Resources/Catalog/recipes/texstudio.json)。
- 重建输入包括这一份定义、验证过摘要的本地安装器和合成的 `.tex` 文件。应用定义沿用 CompatForge 的 `unknown` 评级。

## 12 月 2 日配置复核

CompatForge `dac1dcd3428eb23ad69b2a318fb201169e9c3787` 的 Application Service 经由 `applications.upsert` 和 `applications.get` 原样读回定义。在一份新的临时 Bottle 中，同名文件放在无关目录时入口数为 `0`，放在 `drive_c/Program Files/texstudio/texstudio.exe` 时为 `1`，状态由 `empty` 变为 `ready`。前一次真实启动请求生成的计划也解析到了这个路径，并按顺序保留 Qt 参数和追加的合成文档路径。

| 测试输入 | 现有 CLI 的标准错误 |
| --- | --- |
| 入口为 `../texstudio.exe` | `launcher executable must be a bounded relative path` |
| 安装器文件名不符 | `installer file name does not match application definition` |
| 安装器文件名相符、PE 内容摘要不符 | `launch preparation failed: requested executable digest does not match inspected content` |

三种错误均返回退出码 `1`。被拒绝的更新保留原应用定义，两次非法安装作业均为 `failed` 且未产生启动事件。

在 Mac-Win 根目录运行以下命令。使用 Python 3.11 或更新版本，将 `CF_CLI` 指向 CompatForge CLI，`CF_ROOT` 指向上述 CompatForge 源码，`CF_PROVIDER_CONFIG` 指向已验证的本地 Runtime Pack 生成的 `provider.json`。脚本在系统临时目录建立独立的 Application Service 数据、路径占位文件和错误输入。

~~~bash
python3 -B tools/check_texstudio_rebuild.py "$CF_CLI" "$CF_PROVIDER_CONFIG" \
  "$CF_ROOT/tests/fixtures/hello-x86_64.exe"
~~~

Mac-Win 旧签名目录另有一个现存问题。用 `swift test --package-path MacWinManager --filter CatalogServiceTests` 复核时，15 项中 14 项通过，内置签名目录测试复现 `catalogHashMismatch`。索引中 TeXstudio 配方的摘要以 `95ffa27a` 开头，当前源码配方的摘要以 `dd9f3897` 开头。见[旧目录读取器](../MacWinManager/Sources/MacWinCore/CatalogService.swift)。

## 从空 Bottle 实机重建

在安装了 Rosetta 的 Apple Silicon Mac 上，以固定的 CompatForge 源码运行 `cargo build --offline --locked --release -p compatforge-cli`。设置 `CF_ROOT`、`CF_CLI`、`CF_RUNTIME_ROOT` 和 `TEXSTUDIO_INSTALLER` 为绝对路径。本机使用 Mac-Win 的 `refs/Whisky-wow64-game-build` 作为 Runtime 根，该构建的 Wine 版本为 `11.11-19-ge584d66d842`，符合旧配方的 11.11 下限。应用定义记录了安装器文件名和摘要。

~~~bash
set -e
: "${CF_ROOT:?}" "${CF_CLI:?}" "${CF_RUNTIME_ROOT:?}" "${TEXSTUDIO_INSTALLER:?}"
case_root="$(mktemp -d /private/tmp/mw3.XXXXXXXX)"
mkdir "$case_root/runtime-store" "$case_root/inputs"
python3 -S -B "$CF_ROOT/tools/register_macos_local_wine.py" \
  --output-root "$case_root/registration" \
  --runtime-store-root "$case_root/runtime-store" \
  --materialized-root "$CF_RUNTIME_ROOT" \
  --wine loader/wine --wineserver server/wineserver \
  --pack-id macwin-p3-wine-preview --version 11.11-19-ge584d66d842
python3 -B - "$case_root" <<'PY'
import json
import sys
from pathlib import Path

root = Path(sys.argv[1])
service = {"schemaVersion": "1", "serviceRoot": str(root / "service")}
(root / "service.json").write_text(json.dumps(service) + "\n", encoding="utf-8")
PY
CF_PROVIDER_CONFIG="$case_root/registration/provider.json"
"$CF_CLI" runtime install "$case_root/runtime-store" "$case_root/registration/bundle" manifest.json
"$CF_CLI" runtime verify "$case_root/runtime-store" \
  sha256:ad5f60aa9c3525a6630f1f79c728f619bc53aec43f06dd47c5e5f498f1e0f469 \
  > "$case_root/runtime-receipt.json"
"$CF_CLI" provider macos context "$CF_PROVIDER_CONFIG" "$case_root/storage" > "$case_root/context.json"
installer="$case_root/inputs/Texstudio-4.9.5-win-qt6-signed.exe"
cp "$TEXSTUDIO_INSTALLER" "$installer"
printf '%s  %s\n' 618c633e1ad6d9aba90ff8c4498d265b2cbfb6d02173d4577ca8ba3c989cc1e4 "$installer" \
  | shasum -a 256 -c
printf '%s\n' "$installer"
"$CF_CLI" api-session "$case_root/context.json" "$case_root/service.json"
~~~

在同一个 `api-session` 中按行发送 JSON。请求外层使用 `schemaVersion: "1"`、唯一的 `requestId`、`operation` 和 `payload`。

| 操作 | 输入与核对点 |
| --- | --- |
| `applications.list`、`bottles.list`、`settings.get` | 确认空应用列表、空 Bottle 列表和服务默认设置 `windows11 / x86_64`。 |
| `applications.upsert` | 在 `payload.application` 中传入完整的应用定义，核对返回的定义。 |
| `bottles.create` | 用 `{"id":"macwin-p3-texstudio"}` 创建 Bottle，核对状态 `empty`。 |
| `jobs.submit` | 传 `schemaVersion: "1"`、`applicationId: "texstudio"`、`kind: "install"` 和前面输出的隔离安装器绝对路径 `executablePath`。 |
| `jobs.poll`、`bottles.get` | 按作业 ID 轮询直至安装终态。核对退出码 `0`、`succeeded` 和 `installedLauncherCount: 1`。枚举 `storage/bottles/macwin-p3-texstudio/prefix/drive_c/Program Files` 的实际目录名，确认条目为小写 `texstudio`。 |
| `jobs.submit`、`jobs.poll` | 在 `drive_c/MacWinP3` 下创建合成样本 `macwin-p3-rebuild.tex`。照上一步传入 `schemaVersion` 和 `applicationId`，用 `kind: "launch"` 和 `launcherId: "texstudio"` 启动，`argumentOverrides` 填 `["C:\\MacWinP3\\macwin-p3-rebuild.tex"]`。核对 `started` 事件，待绘制完成后确认编辑器中的样本文字。 |
| 关闭窗口、`jobs.poll` | 桌面提示缺少 LaTeX 发行版时先按「确定」，随后关闭编辑器窗口并轮询作业终态。出现待清理的异常时，按该作业 ID 用 `jobs.cancel` 收尾并记录。 |

合成样本使用以下内容，末尾保留一个换行。

~~~tex
\documentclass{article}
\begin{document}
Mac-Win P3 rebuild check.
\end{document}
~~~

## 实机记录

2026-12-01 在 Apple Silicon macOS `27.2.1 (26B131)` 首次从空 Bottle 运行安装器。当时使用显式注册的 Whisky 派生 Wine `7.7`，Pack 摘要为 `sha256:3b071b1c9c95302e17ee3e74268dd5880304fb50ba56c63f2cf006db33429cd2`。安装器退出码为 `0`，服务报告一个已安装入口。目录枚举确认实际大小写为小写 `texstudio`，安装文件的 SHA-256 为 `d037bba7ceec90ce2e3493181c7f6c19907baf25e3522a42979c4d070e962340`，与旧 Bottle 的同一文件一致。旧 Bottle 清单与该可执行文件的前后摘要一致。

安装收尾记录了 `ClientCleanup`，同一服务会话发起的首次启动被前缀占用拦截，启动计划已写入。使用本地自动配置入口时，CrossOver 还复现过 `Wineboot`，Whisky 复现过 `FontPreparation; ClientCleanup`。

2026-12-02 用 `lsof` 确认该隔离前缀无客户端占用，再用同一份配置重开 `api-session`。启动作业记录了 `started`、`wine-server-stop-requested` 和 `exited`，约 14 秒后以 `0` 退出。后来在解锁且可观察窗口的本机桌面再次运行 Wine 7.7，约 11 秒后以 0 退出，仍无编辑器窗口。这个隔离前缀登记为 Windows 10 Pro 19043。

~~~bash
system32="$case_root/storage/bottles/macwin-p3-texstudio/prefix/drive_c/windows/system32"
/usr/sbin/lsof -t -- "$system32/ntdll.dll" "$system32"
~~~

`lsof` 返回 `1` 且标准输出、标准错误均为空，表示未发现占用。随后可用同一份 `context.json` 与 `service.json` 重开 `api-session` 复测。

同日改用上文的 Wine 11.11，在全新的隔离 Bottle 重建成功，安装作业退出 0，未记录清理失败。新安装的 TeXstudio 可执行文件摘要与原 Bottle 相同。启动后观察到标题包含 `C:\MacWinP3\macwin-p3-rebuild.tex` 的窗口。初次捕获只见边框与标题，等待后可见样本文字 `Mac-Win P3 rebuild check.`、语法高亮和中文菜单。实际前缀登记为 Windows 10 Pro 19045，虽然服务默认设置值为 `windows11`。见[11.11 重建结果](/private/tmp/mwa.p46PyTcp/w11/summary.json)、[首帧分析](/private/tmp/macwin-audit.RnWngtsn/texstudio-capture-early.json)和[已绘制的编辑器](/private/tmp/macwin-audit.RnWngtsn/texstudio-reopen-1-9s.png)。

关闭和重开至少完成一轮。启动作业 `job-1796151233482-1` 确认提示后，通过该进程的窗口关闭按钮正常退出 0。下一作业 `job-1796151274959-1` 再次打开同一合成文档。随后两次自动关闭未稳定通过缺少 LaTeX 发行版的提示，使用作业取消收尾。各次收尾复查均无该测试前缀占用，输入文件摘要一致。见[正常退出及重开事件](/private/tmp/macwin-audit.RnWngtsn/texstudio-normal-close.log)、[重开截图](/private/tmp/macwin-audit.RnWngtsn/texstudio-normal-close-2-9s.png)和[追加点击结果](/private/tmp/macwin-audit.RnWngtsn/texstudio-click-close.log)。

窗口重复关闭仍需在实际桌面用人工点击确认复核。若验收包含编译与 PDF 预览，还需在同一 Bottle 准备 TeX 发行版和获准的项目样本。整瓶快照使用 CompatForge 自带样本在 macOS 复核，返回 `unsupported-platform`。该路径的实测需要其支持的 Linux 或 Windows 主机以及经授权的源备份。
