#!/usr/bin/env bash

CONFIG_FILE="$HOME/.config/illogical-impulse/config.json"
JSON_PATH=".screenRecord.savePath"

CUSTOM_PATH=$(jq -r "$JSON_PATH" "$CONFIG_FILE" 2>/dev/null)

RECORDING_DIR=""

if [[ -n "$CUSTOM_PATH" ]]; then
    RECORDING_DIR="$CUSTOM_PATH"
else
    RECORDING_DIR="$HOME/Videos" # Use default path
fi

getdate() {
    date '+%Y-%m-%d_%H.%M.%S'
}
getaudiooutput() {
    pactl list sources | grep 'Name' | grep 'monitor' | cut -d ' ' -f2
}
getactivemonitor() {
    hyprctl monitors -j | jq -r '.[] | select(.focused == true) | .name'
}

mkdir -p "$RECORDING_DIR"
cd "$RECORDING_DIR" || exit

# parse --region <value> without modifying $@ so other flags like --fullscreen still work
ARGS=("$@")
MANUAL_REGION=""
SOUND_FLAG=0
FULLSCREEN_FLAG=0
for ((i=0;i<${#ARGS[@]};i++)); do
    if [[ "${ARGS[i]}" == "--region" ]]; then
        if (( i+1 < ${#ARGS[@]} )); then
            MANUAL_REGION="${ARGS[i+1]}"
        else
            notify-send "Recording cancelled" "No region specified for --region" -a 'Recorder' & disown
            exit 1
        fi
    elif [[ "${ARGS[i]}" == "--sound" ]]; then
        SOUND_FLAG=1
    elif [[ "${ARGS[i]}" == "--fullscreen" ]]; then
        FULLSCREEN_FLAG=1
    fi
done

if pidof gpu-screen-recorder > /dev/null; then
    notify-send "Recording Stopped" "Stopped" -a 'Recorder' &
    kill -SIGINT $(pidof gpu-screen-recorder)
else
    GSR_ARGS=(-pixfmt yuv420 -o './recording_'"$(getdate)"'.mp4')
    if [[ $SOUND_FLAG -eq 1 ]]; then
        GSR_ARGS+=(-a default_output)
    fi

    if [[ $FULLSCREEN_FLAG -eq 1 ]]; then
        GSR_ARGS+=(-w "$(getactivemonitor)")
    else
        # If a manual region was provided via --region, convert X,Y WxH to WxH+X+Y if needed; otherwise run slurp.
        if [[ -n "$MANUAL_REGION" ]]; then
            if [[ "$MANUAL_REGION" =~ ^([0-9]+),([0-9]+)[[:space:]]+([0-9]+)x([0-9]+)$ ]]; then
                region="${BASH_REMATCH[3]}x${BASH_REMATCH[4]}+${BASH_REMATCH[1]}+${BASH_REMATCH[2]}"
            else
                region="$MANUAL_REGION"
            fi
        else
            if ! region="$(slurp -f "%wx%h+%x+%y" 2>&1)"; then
                notify-send "Recording cancelled" "Selection was cancelled" -a 'Recorder' & disown
                exit 1
            fi
        fi
        GSR_ARGS+=(-w "$region")
    fi

    notify-send "Starting recording" 'recording_'"$(getdate)"'.mp4' -a 'Recorder' & disown
    gpu-screen-recorder "${GSR_ARGS[@]}"
fi