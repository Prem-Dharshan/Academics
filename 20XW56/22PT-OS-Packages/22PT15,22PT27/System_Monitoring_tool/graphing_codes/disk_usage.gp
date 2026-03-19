datafile = 'disk_usage_data.csv'
outputfile = './Graphs/disk_usage.png'

set datafile separator


# Set labels and title
set xlabel "Timestamp"
set ylabel "Disk Utilization (%)"
set title "Disk Utilization Over Time"
set key top left

# Set terminal and output file format
set terminal png size 800,600
set output outputfile

# Set time format for x-axis
set xdata time
set timefmt "%H:%M:%S"
set format x "%H:%M"

#yaxis limit
set yrange [1:*] # Adjust the range as needed

# Plot %util
plot datafile using 1:24 with lines lw 2 title "%util"

