#!/bin/bash


list_services(){

        service --status-all | grep '+'

}


check_disk_usage(){

        df -h

}


extract_ips(){

        file="$1"
        grep -oE "\b([0-9]{1,3}\.){3}[0-9]{1,3}\b" $file

}


mask_credit_cards() {

        file="$1"
        sed -E 's/([0-9]{4} ){3}[0-9]{4}/XXXX-XXXX-XXXX-XXXX/g' $file

}


display_system_info() {

        uname -a
        cat /etc/os-release

}


list_users() {

        cut -d: -f1 /etc/passwd

}


find_recently_modified_files() {

        find / -type f -mtime -1
}


check_website_status() {

        website="$1"
        curl -Is $website | head -n 1

}


list_installed_packages() {

        dpkg --get-selections

}


search_files() {

        pattern="$1"
        grep -r $pattern /var/log/

}


top_memory_processes() {


        ps aux --sort -rss | head -n 6

}


top_cpu_processes() {

        ps aux --sort -%cpu | head -n 6

}


display_network_interfaces() {

        ifconfig -a | grep -E "^[a-zA-Z0-9]" | awk '{print $1, $2}'

}


display_directory_disk_usage() {

        du -h --max-depth=1

}


display_open_ports() {

        netstat -tuln

}


display_load_average() {

        uptime

}


display_system_uptime() {

        uptime -p

}


display_current_users() {

        who

}


