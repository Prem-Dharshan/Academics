set terminal pngcairo size 800,600 enhanced font 'Verdana,10'
set output './Graphs/top_cpu_usage.png'
set title "Top 10 Running Processes sorted by CPU Usage"
set xlabel "Process"
set ylabel "Memory Usage (%)"
set ytics nomirror
set yrange [0:100]
set y2range [0:100]
set boxwidth 0.5 relative
set style fill solid border -1

plot 'top_running_process_cpu.txt' using 3:xtic(1) with boxes linecolor rgb "green" title "CPU Usage (%)", \
     '' using 0:3:(sprintf("%f", $4)) with labels offset 0,7 rotate by 90 notitle

