#Execution: ~/Desktop/collect_outputs_CPAchecker.sh

root_directory="$HOME/Desktop/liveness_analysis"
output="$root_directory/output.csv"

echo "Name,Verification Result Line,Last Line" > "$output"

find "$root_directory" -type f -iname "output.txt" | sort | while read -r file; do
    folder_name=$(basename "$(dirname "$file")")

    verification_result_line=$(grep -m 1 '^Verification result:' "$file")
    verification_result_line=$(echo "$verification_result_line" | sed 's/"/""/g')
    
    last_line=$(grep . "$file" | tail -n 1 | sed 's/"/""/g')

    echo "\"$folder_name\",\"$verification_result_line\",\"$last_line\"" >> "$output"
done