#!/bin/bash

get_cpu_usage() {
    cpu_usage=$(top -bn1 | grep "Cpu(s)" | sed "s/., \([0-9.]\)% id.*/\1/" | awk '{print $8}')
}

get_memory_usage() {
    memory_usage=$(free | awk '/Mem/{printf("%.2f%"), $3/$2*100}')
}

get_disk_usage() {
    disk_usage=$(df -h | awk '$NF=="/"{printf "Disk Usage: %d/%dGB (%s)\n", $3,$2,$5}')
}

get_system_uptime() {
    uptime=$(uptime | awk '{print "System Uptime: " $3}')
}

get_logged_in_users() {
    users=$(who | wc -l)
    logged_in_users=$(($users))
}

check_system_load() {
    load_average=$(uptime | awk -F'load average:' '{print $2}')
}

list_running_processes() {
    processes=$(ps aux --sort=-%cpu | head -n 6)
}

display_system_info() {
    system_info=$(uname -a)
}

check_disk_space_usage() {
    disk_space_usage=$(df -h /var/log /home /tmp | awk '{print "Disk Usage for " $6 ": " $3 "/" $2 " (" $5 ")"}')
}

plot_usage_graph() {
    echo -e "set term png size 800,600\nset output 'cpu_memory_usage.png'\nset title 'CPU and Memory Usage Over Time'\nset xlabel 'Time'\nset ylabel 'Percentage'\nset xdata time\nset timefmt '%H:%M:%S'\nset format x '%H:%M:%S'\nplot 'usage_data.dat' using 1:2 with lines title 'CPU Usage', '' using 1:3 with lines title 'Memory Usage'\n" | gnuplot -persist
}

collect_usage_data() {
    while true; do
        timestamp=$(date +%H:%M:%S)
        get_cpu_usage
        get_memory_usage
        echo "$timestamp $cpu_usage $memory_usage" >> usage_data.dat
        sleep 5
    done
}

main() {
    collect_usage_data &

    while true; do
        get_disk_usage
        get_system_uptime
        get_logged_in_users
        check_system_load
        list_running_processes
        display_system_info
        check_disk_space_usage
        plot_usage_graph
        zenity --info --width=700 --title="System Monitoring Tool" --text="System Information:\n$system_info\n\n$disk_usage\n$network_activity\n$uptime\nLogged in Users: $logged_in_users\nSystem Load: $load_average\n\nRunning Processes:\n$processes\n\nDisk Space Usage:\n$disk_space_usage\n\n$system_temperature" --timeout=15
        sleep 15
    done
}

main


