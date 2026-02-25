source ./check_input.sh
source ./print_param.sh

check_input "$@"

if [ $? -ne 0 ]; then
    exit 1
fi 

print_param "$1"