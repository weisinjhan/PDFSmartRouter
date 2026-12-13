# 離線還原

交付時將本目錄的 `PDFSmartRouter.json` 與 `Restore-Project.ps1` 複製到目標 Windows 電腦。
在允許執行本機腳本的 PowerShell 5.1 執行：

```powershell
.\Restore-Project.ps1 -Source .\PDFSmartRouter.json -Destination C:\PDFSmartRouter
```

先驗證：` .\Restore-Project.ps1 -Source .\PDFSmartRouter.json -Destination C:\PDFSmartRouter -VerifyOnly `。
目標目錄必須不存在；不需要 Git、Node、網路連線或系統管理員權限。
Base64 不具保密性。SHA-256 只能檢查單檔損壞；請使用可信管道核對封包來源。