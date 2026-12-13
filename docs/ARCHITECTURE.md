# 架構與限制

Chrome 151+ `mime_types_handler` → 單次讀取 PDF stream → 實驗性字串掃描 →
一般／未知：`abortAndFallbackToNativeHandler()`；候選：顯示手動操作頁面。
純擴充功能的背景下載完成事件無法使用需 user gesture 的 `downloads.open()` 自動開啟。
Phase B 若經驗證有必要，加入 Native Messaging Host 與官方 MIP SDK；不以字串搜尋替代 SDK 判斷。

參考：Chrome MIME Handler https://developer.chrome.com/docs/extensions/reference/api/mimeHandler
Chrome Downloads https://developer.chrome.com/docs/extensions/reference/api/downloads
Microsoft MIP SDK https://learn.microsoft.com/en-us/information-protection/develop/concept-handler-file-status-cpp