# 1.1.0 教學逐字稿 / Transcript

繁體中文為實際旁白；英文、簡體中文為翻譯字幕。

## zh-Hant

**00:00** 用 Container Desk 一點一版，把命令列專案帶回 App，整理不再使用的映像檔。

**00:10** 先確認使用 Apple Container 命令列，並已有本機映像檔。

**00:16** 建立容器時加入 project 標籤。同一個值，就會歸入同一個專案。

**00:22** 這次只建立停止的測試容器，不會啟動虛擬機。

**00:33** 回到專案頁面，選擇 video tutorial。兩個容器已依標籤自動分組。

**00:40** 按更新，或使用 Command R。再按開啟容器，即可查看詳細資訊。

**00:47** 這是 Apple Container 的同步，不會直接接管 Docker Desktop 的容器。

**00:55** 在設定頁面找到自動清理。預設開啟，未使用保留期為七天。

**01:02** 使用右側的箭頭調整天數。這裡改成八天，再還原七天。

**01:08** 也可以關閉自動清理。這次不按立即清理，不刪除既有映像檔。

**01:17** 在映像檔頁面搜尋，選取映像檔，再按保留映像檔。

**01:23** 外部腳本會用到，或只存在本機的映像檔，建議先保留。

**01:29** 這次示範最後取消保留，還原原狀；取消後會重新給予完整保留期。

**01:39** 七天從首次觀測到未使用開始計算。App 開啟時，每小時檢查一次。

**01:46** 執行中或已停止容器、已登記專案、復原與手動保留的映像檔，都受到保護。

**01:54** App 關閉時不會清理，也無法觀測外部的短暫使用。

**02:01** 前往官網，下載一點一版安裝檔。詳細指令與三語教學，都在 GitHub。

**02:09** 目前採用臨時簽署，尚未經 Apple 公證。請依安裝教學操作。

## zh-Hans

**00:00** 用 Container Desk 一点一版，把命令行项目带回 App，整理不再使用的映像。

**00:10** 先确认使用 Apple Container 命令行，并已有本机映像。

**00:16** 创建容器时加入 project 标签。相同的值，就会归入同一个项目。

**00:22** 本次只创建停止的测试容器，不会启动虚拟机。

**00:33** 返回项目页面，选择 video tutorial。两个容器已按标签自动分组。

**00:40** 点击刷新，或使用 Command R。再点击打开容器，即可查看详细信息。

**00:47** 这是 Apple Container 的同步，不会直接接管 Docker Desktop 的容器。

**00:55** 在设置页面找到自动清理。默认开启，未使用保留期为七天。

**01:02** 用右侧箭头调整天数。这里改成八天，再恢复七天。

**01:08** 也可以关闭自动清理。本次不点击立即清理，不删除现有映像。

**01:17** 在映像页面搜索，选择映像，再点击保留映像。

**01:23** 外部脚本会用到，或只存在本机的映像，建议先保留。

**01:29** 本次演示最后取消保留，恢复原状；取消后会重新给予完整保留期。

**01:39** 七天从首次观测到未使用开始计算。App 开启时，每小时检查一次。

**01:46** 运行中或已停止容器、已登记项目、恢复与手动保留的映像，都受到保护。

**01:54** App 关闭时不会清理，也无法观测外部的短暂使用。

**02:01** 前往官网，下载一点一版安装文件。详细命令和三语教程都在 GitHub。

**02:09** 目前采用临时签名，尚未经过 Apple 公证。请按安装教程操作。

## en

**00:00** Container Desk 1.1 brings CLI projects into the app and helps manage unused images.

**00:10** Use the Apple Container CLI and an image already downloaded locally.

**00:16** Add the project label when creating containers. Matching values form one project.

**00:22** This demo creates stopped test containers; it does not start a VM.

**00:33** Open Projects and select video-tutorial. The two containers are grouped by their labels.

**00:40** Refresh, or press Command-R. Choose Open container to inspect its details.

**00:47** This sync uses Apple Container; it does not take over Docker Desktop containers.

**00:55** In Settings, automatic cleanup is enabled by default with seven-day retention.

**01:02** Use the arrows to adjust retention. We change seven days to eight, then restore seven.

**01:08** You can also disable cleanup. This recording does not invoke cleanup or delete existing images.

**01:17** Search on the Images page, select an image, and choose Keep image.

**01:23** Keep images needed by external scripts, especially those that exist only locally.

**01:29** The demo then removes the pin to restore the original state. Unpinning starts a full retention period.

**01:39** Seven days starts at first observed non-use. Checks run hourly while the app is open.

**01:46** Images used by running or stopped containers, registered projects, recovery records or pins are protected.

**01:54** Cleanup stops when the app is closed. Brief external use between observations may be missed.

**02:01** Download version 1.1.0 from the website. Commands and guides in three languages are on GitHub.

**02:09** The app is ad hoc signed and not Apple notarized. Follow the installation guide.
