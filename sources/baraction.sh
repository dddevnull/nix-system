#!/bin/sh
# baraction.sh script for spectrwm status bar
#
# ToDo: Blue background when charching and incrementally lighter shades of used background color, based on the value of the battery
# And: slowly changing from red to green while discharging:
# 100% = rgb:00/ff/00
# 50%  = rgb:ff/ff/00
# 0%   = rgb:ff/00/00
#
# ToDo: Add ping time (to dns sever 9.9.9.9) to network info. Maybe every 5s.

#echo -e "\u2605 <-- a star "

COLOR=true
if [ "${COLOR}" = true ]; then
    BG_CLEAR="+@bg=0;"
    BG_RED="+@bg=1;"
    BG_YELLOW="+@bg=2;"
    BG_GREEN="+@bg=3;"
    BG_MARINE_BLUE="+@bg=4;"

    FG_CLEAR="+@fg=0;"
    FG_WHITE="+@fg=1;"
    FG_BLACK="+@fg=2;"
    FG_GREEN="+@fg=3;"
    FG_RED="+@fg=4;"
    FG_YELLOW="+@fg=5;"

    FONT_MONO="+@fn=1;"
    FONT_RESET="+@fn=0;"

    SPACE="+4<"
fi


### Put input value $1 in input range from $2 to $3 into range from 0 to 100
# input : $1, input range lower bound : $2, input range upper bound : $3
put_in_range_100() {
    LOWER_BOUND_IN=$2
    UPPER_BOUND_IN=$3
    LOWER_BOUND_OUT=0
    UPPER_BOUND_OUT=100
    VALUE=$1
    #                   100            -        0          /        60        -        0
    SCALE_FACTOR=$(( (100*($UPPER_BOUND_OUT - $LOWER_BOUND_OUT)) / ($UPPER_BOUND_IN - $LOWER_BOUND_IN) ))
    out=$(( ( ( ( $VALUE - $LOWER_BOUND_IN ) * $SCALE_FACTOR ) + $LOWER_BOUND_OUT ) / 100))
    echo $out
}

### Get background color
# More is better:
# >= 70 Green, >= 30 Yellow, < 29 Red
get_background_color() {
    if [ $1 -ge 50 ]; then
        echo $BG_GREEN
    elif [ $1 -ge 20 ]; then
        echo $BG_YELLOW
    else
        echo $BG_RED
    fi
}
get_foreground_color() {
    if [ $1 -ge 70 ]; then
        echo $FG_GREEN
    elif [ $1 -ge 30 ]; then
        echo $FG_YELLOW
    else
        echo $FG_RED
    fi
}

### Get battery information
get_battery_info() {
    BAT_PERCENT=$(upower -i `upower -e | grep 'BAT'` | grep percentage | cut -d ":" -f 2 | awk '{$1=$1;print}')
    BAT_NO_PERCENT=$(echo ${BAT_PERCENT} |  cut -d '%' -f 1)

    BAT_STATE=$(upower -i `upower -e | grep 'BAT'` | grep state | cut -d ':' -f 2 | awk '{$1=$1;print}')
    BAT_STATE_SYMBOL='?'
    if [[ ${BAT_STATE} == 'discharging' ]]; then
        BAT_STATE_SYMBOL='-'
        BAT_COLOR="$(get_background_color ${BAT_NO_PERCENT})${FG_BLACK}"
    else
        BAT_STATE_SYMBOL='+'
        BAT_COLOR="${BG_MARINE_BLUE}${FG_WHITE}"
    fi


    echo "${BAT_COLOR} ${BAT_PERCENT}${BAT_STATE_SYMBOL} Battery ${BG_CLEAR}${FG_CLEAR}"
}

### Get memory information
get_memory_info() {
    MEM_FREE=$(awk '/MemFree/{print $2}' /proc/meminfo)
    MEM_AVAIL=$(awk '/MemAvailable/{print $2}' /proc/meminfo)
    MEM_TOTAL=$(awk '/MemTotal/{print $2}' /proc/meminfo)

    MEM_PERC=$(( 100 - (($MEM_AVAIL*100/$MEM_TOTAL*100) / 100)))
    MEM_COLOR=$(get_background_color $((100-${MEM_PERC})))

    echo "${MEM_COLOR}${FG_BLACK} ${MEM_PERC}% Memory ${FG_CLEAR}${BG_CLEAR}"
}

### Get volume information
get_volume_info() {
    MUTED=$(pulseaudio-ctl full-status | cut -d ' ' -f 2)
    LEVEL=$(pulseaudio-ctl current)
    if [[ $MUTED == 'yes' ]]; then
        MUTED_COLOR=${BG_CLEAR}${FG_RED}
    elif [[ $MUTED == 'no' ]]; then
        MUTED_COLOR="${BG_MARINE_BLUE}${FG_GREEN}"
    else
        MUTED_COLOR="${BG_CLEAR}${FG_CLEAR}"
        echo " audio daemon off "
        exit;
    fi
    echo "${MUTED_COLOR} $LEVEL Volume ${BG_CLEAR}${FG_CLEAR}"
}

### UNUSED
get_cpu_average_current() {
    AVG=$(top -bn1 | grep "Cpu(s)" | \
           sed "s/.*, *\([0-9.]*\)%* id.*/\1/" | \
           awk '{print 100 - $1"%"}')
    echo $AVG
}
###

