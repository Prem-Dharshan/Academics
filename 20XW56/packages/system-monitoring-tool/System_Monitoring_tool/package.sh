#!/bin/bash

# ANSI color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[0;37m'

# Reset color
NC='\033[0m' # No Color



printf "**************************************************************************************************************************"

printf "${CYAN}\n\n\n \t\t\t\t SYSTEM MONITORING TOOL ${NC}\n\n\n"
printf "\t\t Date: %s" "$(date +"%Y-%m-%d")"
printf "\t\t\t Time: %s" "$(date +"%H:%M:%S")"
printf "\n\n\n"

printf "**************************************************************************************************************************"


while true;
do
	printf "${BLUE}\n\n \t\t\t\t OPTIONS FOR ANALYSIS ${NC}\n"
	printf "${BLUE}\t\t\t\t -------------------- ${NC}\n\n"
	printf "${RED}\t\t\t 1. Memory usage analysis ${NC}\n"
	printf "${RED}\t\t\t 2. Filesystem analysis  ${NC}\n"
	printf "${RED}\t\t\t 3. CPU usage analysis  ${NC}\n"
	printf "${RED}\t\t\t 4. Disk usage analysis  ${NC}\n"
	printf "${RED}\t\t\t 5. Network usage analysis  ${NC}\n"
	printf "${RED}\t\t\t 6. QUIT  ${NC}\n\n"
	printf "\t\t "
	read -p "Enter your choice: " ch
#	echo "You entered $ch"
	clear

	if [ "$ch" -eq 1 ];
	then
		printf "\n\n**************************************************************************************************************************"

		printf "${CYAN}\n\n\n \t\t\tMEMORY USAGE ANALYSIS  \n${NC}"
		printf "${CYAN}\t\t\t---------------------  \n\n${NC}"

		printf "${GREEN}\nPercentage of Memory used \n\n${NC}"
		free -m

		data=$(free -m | awk 'NR==1 {print $1 "\n" $2 "\n" $3 "\n" $4 "\n" $5 "\n" $6}')
		value=$(free -m | awk 'NR==2 {print $2 "\n" $3 "\n" $4 "\n" $5 "\n" $6 "\n" $7}')
		paste -d "," <(printf "$data") <(printf "$value") > memory_usage.csv

		printf "${YELLOW}\n\nAnalysis: \n\n${NC}"
		mem_usage_perc=$(free -m | awk 'NR==2 { print ($3 / $2)*100 }')
		swap_usage_perc=$(free -m | awk 'NR==3 { print ($3 / $2)*100 }')
		echo " * Percentage of Memory used : $mem_usage_perc"
		echo " * Percentage of Swap Memory used : $swap_usage_perc"


		printf "${YELLOW}\n\nVisualize main memory usage through a piechart \n${NC}"
		gnuplot ./graphing_code/memory_usage.gp
		feh ./Graphs/memory_usage_pie.png



		rm memory_usage.csv

		printf "\n--------------------------------------------------------------------------------------------------------------------------\n"

		printf "${GREEN}\nTop 10 Running proccess utilising most memory \n\n${NC}"

                ps axo pid,user,pmem,comm --sort -pmem | head -n 11 > top_running_process_mem.txt
		echo ""
                cat top_running_process_mem.txt

		printf "${YELLOW}\n\nVisualising it through a Histogram \n${NC}"
                gnuplot ./graphing_code/mem.gp
                feh  ./Graphs/top_memory_usage.png

		rm top_running_process_mem.txt

		printf "\n\n**************************************************************************************************************************\n"



	elif [ "$ch" -eq 2 ];
	then
		printf "\n\n**************************************************************************************************************************\n"

		printf "${CYAN}\n \t\tFILE SYSTEM USAGE ANALYSIS${NC}"
		printf "${CAYN}\n \t\t-------------------------- \n\n${NC}"

		printf "${GREEN}\nSpace used by various File Systems mounted \n\n${NC}"
		df -h

		#about file system usage
		df -h | awk 'NR>1 {
		    for(i=2; i<=4; i++) {
	        	if(index($i, "K")) {
	            $i = $i / (1024*1024);  # Convert KB to GB
        	    $i = sprintf("%.6fM", $i);  # Format as GB with 6 decimal places
		        }
		        if(index($i, "M")) {
		            $i = $i / (1024);  # Convert MB to GB
		            $i = sprintf("%.6fG", $i);  # Format as GB with 6 decimal places
		        }
		    }
		    print $1 "\t\t" $2 "\t\t" $3 "\t\t" $4
		}' > file_usage.txt


		printf "${YELLOW}\n\nAnalysis: \n\n${NC}"
		large_fs=$(cat file_usage.txt | sort -k2,2nr | awk 'NR==1 { print $1 }')
		max_fs=$(cat file_usage.txt | sort -k3,3nr | awk 'NR==1 { print $1 }')
		echo " * Largest filesystem : $large_fs"
		echo " * Highest used filesystem: $max_fs"


		printf "${YELLOW}\n\nVisualizing the total space and amount of space used by each file system using a stacked bar graph \n${NC}"
		printf "${PURPLE}**Note: For plotting all the data is converted to MB for convinience \n${NC}"

		gnuplot ./graphing_code/file_usage.gp
		feh ./Graphs/filesystem_usage.png

		rm file_usage.txt

		printf "\n\n**************************************************************************************************************************\n"


	elif [ "$ch" -eq 3 ]; then

		printf "\n\n**************************************************************************************************************************\n"

		printf "${CYAN}\n\n \t\tCPU USAGE ANALYSIS${NC}"
		printf "${CYAN}\n \t\t------------------ \n\n${NC}"

		#cpu usage over a time(10 mins)
		printf "${GREEN}\nAmount of time spent by a CPU in User space, Kernal space, I/O operations\n\n${NC}"

		printf "${PURPLE}\nAnalysis for over a time period of past (10 mins)\n\n${NC}"
		cat cpu_data.csv

