set terminal pngcairo size 800,600 enhanced font 'Verdana,10'
set output './Graphs/packets_plot.png'

set xlabel "Time"
set ylabel 'Packets per second'
set xdata time
set title 'no.of packets sent and received'

set xdata time
set timefmt "%H:%M:%S"
set format x "%H:%M:%S"

plot 'traffic_data_sent.txt' using 1:2 with lines title 'packets_sent', \
     'traffic_data_recv.txt' using 1:2 with lines title 'packets_received'
