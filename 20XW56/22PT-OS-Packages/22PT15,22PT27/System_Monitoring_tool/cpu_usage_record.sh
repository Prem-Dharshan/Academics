#!/bin/bash

# File to append data to
file="cpu_data.csv"

sar -u 1 1 | awk 'NR==3 { print $0 }' >> "$file"

while true;
do
	# Check the number of lines in the file
	line_count=$(wc -l < "$file")

	# If line count is greater than or equal to 20, delete the first line
	if [[ "$line_count" -gt 20 ]]; then
#	    echo "yes"
	    sed -i '2d' "$file"
#	    echo "deleted"
	fi

	# Redirect output of sar -u 30 to the file
	#sar -u 10 >> "$file"
	sar -u 1 1 | awk 'NR==4 { print $0 }' >> "$file"

	sleep 30

done
