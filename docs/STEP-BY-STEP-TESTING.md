# 從 GitHub JSON 離線還原至 PoC 測試：逐步操作

> 版本 0.1.0：這是**未驗收的 PoC**，不是可部署的 MIP 自動開啟產品。
> 僅使用獲准的非機密檔案；不要把公司的 PDF、內部網址、帳號或測試結果提交 Git。

## 0. 準備

目標環境需 Windows PowerShell 5.1；要做瀏覽器測試需 Chrome 151 以上；
要做 Node 單元測試才需要 Node.js。還原本身不需 Git、Node、網路或系統管理員權限。
執行 PowerShell 腳本需符合公司執行政策；如果被阻擋，請請管理員核准，**勿自行繞過政策**。

## 1. 從 Private GitHub Repository 下載

以獲授權的帳號在瀏覽器開啟專案的 Private Repository，在 `main` 分支的 `offline` 目錄
分別取得以下**同一版本**的檔案，存至例如 `C:\PDFSmartRouter-Package`：

```text
C:\PDFSmartRouter-Package\PDFSmartRouter.json
C:\PDFSmartRouter-Package\Restore-Project.ps1
C:\PDFSmartRouter-Package\SHA256SUMS.txt
```

可下載整個 Repository ZIP，解壓後取出 `offline` 中這三個檔案；**不要把 GitHub 網頁的 HTML
當作 JSON 下載**。確保副檔名正確，不要從不可信的來源執行腳本。若 ZIP 已含完整原始碼，
依然可以用這三個檔案測試 JSON 還原；不需 `git clone`。

## 2. 先驗證封包雜湊

在 PowerShell 執行（兩行 hash 應完全一致）：

```powershell
$p = 'C:\PDFSmartRouter-Package'
(Get-FileHash -LiteralPath "$p\PDFSmartRouter.json" -Algorithm SHA256).Hash.ToLowerInvariant()
(Get-Content -LiteralPath "$p\SHA256SUMS.txt" -Raw).Split(' ')[0]
```

此比對只證明 JSON 與校驗檔一致；若兩者來自同一個不可信管道，**不能**證明發行者身分。
建議透過獨立可信管道核對雜湊。JSON 內容是明文 Base64，不是加密。

## 3. 不寫入檔案的內容驗證

```powershell
& 'C:\PDFSmartRouter-Package\Restore-Project.ps1' `
  -Source 'C:\PDFSmartRouter-Package\PDFSmartRouter.json' `
  -Destination 'C:\PDFSmartRouter-FromJSON' -VerifyOnly
```

預期顯示 `Verified ... files and ... directories.`；若報錯，**停止操作**。

## 4. 在新目錄還原

`C:\PDFSmartRouter-FromJSON` **必須尚不存在**，腳本不會覆蓋既有檔案。

```powershell
& 'C:\PDFSmartRouter-Package\Restore-Project.ps1' `
  -Source 'C:\PDFSmartRouter-Package\PDFSmartRouter.json' `
  -Destination 'C:\PDFSmartRouter-FromJSON'
Test-Path -LiteralPath 'C:\PDFSmartRouter-FromJSON\extension\manifest.json'
Test-Path -LiteralPath 'C:\PDFSmartRouter-FromJSON\docs\STEP-BY-STEP-TESTING.md'
```

兩個 `Test-Path` 應顯示 `True`。不要在目標根目錄已存在時重跑；另選全新的路徑即可。
封包不包含 `.git` 歷史或 JSON 自身，但包含來源程式、文件、測試與匯出／還原工具。

## 5. 來源與還原檔案一致性（可選）

若手邊同時有 GitHub ZIP 解壓後的原始專案，可逐一比對檔案 SHA-256。
注意封包刻意不包含 `.git`、`offline/PDFSmartRouter.json`、`offline/SHA256SUMS.txt`。
只有 JSON 時，可用 `-VerifyOnly` 對封包每個檔案的雜湊做驗證，但無法藉此確認發布者。

## 6. 執行自動測試（需 Node.js）

