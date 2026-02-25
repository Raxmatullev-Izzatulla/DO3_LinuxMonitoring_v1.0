print_system_info() {
    HOSTNAME=$(hostname)
    TIMEZONE="$(timedatectl | grep 'Time zone' | awk '{print $3, $4, $5}')"
    USER=$(whoami)
    OS=$(grep PRETTY_NAME /etc/os-release | cut -d= -f2 | tr -d '"')
    DATE=$(date +"%d %B %Y %H:%M:%S")
    UPTIME=$(uptime -p | cut -d " " -f2-)
    UPTIME_SEC=$(cat /proc/uptime | awk '{print int($1)}')
    IP=$(hostname -I | awk '{print $1}')
    MASK=$(ip -o -f inet addr show | awk '/scope global/ {print $4}' | cut -d/ -f2 | head -n1)
    MASK=$(ipcalc -m "$IP"/"$MASK" | grep -w 'Netmask' | awk '{print $2}')
    GATEWAY=$(ip route | grep default | awk '{print $3}')

    RAM_TOTAL=$(free -m | awk '/Mem:/ {printf "%.3f", $2/1024}')
    RAM_USED=$(free -m | awk '/Mem:/ {printf "%.3f", $3/1024}')
    RAM_FREE=$(free -m | awk '/Mem:/ {printf "%.3f", $4/1024}')

    SPACE_ROOT=$(df / --block-size=1M | awk 'NR==2 {printf "%.2f", $2}')
    SPACE_ROOT_USED=$(df / --block-size=1M | awk 'NR==2 {printf "%.2f", $3}')
    SPACE_ROOT_FREE=$(df / --block-size=1M | awk 'NR==2 {printf "%.2f", $4}')

    echo "HOSTNAME = $HOSTNAME"
    echo "TIMEZONE = $TIMEZONE"
    echo "USER = $USER"
    echo "OS = $OS"
    echo "DATE = $DATE"
    echo "UPTIME = $UPTIME"
    echo "UPTIME_SEC = $UPTIME_SEC"
    echo "IP = $IP"
    echo "MASK = $MASK"
    echo "GATEWAY = $GATEWAY"
    echo "RAM_TOTAL = $RAM_TOTAL GB"
    echo "RAM_USED = $RAM_USED GB"
    echo "RAM_FREE = $RAM_FREE GB"
    echo "SPACE_ROOT = $SPACE_ROOT MB"
    echo "SPACE_ROOT_USED = $SPACE_ROOT_USED MB"
    echo "SPACE_ROOT_FREE = $SPACE_ROOT_FREE MB"
}