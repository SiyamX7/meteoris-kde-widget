#!/bin/bash

now=0; full=0; charging=0; discharging=0; full_cnt=0; bat_cnt=0
for d in /sys/class/power_supply/BAT*; do
    [ -d "$d" ] || continue
    bat_cnt=$((bat_cnt+1))
    name=$(basename "$d")
    if [ -f "$d/energy_now" ] && [ -f "$d/energy_full" ]; then
        n=$(cat "$d/energy_now"); f=$(cat "$d/energy_full")
    elif [ -f "$d/charge_now" ] && [ -f "$d/charge_full" ]; then
        n=$(cat "$d/charge_now"); f=$(cat "$d/charge_full")
    else
        n=0; f=0
    fi
    now=$((now+n)); full=$((full+f))
    s=$(cat "$d/status" 2>/dev/null)
    [ -z "$s" ] && s=Unknown
    [ "$s" = "Charging" ] && charging=1
    [ "$s" = "Discharging" ] && discharging=1
    [ "$s" = "Full" ] && full_cnt=$((full_cnt+1))
    if [ "$f" -gt 0 ]; then pct=$((n*100/f)); else pct=0; fi
    echo "BAT:${name}:${pct}:${s}"
done
if [ "$bat_cnt" -gt 0 ]; then
    if [ "$full" -gt 0 ]; then aggpct=$((now*100/full)); else aggpct=0; fi
    if [ "$charging" -eq 1 ]; then aggstatus=Charging
    elif [ "$discharging" -eq 1 ]; then aggstatus=Discharging
    elif [ "$full_cnt" -eq "$bat_cnt" ]; then aggstatus=Full
    else aggstatus=Unknown
    fi
    echo "AGG:${aggpct}:${aggstatus}"
fi
