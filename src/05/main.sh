#!/bin/bash

if [ $# -ne 1 ] || [[ "$1" != */ ]]; then
    echo "Usage: $0 <directory_path_ending_with_slash>"
    exit 1
fi

DIR="$1"
START=$(date +%s.%N)

if [ ! -d "$DIR" ]; then
    echo "Directory does not exist: $DIR"
    exit 1
fi

echo "Total number of folders (including all nested ones) = $(find "$DIR" -type d | wc -l)"

echo "TOP 5 folders of maximum size arranged in descending order (path and size):"
du -h --max-depth=1 "$DIR" 2>/dev/null | sort -hr | head -n 5 | nl -w1 -s' - '

echo "Total number of files = $(find "$DIR" -type f | wc -l)"

echo "Number of:"
echo "Configuration files (with the .conf extension) = $(find "$DIR" -type f -name "*.conf" | wc -l)"
echo "Text files = $(find "$DIR" -type f -exec file --mime-type {} + 2>/dev/null | grep 'text/plain' | wc -l)"
echo "Executable files = $(find "$DIR" -type f -executable | wc -l)"
echo "Log files (with the extension .log) = $(find "$DIR" -type f -name "*.log" | wc -l)"
echo "Archive files = $(find "$DIR" -type f \( -iname "*.tar" -o -iname "*.gz" -o -iname "*.zip" -o -iname "*.rar" -o -iname "*.7z" \) | wc -l)"
echo "Symbolic links = $(find "$DIR" -type l | wc -l)"

echo "TOP 10 files of maximum size arranged in descending order (path, size and type):"
find "$DIR" -type f -exec du -b {} + 2>/dev/null | sort -nr | head -n 10 | while read -r size path; do
    type=$(file -b --mime-type "$path" | awk -F/ '{print $2}')
    echo "$path, $(numfmt --to=iec --suffix=B "$size"), $type"
done | nl -w1 -s' - '

echo "TOP 10 executable files of the maximum size arranged in descending order (path, size and MD5 hash of file):"
find "$DIR" -type f -executable -exec du -b {} + 2>/dev/null | sort -nr | head -n 10 | while read -r size path; do
    hash=$(md5sum "$path" | awk '{print $1}')
    echo "$path, $(numfmt --to=iec --suffix=B "$size"), $hash"
done | nl -w1 -s' - '

END=$(date +%s.%N)
EXEC_TIME=$(echo "$END - $START" | bc)

printf "Script execution time (in seconds) = %.2f\n" "$EXEC_TIME"