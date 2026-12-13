# PDF Smart Router — 研究用 PoC

此專案仍是 **未完成的概念驗證**，不是可部署的 MIP 自動開啟工具。
Chrome 151+ MIME Handler 攔截進入 PDF Viewer 的 PDF；普通或未知檔案完整讀取後交還 Chrome。
含 `/MicrosoftIRMServices` 原始特徵的檔案只標為「疑似」並提供使用者**手動**下載按鈕。
不會自動下載、解密、修改、上傳 PDF，亦不會啟動 Windows 預設閱讀器。
**此字串不能證明 MIP 保護，也可能被偽造或藏於壓縮結構。** 未經官方 SDK 與真實測試樣本驗證，不得用於正式自動分流。

## 測試

**從 GitHub 下載離線 JSON、還原並逐項測試的完整 SOP：`docs/STEP-BY-STEP-TESTING.md`。**

在 `C:\Code\PDFSmartRouter` 執行 `node --test tests/*.test.js`。用 Chrome 151+ 於
`chrome://extensions` 載入 `extension` 資料夾並使用非機密 PDF 手動測試。
不得將真實 PDF、內部網址、憑證、帳號或測試日誌提交至 Git。
競爭的 PDF 擴充功能可能接管 PDF；不處理網站強制 attachment 下載。

## 離線搬移

執行 `scripts/Export-Project.ps1` 建立 `offline/PDFSmartRouter.json`；
將 JSON 與 `scripts/Restore-Project.ps1`（或其 offline 副本）帶至目標環境，依 `offline/README.md` 還原。
離線 JSON 與 SHA-256 校驗檔納入 Git；內容為明文 Base64，攜出前必須檢查隱私。

## 發布狀態

真實 MIP 偵測、Chrome 實際導覽、下載／開啟及企業內網驗收均未完成；禁止當作正式產品使用。