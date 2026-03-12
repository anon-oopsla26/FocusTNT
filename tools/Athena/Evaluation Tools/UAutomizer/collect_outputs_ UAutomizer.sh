#Execution: ~/Desktop/collect_outputs_UAutomizer.sh

root_directory="$HOME/Desktop/liveness_analysis"
output="$root_directory/output.csv"

echo "Name,Last Second Line,Last Line" > "$output"

find "$root_directory" -type f -iname "output.txt" | sort | while read -r file; do
    folder_name=$(basename "$(dirname "$file")")
    
    last_two_lines=$(grep . "$file" | tail -n 2)
    line_count=$(echo "$last_two_lines" | wc -l)
    if [ "$line_count" -eq 2 ]; then
        last_second_line=$(echo "$last_two_lines" | head -n 1 | sed 's/"/""/g')
    else
        last_second_line=""
    fi
    
    last_line=$(grep . "$file" | tail -n 1 | sed 's/"/""/g')
    
    echo "\"$folder_name\",\"$last_second_line\",\"$last_line\"" >> "$output"
done