### Get CPU usage information
get_cpu_info() {
    #LOAD_AVG_MINUTE=$(uptime | cut -d ' ' -f 12 | cut -d ',' -f 1)
    #LOAD_AVG_MINUTE=$(uptime | cut -d ':' -f 5 | cut -d ' ' -f 2 | cut -d ',' -f 1)
    #LOAD_AVG_MINUTE=$(uptime | cut -d ',' -f 3 | cut -d ':' -f 2)
    #LOAD_AVG_MINUTE=$(uptime | cut -d ' ' -f 16)
    LOAD_AVG_MINUTE=$(cat /proc/loadavg | cut -d ' ' -f 3)
    #CORES=$(cat /proc/cpuinfo | grep 'processor' | wc -l)
    CORES=$(nproc)
    #LOAD_COLOR=''
    echo "${BG_MARINE_BLUE}${FG_WHITE} ${LOAD_AVG_MINUTE} ${BG_CLEAR}${FG_CLEAR} on ${CORES} cores "
}

### Get WIFI strength symbol
# >= 70 : ((¡)), >= 30 : (¡), < 29 : ¡
get_wifi_symbol() {
    # ¡ is an inverted exclamation point
    LEVEL_SYMBOL_GREEN='((¡))'
    LEVEL_SYMBOL_YELLOW=" (¡) "
    LEVEL_SYMBOL_RED="+2<¡+2<"
    RETURN=""
    if [ $1 -ge 70 ]; then
        RETURN=${LEVEL_SYMBOL_GREEN}
    elif [ $1 -ge 30 ]; then
        RETURN=${LEVEL_SYMBOL_YELLOW}
    else
        RETURN=${LEVEL_SYMBOL_RED}
    fi
    RETURN="${FONT_MONO}${RETURN}${FONT_RESET}"
    echo $RETURN
}

get_ping_info() {
    DNS_IP='9.9.9.9'

    RETURN=$(ping -c 1 ${DNS_IP} | grep 'time=' | cut -d '=' -f -4 | cut -d '=' -f 4&)
    echo ${RETURN}
    #sleep 5
}

### Get network information
get_network_info() {
    STATE=$(nmcli -g STATE general status)
    LEVEL=''
    LEVEL_SYMBOL=''
    if [[ $STATE == 'connected' ]]; then
        INTERFACE=$(nmcli device show | grep -B 1 wifi$ | head -n 1 | awk '{print $2}')
        NETWORK_NAME="$(nmcli -g CONNECTION device status | head -n 1)"
        NETWORK_COLOR=$(get_background_color 100)
        LEVEL=$(cat /proc/net/wireless | grep ${INTERFACE} | awk '{print $4}' | cut -d '.' -f 1)
        # The signal gets exponentially worse.
        LEVEL_ON_RANGE=$(put_in_range_100 $(($LEVEL * -1)) 30 90)
        # 30-50 : Green, 51-70 : Yellow, 71-90 : Red
        LEVEL_COLOR=$(get_foreground_color $((100 - LEVEL_ON_RANGE )))
        LEVEL_SYMBOL=$(get_wifi_symbol $((100 - LEVEL_ON_RANGE )))
        #PING_INFO=$(get_ping_info&)

        echo "${BG_MARINE_BLUE}${FG_WHITE} ${NETWORK_NAME} ${BG_CLEAR} ${LEVEL_COLOR}${LEVEL_SYMBOL} ${FG_CLEAR}${BG_CLEAR}"
        #echo "${BG_MARINE_BLUE}${FG_WHITE} ${NETWORK_NAME} ${BG_CLEAR} ${LEVEL_COLOR}${LEVEL_SYMBOL} ${BG_MARINE_BLUE}${FG_WHITE} ${PING_INFO} ${FG_CLEAR}${BG_CLEAR}"
    elif [[ $STATE == 'disconnected' ]]; then
        HW=$(nmcli -g 'WIFI-HW' general status)
        if [[ ${HW} == 'disabled' ]]; then
            # HW disabled
            STATE='HW disabled'
        fi
        NETWORK_COLOR=$(get_foreground_color 1)
        echo "${BG_CLEAR}${FG_BLACK}${NETWORK_COLOR} ${STATE} ${FG_CLEAR}${BG_CLEAR}"
    else
        NETWORK_COLOR=$(get_foreground_color 50)
        echo "${BG_CLEAR}${FG_BLACK}${NETWORK_COLOR} ${STATE} ${FG_CLEAR}${BG_CLEAR}"
    fi
    #echo "${FG_BLACK}${NETWORK_COLOR} ${STATE} ${LEVEL_COLOR} ${LEVEL_SYMBOL} ${FG_CLEAR}${BG_CLEAR}"
    #echo "${BG_MARINE_BLUE}${FG_WHITE}${NETWORK_NAME}${BG_CLEAR} ${LEVEL_COLOR}${LEVEL_SYMBOL} ${BG_CLEAR}${FG_BLACK}${NETWORK_COLOR} ${STATE} ${FG_CLEAR}${BG_CLEAR}"
}

SLEEP_SEC=1  # set bar_delay = 5 in /etc/spectrwm.conf
COUNT=0

while :; do
    let COUNT=$COUNT+1

    MEM_INFO=$(get_memory_info)
    BAT_INFO=$(get_battery_info)
    VOLUME=$(get_volume_info)
    CPU_INFO=$(get_cpu_info)
    NETWORK_INFO=$(get_network_info)

    OUT="󰓎 ${BAT_INFO}${MEM_INFO} ${SPACE} ${CPU_INFO} ${SPACE} ${NETWORK_INFO} ${SPACE} ${VOLUME}"
    echo -e ${OUT}

    sleep $SLEEP_SEC
done
