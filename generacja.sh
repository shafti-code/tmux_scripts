#!/bin/bash
if [[ $1 == "polls" ]]; then
    proj="polls"
    prefix="mypolitics-polls"
elif [[ $1 == "ngo" ]]; then
    proj="ngo"
    prefix="ngo-manager"
elif [[ $1 == "dzialaj" ]]; then
    proj="dzialaj"
    prefix="dzialaj-org"
elif [[ $1 == "survey" ]]; then
    proj="survey"
    prefix="mypolitics-survey-producer"
else
    echo "first argument is invalid"
    exit 1
fi
if [[ $2 == "api" ]]; then
    ngo_path="$HOME/Projects/generacja_innowacja/$proj/$prefix-api/"
    name="$proj-api"
    runcommand="docker compose up -d --build && docker compose logs -f"
    test="docker compose exec app npm run test:functional"
elif [[ $2 == "app" ]]; then
    ngo_path="$HOME/Projects/generacja_innowacja/$proj/$prefix-app/"
    name="$proj-app"
    runcommand="yarn dev"
else
    ngo_path="$HOME/Projects/generacja_innowacja/$proj/"
    name="$proj"
fi

docker info
if [[ $? != 0 ]]; then
    docker desktop start
fi

tmux new-session -A -d -n code -s $name -c $ngo_path
tmux send-keys -t $name:code "vim ." C-m

if [[ $name == "$proj-api" ]]; then
    tmux new-window -t $name -n docker -c $ngo_path 
    tmux new-window -t $name -n testing -c $ngo_path
    tmux new-window -t $name -n logs -c $ngo_path 
    tmux send-keys -t $name:logs "$runcommand" C-m
    tmux send-keys -t $name:testing "$test"
elif [[ $name == "$proj-app" ]]; then
    tmux new-window -t $name -n next -c $ngo_path 
    tmux send-keys -t $name:next "$runcommand" C-m
    tmux new-window -t $name -n countdown -c $ngo_path 
fi
tmux new-window -t $name -n git -c $ngo_path
tmux switch-client -t $name:code
if [[ $name == "$proj-app" ]]; then
    tmux switch-client -t $name:countdown
    for i in 1 2 3 4 5; do
    sleep 1
    num=$((6-$i))
    tmux send-keys -t $name:countdown "clear && echo $num" C-m
done
    open http://localhost:3000/
    tmux kill-window -t $name:countdown
fi

if [[ !$TMUX ]]; then
    tmux a
fi
