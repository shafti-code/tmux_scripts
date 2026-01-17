#!/bin/bash
path=$(pwd)

for i in $(seq 1 $1)
do
    tmux new-window -c "$path"
done
