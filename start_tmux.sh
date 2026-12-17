
#!/bin/bash

SESSION="main"
RESURRECT_FILE="$HOME/dotfiles/tmux_resurrect_save_files/last"

# --------------------------------------------------
# Prevent nested tmux sessions
# --------------------------------------------------

if [ -n "$TMUX" ]; then
    echo "Already inside a tmux session. Skipping startup."
    exit 0
fi

# --------------------------------------------------
# Attach if session already exists
# --------------------------------------------------

if tmux has-session -t "$SESSION" 2>/dev/null; then
    exec tmux attach-session -t "$SESSION"
    exit 0
fi

# --------------------------------------------------
# Read pane working directories
# --------------------------------------------------

PANE0_DIR="$HOME"
PANE1_DIR="$HOME"
PANE2_DIR="$HOME"

if [ -f "$RESURRECT_FILE" ]; then
    PANE0_DIR=$(grep "^pane" "$RESURRECT_FILE" | awk 'NR==1{print $8}' | sed 's/^://')
    PANE1_DIR=$(grep "^pane" "$RESURRECT_FILE" | awk 'NR==2{print $8}' | sed 's/^://')
    PANE2_DIR=$(grep "^pane" "$RESURRECT_FILE" | awk 'NR==3{print $8}' | sed 's/^://')

    [ -d "$PANE0_DIR" ] || PANE0_DIR="$HOME"
    [ -d "$PANE1_DIR" ] || PANE1_DIR="$HOME"
    [ -d "$PANE2_DIR" ] || PANE2_DIR="$HOME"
fi

# --------------------------------------------------
# Create session
# --------------------------------------------------

#tmux new-session -d -s "$SESSION" -c "$PANE0_DIR"

# Top pane
#PANE0=$(tmux display-message -t "$SESSION:0.0" -p "#{pane_id}")

## Split bottom
#tmux split-window -v -p 50 \
#    -t "$PANE0" \
#    -c "$PANE1_DIR"

## Split bottom into two
#tmux split-window -h -p 50 \
#    -t "$SESSION:0.1" \
#    -c "$PANE2_DIR"


tmux new-session -d -s "$SESSION" -c "$PANE0_DIR"

PANE0=$(tmux display-message -t "$SESSION:0.0" -p "#{pane_id}")

PANE1=$(tmux split-window -v -p 50 -t "$PANE0" -c "$PANE1_DIR" -P -F "#{pane_id}")

PANE2=$(tmux split-window -h -p 50 -t "$PANE1" -c "$PANE2_DIR" -P -F "#{pane_id}")

#tmux list-panes -t "$SESSION" \
#  -F 'ID=#{pane_id} INDEX=#{pane_index} TOP=#{pane_top} LEFT=#{pane_left} WIDTH=#{pane_width} HEIGHT=#{pane_height}'

# --------------------------------------------------
# Identify panes by position
# --------------------------------------------------

PANE0=$(tmux list-panes -t "$SESSION" \
    -F '#{pane_id} #{pane_top}' |
    sort -k2n | head -1 | awk '{print $1}')

PANE1=$(tmux list-panes -t "$SESSION" \
    -F '#{pane_id} #{pane_top} #{pane_left}' |
    awk '$2 > 0 && $3 == 0 {print $1}')

PANE2=$(tmux list-panes -t "$SESSION" \
    -F '#{pane_id} #{pane_top} #{pane_left}' |
    awk '$2 > 0 && $3 > 0 {print $1}')

# --------------------------------------------------
# Start applications
# --------------------------------------------------

sleep 0.5

tmux send-keys -t "$PANE0" 'btop' C-m
#tmux send-keys -t "$PANE2" 'tmux clock-mode' C-m

tmux clock-mode -t "$PANE2"

# Focus bottom left
tmux select-pane -t "$PANE1"

# --------------------------------------------------
# Attach
# --------------------------------------------------

# Focus bottom-left pane
tmux select-pane -t "$PANE1"

exec tmux attach-session -t "$SESSION"

