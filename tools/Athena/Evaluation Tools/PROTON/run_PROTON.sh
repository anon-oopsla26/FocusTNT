#Execute: ~/Desktop/run_PROTON.sh

root_directory="$HOME/Desktop/liveness_analysis"

cd "$root_directory/Benchmarks"

while IFS= read -r path; do

    echo "Processing $path ..."

    path_postfix="${path#./}"
    path_postfix_prefix="${path_postfix%.*}"
    witness_file_path="${path_postfix_prefix}.witness.graphml"
    directory_path=$(dirname "$path_postfix")
    output_file_path="$directory_path/output.txt"

    search_path="/$path_postfix/"
    if [[ "$search_path" == *"/FSE/"* ]]; then
        timeout=1200
    elif [[ "$search_path" == *"/TermCOMP/"* ]]; then
        timeout=900
    else
        timeout=900
    fi

    start_time=$(gdate +%s%N)
    {
        docker run --rm --platform linux/amd64 \
            -v "$root_directory":/liveness_analysis \
            -w /opt/term/proton \
            proton \
            bash -lc "timeout "$timeout" ./proton --64 \
                --propertyFile /opt/term/proton/termination.prp \
                --graphml-witness /liveness_analysis/Benchmarks/\"$witness_file_path\" \
                /liveness_analysis/Benchmarks/\"$path_postfix\""
    } >> "$output_file_path" 2>&1

    end_time=$(gdate +%s%N)
    elapsed_time=$(((end_time - start_time) / 1000000))
    printf "Runtime: %d milliseconds" "$elapsed_time" >> "$output_file_path"

done < <(find . -type f \( -name "*.c" -o -name "*.cpp" \) | sort)