#		printf "${YELLOW}\n\nAnalysis: \n"
#		max_time_CpuState=$(cat cpu_data.csv | sort -k10,10nr | awk 'NR==2 { print $10 }')


#		printf " * Maximum amount of time the CPU is
		#graph
		printf "${YELLOW}\n\nA Real time visualization of the changes in time spent by CPU through the line graph \n${NC}"
		cat cpu_data.csv | tail -n 20 > cpu_usage_data.csv

		gnuplot ./graphing_code/cpu_usage.gp
		feh ./Graphs/cpu_usage.png

		rm cpu_usage_data.csv

		printf "\n\n--------------------------------------------------------------------------------------------------------------------------\n"


		printf "${GREEN}\n\nTop 10 Running proccess utilising the most CPU time\n${NC}"

		ps axo pid,user,pcpu,comm --sort -pcpu | head -n 11 > top_running_process_cpu.txt

		echo ""
		cat top_running_process_cpu.txt

	 	printf "${YELLOW}\n\nAnalysis: \n${NC}"
                max_process=$(cat top_running_process_cpu.txt | sort -k3,3nr | awk 'NR==2 { print $1 }')
		least_process=$(ps axo pid,user,pcpu,comm --sort -pcpu | tail -n 1 | awk 'NR==1 { print $1 }')
                echo " * Process with PID:$max_process has utilized the max amount of CPU time "
		echo " * Process with PID:$least_process has utilized the least amount of CPU time "


		printf "${YELLOW}\n\n\nVisualizing the top 10 running process utilising the most CPU time using a bar graph\n${NC}"

		gnuplot ./graphing_code/cpu.gp
		feh  ./Graphs/top_cpu_usage.png

		rm top_running_process_cpu.txt


		printf "\n\n--------------------------------------------------------------------------------------------------------------------------\n"

		printf "${GREEN}\n\nAverage of all the CPUs' idle time (over a period of past 10 sec) \n\n${NC}"
		mpstat -P ALL 1 10 > avg_cpu_usage.txt
		#cat avg_cpu_usage.txt
		echo "timestamp   %Idle_time"
		awk '$4=="all" {split($1, time, ":"); printf "%d:%d:%d     %s\n", time[1], time[2], time[3], $14}' avg_cpu_usage.txt > overall_cpu_utilization.txt

		cat overall_cpu_utilization.txt


		printf "${YELLOW}\n\n\nVisualizing the Average of all the CPUs' idle time using a linegraph\n${NC}"

		gnuplot ./graphing_code/avg_cpu.gp
		feh ./Graphs/overall_cpu_ideal_time.png


		printf "\n\n--------------------------------------------------------------------------------------------------------------------------\n"

		printf "${GREEN}\n\nIdle Time of each CPU in the system \n\n${NC}"
		# Extract and format the data
		awk '$4==0{split($1, time, ":"); printf "%d:%d:%d    %s\n", time[1], time[2], time[3], $14}' avg_cpu_usage.txt > overall_cpu0_utilization.txt
		awk '$4==1{split($1, time, ":"); printf "%d:%d:%d    %s\n", time[1], time[2], time[3], $14}' avg_cpu_usage.txt > overall_cpu1_utilization.txt
		awk '$4==2{split($1, time, ":"); printf "%d:%d:%d    %s\n", time[1], time[2], time[3], $14}' avg_cpu_usage.txt > overall_cpu2_utilization.txt
		awk '$4==3{split($1, time, ":"); printf "%d:%d:%d    %s\n", time[1], time[2], time[3], $14}' avg_cpu_usage.txt > overall_cpu3_utilization.txt


		printf "${PURPLE}\n\nCPU-0\n${NC}"
		printf "${PURPLE}-----\n${NC}"
		printf "timestamp       percentage-Idle_time\n"
		cat overall_cpu0_utilization.txt

		printf "${PURPLE}\nCPU-1\n${NC}"
		printf "${PURPLE}-----\n${NC}"
                printf "timestamp       percentage-Idle_time\n"
                cat overall_cpu1_utilization.txt

		printf "${PURPLE}\nCPU-2\n${NC}"
		printf "${PURPLE}-----\n${NC}"
                printf "timestamp       percentage-Idle_time\n"
                cat overall_cpu2_utilization.txt

		printf "${PURPLE}\nCPU-3\n${NC}"
		printf "${PURPLE}-----\n${NC}"
                printf "timestamp       percentage-Idle_time\n"
                cat overall_cpu3_utilization.txt


		printf "${YELLOW}\n\nReal time plotting to compare percentage of Idle time of each CPU over a period of 10 sec\n${NC}"
		gnuplot ./graphing_code/each_cpu.gp
		feh ./Graphs/each_cpu_ideal_time.png


		rm  avg_cpu_usage.txt overall_cpu0_utilization.txt  overall_cpu1_utilization.txt  overall_cpu2_utilization.txt  overall_cpu3_utilization.txt  overall_cpu_utilization.txt



		printf "\n\n**************************************************************************************************************************\n"


	elif [ "$ch" -eq 4 ];
	then
		printf "\n\n**************************************************************************************************************************\n"

		printf "${CYAN}\n \t\tDISK USAGE ANALYSIS${NC}"
		printf "${CYAN}\n \t\t------------------- \n\n${NC}"

		printf "${GREEN}\nAnalysis of a physical storage device 'SDA' over a time period of past (5 mins)\n\n${NC}"


		printf "${PURPLE}The percentage of time the device was busy handling I/O requests (device utilization). in past 5 mins\n\n${NC}"
                cat disk_data.csv | head -n 1  | awk '{ print $1 "\t" $24 }'
                cat disk_data.csv | tail -n 10 | awk '{ print $1 "\t" $24 }'

		#graph
		printf "${YELLOW}\nA Real time visualization of the changes in time spent by Storage Device busy handling the I/O request through the line graph (for a period of past 10 mins)\n\n\n${NC}"
		cat disk_data.csv | tail -n 20 > disk_usage_data.csv

		gnuplot ./graphing_code/disk_usage.gp
		feh ./Graphs/disk_usage.png


                printf "${PURPLE}\nThe percentage of read requests, write requests, discard request merged respectively in past 5 mins\n\n${NC}"
		cat disk_data.csv | head -n 1  | awk '{ print $1 "\t" $6 "\t" $12 "\t" $18 }'
		cat disk_data.csv | tail -n 10 | awk '{ print $1 "\t" $6 "\t" $12 "\t" $18 }'

		printf "${YELLOW}\n\nAnalysis: \n${NC}"
		check=$(cat disk_data.csv | sort -k12,12nr | awk 'NR==1 { print int($12) }')

		if [ "$check" -ge 50 ];	then
			echo -e "${RED}Highest value of %wrqm is $check. Higher value of %wrqm indicates that disk I/O is optimized by reducing the number of individual I/O requests and merging them hence improving overall efficiency.${NC}"
		else
			echo -e "${RED}Highest value of %wrqm is $check. It indicates the suboptimal disk usage and might decrease the overall performance.${NC}"

		fi

		rm disk_usage_data.csv

		printf "\n\n**************************************************************************************************************************\n"


	elif [ "$ch" -eq 5 ];
	then
		printf "\n\n**************************************************************************************************************************\n"

		printf "${CYAN}\n \t\tNETWORK ANALYSIS${NC}"
                printf "${CYAN}\n \t\t---------------- \n\n${NC}"

		nl network.csv > temp1.csv

		printf "${YELLOW}\nVisualization of packets size(in kB) sent and received over a period of time through line graph\n${NC}"
		gnuplot ./graphing_code/networkplot.gp
		feh ./Graphs/network_usage.png

		rm temp1.csv


		printf "${GREEN}\n\nAnalysis: \n${NC}"

		tail -n 30 data.txt | awk '$4 == "enp0s3"{split($1, time, ":"); printf "\t\t\t\t%d:%d:%d    %s\n", time[1], time[2], time[3], $5 }' > traffic_data_recv.txt
		tail -n 30 data.txt | awk '$4 == "enp0s3"{split($1, time, ":"); printf "\t\t\t\t%d:%d:%d    %s\n", time[1], time[2], time[3], $6 }' > traffic_data_sent.txt

		max_recv=$(tail -n 30 data.txt | awk '$4 == "enp0s3"{print $0}' |sort -k 5|tail -n 1|awk '{print $1}')
		printf "\n * Time at which most packet are recieved: $max_recv"

		max_sent=$(tail -n 30 data.txt | awk '$4 == "enp0s3"{print $0}' |sort -k 6|tail -n 1|awk '{print $1}')
		printf "\n * Time at which most packet are sent: $max_sent \n"

		printf "${YELLOW}\nVisualization of packets size(in kB) sent and received over a period of time through line graph\n${NC}"
		gnuplot ./graphing_code/packets.gp
		feh ./Graphs/plot.png
		rm traffic_data_sent.txt traffic_data_recv.txt


		printf "\n\n**************************************************************************************************************************\n"


	elif [ "$ch" -eq 6 ];
	then
		break

	else
		printf "\n\t\t\t **ENTER A VALID CHOICE!"

	fi


done
