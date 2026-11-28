set terminal pngcairo size 800,600 enhanced font 'Verdana,10'
set xlabel "Time"
set ylabel "CPU Idle(%)"
set title "Overall %CPU_Idle over time"
set xdata time
set output './Graphs/overall_cpu_ideal_time.png'
set timefmt "%H:%M:%S"
set format x "%H:%M:%S"
plot 'overall_cpu_utilization.txt' using 1:2 with linespoints title "Overall CPU Utilization (%)"

