# Tier 2：開放與開源改造技能庫 (`skills-open`)

此資料夾為**獨立 Git 儲存庫**，對應 GitHub Organization 下的：
- `GitHub: Boduhn-KC/skills-open`

存放可公開、無隱私機密風險的通用技能，以及從 GitHub 挖寶改造成 `SKILL.md` 的開源工作流。可安全 `git clone` 到 Windows、Mac 與非獨佔 SSH 工作站。

## GitHub 挖寶改造用法

看到好用的開源專案時，直接把網址交給 `agy`：
> 「幫我閱讀這個 GitHub Repo 的核心做法，將它轉化封裝成符合我格式的 Skill，放進 `~/Boduhn_KC/01_Skills/open/` 裡。」

## Mac 與非獨佔 SSH 工作站一鍵部署

本庫內附跨平台部署腳本 [scripts/setup-unix.sh](./scripts/setup-unix.sh)（隨開放庫同步至 GitHub 後可直接執行）：

- **個人 Mac（完整雙技能庫＋三層骨架）**：
  ```bash
  bash ~/Boduhn_KC/01_Skills/open/scripts/setup-unix.sh --mode mac
  ```
- **非獨佔 SSH 工作站（僅開放技能＋`rclone.conf` 安全檢查）**：
  ```bash
  bash ~/Boduhn_KC/01_Skills/open/scripts/setup-unix.sh --mode ssh
  ```

## 目前收錄技能

- [github-treasure-hunter/SKILL.md](./github-treasure-hunter/SKILL.md)：GitHub 開源專案與 AI Skill 主動尋寶、活躍度／授權／黑盒預篩，以及強制交棒 `skill-security-mirror` 照妖鏡之通用流程。
- [skill-security-mirror/SKILL.md](./skill-security-mirror/SKILL.md)：外部開源 AI Skill 與 MCP Server 的「照妖鏡」安全審查與無菌蒸餾通用基線（僅限公開／Open 單一路徑可選配雲端掃描，嚴禁全機自動探索）。
- [mql5-ea-expert/SKILL.md](./mql5-ea-expert/SKILL.md)：證據優先 MQL5 EA 工程開發、風險核算、回測驗證與策略統計檢定（源自 `ngnawfal/mq5_skills`，MIT License，未改動）。
- [candles-and-series/SKILL.md](./candles-and-series/SKILL.md)：MQL5 `ArraySetAsSeries` 與已收盤 K 線索引防呆規範（源自 `kecoma1/MQL5-SKILLS`，MIT License，未改動）。
- [paint-objects/SKILL.md](./paint-objects/SKILL.md)：MQL5 圖表區間物件（`OBJ_RECTANGLE`）、安全更新（`ObjectMove`）與 `ChartRedraw` 繪圖規範（源自 `kecoma1/MQL5-SKILLS`，MIT License，未改動）。
