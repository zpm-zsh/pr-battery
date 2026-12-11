#!/usr/bin/env zsh
source "${PROMPT_BUILDER:?set PROMPT_BUILDER to a zpm-zsh/prompt-builder checkout}/ci/harness.zsh"

load_plugin colors

local root="$(mktemp -d)"
trap 'command rm -rf "$root"' EXIT
mkdir -p "$root/bin" "$root/ps/BAT0" "$root/ps/AC"

battery() { # battery <capacity> <status>
  print -r -- $1 >| "$root/ps/BAT0/capacity"
  print -r -- $2 >| "$root/ps/BAT0/status"
}

PR_BATTERY_PATH="$root/ps"
path=( "$root/bin" $path )
hash -r
load_plugin pr-battery

battery 80 Charging
run_hooks
assert_match '80%' "$(plain "$pr_battery")" 'charging shows capacity'
assert_eq " $PR_BATTERY_CHARGING_SYMBOL 80%" "$(plain "$pr_battery")" 'charging shows charging symbol'
assert_eq ' ' "${pr_battery[1]}" 'segment starts with one space'

battery 55 Discharging
run_hooks
assert_eq " $PR_BATTERY_DISCHARGING_SYMBOL 55%" "$(plain "$pr_battery")" 'discharging shows discharging symbol'

battery 20 Discharging
run_hooks
assert_eq " $PR_BATTERY_LOW_SYMBOL 20%" "$(plain "$pr_battery")" 'capacity at the threshold is low'

battery 10 Charging
run_hooks
assert_eq " $PR_BATTERY_CHARGING_SYMBOL 10%" "$(plain "$pr_battery")" 'low but charging shows charging'

battery 100 Full
run_hooks
assert_eq '' "$pr_battery" 'hidden when full'

battery 80 'Not charging'
run_hooks
assert_eq '' "$pr_battery" 'hidden when plugged in and not charging'

PR_BATTERY_LOW=60
battery 55 Discharging
run_hooks
assert_eq " $PR_BATTERY_LOW_SYMBOL 55%" "$(plain "$pr_battery")" 'PR_BATTERY_LOW set after load takes effect'
PR_BATTERY_LOW=20

PR_BATTERY_DISCHARGING_SYMBOL='%'
run_hooks
assert_eq ' % 55%' "$(plain "$pr_battery")" 'a literal % in the symbol is shown'
PR_BATTERY_DISCHARGING_SYMBOL=D

PR_BATTERY_PATH="$root/none"
run_hooks
assert_eq '' "$pr_battery" 'hidden without a battery'

# macOS fallback through pmset, cached for PR_BATTERY_INTERVAL seconds
print -r -- $'#!/bin/sh\necho x >> "'$root$'/calls"\necho "Now drawing from \'Battery Power\'"\necho " -InternalBattery-0 (id=1)\t42%; discharging; 3:00 remaining present: true"' >| "$root/bin/pmset"
chmod +x "$root/bin/pmset"
hash -r
PR_BATTERY_INTERVAL=3600
run_hooks
assert_eq ' D 42%' "$(plain "$pr_battery")" 'pmset fallback shows the battery'
run_hooks
run_hooks
assert_eq 1 "$(wc -l < "$root/calls")" 'pmset is called once within the interval'
assert_eq ' D 42%' "$(plain "$pr_battery")" 'cached value is still shown'

harness_finish
