datafile = 'cpu_usage_data.csv'
outputfile = './Graphs/cpu_usage.png'

set datafile separator
set terminal png size 800,600

set xlabel "Time"
set ylabel "CPU Utilization (%)"
set title "CPU Utilization Over Time"
set key top left
set output outputfile

# Set time format for x-axis
set xdata time
set timefmt "%H:%M:%S"
set format x "%H:%M"

#set y axis limits
#set yrange [0:1]
#set ytics 0,1


# Plot %user, %system, %iowait, and %idle
plot datafile using 1:5 with lines lw 2 title "%user", \
           "" using 1:7 with lines lw 2 title "%system", \
           "" using 1:8 with lines lw 2 title "%iowait"
#           "" using 1:8 with lines lw 2 title "%idle"
