set terminal pngcairo size 800,600 enhanced font 'Verdana,10'
set output './Graphs/top_memory_usage.png'
set title "Top 10 Running Processes snorted by Memory Usage"
set xlabel "Process"
set ylabel "Memory Usage (%)"
set ytics nomirror
set yrange [0:15]
set y2range [0:15]
set boxwidth 0.5 relative
set style fill solid border -1

plot 'top_running_process_mem.txt' using 3:xtic(1) with boxes linecolor rgb "purple" title "Memory Usage (%)", \
     '' using 0:3:(sprintf("%.02f", $4)) with labels offset 0,3 rotate by 90 notitle

