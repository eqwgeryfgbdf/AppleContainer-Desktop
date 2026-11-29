# Container Desk 1.1.0

Released 2026-11-29 · Apple Silicon · macOS 26+

[Download DMG](https://github.com/eqwgeryfgbdf/container-desk/releases/download/v1.1.0/Container-Desk-1.1.0-arm64.dmg) · [Website](https://container.emo-lab.com/) · [Source](https://github.com/eqwgeryfgbdf/container-desk/tree/v1.1.0)

## English

### CLI projects appear automatically

Projects created with the local Apple Container CLI now appear in **Projects** without re-importing. The app recognizes Container Desk and Docker Compose project labels on Apple Container containers. Unlabelled containers are grouped by custom networks or shown as standalone containers. Changes refresh automatically; open any container from its project to manage it. Inferred network groups do not reconstruct Compose files or take ownership of foreign containers. A separate Docker Desktop engine is not scanned.

### Default seven-day image cleanup

Unused images receive a full **7-day grace period from first observation**, regardless of image creation date. The app checks hourly while open. **Running and stopped containers**, registered projects, recovery images, manually kept images and their digest aliases are protected. Observed reuse or changed image identity resets the timer. Settings let you change retention (1–365 days), disable cleanup, run an eligible-image check or view recent removals. Use **Images → Keep image** for images needed by external workflows. No container, volume or build-cache pruning occurs.

The app rechecks inventory before each deletion and pauses on unverifiable state. It cannot observe brief CLI use between refreshes or while closed, and CLI changes can race with cleanup. Keep local-only or externally needed images; removed image contents are not archived.

### Install and verify

Quit Container Desk, open the DMG, replace the app in Applications and reopen it. The engine and container data are separate from the app bundle. This build remains **ad hoc signed, without Developer ID or Apple notarization**; follow the [installation guide](https://github.com/eqwgeryfgbdf/container-desk/blob/v1.1.0/docs/QUICK_START.md) if macOS blocks opening.

Existing automated suites passed; targeted live tests passed 38 assertions with a tiny disposable OCI image and an isolated test clock. Three-language native UI checks passed. Tested on the developer's M4 Mac mini, macOS 26.7.1 and Apple Container 1.5.0 only; second-Mac testing remains deferred. Seven-day expiry was simulated, not observed over seven wall-clock days.

[CLI sync and cleanup tutorial](https://github.com/eqwgeryfgbdf/container-desk/blob/v1.1.0/docs/CLI_SYNC_AND_CLEANUP.md) · [Quick start](https://github.com/eqwgeryfgbdf/container-desk/blob/v1.1.0/docs/QUICK_START.md)

## 中文（繁體）

### 自動辨識 CLI 專案

透過本機 Apple Container CLI 建立的專案，現在會自動顯示於「專案」，不必重新匯入。支援 Apple Container 容器上的 Container Desk 與 Docker Compose 專案標籤；沒有標籤時，依自訂網路分組，其餘列為獨立容器。狀態會自動同步，可從專案直接開啟容器管理。推斷分組不會還原 Compose 檔或取得其他容器擁有權，也不會掃描另一個 Docker Desktop 引擎。

### 預設 7 天映像檔清理

從**首次觀測到未使用**起給予完整 7 天保留期，不因建立日期較舊就立即刪除。App 開啟時每小時檢查；**執行中與已停止容器**、已登記專案、復原映像檔、手動保留項目及相同摘要別名都受保護。觀測到再次使用或映像身分改變會重新計時。「設定」可調整為 1–365 天、關閉、立即檢查到期項目及查看清理紀錄；外部流程需要的映像檔可在「映像檔 → 保留映像檔」保護。不會清除容器、儲存卷或建置快取。

每次刪除前重新確認引用，無法驗證時暫停。App 關閉或兩次更新間的短暫 CLI 使用無法觀測，CLI 變更亦可能與清理同時發生。僅存本機或外部流程需要的映像檔請設為保留；刪除內容不另行封存。

### 安裝與驗證

結束 Container Desk，開啟 DMG，取代「應用程式」內的 App 後重新開啟；引擎與容器資料獨立於 App 安裝包。此版本仍為 **ad hoc 簽署，沒有 Developer ID 或 Apple 公證**；遇到 macOS 阻擋時，請依[安裝教學](https://github.com/eqwgeryfgbdf/container-desk/blob/v1.1.0/docs/QUICK_START.zh-Hant.md)處理。

既有自動化測試通過；以極小的專屬 OCI 映像檔與獨立測試時鐘完成 38 項實機驗證，三語原生介面測試通過。僅在開發者的 M4 Mac mini／macOS 26.7.1／Apple Container 1.5.0 驗證，第二台 Mac 測試仍延後。7 天到期以測試時鐘模擬，並非實際等待 7 天。

[CLI 同步與清理教學](https://github.com/eqwgeryfgbdf/container-desk/blob/v1.1.0/docs/CLI_SYNC_AND_CLEANUP.zh-Hant.md) · [快速上手](https://github.com/eqwgeryfgbdf/container-desk/blob/v1.1.0/docs/QUICK_START.zh-Hant.md)

## 中文（简体）

### 自动识别 CLI 项目

通过本机 Apple Container CLI 创建的项目会自动显示在“项目”，无需重新导入。支持 Apple Container 容器上的 Container Desk 与 Docker Compose 项目标签；没有标签时按自定义网络分组，其余列为独立容器。状态自动同步，可从项目直接打开容器管理。推断分组不会还原 Compose 文件或获取其他容器所有权，也不会扫描另一个 Docker Desktop 引擎。

### 默认 7 天映像清理

从**首次观测到未使用**起给予完整 7 天保留期，不按较早的创建日期立即删除。App 开启时每小时检查；**运行中与已停止容器**、已登记项目、恢复映像、手动保留项目及相同摘要别名均受保护。观测到再次使用或映像身份改变会重新计时。“设置”可调整为 1–365 天、关闭、立即检查到期项目并查看清理记录；外部流程需要的映像可在“映像 → 保留映像”保护。不清除容器、存储卷或构建缓存。

每次删除前重新确认引用，无法验证时暂停。App 关闭或两次刷新之间的短暂 CLI 使用无法观测，CLI 变更也可能与清理同时发生。仅存本机或外部流程需要的映像请设为保留；删除内容不会另行归档。

### 安装与验证

退出 Container Desk，打开 DMG，替换“应用程序”中的 App 后重新打开；引擎与容器数据独立于 App 安装包。当前仍为 **ad hoc 签名，没有 Developer ID 或 Apple 公证**；被 macOS 阻止时，请按[安装教程](https://github.com/eqwgeryfgbdf/container-desk/blob/v1.1.0/docs/QUICK_START.zh-Hans.md)操作。

既有自动化测试通过；使用极小的专属 OCI 映像与独立测试时钟完成 38 项实机验证，三语原生界面测试通过。仅在开发者的 M4 Mac mini／macOS 26.7.1／Apple Container 1.5.0 验证，第二台 Mac 测试仍推迟。7 天到期由测试时钟模拟，并非实际等待 7 天。

[CLI 同步与清理教程](https://github.com/eqwgeryfgbdf/container-desk/blob/v1.1.0/docs/CLI_SYNC_AND_CLEANUP.zh-Hans.md) · [快速上手](https://github.com/eqwgeryfgbdf/container-desk/blob/v1.1.0/docs/QUICK_START.zh-Hans.md)

---

Only the `.dmg` installer is uploaded as a release asset. GitHub may also display its automatically generated source-code ZIP/TAR links; no test kit or source archive is manually attached.

手動上傳附件僅 `.dmg` 安裝檔；GitHub 自動提供的原始碼 ZIP／TAR 連結仍可能顯示。不附測試包或額外原始碼壓縮檔。

手动上传附件仅 `.dmg` 安装文件；GitHub 自动生成的源码 ZIP／TAR 链接仍可能显示。不附测试包或额外源码压缩文件。
