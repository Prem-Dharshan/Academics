#!/usr/bin/env bash

help() {
    echo "Usage:"
    echo
    echo "To run a server with the default parameters:"
    echo
    echo
    echo "Use the following environment variable to change the connection parameters:"
    echo
    echo "CHAT_PORT: Enter a chat port"
    echo
    echo "Example:"
    echo
    echo "   CHAT_PORT=9999 CHAT_COLOR=red"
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

    if [ "$choice" = "1" ]; then

        echo "Enter port"
        read CHAT_PORT
        while true; do
                nc -l -v $CHAT_PORT
        done

    elif [ "$choice" = "2" ]; then
        echo
        help

    elif [ "$choice" = "3" ]; then
        break

    else
        echo "Invalid choice."
    fi
done
