#Execution: ~/Desktop/collect_outputs_2LS.sh

root_directory="$HOME/Desktop/liveness_analysis"
output="$root_directory/output.csv"

echo "Name,Main Line,Last Line" > "$output"

find "$root_directory" -type f -iname "output.txt" | sort | while read -r file; do
    folder_name=$(basename "$(dirname "$file")")

    main_line=$(grep -m 1 '^\[main\]:' "$file")
    main_line=$(echo "$main_line" | sed 's/"/""/g')

    last_line=$(grep . "$file" | tail -n 1 | sed 's/"/""/g')

    echo "\"$folder_name\",\"$main_line\",\"$last_line\"" >> "$output"
done