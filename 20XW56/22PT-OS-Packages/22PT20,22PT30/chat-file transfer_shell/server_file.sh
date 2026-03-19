#!/usr/bin/env bash

help() {
    echo "Usage:"
    echo
    echo "To run a server with the default parameters:"
    echo
    echo "   $0"
    echo
    echo "Use the following environment variable to change the connection parameters"
    echo
    echo "'CHAT_PORT': TCP port (default: 12345)"
    echo
    echo "Example:"
    echo
    echo "   CHAT_PORT=9999 $0"
    echo
}

echo "----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------"
echo "                                                                           Welcome to File Transfer Application"
echo "----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------"

echo

echo "enter port"
read CHAT_PORT

echo "Running the server on port $CHAT_PORT"
echo

while true; do

        echo "1.Receive File"
        echo "2.Decrypt the received File"
        echo "3.Help"
        echo "4.Quit"

        echo "Enter choice"
        read choice

        if [ "$choice" = '1' ]; then

                nc -l -v -p $CHAT_PORT > received_file
                echo "File received"


        elif [ "$choice" = '2' ]; then
                cat received_file|base64 -d >recv_file

        elif [ "$choice" = '3' ]; then
                help

        elif [ "$choice" = '4' ]; then
                break
        fi
done
