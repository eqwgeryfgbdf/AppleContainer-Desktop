# CLI 项目同步与映像自动清理

[English](CLI_SYNC_AND_CLEANUP.md) · [繁體中文](CLI_SYNC_AND_CLEANUP.zh-Hant.md) · [简体中文](CLI_SYNC_AND_CLEANUP.zh-Hans.md)

适用于 [Container Desk 1.1.0](https://github.com/eqwgeryfgbdf/container-desk/releases/tag/v1.1.0)。

## CLI 创建后直接在 App 查看

App 与 `container` CLI 共用本机 **Apple Container** 引擎。连接且空闲时约每 5 秒刷新，耗时操作可能延后；也可按 **⌘R** 手动刷新。已停止的容器同样会同步，无需重新导入。

“项目”选择器合并已导入项目与引擎实时清单：

- `app.containerdesk.project`：App 项目所有者 ID，与已导入 ID 相同时不重复显示；可用 `app.containerdesk.project.name` 指定显示名称。
- `com.docker.compose.project`：在 Apple Container CLI 中指定此标签，同值容器归为一组。
- 没有项目标签：按共用自定义网络分组，明确标注为推断；连接多个自定义网络时可出现在多组。default、host、none 不代表项目。
- 其余显示在“独立容器”。

使用本机已下载的映像创建示例：

```sh
container create --name my-web \
  --label com.docker.compose.project=my-site \
  --label com.docker.compose.service=web \
  --cpus 1 --memory 256M \
  docker.io/library/nginx:alpine
```

进入“项目 → my-site → 打开容器”即可管理。识别不会自动执行标签中的路径、获取其他容器所有权或还原丢失的 Compose 文件。推断分组不提供整组部署操作；部署时请导入源项目文件。Docker Desktop 属于另一引擎，仍需使用现有 Docker 转换／导入流程。

## 默认 7 天保留期

“设置 → 映像自动清理”默认开启，保留 **7 天**，可调整为 1–365 天或关闭。App 开启时每小时检查；“立即检查并清理到期映像”也遵守相同保留期和保护规则。关闭 App 即停止自动清理，没有安装后台服务。

从新版**首次观测到未使用**开始计时，不按创建日期立即删除旧映像。观测到再次使用就清除计时；标签摘要或平台版本变化也重新计时。记录跨 App 重启保留，按经过的日历时间计算；App 关闭时或两次刷新之间的短暂外部使用无法观测，请将外部流程需要的映像设为保留。

以下映像受到保护：

- 运行中或**已停止容器**引用的映像。
- 已登记且可读取的项目配置需要的映像。
- App 更新流程生成的恢复标签和回滚记录。
- 在“映像”行操作／右键菜单设为“保留映像”的项目。
- 与上述项目共用摘要的平台版本或其他标签。

取消保留后重新给予完整保留期；恢复标签仍有独立保护。旧映像仅在未使用且未受保护时才符合清理条件，不按版本名或创建时间判断。不清理容器、容器可写层、存储卷或 BuildKit 缓存。

每次删除前重新读取映像、全部容器、项目与恢复记录，只执行精确的 `container image delete -- <reference>`，不使用 `--all`、`--force` 或全局 prune。清单格式错误、项目文件无法读取、记录损坏、写入失败或 BuildKit 正在运行时会暂停。引擎没有跨进程锁，请避免清理期间用 CLI 同时重新标记或构建映像。

设置页显示最近扫描和最多 50 条成功删除记录。状态文件为 `~/Library/Application Support/ContainerDesk/image-retention.json`，使用私人文件权限。记录损坏时保留原件并暂停，请恢复有效副本，不要修改时间戳强制到期。保留操作或删除失败同样显示暂停。删除的映像不会另行归档；远端仍存在时可重新下载，仅存本机的映像可能无法恢复，请设为保留。

## 脚本验证

```sh
bash scripts/test.sh
bash scripts/test-discovery-retention.sh --live-readonly
bash scripts/test-discovery-retention.sh --live-owned
```

单元测试覆盖项目识别、到期、再次使用、摘要别名、无效数据、删除前竞态与持久化。只读模式核对实际清单，不修改资源。

`--live-owned` 创建极小且内容唯一的空 OCI 映像和**停止状态**的 CLI 标签容器，验证识别及引用保护，移除测试容器，再将独立测试时钟推进 7 天，仅删除该测试映像。不等待 7 天、不启动 VM、不下载模型、不改主机时间，也不让现有映像提前到期。随机名称和精确命令白名单限制修改范围；结束后比较原容器配置与映像引用，并移除临时文件。
