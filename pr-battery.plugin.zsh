#!/usr/bin/env zsh

0="${${ZERO:-${0:#$ZSH_ARGZERO}}:-${(%):-%N}}"
0="${${(M)0:#/*}:-$PWD/$0}"

: ${PR_BATTERY_PATH:=/sys/class/power_supply}
: ${PR_BATTERY_INTERVAL:=60}
: ${PR_BATTERY_LOW:=20}
: ${PR_BATTERY_CHARGING_SYMBOL:='󰂄'}
: ${PR_BATTERY_DISCHARGING_SYMBOL:='󰁹'}
: ${PR_BATTERY_LOW_SYMBOL:='󰂃'}

if (( $+functions[zpm] )); then
  zpm load zpm-zsh/colors
fi

zmodload zsh/datetime

typeset -g pr_battery=''
typeset -gi _pr_battery_checked=0
typeset -g _pr_battery_capacity=''
typeset -g _pr_battery_status=''

# Sets _pr_battery_capacity and _pr_battery_status; capacity is empty when there is no battery.
function _pr_battery_read() {
  local -a bats=( ${PR_BATTERY_PATH}/BAT*/capacity(N) )
  if (( $#bats )); then
    _pr_battery_capacity=$(<${bats[1]})
    _pr_battery_status=''
    [[ -r ${bats[1]:h}/status ]] && _pr_battery_status=$(<${bats[1]:h}/status)
    return 0
  fi

  # macOS: pmset forks, so it is queried at most every PR_BATTERY_INTERVAL seconds.
  if (( ! $+commands[pmset] )); then
    _pr_battery_capacity=''
    _pr_battery_status=''
    return 0
  fi
  if (( _pr_battery_checked && EPOCHSECONDS - _pr_battery_checked < PR_BATTERY_INTERVAL )); then
    return 0
  fi
  _pr_battery_checked=$EPOCHSECONDS
  local out
  out=$(command pmset -g batt 2>/dev/null)
  _pr_battery_capacity=''
  _pr_battery_status=''
  if [[ $out =~ '([0-9]+)%; ([A-Za-z ]+)' ]]; then
    _pr_battery_capacity=$match[1]
    _pr_battery_status=$match[2]
    _pr_battery_status=${_pr_battery_status/Charged/Full}
  fi
}

function _pr_battery() {
  pr_battery=''

  _pr_battery_read

  [[ $_pr_battery_capacity == <-> ]] || return 0

  local color symbol
  case ${(L)_pr_battery_status} in
    charging)
      color=green
      symbol=$PR_BATTERY_CHARGING_SYMBOL
      ;;
    discharging)
      if (( _pr_battery_capacity <= PR_BATTERY_LOW )); then
        color=red
        symbol=$PR_BATTERY_LOW_SYMBOL
      else
        color=yellow
        symbol=$PR_BATTERY_DISCHARGING_SYMBOL
      fi
      ;;
    *) return 0 ;; # full, not charging, unknown
  esac

  pr_battery=" %{${c[$color]}${c[bold]}%}${symbol//\%/%%} $_pr_battery_capacity%%%{${c[reset]}%}"
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd _pr_battery
_pr_battery