menu_1() {

        set_menu_choice(){

                echo "---------------------------------------------"
                echo "         HOTEL MANAGEMENT MENU"
                echo "---------------------------------------------"
                echo " "
                echo "1: BOOK A ROOM."
                echo "2: VIEW YOUR DATA."
                echo "3: BACKUP DATA."
                echo "4: VALIDATE USER CREDENTIALS."
                echo "5: MANAGE RESERVATIONS."
                echo "6: CALCULATE BILL."
                echo "7: CHECK ROOM AVAILABILITY."
                echo "Enter 'exit' to quit."
                echo " "
                echo "---------------------------------------------"
                echo "---------------------------------------------"
                echo " "
                read -p "Please enter your choice: " menu_choice
                clear

        }


        roombooking(){

                local price rtype hnum pr sty i j x bill r

                echo "ENTER YOUR PRICE RANGE MINIMUM (4000): "
                read price

                echo "HOTELS AVAILABLE"
                if [[ $price -lt 4000 ]]; then

                        echo "SORRY, NO HOTEL AVAILABLE IN THIS RANGE"

                elif [[ $price -ge 4000 && $price -lt 5000 ]]; then

                        echo "HOTEL RAMADA"

                elif [[ $price -ge 5000 && $price -lt 7000 ]]; then

                        echo "1: HOTEL RAMADA."
                        echo "2: TAJ MAHAL."

                elif [[ $price -ge 7000 && $price -lt 9000 ]]; then

                        echo "1: HOTEL RAMADA."
                        echo "2: TAJ MAHAL."
                        echo "3: HOTEL MEHRAN."

                elif [[ $price -ge 9000 && $price -lt 10000 ]]; then

                        echo "1: HOTEL RAMADA."
                        echo "2: TAJ MAHAL."
                        echo "3: HOTEL MEHRAN."
                        echo "4: MOVE AND PICK."

                elif [[ $price -ge 10000 ]]; then

                        echo "1: PEARL CONTINENTAL."
                        echo "2: MOVE AND PICK."
                        echo "3: HOTEL MEHRAN."
                        echo "4: TAJ MAHAL."
                        echo "5: HOTEL RAMADA."

                fi


                read -p "Select hotel (1-5): " hnum
                case $hnum in

                        1) hotel="HOTEL RAMADA";;
                        2) hotel="TAJ MAHAL";;
                        3) hotel="HOTEL MEHRAN";;
                        4) hotel="MOVE AND PICK";;
                        5) hotel="PEARL CONTINENTAL";;

                esac


                case $hotel in

                        "HOTEL RAMADA")
                                echo "Room Types Available: 1. Standard (4000), 2. Deluxe (5000)"
                        ;;
                        "TAJ MAHAL")
                                echo "Room Types Available: 1. Standard (5000), 2. Deluxe (6000)"
                        ;;
                        "HOTEL MEHRAN")
                                echo "Room Types Available: 1. Standard (7000), 2. Deluxe (8000)"
                        ;;
                        "MOVE AND PICK")
                                echo "Room Types Available: 1. Standard (9000), 2. Deluxe (10000)"
                        ;;
                        "PEARL CONTINENTAL")
                                echo "Room Types Available: 1. Standard (10000), 2. Deluxe (11000)"
                        ;;

                esac


                read -p "Select room type (1-2): " rtype
                case $rtype in

                        1) room_type="Standard"; price=4000;;
                        2) room_type="Deluxe"; price=5000;;

                esac


                read -p "Enter number of days of stay: " sty
                bill=$(($price * $sty))
                echo "Your total bill for $sty days at $hotel ($room_type room) is: $bill"

        }


        backup_data(){

                backup_dir="backup_data.txt"

                read -p "Enter username: " username
                bu=$(grep "^$username" reservation.txt)

                echo "$bu" >> "$backup_dir"
                echo "Backup completed successfully."

        }


        validate_user_credentials() {

                valid_users=("user1" "user2" "user3")

                read -p "Enter username: " username
                if [[ " ${valid_users[@]} " =~ " $username " ]]; then

                        echo "User authentication successful."

                else

                        echo "Invalid username. Authentication failed."
                fi

        }


        manage_reservations(){

                local reservations_file="reservation.txt"
                echo "1. Add reservation"
                echo "2. Modify reservation"
                echo "3. Delete reservation"
                read -p "Enter your choice: " choice

                case $choice in

                        1)
                                read -p "Enter username: " username
                                read -p "Enter room type: " room_type
                                read -p "Enter check-in date (YYYY-MM-DD): " checkin_date
                                read -p "Enter check-out date (YYYY-MM-DD): " checkout_date
                                echo "$username $room_type $checkin_date $checkout_date" >> "$reservations_file"
                                echo "Reservation added successfully."
                        ;;
                        2)
                                read -p "Enter username to modify reservation: " username
                                grep -q "^$username" "$reservations_file"


                                if [ $? -eq 0 ]; then

                                        temp_file=$(mktemp)
                                        grep -v "^$username" "$reservations_file" > "$temp_file"
                                        mv "$temp_file" "$reservations_file"
                                        read -p "Enter new room type: " room_type
                                        read -p "Enter new check-in date (YYYY-MM-DD): " checkin_date
                                        read -p "Enter new check-out date (YYYY-MM-DD): " checkout_date
                                        echo "$username $room_type $checkin_date $checkout_date" >> "$reservations_file"
                                        echo "Reservation modified successfully."

                                else

                                        echo "Reservation not found for $username."

                                fi


                        ;;
                        3)
                                read -p "Enter username to delete reservation: " username
                                grep -q "^$username" "reservations_file"


                                if [ $? -eq 0 ]; then

                                        temp_file=$(mktemp)
                                        grep -v "^$username" "$reservations_file" > "$temp_file"
                                        mv "$temp_file" "$reservation.txt"
                                        echo "Reservation deleted successfully."

                                else

                                        echo "Reservation not found for $username."
                                fi


                        ;;
                        *)
                                echo "Invalid choice"
                        ;;

                esac

        }


        calculate_bill() {

                read -p "Enter the room rate: " room_rate
                read -p "Enter number of days of stay: " days
                total_bill=$((room_rate * days))
                echo "Total bill for $days days of stay is: $total_bill"

        }


        check_room_availability() {

                read -p "Enter check-in date (YYYY-MM-DD): " checkin_date
                read -p "Enter check-out date (YYYY-MM-DD): " checkout_date


                available_rooms=$(awk -v checkin="$checkin_date" -v checkout="$checkout_date" '$3 < checkin || $2 > checkout {print $0}' reservation.txt)
                if [ -z "$available_rooms" ]; then

                        echo "Rooms are available for the selected dates."

                else

                        echo "Rooms are not available for the selected dates."

                fi

        }


        display_data() {

                read -p "Enter username: " username
                grep "^$username" reservation.txt

        }


        while true; do

                set_menu_choice

                case $menu_choice in

                        1) roombooking ;;
                        2) display_data ;;
                        3) backup_data ;;
                        4) validate_user_credentials ;;
                        5) manage_reservations ;;
                        6) calculate_bill ;;
                        7) check_room_availability ;;
                        exit) echo "Exiting. Goodbye!"; break ;;
                        *) echo "Invalid choice. Try again." ;;

                esac

                read temporary
                clear

        done

}


