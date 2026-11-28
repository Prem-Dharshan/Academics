while true; do
    echo "The Following options are available:"
    echo "Press 1. To Sign - In"
    echo "Press 2. To Sign - Up"
    echo "Press 3.Exit"
    read -p "Dear user enter your option:" opt
    case $opt in
        1)
        read -p "Dear user enter your user name:" user_name
        flag=0
        users=()
        users+=$(awk -F ',' '{print $1}' registration.txt)
        echo $users
        for i in ${users[@]}; do
            if [[ "$i" == "$user_name" ]] ; then
                echo "The username is:$i,$user_name"
                flag=1
                break
            else
                flag=0
            fi
        done
        if [[ $flag -eq 1 ]] ; then
            #echo "The entered username is available."
            count=0
                while [ $count -lt 5 ]; do
                    read -s -p "Enter the password: " pass
                    echo
                    pass_list=($(awk -F ',' -v uname="$user_name" '$1 == uname {print $2}' registration.txt))
                    if [[ $pass == $pass_list ]]; then
                            echo "Dear $uname you have successfully logged in."
                            flag=1
			    echo "1.Disk Scheduling Algorithms"
			    echo "2.Image Resizer"
			    read -p "Enter the option:" op
			    if [[ $op -eq 1 ]]; then
			    	./disk_sched.sh
			    else
				./image_resizer.sh
			    fi
                            break
                    else
                            flag=2
                            echo "Dear $uname, you have entered a wrong password. Please try again."
                    fi
                    ((count++))
                done
        else
            echo "The username is not available."
	    fi
	;;

        2)

        echo "Welcome to the Registration Page."
        echo "Enter the following details to create an account."
        read -p "Dear user enter your name:" name
        echo "Your name has been successfully entered."

        read -p "Username:" uname

        ucheck()
        {
            if [[ "$uname" == *" "* ]] ; then
                echo "No"
            else
                echo "Yes"
            fi
        }

        uans=$(ucheck)
        while [ $uans == "No" ] ; do
            echo "Username is invalid. No whitespace is allowed."
            echo "Please enter your username again."
            read -p "Username:" uname
            uans=$(ucheck)
        done
        echo "Your username has been set to:$uname successfully."

        mailcheck()
        {
            if echo $email | grep -qE "^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$" ; then
                echo "Yes"
            else
                echo "No"
            fi
        }

        read -p "Enter your E-mail id:" email
        eans=$(mailcheck)
        while [ $eans == "No" ] ; do
            echo "Entered E-mail is invalid."
            echo "Please enter your E-mail again."
            read -p "E-mail Id:" email
            eans=$(mailcheck)
        done
        echo "Your email is valid and successfully entered."

        read -p "Enter your contact mobile number:" phone

        check_password()
        {
            min_length=8
                has_uppercase="[A-Z]"
                has_lowercase="[a-z]"
                has_digit="[0-9]"
                has_special="[@#$%^&+=]"
                success=0
                while [[ $success==0 ]] ; do
                read -s -p "Enter your password: " password
                echo
                    if [ ${#password} -lt $min_length ]; then
                        echo "Password must be at least $min_length characters long. Failed to save your password."
                    success=0

                    elif ! [[ $password =~ $has_uppercase && $password =~ $has_lowercase && $password =~ $has_digit && $password =~ $has_special ]]; then
                        echo "Password must contain at least one uppercase letter, one lowercase letter, one digit, and one special character. Failed to save your password."
                    success=0

                else
                    echo "Password is strong and is saved successfully."
                        success=1
                    break

                fi
            #echo "The value of success is:$success"
                done
        }
        check_password
	echo "$uname,$password,$name,$phone,$email" >> registration.txt
	echo "All your details have been entered successfully."
        ;;
        *)
        echo "Thank you for using our project!"
        exit 0
	;;
    esac
done

