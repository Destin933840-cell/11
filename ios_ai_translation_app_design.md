# iOS AI 串聯自動翻譯 App 設計（英／泰／越／中）

## 1. 產品目標
打造一個 iOS App，使用者輸入任一語言（英文、泰文、越文、中文）後，系統可自動辨識來源語言，並一鍵輸出其餘三種語言翻譯結果。

---

## 2. 核心功能
1. **自動語言辨識**：輸入文字後，先判斷來源語言。
2. **多語同步翻譯**：同時輸出 EN / TH / VI / ZH 四語卡片。
3. **語音輸入與朗讀**：支援 Speech-to-Text（輸入）與 Text-to-Speech（播放翻譯）。
4. **翻譯歷史與收藏**：可快速重用常用句。
5. **離線備援**：網路不可用時，切換到本地簡易翻譯模型（可選）。

---

## 3. 建議系統架構

### App 架構（iOS）
- **UI 層**：SwiftUI
- **狀態管理**：MVVM（ObservableObject + async/await）
- **資料儲存**：Core Data 或 SQLite（歷史紀錄、收藏）
- **語音能力**：Apple Speech framework + AVSpeechSynthesizer

### 後端服務（建議）
- **API Gateway**：統一入口與驗證（JWT / API Key）
- **Language Detection Service**：語言辨識
- **Translation Orchestrator**：串聯多模型，負責重試與回退
- **Provider Adapter**：封裝不同翻譯 AI（OpenAI / Google / Azure / 自建）
- **Cache 層**：Redis 快取熱門句（降低成本與延遲）
- **Log & Metrics**：監控成功率、延遲、成本

---

## 4. 翻譯流程（串聯 AI）
1. 使用者輸入文字。
2. 呼叫 `detectLanguage(text)` 得到來源語言。
3. 建立目標語言清單（排除來源語言）。
4. 平行呼叫 `translate(text, source, target)`。
5. 若主要模型失敗，啟用備援模型重試（最多 2 次）。
6. 回傳四語結果並寫入歷史。

> 建議：把每一個翻譯供應商做成 Adapter，Orchestrator 只依賴介面，不綁定單一廠商。

---

## 5. API 設計範例

### `POST /v1/translate/multi`

Request:
```json
{
  "text": "Where is the station?",
  "source": "auto",
  "targets": ["en", "th", "vi", "zh-TW"]
}
```

Response:
```json
{
  "detectedSource": "en",
  "translations": {
    "th": "สถานีอยู่ที่ไหน",
    "vi": "Nhà ga ở đâu?",
    "zh-TW": "車站在哪裡？"
  },
  "latencyMs": 420
}
```

---

## 6. iOS 畫面規劃
1. **首頁翻譯頁**
   - 輸入框（文字/語音）
   - 「自動辨識」來源語
   - 四語翻譯卡片（可複製、播放）
2. **歷史頁**
   - 最近翻譯清單
   - 搜尋與收藏
3. **設定頁**
   - 偏好語言
   - 語速、字體大小
   - 隱私與資料清除

---

## 7. 資安與隱私
- 傳輸使用 HTTPS + Certificate Pinning（可選）。
- 敏感資料（token、使用者偏好）存放 Keychain。
- 日誌脫敏（不紀錄完整原文或個資）。
- 提供「不保留歷史」模式。

---

## 8. 成本與效能優化
1. 相同句子 + 相同語對先查快取。
2. 長句切段後並行翻譯，再做後處理拼接。
3. 設定超時與降級策略（例如 1.5 秒未回應即切備援）。
4. 對高頻語句建立術語庫（glossary）提升一致性。

---

## 9. MVP 開發里程碑（8 週）
- **第 1-2 週**：UI 原型 + 基礎翻譯 API 串接
- **第 3-4 週**：多語同步翻譯 + 歷史紀錄
- **第 5-6 週**：語音輸入/朗讀 + 快取 + 監控
- **第 7 週**：備援模型、錯誤處理、壓測
- **第 8 週**：TestFlight 測試與上架準備

---

## 10. 你可以直接採用的技術組合
- **iOS**：SwiftUI + Combine/async-await + CoreData
- **Backend**：FastAPI / Node.js (NestJS)
- **AI 翻譯**：OpenAI + 備援供應商（Google/Azure）
- **部署**：AWS ECS / GCP Cloud Run
- **監控**：Prometheus + Grafana / Datadog

如果你要，我下一步可以直接給你：
1. iOS SwiftUI 專案目錄結構
2. `TranslationService` 介面與實作範例
3. 可直接跑的後端 FastAPI 範本（含 multi-translate API）
