set terminal pngcairo size 800,600 enhanced font 'Verdana,10'
set xlabel "Time"
set ylabel "CPU Utilization (%)"
set title "Overall %Idle of each CPU "
set xdata time
set output './Graphs/each_cpu_ideal_time.png'
set timefmt "%H:%M:%S"
set format x "%H:%M:%S"
plot for [i=0:3] 'overall_cpu'.i.'_utilization.txt' using 1:2 with lines title 'CPU '.i
