# 讀取 .env 檔案
$envFile = Join-Path $PSScriptRoot ".env"

if (-not (Test-Path $envFile)) {
    Write-Host "[ERROR] .env file not found!" -ForegroundColor Red
    Write-Host "Please create a .env file with the following content:" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "DEV_DOMAIN=your-domain.net"
    Write-Host ""
    Write-Host "Press any key to exit..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit 1
}

# 解析 .env 檔案
$config = @{}
Get-Content $envFile | ForEach-Object {
    if ($_ -match '^\s*([^#][^=]*?)\s*=\s*(.+?)\s*$') {
        $config[$matches[1]] = $matches[2]
    }
}

# 取得域名設定
$devDomain = $config['DEV_DOMAIN']

if ([string]::IsNullOrWhiteSpace($devDomain)) {
    Write-Host "[ERROR] DEV_DOMAIN not found in .env file!" -ForegroundColor Red
    Write-Host "Press any key to exit..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit 1
}

# 主邏輯
$hostsPath = "C:\Windows\System32\drivers\etc\hosts"
$content = Get-Content $hostsPath

Write-Host "========================================"
Write-Host "   Dev Environment Toggle Script"
Write-Host "========================================"
Write-Host "Domain: $devDomain" -ForegroundColor Cyan
Write-Host ""

# 使用變數進行匹配
$commentedPattern = "# 127\.0\.0\.1 $([regex]::Escape($devDomain))"
$enabledPattern = "^127\.0\.0\.1 $([regex]::Escape($devDomain))"

$hasCommented = $content -match $commentedPattern
$hasEnabled = $content -match $enabledPattern

if ($hasCommented) {
    Write-Host "Current Status: [OFF] Disabled"
    Write-Host "Action: Enabling..."
    Write-Host ""
    
    $newContent = $content -replace $commentedPattern, "127.0.0.1 $devDomain"
    $newContent | Out-File -FilePath $hostsPath -Encoding ASCII -Force
    
    Write-Host "[SUCCESS] Dev environment is now ENABLED" -ForegroundColor Green
} 
elseif ($hasEnabled) {
    Write-Host "Current Status: [ON] Enabled"
    Write-Host "Action: Disabling..."
    Write-Host ""
    
    $newContent = $content -replace $enabledPattern, "# 127.0.0.1 $devDomain"
    $newContent | Out-File -FilePath $hostsPath -Encoding ASCII -Force
    
    Write-Host "[SUCCESS] Dev environment is now DISABLED" -ForegroundColor Yellow
} 
else {
    Write-Host "[INFO] Entry not found. Adding new entry (disabled by default)..."
    Write-Host ""
    
    $content += "# 127.0.0.1 $devDomain"
    $content | Out-File -FilePath $hostsPath -Encoding ASCII -Force
    
    Write-Host "[SUCCESS] Entry added to hosts file (disabled)" -ForegroundColor Green
    Write-Host "Run this script again to enable it."
}

Write-Host ""
Write-Host "========================================"