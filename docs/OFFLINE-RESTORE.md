# 離線封裝

執行 `scripts/Export-Project.ps1` 匯出 JSON；`scripts/Restore-Project.ps1` 會拒絕
不安全的相對路徑、重複路徑、損毀檔案、存在的目標目錄。
資料格式：`schemaVersion: 1`、`projectName`、`directories: string[]`、
`files: {path, size, sha256, contentBase64}[]`。所有路徑為 `/` 分隔的相對路徑；
不含 `.git`、原始 PDF、秘密檔、生成的 JSON。本格式不含 Git history。
請與 `offline/README.md` 一起閱讀，並在可信管道核對發行檔 SHA-256。