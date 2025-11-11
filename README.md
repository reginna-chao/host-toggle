# Dev Environment Toggle Script

A cross-platform tool to quickly toggle development environment hosts settings without manually editing the hosts file every time.

**Supported Platforms:** Windows, macOS, Linux

## 🌐 Languages

- [English](README.md)
- [繁體中文](docs/README.zh-TW.md)

---

## Features

- 🚀 One-click toggle between enabled/disabled states
- 🔧 Flexible environment configuration via `.env` file
- 📦 Support for multiple domains per environment
- 🎯 Dynamic environment detection - automatically discovers all configured environments
- ⚡ Support for custom environment names (not limited to dev/stage/prod)
- 💡 Interactive menu or command-line parameters

## Quick Start

### 1. Setup

```bash
# Copy the example configuration file
copy .env.example .env    # Windows
cp .env.example .env      # Mac/Linux

# Edit .env and fill in your actual domains
notepad .env              # Windows
nano .env                 # Mac/Linux
```

### 2. Usage

#### For Windows

**Method 1: Interactive Menu (Recommended)**
- Right-click `toggle-env.bat` → Run as administrator
- Select your environment from the menu
- Done!

**Method 2: Command Line Parameters**
```cmd
# Run as administrator
toggle-env.bat dev
toggle-env.bat stage
toggle-env.bat prod
```

**Method 3: Create Shortcuts (Most Convenient)**

Create shortcuts for quick access:

1. Right-click `toggle-env.bat` → Create shortcut
2. Right-click the shortcut → Properties → Advanced
3. Check "**Run as administrator**"
4. Rename to something memorable, e.g., "🔄 Toggle Dev"
5. Place on desktop or pin to taskbar

You can create multiple shortcuts with different parameters in the "Target" field:
```
C:\path\to\toggle-env.bat dev
C:\path\to\toggle-env.bat stage
C:\path\to\toggle-env.bat prod
```

After setup, just **double-click the shortcut** to quickly toggle your environment!

#### For Mac / Linux

**Method 1: Interactive Menu (Recommended)**
```bash
# Make script executable (first time only)
chmod +x toggle-env.sh

# Run with sudo
sudo ./toggle-env.sh
```

**Method 2: Command Line Parameters**
```bash
sudo ./toggle-env.sh dev
sudo ./toggle-env.sh stage
sudo ./toggle-env.sh prod
```

**Method 3: Install Globally (Optional)**
```bash
# Copy to /usr/local/bin for system-wide access
sudo cp toggle-env.sh /usr/local/bin/toggle-env
sudo chmod +x /usr/local/bin/toggle-env

# Now you can use it from anywhere
sudo toggle-env dev
```

## Configuration

### .env File Structure

The script automatically detects all environments defined in `.env`. Just follow the pattern: `<ENVIRONMENT_NAME>_DOMAINS=domain1,domain2,domain3`

**Basic Example (Single Environment)**
```env
# Development environment only
DEV_DOMAINS=ece.example-dev.net,api.example-dev.net
```

**Full Example (Multiple Environments)**
```env
# Development environment
DEV_DOMAINS=ece.example-dev.net,api.example-dev.net,admin.example-dev.net

# Staging environment
STAGE_DOMAINS=ece.example-stage.net,api.example-stage.net

# Production environment
PROD_DOMAINS=ece.example.net,api.example.net
```

**Custom Environment Names**
```env
# You can use any environment names you want!
LOCAL_DOMAINS=localhost.dev
DEV_DOMAINS=dev.example.net
QA_DOMAINS=qa.example.net
UAT_DOMAINS=uat.example.net
STAGE_DOMAINS=stage.example.net
PROD_DOMAINS=example.net
```

### How It Works

The script toggles entries in your hosts file:
- **Disabled state**: `# 127.0.0.1 ece.example-dev.net` (commented)
- **Enabled state**: `127.0.0.1 ece.example-dev.net` (uncommented)

## File Structure

```
hosts-toggle/
├── toggle-env.bat       # Windows: Batch file to launch PowerShell script
├── toggle-env.ps1       # Windows: Main logic script
├── toggle-env.sh        # Mac/Linux: Bash script for Unix-like systems
├── .env                 # Your actual configuration (not in git)
├── .env.example         # Configuration template (in git)
├── .gitignore           # Git ignore file
├── LICENSE              # MIT License
├── README.md            # Documentation (English)
└── docs/
    └── README.zh-TW.md  # Documentation (Traditional Chinese)
```

## Example Output

### Scenario 1: Single Environment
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

### Scenario 2: Multiple Environments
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

## Important Notes

- ⚠️ **Must run as administrator** - Otherwise, the script cannot modify the hosts file
- ⚠️ The script automatically adds missing entries (in disabled state by default)
- ⚠️ All domains for an environment are toggled together
- ⚠️ Ensure correct format in hosts file:
  - Enabled: `127.0.0.1 ece.example-dev.net`
  - Disabled: `# 127.0.0.1 ece.example-dev.net`

## Troubleshooting

### Issue: Permission Error
**Solution**: Make sure you're running the batch file as administrator

### Issue: Environment Not Found
**Solution**: Check that your `.env` file has the correct format: `<ENV_NAME>_DOMAINS=...`

### Issue: PowerShell Execution Policy Error
**Solution**: The script uses `-ExecutionPolicy Bypass` parameter, so this shouldn't occur

### Issue: No Environments Detected
**Solution**: Make sure your `.env` file has at least one line matching the pattern `*_DOMAINS=...`

## Git Integration

The repository is configured to keep configuration private:

```gitignore
# .gitignore
.env                # Your actual configuration (ignored)
!.env.example       # Template for other developers (tracked)
```

**For Team Collaboration:**
1. Only commit `.env.example` and scripts to git
2. Team members clone the repo and create their own `.env` file
3. Each developer can configure their own domains without affecting others

## System Requirements

### Windows
- Windows 10/11
- PowerShell 5.0 or later (built-in with Windows 10/11)
- Administrator privileges

### Mac
- macOS 10.10 or later
- Bash shell (built-in)
- sudo privileges

### Linux
- Any modern Linux distribution
- Bash shell (built-in)
- sudo privileges

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
