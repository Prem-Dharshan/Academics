#!/usr/bin/env bash

help() {
    echo "Usage:"
    echo
    echo "To run a client with the default parameters:"
    echo
    echo "   $0"
    echo
    echo "Use the following environment variables to change the connection parameters:"
    echo
    echo "* 'CHAT_HOST': Hostname or IP address of the server (default: localhost)"
    echo "* 'CHAT_PORT': TCP port (default: 12345)"
    echo "* 'CHAT_USER': Your username (default: the result of the 'whoami' command)"
    echo
    echo "Example:"
    echo
    echo "   CHAT_HOST=alice-laptop CHAT_PORT=9999 CHAT_USER=Bob $0"
    echo
}

echo "-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------"

echo "                                                                          Welcome to File transfer Application"

echo "----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------"

echo


echo "CHAT_HOST"
read CHAT_HOST
echo
echo "CHAT_PORT"
read CHAT_PORT
echo


while true; do

        echo "1.Send File"
        echo "2.Help"
        echo "3.Quit"
        echo "Enter choice"

        read choice

        if [ "$choice" = '1' ]; then

                echo "enter file"
                read send_file

                base64 $send_file > encoded_file

                echo "File transfered"

                nc -v $CHAT_HOST $CHAT_PORT < encoded_file



        elif [ "$choice" = '2' ]; then

                help

        elif [ "$choice" = '3' ]; then

                break
        fi

done
