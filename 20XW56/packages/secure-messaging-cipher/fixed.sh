#!/bin/bash

# Create alphabet array
array=()
for (( i=0; i<26; i++ ))
do
    alphabet=$(printf "\\$(printf '%03o' "$((i + 97))")")
    array+=("$alphabet")
done

# Encode function
encode() {
    local string=""
    local code=""
    local file=$1
    local shift=$2

    for (( i=0; i<26; i++ ))
    do
        string+="${array[$i]}"
        code+="${array[$(((i+shift)%26))]}"
    done

    sed -i.bak "y/$string/$code/" "$file"  # Cross-platform sed usage
}

# Decode function
decode() {
    local string=""
    local code=""
    local file=$1
    local shift=$2

    for (( i=0; i<26; i++ ))
    do
        string+="${array[$i]}"
        code+="${array[$(( (i-shift+26) % 26 ))]}"  # Fix for negative values
    done

    sed -i.bak "y/$string/$code/" "$file"
}

# Main program loop
while true
do
    f=0
    a=0
    while [[ $f -eq 0 ]]
    do
        echo '1. Login'
        echo '2. Sign Up'
        echo '3. Exit'
        echo 'Enter your choice:'
        read -r ch
        if [[ $ch == '1' ]]
        then
            echo 'Enter username:'
            read -r name
            echo 'Enter password:'
            read -r pass

            var=$(grep -o "${name}->${pass}" userlog)
            echo "$var"
            if [[ $var == "${name}->${pass}" ]]
            then
                echo 'Login Successful'
                break
            else
                aval=$(grep "${name}->${pass}" adminuser)
                if [[ $aval == "${name}->${pass}" ]]
                then
                    f=1
                    a=1
                    echo 'Admin Login Successful'
                else
                    echo 'Login Unsuccessful'
                fi
            fi
        elif [[ $ch == '2' ]]
        then
            echo 'Enter username:'
            read -r name
            echo 'Enter new password:'
            read -r pass
            echo 'Enter new password again:'
            read -r newpass

            var=$(grep -o "${name}->${pass}" userlog)
            if [[ $pass == "$newpass" && -z "$var" ]]
            then
                echo 'Enter encryption number:'
                read -r encrypt
                echo "${name}->${pass}->${encrypt}" >> userlog
                mkdir -p "./message/${name}"  # Create message directory for user
                echo 'Sign Up Successful'
            else
                echo 'Sign Up Unsuccessful'
            fi
        elif [[ $ch == '3' ]]
        then
            exit 0
        else
            echo 'Invalid Choice!'
        fi
    done

    # Admin tasks if user is admin
    if [[ $a -eq 1 ]]
    then
        while true
        do
            echo '1. Entry status'
            echo '2. Exit status'
            echo '3. Create admin user'
            echo '4. Messages sent'
            echo '5. Messages received'
            echo '6. Exit'
            echo 'Enter your choice:'
            read -r ach

            if [[ $ach -eq 1 ]]
            then
                grep 'Entry' entrylog | sed 's/ E/\nE/g'
            elif [[ $ach -eq 2 ]]
            then
                grep 'Exit' entrylog | sed 's/ E/\nE/g'
            elif [[ $ach -eq 3 ]]
            then
                echo 'Username:'
                read -r user
                echo 'Password:'
                read -r pass
                echo 'New Password:'
                read -r newpass
                val=$(grep "${user}->${pass}" adminuser)
                if [[ -z "$val" && $pass == "$newpass" ]]
                then
                    echo "${user}->${pass}" >> adminuser
                else
                    echo 'User already exists or password does not match'
                fi
            elif [[ $ach -eq 4 ]]
            then
                grep 'sent' entrylog
            elif [[ $ach -eq 5 ]]
            then
                grep 'received' entrylog
            elif [[ $ach -eq 6 ]]
            then
                exit 0
            else
                echo 'Invalid Choice'
            fi
        done
    fi

    # User interaction
    while true
    do
        echo '1. Display All Messages'
        echo '2. Display Unread Messages'
        echo '3. Send Message'
        echo '4. Read Message'
        echo '5. Logout'
        echo 'Enter your choice:'
        read -r mch

        if [[ $mch == '1' ]]
        then
            ls "./message/${name}"
        elif [[ $mch == '2' ]]
        then
            unread_count=$(find "./message/${name}" -type f -name '*.u' | wc -l)
            if [[ $unread_count -gt 0 ]]
            then
                ls ./message/${name}/*.u
            else
                echo 'No unread messages'
            fi
        elif [[ $mch == '3' ]]
        then
            echo 'Enter recipient username:'
            read -r senduser

            var=$(grep -o "$senduser" userlog)
            if [[ -z "$var" ]]
            then
                echo 'User does not exist'
                continue
            fi

            echo 'Enter message topic:'
            read -r filename
            echo 'Enter the message:'
            echo "Message from $name" > "$filename.u"
            cat >> "$filename.u"
            cryptnum=$(grep "$senduser" userlog | cut -d '>' -f3)
            encode "$filename.u" "$cryptnum"
            mv "$filename.u" "./message/$senduser"

            year=$(date +'%Y')
            month=$(date +'%m')
            day=$(date +'%A')
            time=$(date +'%T')

            echo "In $year,$month,$day,$time $name sent message to $senduser" >> entrylog
            echo "In $year,$month,$day,$time $senduser received a message from $name" >> entrylog

        elif [[ $mch == '4' ]]
        then
            echo 'Enter message name:'
            read -r filename
            if [[ -f "./message/${name}/${filename}" ]]
            then
                if [[ "$filename" == *.u ]]
                then
                    cryptnum=$(grep "$name" userlog | cut -d '>' -f3)
                    decode "./message/${name}/${filename}" "$cryptnum"
                    cat "./message/${name}/${filename}"
                    mv "./message/${name}/${filename}" "./message/${name}/${filename%.u}.r"
                else
                    cat "./message/${name}/${filename}"
                fi
            else
                echo 'Message does not exist'
            fi
        elif [[ $mch == '5' ]]
        then
            break
        else
            echo 'Invalid Choice!'
        fi
    done
done
