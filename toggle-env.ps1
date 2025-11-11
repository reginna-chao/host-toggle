param(
    [Parameter(Mandatory=$false)]
    [string]$Environment
)

# Read .env file
$envFile = Join-Path $PSScriptRoot ".env"

if (-not (Test-Path $envFile)) {
    Write-Host "[ERROR] .env file not found!" -ForegroundColor Red
    Write-Host "Please create a .env file based on .env.example"
    Write-Host ""
    Read-Host "Press Enter to exit"
    exit 1
}

# Parse .env file
$config = @{}
Get-Content $envFile | ForEach-Object {
    if ($_ -match '^\s*([^#][^=]*?)\s*=\s*(.+?)\s*$') {
        $config[$matches[1]] = $matches[2]
    }
}

# Automatically detect all environments (look for *_DOMAINS settings)
$availableEnvironments = @()
foreach ($key in $config.Keys) {
    if ($key -match '^(.+)_DOMAINS$') {
        $envName = $matches[1].ToLower()
        $availableEnvironments += $envName
    }
}

# Sort environments (prioritize dev, stage, prod)
$envOrder = @('dev', 'stage', 'prod')
$sortedEnvironments = $availableEnvironments | Sort-Object {
    $index = $envOrder.IndexOf($_)
    if ($index -ge 0) { $index } else { 999 }
}

if ($sortedEnvironments.Count -eq 0) {
    Write-Host "[ERROR] No environment found in .env file!" -ForegroundColor Red
    Write-Host "Please add environment settings like DEV_DOMAINS, STAGE_DOMAINS, etc."
    Write-Host ""
    Read-Host "Press Enter to exit"
    exit 1
}

# If no environment parameter provided, show interactive menu
if (-not $Environment) {
    Write-Host "========================================"
    Write-Host "   Dev Environment Toggle Script"
    Write-Host "========================================"
    Write-Host ""
    Write-Host "Available environments:"
    
    $menuIndex = 1
    $menuMap = @{}
    
    foreach ($env in $sortedEnvironments) {
        Write-Host "  $menuIndex. $($env.ToUpper())"
        $menuMap[$menuIndex.ToString()] = $env
        $menuIndex++
    }
    
    Write-Host "  Q. Quit"
    Write-Host ""
    
    $choice = Read-Host "Enter your choice (1-$($sortedEnvironments.Count), Q)"
    
    if ($choice.ToUpper() -eq 'Q') {
        exit 0
    }
    
    if ($menuMap.ContainsKey($choice)) {
        $Environment = $menuMap[$choice]
    } else {
        Write-Host "[ERROR] Invalid choice!" -ForegroundColor Red
        Read-Host "Press Enter to exit"
        exit 1
    }
    
    Write-Host ""
}

# Validate if selected environment exists
$Environment = $Environment.ToLower()
if ($Environment -notin $sortedEnvironments) {
    Write-Host "[ERROR] Environment '$Environment' not found in .env file!" -ForegroundColor Red
    Write-Host "Available environments: $($sortedEnvironments -join ', ')"
    Write-Host ""
    Read-Host "Press Enter to exit"
    exit 1
}

# Get domain configuration for the selected environment
$envKey = "${Environment}_DOMAINS".ToUpper()
$domainsStr = $config[$envKey]

if ([string]::IsNullOrWhiteSpace($domainsStr)) {
    Write-Host "[ERROR] $envKey is empty in .env file!" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

# Split domains by comma and trim whitespace
$domains = $domainsStr -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' }

if ($domains.Count -eq 0) {
    Write-Host "[ERROR] No valid domains found for $envKey!" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

# Main logic
$hostsPath = "C:\Windows\System32\drivers\etc\hosts"
$content = Get-Content $hostsPath

Write-Host "========================================"
Write-Host "   Environment: $($Environment.ToUpper())" -ForegroundColor Cyan
Write-Host "========================================"
Write-Host "Domains: $($domains -join ', ')"
Write-Host ""

# Check current status of all domains
$allEnabled = $true
$allDisabled = $true

foreach ($domain in $domains) {
    $commentedPattern = "# 127\.0\.0\.1 $([regex]::Escape($domain))"
    $enabledPattern = "^127\.0\.0\.1 $([regex]::Escape($domain))"
    
    $hasCommented = $content -match $commentedPattern
    $hasEnabled = $content -match $enabledPattern
    
    if (-not $hasEnabled) { $allEnabled = $false }
    if (-not $hasCommented) { $allDisabled = $false }
}

# Perform toggle operation
if ($allDisabled) {
    # Currently disabled - enable all domains
    Write-Host "Current Status: [OFF] All Disabled"
    Write-Host "Action: Enabling..."
    Write-Host ""
    
    foreach ($domain in $domains) {
        $commentedPattern = "# 127\.0\.0\.1 $([regex]::Escape($domain))"
        if ($content -match $commentedPattern) {
            $content = $content -replace $commentedPattern, "127.0.0.1 $domain"
        } else {
            # If entry doesn't exist, add it as enabled
            $content += "127.0.0.1 $domain"
        }
    }
    
    $content | Out-File -FilePath $hostsPath -Encoding ASCII -Force
    Write-Host "[SUCCESS] $($Environment.ToUpper()) environment is now ENABLED" -ForegroundColor Green
    
} elseif ($allEnabled) {
    # Currently enabled - disable all domains
    Write-Host "Current Status: [ON] All Enabled"
    Write-Host "Action: Disabling..."
    Write-Host ""
    
    foreach ($domain in $domains) {
        $enabledPattern = "^127\.0\.0\.1 $([regex]::Escape($domain))"
        $content = $content -replace $enabledPattern, "# 127.0.0.1 $domain"
    }
    
    $content | Out-File -FilePath $hostsPath -Encoding ASCII -Force
    Write-Host "[SUCCESS] $($Environment.ToUpper()) environment is now DISABLED" -ForegroundColor Yellow
    
} else {
    # Mixed status - enable all domains
    Write-Host "Current Status: [MIXED]"
    Write-Host "Action: Enabling all..."
    Write-Host ""
    
    foreach ($domain in $domains) {
        $commentedPattern = "# 127\.0\.0\.1 $([regex]::Escape($domain))"
        $enabledPattern = "^127\.0\.0\.1 $([regex]::Escape($domain))"
        
        $hasCommented = $content -match $commentedPattern
        $hasEnabled = $content -match $enabledPattern
        
        if ($hasCommented) {
            $content = $content -replace $commentedPattern, "127.0.0.1 $domain"
        } elseif (-not $hasEnabled) {
            $content += "127.0.0.1 $domain"
        }
    }
    
    $content | Out-File -FilePath $hostsPath -Encoding ASCII -Force
    Write-Host "[SUCCESS] $($Environment.ToUpper()) environment is now ENABLED" -ForegroundColor Green
}

Write-Host ""
Write-Host "========================================"
