#!/bin/bash

colors_bg=( "" "47" "41" "42" "44" "45" "40" )
colors_fg=( "" "97" "91" "92" "94" "95" "30" )
color_names=( "" "white" "red" "green" "blue" "purple" "black" )

default_col1_bg=6  
default_col1_fg=1  
default_col2_bg=2  
default_col2_fg=4  

config_file="./config.conf"

if [[ -f $config_file ]]; then
    source "$config_file"
fi

is_valid_color() {
    [[ "$1" =~ ^[1-6]$ ]]
}

name_bg=$(is_valid_color "$column1_background" && echo "$column1_background" || echo "$default_col1_bg")
name_fg=$(is_valid_color "$column1_font_color" && echo "$column1_font_color" || echo "$default_col1_fg")
value_bg=$(is_valid_color "$column2_background" && echo "$column2_background" || echo "$default_col2_bg")
value_fg=$(is_valid_color "$column2_font_color" && echo "$column2_font_color" || echo "$default_col2_fg")

if [[ "$name_bg" -eq "$name_fg" ]]; then
    name_fg=$default_col1_fg
fi
if [[ "$value_bg" -eq "$value_fg" ]]; then
    value_fg=$default_col2_fg
fi

name_color="\e[${colors_bg[$name_bg]};${colors_fg[$name_fg]}m"
value_color="\e[${colors_bg[$value_bg]};${colors_fg[$value_fg]}m"
reset="\e[0m"

print_colored() {
    label=$1
    value=$2
    echo -e "${name_color}${label}${reset} = ${value_color}${value}${reset}"
}

HOSTNAME=$(hostname)
TIMEZONE=$(timedatectl | grep "Time zone" | awk '{print $3, $4, $5}')
USER=$(whoami)
OS=$(awk -F= '/^PRETTY_NAME/{print $2}' /etc/os-release | tr -d '"')
DATE=$(date +"%d %B %Y %T")
UPTIME=$(uptime -p)
UPTIME_SEC=$(awk '{print int($1)}' /proc/uptime)
IP=$(hostname -I | awk '{print $1}')
MASK_BITS=$(ip -o -f inet addr show | grep "$IP" | awk '{print $4}' | cut -d'/' -f2 | head -n 1)
if command -v ipcalc &> /dev/null; then
    MASK=$(ipcalc -m "$IP/$MASK_BITS" | awk -F= '{print $2}')
else
    MASK=""
fi
GATEWAY=$(ip route | grep default | awk '{print $3}')
RAM_TOTAL=$(free -m | awk '/Mem:/ {printf "%.3f GB", $2/1024}')
RAM_USED=$(free -m | awk '/Mem:/ {printf "%.3f GB", $3/1024}')
RAM_FREE=$(free -m | awk '/Mem:/ {printf "%.3f GB", $4/1024}')
SPACE_ROOT=$(df / --block-size=1M | awk 'NR==2 {printf "%.2f MB", $2}')
SPACE_ROOT_USED=$(df / --block-size=1M | awk 'NR==2 {printf "%.2f MB", $3}')
SPACE_ROOT_FREE=$(df / --block-size=1M | awk 'NR==2 {printf "%.2f MB", $4}')

print_colored "HOSTNAME" "$HOSTNAME"
print_colored "TIMEZONE" "$TIMEZONE"
print_colored "USER" "$USER"
print_colored "OS" "$OS"
print_colored "DATE" "$DATE"
print_colored "UPTIME" "$UPTIME"
print_colored "UPTIME_SEC" "$UPTIME_SEC"
print_colored "IP" "$IP"
print_colored "MASK" "$MASK"
print_colored "GATEWAY" "$GATEWAY"
print_colored "RAM_TOTAL" "$RAM_TOTAL"
print_colored "RAM_USED" "$RAM_USED"
print_colored "RAM_FREE" "$RAM_FREE"
print_colored "SPACE_ROOT" "$SPACE_ROOT"
print_colored "SPACE_ROOT_USED" "$SPACE_ROOT_USED"
print_colored "SPACE_ROOT_FREE" "$SPACE_ROOT_FREE"

echo ""
print_color_info() {
    local label=$1
    local value=$2
    echo "$label = $value (${color_names[$value]})"
}

print_color_info "Column 1 background" "$name_bg"
print_color_info "Column 1 font color" "$name_fg"
print_color_info "Column 2 background" "$value_bg"
print_color_info "Column 2 font color" "$value_fg"