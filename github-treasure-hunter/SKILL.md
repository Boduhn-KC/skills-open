---
name: github-treasure-hunter
description: >-
  GitHub 開源專案與 AI Skill 的「百寶箱／藏寶圖」主動尋寶技能。當使用者想找免費開源替代工具、搜尋 GitHub Trending／Awesome 清單或現成 SKILL.md、篩選高品質開源專案，並準備銜接照妖鏡安全審查時啟用。
---

# GitHub Treasure Hunter（主動尋寶與照妖鏡交棒）

## 1. 目標與交付物 (Outcome)
- 依使用者的白話痛點，從 GitHub 精準檢索、過濾並產出 **Top 3 候選開源專案／Skill 比較表**（含活躍度、授權、適用形態與初步風險預警），在使用者選定目標後**強制交棒給 `skill-security-mirror` 進行隔離安檢與無菌蒸餾**。

## 2. 尋寶紅線與篩選護欄 (Guardrails)
- **全程唯讀、嚴禁提前落地**：尋寶階段只透過 `gh` API／搜尋指令或網頁檢索評估；**嚴禁**提前 `git clone` 進已掛載技能目錄、嚴禁執行任何一鍵安裝指令（`npx`、`pip install`、`curl | bash`）或下載執行檔。
- **品質與衛生濾網**：
  - **活躍度**：優先挑選近 12 個月仍有提交或 Release 的專案；若已歸檔（Archived）或超過 18 個月未更新須明確標註淘汰或警告。
  - **授權清晰**：優先 `MIT`、`Apache-2.0`、`BSD` 等寬鬆開源授權；無授權（No License）或強傳染性授權須明確提醒。
  - **黑盒預警**：透過遠端檔案樹預覽（`gh api repos/<owner>/<repo>/git/trees/<branch>?recursive=1`）提前標記夾帶預編譯二進位（`.exe`、`.dll`、`.so`、`.dylib`、`.msi`）或混淆安裝腳本的高風險專案。
  - **純對話 vs 工具依賴標記**：標明該寶藏屬於「純思考／工作流方法（可無依賴蒸餾為純文字 Skill，斷網內網也可用）」還是「需外部 CLI／套件輔助」。

## 3. 檢索入口與標準流程 (Workflow)
1. **多路檢索**：視需求組合使用 `gh search repos`、`gh search code "filename:SKILL.md <keyword>"`、GitHub Trending 與 `awesome-*` 清單，將使用者的中文痛點轉為精準英文關鍵字與主題標籤（如 `topic:agent-skills`）。
2. **產出 Top 3 決策比較表**：固定列出「專案與連結、星星與最近更新、開源授權、核心價值／取代什麼付費工具、形態（純對話 vs CLI）、初步風險燈號」，並給出單一首選建議。
3. **強制交棒照妖鏡**：使用者點選候選專案後，**禁止直接安裝或照搬原檔**，立即切換／呼叫 `skill-security-mirror` 走完「隔離區下載（停用 Git Hooks）→ 離線掃描 → 語意複審 → 無菌蒸餾入庫與清理」。

## 4. 硬核驗收清單 (Definition of Done)
- [ ] 尋寶全程保持唯讀，未在系統執行外部腳本或將未審核檔案寫入正式技能目錄。
- [ ] Top 3 候選皆已核實真實存在（非捏造連結），並標明活躍度、授權、黑盒預檢與蒸餾形態。
- [ ] 明確提示使用者挑選目標後將自動交由 `skill-security-mirror` 審查，不誘導直接盲裝。
