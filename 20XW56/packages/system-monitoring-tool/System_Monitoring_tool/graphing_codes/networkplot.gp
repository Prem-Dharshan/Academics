#gnuplot code
datafile = 'temp1.csv'
outputfile = './Graphs/network_usage.png'

set datafile separator

set xlabel "Time"
set ylabel "No. of Bytes"
set title "Network Analysis"
set key top left

set terminal png size 800,600
set output outputfile

# Set x-axis range
set xrange [0:30]
# Set x-axis labels
set xtics 1

# Plot second and third columns of the data file
plot datafile using 1:3 with lines lw 2 title "sending",\
     datafile using 1:4 with lines lw 2 title "receiving"

#rm temp1.csv

