# Plugin for ZSH who display battery info

Plugin creates a global variable `pr_battery` with the battery charge that can be displayed in prompts.
It is empty when the battery is full, plugged in without charging, or missing.

On Linux the charge is read from `$PR_BATTERY_PATH/BAT*/{capacity,status}` with zsh only, no fork.
On macOS it falls back to `pmset -g batt`, called at most every `PR_BATTERY_INTERVAL` seconds.

Colours: green while charging, yellow while discharging, red at or below `PR_BATTERY_LOW`.

### Example

```sh
PROMPT='$pr_battery ...REST OF PROMPT'
```

## Settings

Set these before the prompt is drawn; they are read on every prompt.

| Variable | Default | Description |
|---|---|---|
| `PR_BATTERY_PATH` | `/sys/class/power_supply` | Directory with the `BAT*` entries |
| `PR_BATTERY_INTERVAL` | `60` | Seconds between `pmset` calls on macOS |
| `PR_BATTERY_LOW` | `20` | Percent at or below which a discharging battery is low |
| `PR_BATTERY_CHARGING_SYMBOL` | `󰂄` | Symbol while charging (U+F0084, nf-md-battery_charging) |
| `PR_BATTERY_DISCHARGING_SYMBOL` | `󰁹` | Symbol while discharging (U+F0079, nf-md-battery) |
| `PR_BATTERY_LOW_SYMBOL` | `󰂃` | Symbol at a low charge (U+F0083, nf-md-battery_alert) |

## Installation

### This plugin depends on [zsh-colors](https://github.com/zpm-zsh/colors)

If you don't use [zpm](https://github.com/zpm-zsh/zpm), install it manually and activate it before this plugin.
If you use zpm you don’t need to do anything

### If you use [oh-my-zsh](https://github.com/robbyrussell/oh-my-zsh)

* Clone this repository into `~/.oh-my-zsh/custom/plugins`
```sh
cd ~/.oh-my-zsh/custom/plugins
git clone https://github.com/zpm-zsh/pr-battery
```
* After that, add `pr-battery` to your oh-my-zsh plugins array.

### If you use [Zgen](https://github.com/tarjoilija/zgen)

1. Add `zgen load zpm-zsh/pr-battery` to your `.zshrc` with your other plugin
2. run `zgen save`

### If you use my [ZPM](https://github.com/zpm-zsh/zpm)

* Add `zpm load zpm-zsh/pr-battery` into your `.zshrc`
