source ./sys_info.sh

print_system_info

read -p "Do you want to save the information to a file? (Y/N): " answer

if [[ "$answer" == "Y" || "$answer" == "y" ]]; then
    filename=$(date +'%d_%m_%y_%H_%M_%S').status
    print_system_info > "$filename"
    echo "Saved to $filename"
else
    echo "Not saved."
fi