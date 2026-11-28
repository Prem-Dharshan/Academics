#!/bin/bash

# Threshold for CPU usage and memory usage
cpu_threshold=90
#mem_threshold=90


while true;
do
	    # Monitor CPU usaga and mem usage and extraxt usage percentage
#	    cpu_usage=$(top -bn1 | grep "Cpu(s)" | sed "s/.*, *\([0-9.]*\)%* id.*/\1/")
	    cpu_usage=$(top -bn1 | grep "Cpu(s)" | sed "s/.*, *\([0-9.]*\)%* id.*/\1/" |  awk '{print int(100 - $1)}' )
#	    mem_usage=$(free | awk '/Mem/{printf("%.2f"), $3/($2 * 100)}')

	    # Round usage to the nearest integer
	    cpu_usage_rounded=$(echo "$cpu_usage" | awk '{print int($1)}')
#	    mem_usage_rounded=$(echo "$mem_usage" | awk '{print int($1)}')

	    # Compare CPU usage against threshold
	    if [ "$cpu_usage_rounded" -gt "$cpu_threshold" ]; then
	        # Trigger alert if CPU usage exceeds threshold
        	echo "*** WARNING: High CPU usage detected! Current CPU usage: $cpu_usage% ***"
	    fi

# 	    if [ "$mem_usage_rounded" -gt "$threshold" ]; then
#        	# Trigger alert if memory usage exceeds threshold and alert hasn't been sent yet
#        	echo "*** WARNING: High memory usage detected! Current memory usage: $mem_usage% ***"
#	    fi
 	sleep 60
done;