menu_2() {

        while true; do

                echo "---------------------------------------------"
                echo "          SERVER MANAGEMENT MENU"
                echo "---------------------------------------------"
                echo " "
                echo "1. List Running Services"
                echo "2. Check Disk Usage"
                echo "3. Extract IP Addresses from a File"
                echo "4. Mask Credit Card Numbers in a File"
                echo "5. Display System Information"
                echo "6. List All Users"
                echo "7. Find Recently Modified Files"
                echo "8. Check Website Status"
                echo "9. List Installed Packages"
                echo "10. Search for a Pattern in Files"
                echo "11. Display Top Memory Processes"
                echo "12. Display Top CPU Processes"
                echo "13. Display Network Interfaces"
                echo "14. Display Directory Disk Usage"
                echo "15. Display Open Ports"
                echo "16. Display System Load Average"
                echo "17. Display System Uptime"
                echo "18. Display Current Users"
                echo "Enter 'exit' to quit."
                echo " "
                echo "---------------------------------------------"
                echo "---------------------------------------------"
                echo " "
                read -p "Enter your choice: " choice
                clear


                case $choice in

                        1) list_services ;;
                        2) check_disk_usage ;;
                        3) read -p "Enter file name: " file; extract_ips "$file" ;;
                        4) read -p "Enter file name: " file; mask_credit_cards "$file" ;;
                        5) display_system_info ;;
                        6) list_users ;;
                        7) find_recently_modified_files ;;
                        8) read -p "Enter website URL: " website; check_website_status "$website" ;;
                        9) list_installed_packages ;;
                        10) read -p "Enter pattern to search: " pattern; search_files "$pattern" ;;
                        11) top_memory_processes ;;
                        12) top_cpu_processes ;;
                        13) display_network_interfaces ;;
                        14) display_directory_disk_usage ;;
                        15) display_open_ports ;;
                        16) display_load_average ;;
                        17) display_system_uptime ;;
                        18) display_current_users ;;
                        exit) echo "Exiting. Goodbye!"; break ;;
                        *) echo "Invalid choice. Try again." ;;

                esac

                read temporary
                clear

        done

}


run_c(){

        gcc final_package_c_code.c
        ./a.out
        read temporary
        clear

}


if [ "$#" -eq 1 ]; then

        if [ "$1" -eq 1 ]; then

                clear
                menu_1

        elif [ "$1" -eq 2 ]; then

                clear
                run_c

        else

                clear
                echo " "
                echo "<Usage> : ./filename.sh 1"
                echo "OR"
                echo "<Usage> : ./filename.sh 2"
                echo " "

        fi

elif [ "$#" -gt 1 ]; then

        clear
        echo " "
        echo "<Usage> : ./filename.sh arg1"
        echo "OR"
        echo "<Usage> : ./filename.sh"
        echo " "

else

        clear
        menu_2

fi