```powershell
node --version
node --test 'C:\PDFSmartRouter-FromJSON\tests\detector.test.js'
node --check 'C:\PDFSmartRouter-FromJSON\extension\detector.js'
node --check 'C:\PDFSmartRouter-FromJSON\extension\handler.js'
```

預期 `tests 3`、`pass 3`、`fail 0`，語法檢查結束碼為 0。
這些單元測試只檢查分類函式，**無法證明 MIP PDF 被正確辨識**，也不等於 Chrome 實測。

## 7. 在 Chrome 手動測試一般 PDF（需 Chrome 151+）

1. 在 Chrome 網址列輸入 `chrome://settings/help`，確認版本至少 151。
2. 在 `chrome://settings/content/pdfDocuments` 確認設定為「在 Chrome 中開啟 PDF」。
   若企業政策鎖定、無法修改，記錄此測試為 BLOCKED；不要擅自變更政策。
3. 確認沒有其他擴充功能接手 PDF；若有，先在**獲允許的測試 Profile**停用衝突項目。
4. 前往 `chrome://extensions`，開啟開發人員模式，按「載入未封裝項目」。
5. 選擇 `C:\PDFSmartRouter-FromJSON\extension`（不是專案根目錄）；確認沒有 manifest 錯誤。
6. 在測試網站開啟**獲准的非機密一般 PDF**，網站須以 Chrome 可預覽的 PDF 回應，
   而不是強制下載 attachment。也可用自己的本機非機密 PDF 測試，但結果需分開記錄。
7. 預期結果：Chrome 原生 PDF Viewer 顯示 PDF，且 `chrome://downloads` **沒有新增該檔案**。
8. 若未預期開啟，於 `chrome://extensions` 該擴充功能的「錯誤」記錄現象，
   不記錄企業文件名稱、網址或實際檔案內容到 Git。

> 本專案未實際完成上述 Chrome GUI 測試；以上為待執行步驟，不能視為 PASS。

## 8. 疑似 IRM／MIP 情境（僅限核准樣本）

1. 使用**經核准、沒有機密內容**且真實受到 MIP 保護的 PDF 測試。
2. 若出現「疑似 Microsoft IRM 特徵」頁面，可選「手動下載」或「改用 Chrome 開啟」。
3. 下載後由使用者手動操作 Windows 開啟 PDF；本版**不會**自動呼叫預設閱讀器。
4. 若直接回到 Chrome，不代表沒有 MIP：字串掃描不可靠；也可能被偽造導致誤報。
5. 以 Microsoft 官方 MIP SDK 的保護狀態為對照，另測標籤但未加密與一般密碼 PDF。
   未取得真實核准樣本與 SDK 對照前，記為 **BLOCKED**，不可宣稱產品驗收通過。
6. 測完後可於 `chrome://extensions` 移除 PoC；不需修改 Windows PDF 預設程式。

## 9. 開發環境重新匯出（可選）

在已還原的專案中執行：

```powershell
& 'C:\PDFSmartRouter-FromJSON\scripts\Test-Privacy.ps1' `
  -Root 'C:\PDFSmartRouter-FromJSON'
& 'C:\PDFSmartRouter-FromJSON\scripts\Export-Project.ps1' `
  -Root 'C:\PDFSmartRouter-FromJSON'
```

輸出為 `C:\PDFSmartRouter-FromJSON\offline\PDFSmartRouter.json` 及 `SHA256SUMS.txt`。
掃描為啟發式，**不能保證**查出所有秘密；發布前仍需人工審查。

## 10. 驗收狀態與故障排查

- `docs/TEST-REPORT.md` 記錄哪些測試已實際通過、哪些仍為 BLOCKED。
- 如果安裝時提示其他 PDF 擴充功能衝突，先在隔離 Profile 測試，勿改企業正式設定。
- 若 PowerShell 提示目的目錄已存在，選另一個全新的目的路徑。
- 若驗證顯示 SHA-256 不符，不要還原；重新從可信管道取得同一版本全部檔案。
- 目前沒有 Native Host、沒有真正 MIP 保護判定、沒有下載後自動開啟；不得當生產版部署。