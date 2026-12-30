#!/bin/bash

# Minimal monochrome status bar for Antigravity CLI
C_RESET=$'\033[0m'
C_VALUE=$'\033[38;5;255m'   # white for active values
C_SUBTLE=$'\033[38;5;248m'  # light muted grey
C_MUTED=$'\033[38;5;245m'   # mid muted grey (effort suffix)
C_DIM=$'\033[38;5;242m'     # dark muted grey (middot, empty bar)
C_ACCENT=$'\033[38;5;180m'  # single soft warm accent (dirty *, high usage)
C_CLAUDE=$'\033[38;2;215;119;87m'  # Anthropic orange (#D77757) for Claude

SEP="  ${C_DIM}·${C_RESET}  "

input=$(cat)

model_raw=""
initial_cwd=""
session_id=""
transcript_path=""
vcs_branch=""
pct=0
json_width=""

if [[ -n "$input" ]]; then
    if parsed=$(jq -r '
        if type == "object" then
            [
                ((.model.display_name // .model.id // "") | tostring | gsub("[\r\n]"; " ")),
                ((.cwd // "") | tostring | gsub("[\r\n]"; " ")),
                ((.session_id // "") | tostring | gsub("[\r\n]"; " ")),
                ((.transcript_path // "") | tostring | gsub("[\r\n]"; " ")),
                ((.vcs.branch // "") | tostring | gsub("[\r\n]"; " ")),
                ((.context_window.used_percentage // 0) | tonumber? // 0 | round | tostring),
                ((.terminal_width // "") | tostring | gsub("[\r\n]"; " "))
            ] | .[]
        else
            empty
        end
    ' <<< "$input" 2>/dev/null); then
        mapfile -t fields <<< "$parsed"
        model_raw="${fields[0]:-}"
        initial_cwd="${fields[1]:-}"
        session_id="${fields[2]:-}"
        transcript_path="${fields[3]:-}"
        vcs_branch="${fields[4]:-}"
        pct="${fields[5]:-0}"
        json_width="${fields[6]:-}"
    fi
fi

# Compact model label: lowercase, strip "Gemini " prefix, shorten medium -> med
model="${model_raw,,}"
model="${model#gemini }"
re_medium='^(.*[^a-z]|)medium([^a-z].*|)$'
if [[ "$model" =~ $re_medium ]]; then
    model="${BASH_REMATCH[1]}med${BASH_REMATCH[2]}"
fi

re_effort='^(.+)[[:space:]](\([^)]+\))$'
if [[ -z "$model" ]]; then
    seg_model="${C_MUTED}?${C_RESET}"
elif [[ "$model" =~ $re_effort ]]; then
    seg_model="${C_VALUE}${BASH_REMATCH[1]}${C_MUTED} ${BASH_REMATCH[2]}${C_RESET}"
else
    seg_model="${C_VALUE}${model}${C_RESET}"
fi

# Resolve cwd (prefer latest run_command Cwd from transcript when available)
cwd="$initial_cwd"
if [[ -n "$session_id" ]]; then
    transcript="$HOME/.gemini/antigravity-cli/brain/$session_id/.system_generated/logs/transcript.jsonl"
    [[ ! -f "$transcript" ]] && transcript="$transcript_path"
    if [[ -n "$transcript" && -f "$transcript" ]]; then
        last_cwd=$(jq -R -r 'fromjson? | .tool_calls[]? | select(.name == "run_command") | ((.args.Cwd // "") | (fromjson? // .))' "$transcript" 2>/dev/null | tail -n 1)
        last_cwd="${last_cwd/#\~/$HOME}"
        if [[ -n "$last_cwd" && "$last_cwd" != /* && -n "$initial_cwd" ]]; then
            last_cwd="$initial_cwd/$last_cwd"
        fi
        if [[ -n "$last_cwd" && -d "$last_cwd" ]]; then
            cwd=$(cd "$last_cwd" 2>/dev/null && pwd || echo "$last_cwd")
        fi
    fi
fi

dir=""
if [[ -n "$cwd" ]]; then
    dir="${cwd%/}"
    dir="${dir##*/}"
    [[ -z "$dir" ]] && dir="/"
fi

# Git branch (only when inside a git repo, with tiny * when dirty)
branch=""
dirty=""
if [[ -n "$cwd" && -d "$cwd" ]]; then
    if git -C "$cwd" --no-optional-locks rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        if [[ "$cwd" == "$initial_cwd" && -n "$vcs_branch" ]]; then
            branch="$vcs_branch"
        else
            branch=$(git -C "$cwd" --no-optional-locks branch --show-current 2>/dev/null)
        fi
        if [[ -z "$branch" ]]; then
            branch=$(git -C "$cwd" --no-optional-locks rev-parse --short HEAD 2>/dev/null)
        fi
        if [[ -n "$(git -C "$cwd" --no-optional-locks status --porcelain 2>/dev/null | head -n 1)" ]]; then
            dirty="*"
        fi
    fi
elif [[ -n "$vcs_branch" ]]; then
    branch="$vcs_branch"
fi

# Clamp percentage and build 10-char thin progress bar
[[ "$pct" =~ ^-?[0-9]+$ ]] || pct=0
(( pct < 0 )) && pct=0
(( pct > 100 )) && pct=100

bar_width=10
filled=$(( (pct + 5) / 10 ))
(( filled > bar_width )) && filled=$bar_width
(( filled < 0 )) && filled=0
empty=$(( bar_width - filled ))

bar_fill_color="$C_SUBTLE"
(( pct >= 80 )) && bar_fill_color="$C_ACCENT"

bar_filled=""
bar_empty=""
for ((i = 0; i < filled; i++)); do bar_filled+="━"; done
for ((i = 0; i < empty; i++)); do bar_empty+="─"; done

seg_ctx=""
[[ -n "$bar_filled" ]] && seg_ctx+="${bar_fill_color}${bar_filled}"
[[ -n "$bar_empty" ]] && seg_ctx+="${C_DIM}${bar_empty}"
seg_ctx+=" ${C_VALUE}${pct}%${C_RESET}"

# Terminal width (main-bar right-alignment + top-line truncation)
width=""
if [[ "${COLUMNS:-}" =~ ^[0-9]+$ ]] && (( COLUMNS > 0 )); then
    width="$COLUMNS"
elif [[ "$json_width" =~ ^[0-9]+$ ]] && (( json_width > 0 )); then
    width="$json_width"
else
    tput_cols=$(tput cols 2>/dev/null || true)
    if [[ "$tput_cols" =~ ^[0-9]+$ ]] && (( tput_cols > 0 )); then
        width="$tput_cols"
    else
        width=80
    fi
fi

# UTF-8 so ${#str} counts characters, not bytes
if [[ "${LC_ALL:-${LC_CTYPE:-${LANG:-}}}" != *[Uu][Tt][Ff]* ]]; then
    LC_ALL=C.UTF-8
fi

# Claude status: ONLY this chat's state file. No session_id or no file -> nothing.
#   running (pid alive) -> orange top line + Claude model replaces seg_model + Claude ctx bar
#   error (<= 60s old)  -> coral-red top line
#   done / anything else -> nothing (single monochrome bar)
claude_line=""
seg_claude_ctx=""
if [[ -n "$session_id" ]]; then
    claude_state="$HOME/.cache/agy-claude/state-${session_id//[^A-Za-z0-9._-]/_}.json"
    if [[ -f "$claude_state" ]] && c_parsed=$(jq -r '
            def s: tostring | gsub("[\r\n\t]"; " ");
            [(.status // "" | s), (.model // "" | s), (.pid // 0 | s), (.ctx_pct // "" | s),
             (.task // "" | s), (.error // "" | s), (.ts // 0 | s)] | .[]
        ' "$claude_state" 2>/dev/null); then
        mapfile -t c_fields <<< "$c_parsed"
        c_status="${c_fields[0]:-}"
        c_model="${c_fields[1]:-}"
        c_pid="${c_fields[2]:-0}"
        c_pct="${c_fields[3]:-}"
        c_task="${c_fields[4]:-}"
        c_err="${c_fields[5]:-}"
        c_ts="${c_fields[6]:-0}"
        printf -v now_ts '%(%s)T' -1

        claude_text=""
        claude_color=""
        if [[ "$c_status" == "running" && "$c_pid" =~ ^[1-9][0-9]*$ ]] && kill -0 "$c_pid" 2>/dev/null; then
            seg_model="${C_CLAUDE}claude ${C_MUTED}${c_model}${C_RESET}"
            claude_text="✳ Waiting for Claude${c_task:+ to ${c_task}}…"
            claude_color="$C_CLAUDE"
            if [[ "$c_pct" =~ ^[0-9]+$ ]]; then
                (( c_pct > 100 )) && c_pct=100
                c_filled=$(( (c_pct + 5) / 10 ))
                c_bar_filled=""
                c_bar_empty=""
                for ((i = 0; i < 10; i++)); do
                    if (( i < c_filled )); then c_bar_filled+="━"; else c_bar_empty+="─"; fi
                done
                seg_claude_ctx="${C_CLAUDE}✳ ${c_bar_filled}${C_DIM}${c_bar_empty} ${C_VALUE}${c_pct}%${C_RESET}"
            fi
        elif [[ "$c_status" == "error" && "$c_ts" =~ ^[0-9]+$ ]] && (( now_ts - c_ts <= 60 )); then
            claude_text="✕ Claude failed${c_err:+: ${c_err}}"
            claude_color=$'\033[38;2;242;121;143m'
        fi

        if [[ -n "$claude_text" ]]; then
            max=$(( width - 1 ))
            (( max > 1 && ${#claude_text} > max )) && claude_text="${claude_text:0:max-1}…"
            claude_line="${claude_color}${claude_text}${C_RESET}"
        fi
    fi
fi

# Assemble main bar
segments=("$seg_model")
[[ -n "$dir" ]] && segments+=("${C_VALUE}${dir}${C_RESET}")
if [[ -n "$branch" ]]; then
    if [[ -n "$dirty" ]]; then
        segments+=("${C_VALUE}${branch}${C_ACCENT}*${C_RESET}")
    else
        segments+=("${C_VALUE}${branch}${C_RESET}")
    fi
fi
segments+=("$seg_ctx")
[[ -n "$seg_claude_ctx" ]] && segments+=("$seg_claude_ctx")

output=""
for ((i = 0; i < ${#segments[@]}; i++)); do
    (( i > 0 )) && output+="$SEP"
    output+="${segments[$i]}"
done

# Right-align the MAIN bar only (1 column of right padding to prevent wrap)
plain="$output"
re_ansi=$'\033\\[[0-9;]*m'
while [[ "$plain" =~ $re_ansi ]]; do
    plain="${plain//"${BASH_REMATCH[0]}"/}"
done
visible_len=${#plain}

pad=$(( width - visible_len - 1 ))
(( pad < 0 )) && pad=0
printf -v padding '%*s' "$pad" ''

# Optional left-aligned Claude line sits directly above the main bar
[[ -n "$claude_line" ]] && printf '%s\n' "$claude_line"
printf '%s%s\n' "$padding" "$output"
