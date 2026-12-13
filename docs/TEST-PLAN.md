# 測試計畫

1. Node 單元測試：正常 PDF、偽裝檔、IRM 候選、一般 PDF 密碼保護。
2. PowerShell 5.1：匯出、VerifyOnly、空目錄還原、逐檔 SHA-256 比對、損壞內容拒絕。
3. Chrome GUI：未安裝其他 PDF Handler，載入擴充功能，驗證一般 PDF 原生預覽且無下載。
4. 經核准的非機密 MIP 與標籤未加密樣本：對比官方 MIP SDK 保護狀態。
5. 正式版 Native Host：下載完成、Windows 預設程式、異常、循環及多檔案測試。

任何未實際完成的項目不得標為通過。缺少真實 MIP 樣本時標記 BLOCKED。