colors_bg=( "" "47" "41" "42" "44" "45" "40" )
colors_fg=( "" "97" "91" "92" "94" "95" "30" )
color_names=( "" "white" "red" "green" "blue" "purple" "black" )

if [ "$#" -ne 4 ]; then
    echo "Error: Use exactly 4 parameters"
    exit 1
fi

name_bg=$1
name_fg=$2
value_bg=$3
value_fg=$4

for arg in "$@"; do
    if ! [[ "$arg" =~ ^[1-6]$ ]]; then
        echo "Error: All parameters must be numbers from 1 to 6"
        exit 1
    fi
done

if [ "name_bg" -eq "name_fg" ]; then
    echo "Error: Background and foreground colors for name must be different"
    exit 1
fi

if [ "value_bg" -eq "value_fg" ]; then
    echo "Error: Background and foreground colors for value must be different"
    exit 1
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
MASK_BITS=$(ip -o -f inet addr show | awk '{print $4}' | cut -d'/' -f2 | head -n 1)
MASK=$(ipcalc -m "$IP/$MASK_BITS" | awk -F= '{print $2}')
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