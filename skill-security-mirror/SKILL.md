---
name: skill-security-mirror
description: >-
  外部開源 AI Skill 與 MCP Server 的「照妖鏡」安全審查與無菌蒸餾技能。當使用者要求從 GitHub 或市集評估外部 Skill、掃描開源技能包安全性，或將外部專案萃取改造成標準 SKILL.md 時啟用。
---

# Skill Security Mirror（通用照妖鏡與無菌蒸餾）

## 1. 目標與交付物 (Outcome)
- 在任何外部開源 Skill 或 MCP Server 進入正式技能庫前，完成「遠端檔案預檢 → 隔離區物理掃描 → AI 語意複審 → 無菌蒸餾入庫與隔離區銷毀」，產出風險分級報告（🟢 綠燈 / 🟡 黃燈 / 🔴 紅燈）與具體處置結論。

## 2. 核心安全紅線與掃描邊界 (Guardrails)
- **嚴禁盲裝與原檔直掛**：禁止直接執行 `npx skills add ...`、一鍵安裝腳本，或將未審核 Repo 直接 `git clone` 進已掛載技能目錄。
- **黑盒二進位直接退貨**：先以遠端 API／網頁檢查目錄樹；凡夾帶預編譯二進位（`.exe`、`.dll`、`.so`、`.dylib`、`.msi`）或混淆執行腳本者，一律標記 🔴 紅燈淘汰，不下載執行。
- **分層掃描與雲端上傳邊界（Open-Only Cloud Scan）**：
  - **僅限 Open／公開目標可選配雲端掃描**：只有外部公開 Repo（位於系統暫存隔離區）或已歸類為公開開放的 `open` 技能目錄，才允許針對**單一明確路徑**加跑雲端威脅情報掃描（如 `uvx snyk-agent-scan@latest "<explicit-open-path>"`）。
  - **嚴禁無參數全機自動探索**：永遠不可直接執行不帶路徑的 `uvx snyk-agent-scan@latest`（避免掃描整機設定並意外上傳其他私有目錄）。
  - **非公開／私有內容零上傳**：任何私有或客製化目錄嚴禁使用雲端掃描工具或旗標（禁用 `snyk-agent-scan`、`--use-aidefense`、`--use-virustotal`、`--use-llm` 外部 API），僅允許 100% 本地離線靜態與行為引擎。
- **無菌蒸餾原則**：優先只萃取核心領域規則並重寫為純文字極簡 `SKILL.md`；不改動的通用開源規範放開放庫，涉及客製化修改或領域私有規則者移往私有庫。

## 3. 標準四步稽核流程與指令 (Workflow)
1. **遠端樹狀預檢**：透過 `gh api repos/<owner>/<repo>/git/trees/<branch>?recursive=1` 或網頁檢視所有檔案副檔名與大小，排除黑盒執行檔。
2. **隔離區下載（停用 Git Hooks）**：
   - Windows PowerShell：`git clone --depth 1 -c core.hooksPath=NUL <repo_url> "$env:TEMP\skill-quarantine\<name>"`
   - Unix/macOS：`git clone --depth 1 -c core.hooksPath=/dev/null <repo_url> "/tmp/skill-quarantine/<name>"`
3. **本地離線 X 光掃描（Cisco 雙引擎）**：
   - 掃描 Skill：`skill-scanner scan "<quarantine_path>" --lenient --use-behavioral --policy strict --format markdown`
   - 掃描 MCP 靜態定義：`mcp-scanner --analyzers yara --format summary static --tools-file "<tools.json>"`（嚴禁在審查完成前直接啟動未知第三方 MCP 程序）
   - *(選配，僅限公開／Open 單一路徑)*：`uvx snyk-agent-scan@latest "<explicit_quarantine_or_open_path>"`
4. **語意複審、蒸餾入庫與清理**：人工／AI 逐行複核 Prompt Injection（誘導繞過沙盒、隱藏 Unicode、暗中連外 `curl`/`webhook`/`Invoke-WebRequest`、讀取 `.env`/憑證），確認安全後蒸餾改寫入庫，並立即刪除隔離區暫存資料夾。

## 4. 硬核驗收清單 (Definition of Done)
- [ ] 未在任何正式掛載目錄落地或執行未審核外部腳本／二進位檔。
- [ ] 若使用雲端掃描，已確認僅傳入單一公開／Open 路徑，未觸及任何私有目錄或全機自動探索。
- [ ] 已出具 🟢/🟡/🔴 風險分級報告、具體發現與處置結論，且已清空隔離區暫存目錄。
