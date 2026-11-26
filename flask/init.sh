#!/bin/bash

INFO_COLOR="\033[36;1m"
ERROR_COLOR="\033[31;1m"
NO_COLOR="\033[0m"

display_msg() {
    local msg="$1"
    local type=${2:-""}

    if [ -n "$type" ]; then
        if [ "$type" = "error" ]; then
            echo -e "$ERROR_COLOR $msg $NO_COLOR"
        elif [ "$type" = "info"]; then
            echo -e "$INFO_COLOR $msg $NO_COLOR"
        fi
    else
        echo -e "$INFO_COLOR $msg $NO_COLOR"
    fi
}

display_msg "init script has started.." 


create_flask_app() {
    if [ ! -d ".venv" ]; then
        display_msg " downloading venv..."
        python3 -m venv .venv
    fi
    pip3 install -U Flask
    pip3 install python-dotenv
    pip3 freeze > requirements.txt
}

export FLASK_DEBUG=1
export FLASK_APP=app.main

flask run --host=0.0.0.0 --port=3000