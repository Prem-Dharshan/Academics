# Set data file and output file
datafile = 'file_usage.txt'
outputfile = './Graphs/filesystem_usage.png'

# Set plot title and labels with increased font size
set title "Filesystem Space Usage" font ",20"
set xlabel "Filesystem" font ",14"
set ylabel "Space (in MB)" font ",14"

# Set y-axis range
set yrange [0:30]

# Define y-axis ticks
set ytics 0, 1, 30

# Set x-axis range
#set xrange [-0.5:* + 0.5]
# Define extra space at both ends of the x-axis range
extra_space = 0.5

# Determine the maximum x-value dynamically
stats datafile using 0 nooutput
max_x = STATS_records - 1

# Define x-axis range with extra space at both ends
set xrange [-0.5 : max_x + extra_space]


# Set terminal type and output format
set terminal png size 800,600
set output outputfile

# Set plot title and labels
set title "Filesystem Space Usage"
set xlabel "Filesystem"
set ylabel "Space (in MB)"

# Set x-axis to display filesystems
set xtics rotate by -45

# Define bar styles
set style fill solid border -1

# Define legend
set key top left

# Plot data
#plot datafile using ($0):($2):xtic(1) with boxes title "Total Space", \
#           '' using ($0):($3) with boxes title "Used Space"

plot datafile using ($0):($2):xtic(1) with boxes linecolor rgb "blue" title "Total Space", \
           '' using ($0):($3) with boxes linecolor rgb "red" title "Used Space"
