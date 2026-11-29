# CLI 專案同步與映像檔自動清理

[English](CLI_SYNC_AND_CLEANUP.md) · [繁體中文](CLI_SYNC_AND_CLEANUP.zh-Hant.md) · [简体中文](CLI_SYNC_AND_CLEANUP.zh-Hans.md)

適用於 [Container Desk 1.1.0](https://github.com/eqwgeryfgbdf/container-desk/releases/tag/v1.1.0)。

## CLI 建立後直接在 App 查看

App 與 `container` CLI 共用本機 **Apple Container** 引擎。連線且閒置時約每 5 秒更新，耗時操作可能延後；也可按 **⌘R** 手動更新。已停止的容器同樣會同步，不必重新匯入。

「專案」選單會合併已匯入專案與引擎即時清單：

- `app.containerdesk.project`：App 專案擁有者 ID，與已匯入的 ID 相同時不重複顯示；可用 `app.containerdesk.project.name` 指定顯示名稱。
- `com.docker.compose.project`：在 Apple Container 的 CLI 指定此標籤，同值容器就會歸成一組。
- 沒有專案標籤：以共用自訂網路分組，明確標示為推斷；連接多個自訂網路時可出現在多組。default、host、none 不算專案。
- 其餘列在「獨立容器」。

使用本機已下載的映像檔建立範例：

```sh
container create --name my-web \
  --label com.docker.compose.project=my-site \
  --label com.docker.compose.service=web \
  --cpus 1 --memory 256M \
  docker.io/library/nginx:alpine
```

到「專案 → my-site → 開啟容器」即可管理。辨識不會自動執行標籤中的路徑、取得其他容器的擁有權或還原遺失的 Compose 檔案。推斷分組不提供整組部署操作；需要部署時，請匯入原始專案檔。Docker Desktop 屬於另一個引擎，仍需先使用既有 Docker 轉換／匯入流程。

## 預設 7 天保留期

「設定 → 映像檔自動清理」預設開啟，保留期 **7 天**，可調整為 1–365 天或關閉。App 開啟時每小時檢查；「立即檢查並清理到期映像檔」也遵守相同保留期與保護規則。關閉 App 就不會自動清理，沒有安裝背景服務。

從新版**首次觀測到未使用**開始計時，不依建立日期立即刪除舊映像檔。觀測到再次使用即清除計時；標籤的摘要或平台版本改變也重新計時。紀錄跨 App 重啟保留，以日曆經過時間計算；App 關閉時或兩次更新之間的短暫外部使用無法觀測，請將外部流程需要的映像檔設為保留。

以下映像檔不會自動刪除：

- 執行中或**已停止容器**引用的映像檔。
- 已登記且可讀取的專案設定所需映像檔。
- App 更新流程產生的復原標籤與回復紀錄。
- 在「映像檔」列操作／右鍵選單設為「保留映像檔」的項目。
- 與以上項目共用摘要的平台版本或其他標籤。

取消保留後重新給予完整保留期；復原標籤仍有獨立保護。只有未使用且未受保護的映像檔才符合清理資格，不因版本名或建立時間判斷。此功能不清理容器、容器可寫層、儲存卷或 BuildKit 快取。

每次刪除前會重新讀取映像檔、全部容器、專案與復原紀錄，只執行精確的 `container image delete -- <reference>`，不使用 `--all`、`--force` 或全域 prune。清單格式錯誤、專案檔無法讀取、紀錄損毀、寫入失敗或 BuildKit 正在執行時會暫停清理。引擎沒有跨程序鎖，請避免清理期間用 CLI 同時重新標記或建置映像檔。

設定頁顯示最近掃描與最多 50 筆成功刪除紀錄。狀態檔為 `~/Library/Application Support/ContainerDesk/image-retention.json`，使用私人檔案權限。紀錄損毀會保留原件並暫停清理，請還原有效副本，勿修改時間戳記強制到期。保留操作或刪除失敗同樣顯示暫停。刪除的映像檔不另行封存；遠端仍存在時可重新下載，僅存本機的映像檔可能無法復原，請設為保留。

## 腳本驗證

```sh
bash scripts/test.sh
bash scripts/test-discovery-retention.sh --live-readonly
bash scripts/test-discovery-retention.sh --live-owned
```

單元測試涵蓋專案辨識、到期、再次使用、摘要別名、資料錯誤、刪除前競態與持久化。唯讀模式核對實際清單，不變更資源。

`--live-owned` 建立極小且內容唯一的空 OCI 映像檔及**停止狀態**的 CLI 標籤容器，驗證辨識與引用保護，移除測試容器，再把獨立測試時鐘推進 7 天，只刪除該測試映像檔。不等待 7 天、不啟動 VM、不下載模型、不改主機時間，也不讓既有映像檔提前到期。以隨機名稱與精確命令白名單限制變更範圍；結束後比較原容器設定及映像引用，並移除測試暫存檔。
