# GL‑MT3600BE 原厂 OpenClash 安装器

[![主分支检查](https://github.com/MUXIEREPU/gl-mt3600be-openclash/actions/workflows/check.yml/badge.svg?branch=main&event=push)](https://github.com/MUXIEREPU/gl-mt3600be-openclash/actions/workflows/check.yml?query=branch%3Amain)

在 GL.iNet Beryl 7（GL‑MT3600BE）原厂固件上，用一条 SSH 命令完成 **检查 → 备份 → 安装必要依赖 → 安装 OpenClash → 安装 Mihomo → 离线校验**。

**安装完成后代理保持关闭，不设置开机自启动，不导入任何个人订阅。** 不刷机，不替换原厂 LuCI、DNS 服务或厂商组件。项目不是 GL.iNet、OpenClash 或 Mihomo 官方项目。

> **首版为实验版。** 本项目源于一次成功的分阶段实机安装，但重新封装的一键脚本尚未在另一台全新原厂设备上完成端到端安装测试。通过的自动化测试和只读设备检查不等同于完整实机安装验证。请先读下文范围与回退限制。

## 支持范围

| 项目 | 固定范围 |
| --- | --- |
| 型号 / board_name | GL‑MT3600BE / `glinet,gl-mt3600be` |
| 原厂版本 | 4.9.2；原流程验证环境为 CN 固件 |
| Linux | 5.4.281 |
| OpenWrt target | `mediatek/mt7987` |
| 软件包架构 | `aarch64_cortex-a53` |
| 管理器 | `opkg` |
| OpenClash | 官方 `v0.48.002` IPK |
| Mihomo | 官方 `v1.19.34` Linux ARM64 |

脚本同时检查三条软件源的名称与完整路径，仅接受本设备环境中观察到的 `fw.gl-inet.com` / `fw.gl-inet.cn` 两种域名。不会改写软件源；安装包仍从清单固定的 `.com` 地址下载并校验。不符合条件会停止，没有“强制安装”参数。**不适用于所有 GL.iNet 路由器，也不适用于已经装过 OpenClash 的设备。** 地区固件可能同版本号而组件不同，最终还必须通过依赖和文件冲突检查。

前提：路由器已联网，能通过 HTTPS 访问 GitHub 官方下载及 `fw.gl-inet.com`；具备原厂 `curl`、CA 证书、`opkg` 等工具；overlay 至少可用 200 MiB，`MemAvailable` 至少 45000 KiB。空间阈值包含备份和下载暂存开销。

## 一条命令安装

先从电脑登录自己的路由器，例如：

```sh
ssh root@192.168.8.1
```

以下命令在**路由器 SSH** 中执行，不是在本机 PowerShell 中执行。它下载固定版本脚本、核对脚本摘要，成功后才安装：

```sh
curl -fL --proto '=https' --proto-redir '=https' -o /tmp/gl-openclash-install.sh https://raw.githubusercontent.com/MUXIEREPU/gl-mt3600be-openclash/v0.1.0/install.sh && echo 'fb156049f0433340959ac2f82e9a72d4e44beb03fbb264570eb9b152509fbdfb  /tmp/gl-openclash-install.sh' | sha256sum -c - && sh /tmp/gl-openclash-install.sh install
```

安装过程中不需要再输入订阅、节点密码或面板密码。脚本自动生成随机的控制面板密钥和代理认证口令；这些保存在路由器的 OpenClash 配置中，文件权限为 `600`，不会输出到公开日志。

愿意先审查的用户可以下载脚本，阅读后执行：

```sh
sh /tmp/gl-openclash-install.sh check
sh /tmp/gl-openclash-install.sh install
```

`check` 只核对设备、固件与软件源，在 `/tmp` 创建并清理少量检查文件。完整的空间、已有安装、依赖计划与路径冲突检查由 `install` 执行。

## 安装器实际做了什么

1. 拒绝已有 OpenClash、代理内核运行、旧文件残留及未提交的 UCI 设置。
2. 将 `/etc`、软件包数据库等备份到 `/root/gl-openclash-backups/run-.../settings.tar.gz`，校验压缩包和关键文件目录。
3. 只下载清单中的固定版本：16 个原厂依赖包和 1 个官方 OpenClash 包，每个文件验证 SHA‑256。已存在且版本一致的依赖跳过；版本不同则停止。
4. 检查安装包所含文件是否会覆盖现有路径；使用 `opkg --noaction` 审查安装计划，拒绝升级、降级及额外依赖。
5. 安装缺少的 Bash、Ruby/YAML 等依赖。**Bash 会向 `/etc/shells` 注册自己的 shell 路径，这是已知的例外变更。** 不更新软件源索引，不升级原厂组件。
6. 用 `IPKG_NO_SCRIPT=1` 安装已审查的 OpenClash 包，跳过其安装后初始化；把首次启动初始化脚本移至 `/usr/share/openclash/gl-safe-disabled/`，仅设置插件自身的停用配置。
7. 将 ARM64 Mihomo 放入 `/etc/openclash/core/clash_meta`，校验压缩文件及解压后的二进制。仅执行 `-v` 和最小配置的 `-t` 检查，不启动代理监听服务。
8. 对比安装前的原有文件校验值、已有软件包版本、IPv4/IPv6 防火墙规则与路由；忽略包计数器和动态 IPv6 路由剩余寿命。
9. 为 OpenClash 设置 `opkg hold`，不创建开机启动链接。清理可重建的 LuCI 菜单索引缓存，不重启原厂 Web 服务。下载暂存文件清理，备份与日志保留。

安装包和内核始终取自上游，本仓库不包含其二进制，也不提供镜像回退。固定文件下架、下载失败或摘要不同会直接停止。SHA‑256 用于确认与本项目审查的文件一致，不是独立于上游的签名证明。

## 安装后的使用

1. 重新登录 LuCI：通常是 `http://192.168.8.1:8080/cgi-bin/luci/`，进入 **服务 → OpenClash**。路由器 LAN 地址不同就替换地址。
2. 如果安装前已经登录过，请退出再登录；旧会话可能缺少新插件 ACL，出现 403。可用无痕窗口排查。
3. 从自己的服务商获取 Clash/Mihomo YAML 文件，在“配置管理”导入。不要把节点、订阅 URL 或备份上传到本仓库。
4. 需要正式使用时，再选中配置、选择规则模式并启动。**这会进入网络接管阶段，OpenClash 可能修改 DNS、添加防火墙和路由规则，不属于本安装器“不启用代理”的验证范围。** 原厂 VPN、DNS 和其他代理服务的协同需要另行检查。
5. 运行正常后，才考虑在“系统 → 启动项”启用 OpenClash 开机启动。不要手动恢复被隔离的首次初始化脚本。

此版本订阅页底部的“更新配置”操作会设置插件启用标志。若仅想准备配置，不要把这个按钮当成纯下载按钮。

安装器没有恢复默认面板密码。正式启动后若需要密钥，可在 OpenClash“插件设置 → 控制面板设置”查看；不要贴到公开 Issue。

## 备份与回退

备份位于路由器持久存储，不是 `/tmp`。**它包含 Wi‑Fi、管理员等私密设置，应另行下载到电脑保管。它是配置备份，不是整机固件镜像，也不能保证断电或闪存故障时恢复。** 可以用 WinSCP 的 SCP 协议，或支持旧 SCP 的客户端复制目录。

### 安装过程失败

- 下载、兼容性检查或模拟安装失败：停止，不继续绕过检查。
- 依赖安装失败：停止，保留已经安装的共享依赖和日志，不强制卸载系统库。
- OpenClash 安装后失败：仅在插件仍未启用、没有内核进程与启动项时，尝试撤销本次插件及内核文件。失败会明确报错并保留记录。
- 断电、进程被强制杀死或硬件错误可能使退出清理无法执行。遇到锁残留或半安装状态，先检查备份和进程，不要直接删锁反复重跑。

### 安装成功但尚未使用

```sh
sh /tmp/gl-openclash-install.sh rollback
```

仅处理本工具最近一次成功安装。若脚本已因重启从 `/tmp` 消失，可重新下载并校验后运行 `rollback`。

回退要求：仍未启用代理、无开机启动项、插件文件摘要不变、未导入用户配置、原有文件和网络状态与基线相符。它不会删除备份，也不会卸载新增的共享依赖。**这是“退回插件安装前、保留基础依赖”，不是恢复成完全相同的整机镜像。**

OpenClash 自带卸载钩子可能触发网络清理。本工具只在上述离线状态下中和本次 OpenClash 的卸载钩子，再卸载包；不会调用 OpenClash 的 `stop/restart`。

**已经启用或使用过代理的环境不要直接使用本离线回退，也不要盲目执行 `opkg remove` 或覆盖整个 `/etc`。** 这时需要针对当前网络规则和配置单独制定卸载步骤。

## 检查与日志

```sh
sh /tmp/gl-openclash-install.sh status
```

每次安装的备份、计划、版本输出和校验结果位于 `/root/gl-openclash-backups/run-.../`。提交 Issue 前只复制经过脱敏的错误片段；不要上传整个目录、`settings.tar.gz`、`/etc/config/openclash` 或 YAML 配置。

再次执行安装不会覆盖已经安装的 OpenClash。项目当前不实现跨版本升级；不要通过删文件、改型号判断、取消校验来强行重跑。

## 验证情况与已知限制

- 原始分阶段流程：GL‑MT3600BE / 原厂 4.9.2 / Linux 5.4.281 上完成依赖、OpenClash、Mihomo 安装与离线校验。
- 本仓库：包含安装计划、错误哈希、错误设备、已有插件、运行中内核和回退拒绝条件等自动化回归测试；执行 ShellCheck 与语法检查。
- 新脚本的 `check` 分支已在上述实机通过；检查前后，网络、DHCP、防火墙、OpenClash 配置摘要及内核进程 PID 均未变化。**新脚本完整安装和完整回退仍需独立测试机验证。**
- 不自动导入订阅、不测速、不启用代理、不配置开机自启、不恢复出厂、不刷机、不修改软件源。
- `opkg hold` 只是防止普通软件包升级，不阻止用户或其他脚本主动替换文件。正式升级需要重新审查上游安装/卸载钩子和原厂兼容性。
- 后台网络变化（如上游重新拨号）可能使校验中止。工具不会为了“通过检查”而还原或重置当前网络。

## 开发

`manifest.json` 记录固定包版本、下载地址、SHA‑256 和安装文件路径。`src/install.sh.in` 是安装逻辑；`install.sh` 是包含清单的独立生成物，路由器只需要它。

```sh
python3 tools/build.py
python3 -m unittest discover -s tests -v
shellcheck --severity=warning install.sh
```

修改依赖或版本时必须重新下载并审核软件包脚本、路径和依赖关系，更新清单、生成脚本并重新测试。发布新的 tag，同时更新安装命令里的脚本摘要。不要用未经审核的 `latest` 自动追踪上游。

## 贡献者

| 贡献者 | 贡献内容 |
| --- | --- |
| [MUXIEREPU](https://github.com/MUXIEREPU) | 项目发起、需求与安装边界、实机环境及使用反馈、仓库维护 |
| [Codex（OpenAI）](https://github.com/openai/codex) | AI 辅助开发：安装器实现、兼容性分析、中文文档、自动化测试与问题排查 |

Codex 参与的提交使用 `Co-authored-by: Codex <noreply@openai.com>` 记录共同作者署名。欢迎通过 Issue 提供脱敏反馈，或通过 Pull Request 改进项目。

## 上游与许可

- [GL.iNet 原厂固件文档](https://docs.gl-inet.com/router/en/4/)
- [OpenClash v0.48.002](https://github.com/vernesong/OpenClash/releases/tag/v0.48.002)
- [Mihomo v1.19.34](https://github.com/MetaCubeX/mihomo/releases/tag/v1.19.34)

本项目原创安装器和文档使用 MIT 许可证。OpenClash、Mihomo 及各依赖继续遵守各自的上游许可证，本项目不改变它们的授权条件。
