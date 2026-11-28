#!/usr/bin/env bash

help() {
    echo "Usage:"
    echo
    echo "To connect to a server:"
    echo
    echo
    echo "Example:"
    echo
    echo "   $0 localhost 12345"
    echo
}

echo "--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------"
echo "                                                                          Welcome to Chatting system"
echo "--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------"

while true; do
    echo "What would you like to do?"
    echo "1. Chat"
    echo "2. Help"
    echo "3. Quit"

    echo "Enter Choice"
    read choice

    if [ "$choice" = '1' ]; then

        echo "Enter your CHAT_HOST:"
        read  CHAT_HOST
        echo "Enter port"
        read CHAT_PORT
        while true; do
                nc -v $CHAT_HOST $CHAT_PORT
        done

    elif [ "$choice" = '2' ]; then
        help

    elif [ "$choice" = '3' ]; then
        break

    else
        echo "Invalid choice."
    fi
done
