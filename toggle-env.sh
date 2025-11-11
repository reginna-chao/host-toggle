#!/bin/bash

# Color definitions
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Detect operating system
OS="$(uname -s)"
case "${OS}" in
    Linux*)     HOSTS_PATH="/etc/hosts";;
    Darwin*)    HOSTS_PATH="/etc/hosts";;
    CYGWIN*)    HOSTS_PATH="/c/Windows/System32/drivers/etc/hosts";;
    MINGW*)     HOSTS_PATH="/c/Windows/System32/drivers/etc/hosts";;
    *)          echo -e "${RED}[ERROR] Unsupported OS: ${OS}${NC}"; exit 1;;
esac

# Check if running with root privileges
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}[ERROR] Please run with sudo${NC}"
    echo "Usage: sudo $0 [environment]"
    exit 1
fi

# Read .env file
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ENV_FILE="$SCRIPT_DIR/.env"

if [ ! -f "$ENV_FILE" ]; then
    echo -e "${RED}[ERROR] .env file not found!${NC}"
    echo "Please create a .env file based on .env.example"
    exit 1
fi

# Parse .env file
declare -A config
while IFS='=' read -r key value; do
    # Skip comments and empty lines
    [[ $key =~ ^#.*$ ]] && continue
    [[ -z $key ]] && continue
    # Trim whitespace
    key=$(echo "$key" | xargs)
    value=$(echo "$value" | xargs)
    config[$key]=$value
done < "$ENV_FILE"

# Get all available environments
available_envs=()
for key in "${!config[@]}"; do
    if [[ $key =~ ^(.+)_DOMAINS$ ]]; then
        env_name="${BASH_REMATCH[1],,}" # Convert to lowercase
        available_envs+=("$env_name")
    fi
done

# Sort environments (prioritize dev, stage, prod)
priority_order=("dev" "stage" "prod")
sorted_envs=()

# Add priority environments first
for priority_env in "${priority_order[@]}"; do
    for env in "${available_envs[@]}"; do
        if [ "$env" == "$priority_env" ]; then
            sorted_envs+=("$env")
        fi
    done
done

# Add remaining environments
for env in "${available_envs[@]}"; do
    if [[ ! " ${sorted_envs[@]} " =~ " ${env} " ]]; then
        sorted_envs+=("$env")
    fi
done

if [ ${#sorted_envs[@]} -eq 0 ]; then
    echo -e "${RED}[ERROR] No environment found in .env file!${NC}"
    echo "Please add environment settings like DEV_DOMAINS, STAGE_DOMAINS, etc."
    exit 1
fi

# If no parameter provided, show interactive menu
if [ -z "$1" ]; then
    echo "========================================"
    echo "   Dev Environment Toggle Script"
    echo "========================================"
    echo ""
    echo "Available environments:"
    
    idx=1
    for env in "${sorted_envs[@]}"; do
        echo "  $idx. ${env^^}"
        ((idx++))
    done
    
    echo "  Q. Quit"
    echo ""
    read -p "Enter your choice (1-${#sorted_envs[@]}, Q): " choice
    
    if [[ $choice == "Q" || $choice == "q" ]]; then
        exit 0
    fi
    
    if [[ $choice =~ ^[0-9]+$ ]] && [ $choice -ge 1 ] && [ $choice -le ${#sorted_envs[@]} ]; then
        ENVIRONMENT="${sorted_envs[$((choice-1))]}"
    else
        echo -e "${RED}[ERROR] Invalid choice!${NC}"
        exit 1
    fi
    
    echo ""
else
    ENVIRONMENT="${1,,}" # Convert to lowercase
fi

# Validate if environment exists
if [[ ! " ${sorted_envs[@]} " =~ " ${ENVIRONMENT} " ]]; then
    echo -e "${RED}[ERROR] Environment '$ENVIRONMENT' not found in .env file!${NC}"
    echo "Available environments: ${sorted_envs[*]}"
    exit 1
fi

# Get domain configuration
ENV_KEY="${ENVIRONMENT^^}_DOMAINS"
DOMAINS_STR="${config[$ENV_KEY]}"

if [ -z "$DOMAINS_STR" ]; then
    echo -e "${RED}[ERROR] $ENV_KEY is empty in .env file!${NC}"
    exit 1
fi

# Split domains by comma
IFS=',' read -ra DOMAINS <<< "$DOMAINS_STR"

# Trim whitespace from each domain
cleaned_domains=()
for domain in "${DOMAINS[@]}"; do
    trimmed=$(echo "$domain" | xargs)
    if [ -n "$trimmed" ]; then
        cleaned_domains+=("$trimmed")
    fi
done
DOMAINS=("${cleaned_domains[@]}")

if [ ${#DOMAINS[@]} -eq 0 ]; then
    echo -e "${RED}[ERROR] No valid domains found for $ENV_KEY!${NC}"
    exit 1
fi

echo "========================================"
echo -e "   Environment: ${CYAN}${ENVIRONMENT^^}${NC}"
echo "========================================"
echo "Domains: ${DOMAINS[*]}"
echo ""

# Check current status of all domains
all_enabled=true
all_disabled=true

for domain in "${DOMAINS[@]}"; do
    # Escape dots in domain for regex
    escaped_domain=$(echo "$domain" | sed 's/\./\\./g')
    
    # Check if enabled (uncommented line exists)
    if grep -q "^127\.0\.0\.1[[:space:]]\+${escaped_domain}" "$HOSTS_PATH"; then
        all_disabled=false
    else
        all_enabled=false
    fi
    
    # Check if disabled (commented line exists)
    if grep -q "^#[[:space:]]*127\.0\.0\.1[[:space:]]\+${escaped_domain}" "$HOSTS_PATH"; then
        all_enabled=false
    fi
done

# Perform toggle operation
if $all_disabled; then
    # Currently disabled - enable all
    echo -e "Current Status: ${YELLOW}[OFF] All Disabled${NC}"
    echo "Action: Enabling..."
    echo ""
    
    for domain in "${DOMAINS[@]}"; do
        escaped_domain=$(echo "$domain" | sed 's/\./\\./g')
        
        # Try to uncomment if exists
        if grep -q "^#[[:space:]]*127\.0\.0\.1[[:space:]]\+${escaped_domain}" "$HOSTS_PATH"; then
            # Use different sed syntax for macOS and Linux
            if [[ "$OS" == "Darwin" ]]; then
                sed -i '' "s/^#[[:space:]]*127\.0\.0\.1[[:space:]]\+${escaped_domain}/127.0.0.1 ${domain}/" "$HOSTS_PATH"
            else
                sed -i "s/^#[[:space:]]*127\.0\.0\.1[[:space:]]\+${escaped_domain}/127.0.0.1 ${domain}/" "$HOSTS_PATH"
            fi
        fi
        
        # If doesn't exist, add new entry
        if ! grep -q "^127\.0\.0\.1[[:space:]]\+${escaped_domain}" "$HOSTS_PATH"; then
            echo "127.0.0.1 $domain" >> "$HOSTS_PATH"
        fi
    done
    
    echo -e "${GREEN}[SUCCESS] ${ENVIRONMENT^^} environment is now ENABLED${NC}"
    
elif $all_enabled; then
    # Currently enabled - disable all
    echo -e "Current Status: ${GREEN}[ON] All Enabled${NC}"
    echo "Action: Disabling..."
    echo ""
    
    for domain in "${DOMAINS[@]}"; do
        escaped_domain=$(echo "$domain" | sed 's/\./\\./g')
        
        # Comment out the line
        if [[ "$OS" == "Darwin" ]]; then
            sed -i '' "s/^127\.0\.0\.1[[:space:]]\+${escaped_domain}/# 127.0.0.1 ${domain}/" "$HOSTS_PATH"
        else
            sed -i "s/^127\.0\.0\.1[[:space:]]\+${escaped_domain}/# 127.0.0.1 ${domain}/" "$HOSTS_PATH"
        fi
    done
    
    echo -e "${YELLOW}[SUCCESS] ${ENVIRONMENT^^} environment is now DISABLED${NC}"
    
else
    # Mixed state - enable all
    echo -e "Current Status: ${CYAN}[MIXED]${NC}"
    echo "Action: Enabling all..."
    echo ""
    
    for domain in "${DOMAINS[@]}"; do
        escaped_domain=$(echo "$domain" | sed 's/\./\\./g')
        
        # Try to uncomment if exists
        if grep -q "^#[[:space:]]*127\.0\.0\.1[[:space:]]\+${escaped_domain}" "$HOSTS_PATH"; then
            if [[ "$OS" == "Darwin" ]]; then
                sed -i '' "s/^#[[:space:]]*127\.0\.0\.1[[:space:]]\+${escaped_domain}/127.0.0.1 ${domain}/" "$HOSTS_PATH"
            else
                sed -i "s/^#[[:space:]]*127\.0\.0\.1[[:space:]]\+${escaped_domain}/127.0.0.1 ${domain}/" "$HOSTS_PATH"
            fi
        fi
        
        # If doesn't exist, add new entry
        if ! grep -q "^127\.0\.0\.1[[:space:]]\+${escaped_domain}" "$HOSTS_PATH"; then
            echo "127.0.0.1 $domain" >> "$HOSTS_PATH"
        fi
    done
    
    echo -e "${GREEN}[SUCCESS] ${ENVIRONMENT^^} environment is now ENABLED${NC}"
fi

echo ""
echo "========================================"
