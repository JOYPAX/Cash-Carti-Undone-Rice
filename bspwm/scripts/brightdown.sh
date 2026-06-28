
brightnessctl set -10%

notify-send -h string:x-dunst-stack-tag:brightness -h int:value:"$(brightnessctl -m | cut -d, -f4 | tr -d '%')" "سطوع الشاشة" "المستوى الحالي: $(brightnessctl -m | cut -d, -f4)" -r 999
