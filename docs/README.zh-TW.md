# 開發環境切換工具

跨平台的開發環境 hosts 設定切換工具，讓你不用每次都手動編輯 hosts 檔案。

**支援平台：** Windows、macOS、Linux

## 🌐 各語系說明

- [English](../README.md)
- [繁體中文](README.zh-TW.md)

---

## 功能特色

- 🚀 一鍵切換啟用/停用狀態
- 🔧 透過 `.env` 檔案彈性配置環境
- 📦 支援每個環境配置多個域名
- 🎯 動態環境偵測 - 自動發現所有已設定的環境
- ⚡ 支援自訂環境名稱（不限於 dev/stage/prod）
- 💡 互動式選單或命令列參數

## 快速開始

### 1. 初始設定

```bash
# 複製範例設定檔
copy .env.example .env    # Windows
cp .env.example .env      # Mac/Linux

# 編輯 .env 並填入實際的域名
notepad .env              # Windows
nano .env                 # Mac/Linux
```

### 2. 使用方式

#### Windows 使用者

**方法一：互動式選單（推薦）**
- 右鍵點擊 `toggle-env.bat` → 以系統管理員身分執行
- 從選單中選擇你的環境
- 完成！

**方法二：命令列參數**
```cmd
# 以系統管理員身分執行
toggle-env.bat dev
toggle-env.bat stage
toggle-env.bat prod
```

**方法三：建立捷徑（最方便）**

建立捷徑以快速存取：

1. 對 `toggle-env.bat` 右鍵 → 建立捷徑
2. 捷徑右鍵 → 內容 → 進階
3. 勾選「**以系統管理員身分執行**」
4. 可以改個好記的名字，例如「🔄 Toggle Dev」
5. 放到桌面或釘選到工作列

你可以建立多個捷徑，在「目標」欄位中加入不同的參數：
```
C:\path\to\toggle-env.bat dev
C:\path\to\toggle-env.bat stage
C:\path\to\toggle-env.bat prod
```

設定完成後，只要**雙擊捷徑**就能快速切換環境！

#### Mac / Linux 使用者

**方法一：互動式選單（推薦）**
```bash
# 第一次使用需要給予執行權限
chmod +x toggle-env.sh

# 使用 sudo 執行
sudo ./toggle-env.sh
```

**方法二：命令列參數**
```bash
sudo ./toggle-env.sh dev
sudo ./toggle-env.sh stage
sudo ./toggle-env.sh prod
```

**方法三：全域安裝（可選）**
```bash
# 複製到系統路徑，可以在任何地方使用
sudo cp toggle-env.sh /usr/local/bin/toggle-env
sudo chmod +x /usr/local/bin/toggle-env

# 現在可以在任何地方使用
sudo toggle-env dev
```

## 設定說明

### .env 檔案結構

腳本會自動偵測 `.env` 中定義的所有環境。只要遵循格式：`<環境名稱>_DOMAINS=域名1,域名2,域名3`

**基本範例（單一環境）**
```env
# 只有開發環境
DEV_DOMAINS=ece.example-dev.net,api.example-dev.net
```

**完整範例（多個環境）**
```env
# 開發環境
DEV_DOMAINS=ece.example-dev.net,api.example-dev.net,admin.example-dev.net

# 測試環境
STAGE_DOMAINS=ece.example-stage.net,api.example-stage.net

# 正式環境
PROD_DOMAINS=ece.example.net,api.example.net
```

**自訂環境名稱**
```env
# 你可以使用任何環境名稱！
LOCAL_DOMAINS=localhost.dev
DEV_DOMAINS=dev.example.net
QA_DOMAINS=qa.example.net
UAT_DOMAINS=uat.example.net
STAGE_DOMAINS=stage.example.net
PROD_DOMAINS=example.net
```

### 運作原理

腳本會切換 hosts 檔案中的項目：
- **停用狀態**：`# 127.0.0.1 ece.example-dev.net`（已註解）
- **啟用狀態**：`127.0.0.1 ece.example-dev.net`（未註解）

## 檔案結構

```
hosts-toggle/
├── toggle-env.bat       # Windows：批次檔，用來啟動 PowerShell 腳本
├── toggle-env.ps1       # Windows：主要邏輯腳本
├── toggle-env.sh        # Mac/Linux：適用於 Unix-like 系統的 Bash 腳本
├── .env                 # 你的實際設定（不進 git）
├── .env.example         # 設定範本（進 git）
├── .gitignore           # Git 忽略檔案
├── LICENSE              # MIT 授權條款
├── README.md            # 說明文件（英文）
└── docs/
    └── README.zh-TW.md  # 說明文件（繁體中文）
```

## 執行結果範例

### 情境 1：單一環境
```
========================================
   Dev Environment Toggle Script
========================================

Available environments:
  1. DEV
  Q. Quit

Enter your choice (1-1, Q): 1

========================================
   Environment: DEV
========================================
Domains: ece.example-dev.net, api.example-dev.net

Current Status: [OFF] All Disabled
Action: Enabling...

[SUCCESS] DEV environment is now ENABLED

========================================
```

### 情境 2：多個環境
```
========================================
   Dev Environment Toggle Script
========================================

Available environments:
  1. DEV
  2. STAGE
  3. PROD
  Q. Quit

Enter your choice (1-3, Q): 2

========================================
   Environment: STAGE
========================================
Domains: ece.example-stage.net, api.example-stage.net

Current Status: [ON] All Enabled
Action: Disabling...

[SUCCESS] STAGE environment is now DISABLED

========================================
```

## 注意事項

- ⚠️ **必須以系統管理員身分執行** - 否則無法修改 hosts 檔案
- ⚠️ 腳本會自動新增不存在的項目（預設為停用狀態）
- ⚠️ 同一環境的所有域名會一起切換
- ⚠️ 請確保 hosts 檔案中的格式正確：
  - 啟用：`127.0.0.1 ece.example-dev.net`
  - 停用：`# 127.0.0.1 ece.example-dev.net`

## 疑難排解

### 問題：權限錯誤
**解決方式**：請確認是否以系統管理員身分執行批次檔

### 問題：找不到環境
**解決方式**：檢查 `.env` 檔案格式是否正確：`<環境名稱>_DOMAINS=...`

### 問題：PowerShell 執行原則錯誤
**解決方式**：腳本已使用 `-ExecutionPolicy Bypass` 參數，應該不會被阻擋

### 問題：沒有偵測到環境
**解決方式**：確認 `.env` 檔案中至少有一行符合 `*_DOMAINS=...` 格式

## Git 整合

儲存庫設定為保持配置私密：

```gitignore
# .gitignore
.env                # 你的實際設定（被忽略）
!.env.example       # 給其他開發者的範本（被追蹤）
```

**團隊協作：**
1. 只將 `.env.example` 和腳本提交到 git
2. 團隊成員 clone 儲存庫後建立自己的 `.env` 檔案
3. 每個開發者可以配置自己的域名而不影響他人

## 系統需求

### Windows
- Windows 10/11
- PowerShell 5.0 或更新版本（Windows 10/11 內建）
- 系統管理員權限

### Mac
- macOS 10.10 或更新版本
- Bash shell（內建）
- sudo 權限

### Linux
- 任何現代 Linux 發行版
- Bash shell（內建）
- sudo 權限

## 授權條款

本專案採用 MIT License 授權 - 詳見 [LICENSE](../LICENSE) 檔案。
