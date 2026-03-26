#!/bin/bash
# Weather script using wttr.in
# Displays current temperature with weather icon in Fahrenheit

WEATHER=$(curl -s --max-time 5 "wttr.in/?format=j1" 2>/dev/null)

if [ -z "$WEATHER" ]; then
    echo '{"text": "?"}'
    exit 0
fi

get_icon() {
    case $1 in
        113) echo "☀️" ;;
        116) echo "⛅" ;;
        119|122) echo "☁️" ;;
        143|248|260) echo "🌫️" ;;
        176|263|353|356|359|362|365|377|386|389|392|395) echo "🌧️" ;;
        200|386|389) echo "⛈️" ;;
        227|230|248|260) echo "🌨️" ;;
        *) echo "🌡️" ;;
    esac
}

CC=$(echo "$WEATHER" | jq -r '.current_condition[0]')
TEMP=$(echo "$CC" | jq -r '.temp_F')
FEELS=$(echo "$CC" | jq -r '.FeelsLikeF')
HUMID=$(echo "$CC" | jq -r '.humidity')
WIND=$(echo "$CC" | jq -r '.windspeedMiles')
WINDDIR=$(echo "$CC" | jq -r '.winddir16Point')
UV=$(echo "$CC" | jq -r '.uvIndex')
ICON=$(echo "$CC" | jq -r '.weatherCode')
ICON_STR=$(get_icon $ICON)

D1=$(echo "$WEATHER" | jq -r '.weather[0]')
D2=$(echo "$WEATHER" | jq -r '.weather[1]')
D3=$(echo "$WEATHER" | jq -r '.weather[2]')

# Hourly for today
H1=$(echo "$D1" | jq -r '.hourly[2]')
H2=$(echo "$D1" | jq -r '.hourly[3]')
H3=$(echo "$D1" | jq -r '.hourly[4]')
H4=$(echo "$D1" | jq -r '.hourly[5]')

H1_T=$(echo "$H1" | jq -r '.tempF')
H1_I=$(get_icon $(echo "$H1" | jq -r '.weatherCode'))
H2_T=$(echo "$H2" | jq -r '.tempF')
H2_I=$(get_icon $(echo "$H2" | jq -r '.weatherCode'))
H3_T=$(echo "$H3" | jq -r '.tempF')
H3_I=$(get_icon $(echo "$H3" | jq -r '.weatherCode'))
H4_T=$(echo "$H4" | jq -r '.tempF')
H4_I=$(get_icon $(echo "$H4" | jq -r '.weatherCode'))

I1=$(get_icon $(echo "$D1" | jq -r '.hourly[4].weatherCode'))
I2=$(get_icon $(echo "$D2" | jq -r '.hourly[4].weatherCode'))
I3=$(get_icon $(echo "$D3" | jq -r '.hourly[4].weatherCode'))

DAY1=$(echo "$D1" | jq -r "\"$I1 Today    Hi \(.maxtempF)°  Lo \(.mintempF)°\"")
DAY2=$(echo "$D2" | jq -r "\"$I2 Tomorrow Hi \(.maxtempF)°  Lo \(.mintempF)°\"")
DAY3=$(echo "$D3" | jq -r "\"$I3 \(.date) Hi \(.maxtempF)°  Lo \(.mintempF)°\"")

TOOLTIP="${ICON_STR} $TEMP°F (Feels $FEELS°)
💧 $HUMID%  🌬️ ${WIND}mph $WINDDIR  ☀️ UV $UV

📅 HOURLY
$H1_I${H1_T}°  $H2_I${H2_T}°  $H3_I${H3_T}°  $H4_I${H4_T}°

📆 3-DAY
$DAY1
$DAY2
$DAY3"

TEXT="$ICON_STR $TEMP°F"
TOOLTIP_JSON=$(jq -Rs '.' <<< "$TOOLTIP")

echo "{\"text\": \"$TEXT\", \"tooltip\": $TOOLTIP_JSON}"
