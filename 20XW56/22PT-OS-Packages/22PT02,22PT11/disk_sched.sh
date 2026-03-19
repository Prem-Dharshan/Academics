function fcfs {

                head=$1

                max_cyc=$2

                shift 2

                queue=("$@")

                #echo "q from fcfs: ${queue[*]}"

                total_distance=0

                seq=()

                seq=(${queue[0]})

                for ((i=1; i<${#queue[@]}; i++)); do

                    seq=("${seq[@]}" "${queue[i]}")

                    next=${queue[i]}

                    distance=$((next - head))

                    total_distance=$((total_distance + (distance > 0 ? distance : -distance)))

                    head=$next

                done



                echo "Total number of disk movements for FCFS: $total_distance"

                echo "Seq in FCFS: ${seq[*]}"

                echo ""

                }



            function sstf {

                head=$1

                max_cyc=$2

                shift 2

                list=("$@")

                total_distance=0

                seq=()

                while [[ ${#list[@]} -gt 0 ]]; do

                    min_distance=99999

                    min_index=-1



                    for ((i=0; i<${#list[@]}; i++)); do

                        distance=$((head - list[i]))

                        distance=$((distance >= 0 ? distance : -distance))

                        if [[ $distance -lt $min_distance ]]; then

                            min_distance=$distance

                            min_index=$i

                        fi

                    done



                    total_distance=$((total_distance + min_distance))

                    seq=("${seq[@]} ${list[min_index]}")

                    head=${list[min_index]}

                    unset 'list[min_index]'

                    list=("${list[@]}")

                done



                echo "Total number of disk movements for SSTF: $total_distance"

                echo "Seq in SSTF: ${seq[*]}"

                echo ""

            }





            scan_alg(){

                total_moves=0

                curr_pos=$1

                max_cyl=$(($2 - 1))

                #echo "mc:" $max_cylinder

                shift 2

                requests=("$@")

                #echo "req: ${requests[*]}"

                seq=()

                sorted_requests=($(printf '%s\n' "${requests[@]}" | sort -n))

                i=0

                for req in "${sorted_requests[@]}"; do

                    if [ $req -ge $curr_pos ]; then

                        #echo "elem:" $req

                        seq=("${seq[@]}" "$req")

                        total_moves=$((total_moves + req - curr_pos))

                        curr_pos=$req

                        unset sorted_requests[$i]

                    fi

                        i=$((i+1))

                done



                #echo "after 1st loop: " $total_moves

                #echo "remaining reqs: " ${sorted_requests[*]}



                total_moves=$((total_moves + max_cyl - curr_pos))

                curr_pos=$max_cyl

                #echo "1st scan: " $total_moves "curr pos: " $curr_pos



                rev_arr=()

                for elem in "${sorted_requests[@]}"; do

                    rev_arr=("$elem" "${rev_arr[@]}")

                done



                for elem in "${rev_arr[@]}"; do

                    seq=("${seq[@]} $elem")

                    total_moves=$((total_moves + curr_pos - elem ))

                    curr_pos=$elem

                done

                #total_moves=$((total_moves + curr_pos ))



                #echo "Sequence of requests served: ${seq[*]}"

                echo "Total number of disk movements for SCAN: $total_moves"

                echo "Seq for SCAN: ${seq[*]}"

                echo ""

            }



            cscan(){

                total_moves=0

                curr_pos=$1

                max_cyl=$(($2 - 1))

                #echo "mc:" $max_cyl

                shift 2

                requests=("$@")

                #echo "req: ${requests[*]}"

                seq=()

                sorted_requests=($(printf '%s\n' "${requests[@]}" | sort -n))

                i=0

                for req in "${sorted_requests[@]}"; do

                    if [ $req -ge $curr_pos ]; then

                        #echo "elem:" $req

                        seq=("${seq[@]}" "$req")

                        total_moves=$((total_moves + req - curr_pos))

                        curr_pos=$req

                        unset sorted_requests[$i]

                    fi

                    i=$((i+1))

                done



                #echo "after 1st loop: " $total_moves

                #echo "remaining reqs: " ${sorted_requests[*]}



                total_moves=$((total_moves + max_cyl - curr_pos ))

                total_moves=$((total_moves + 1 ))

                curr_pos=$((0))

                #echo "tot before:" $total_moves



                for elem in "${sorted_requests[@]}"; do

                #echo "csan 2nd llop: " $elem

                seq=("${seq[@]}" "$elem")

                total_moves=$((total_moves + elem - curr_pos))

                curr_pos=$elem

                done



                #total_moves=$((total_moves + max_cyl - curr_pos ))

                echo "Total CSCAN:" $total_moves

                echo "Seq in CSCAN: ${seq[@]}"

                echo ""

            }



            look(){

                total_moves=0

                curr_pos=$1

                max_cyl=$(($2 - 1))

                #echo "mc:" $max_cylinder

                shift 2

                requests=("$@")

                #echo "req: ${requests[*]}"

                seq=()

                sorted_requests=($(printf '%s\n' "${requests[@]}" | sort -n))

                    i=0

                    for req in "${sorted_requests[@]}"; do

                        if [ $req -ge $curr_pos ]; then

                            #echo "elem:" $req

                            seq=("${seq[@]}" "$req")

                            total_moves=$((total_moves + req - curr_pos))

                            curr_pos=$req

                            unset sorted_requests[$i]

                        fi

                        i=$((i+1))

                    done



                    #echo "after 1st loop: " $total_moves

                    #echo "remaining reqs:  ${sorted_requests[*]}"



                    #total_moves=$((total_moves + max_cyl - curr_pos))

                    #curr_pos=$max_cyl

                    #echo "1st scan: " $total_moves "curr pos: " $curr_pos



                    rev_arr=()

                    for elem in "${sorted_requests[@]}"; do

                            rev_arr=("$elem" "${rev_arr[@]}")

                    done



                    for elem in "${rev_arr[@]}"; do

                            seq=("${seq[@]}" "$elem")

                            total_moves=$((total_moves + curr_pos - elem ))

                            curr_pos=$elem

                    done

                    #total_moves=$((total_moves + curr_pos ))



                #echo "Sequence of requests served: ${seq[*]}"

                echo "Total number of disk movements for LOOK: $total_moves"

                echo "Seq for LOOK: ${seq[*]}"

                echo ""



            }





            function get_input {

                printf "Enter head Position : "

                read head_pos

                printf "Enter Maximum Cylinder Size : "

                read max_cylinder

                read -p "Enter the requests (space-separated): " inp

                queue=($inp)

            }



            while true; do

                echo "Disk Scheduling Algorithms Menu:"

                echo "1. Get Input"

                echo "2. First Come First Serve (FCFS)"

                echo "3. Shortest Seek Time First (SSTF)"

                echo "4. SCAN"

                echo "5. CSCAN"

                echo "6. LOOK"

                echo "7. Exit"

                read -p "Enter your choice: " choice



                case $choice in

                    1)

                        get_input

                        ;;

                    2)

                        fcfs $head_pos $max_cylinder "${queue[@]}"

                        ;;

                    3)

                        sstf $head_pos $max_cylinder "${queue[@]}"

                        ;;

                    4)

                        scan_alg $head_pos $max_cylinder "${queue[@]}"

                        ;;

                    5)

                        cscan $head_pos $max_cylinder "${queue[@]}"

                        ;;

                    6)

                        look $head_pos $max_cylinder "${queue[@]}"

                        ;;

                    7)

                        echo "Exiting..."

                        exit 0

                        ;;

                    *)

                        echo "Invalid option. Please choose again."

                        ;;

                esac

            done