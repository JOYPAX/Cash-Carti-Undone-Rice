#!/bin/bash

SOUND_OPEN="$HOME/.config/bspwm/assets/Sounds/add.wav"
SOUND_CLOSE="$HOME/.config/bspwm/assets/Sounds/remove.wav"
SOUND_FOCUS="$HOME/.config/bspwm/assets/Sounds/tile.wav"

# التحكم في الصوت (0 الأصلي، -15 خفيض)
VOL="-15"

# التسمع للأحداث مع توجيه المخرجات والأخطاء إلى /dev/null
bspc subscribe node_add node_remove node_focus | while read -r event; do
    case "$event" in
        *node_add*)
            [ -f "$SOUND_OPEN" ] && canberra-gtk-play --volume="$VOL" -f "$SOUND_OPEN" >/dev/null 2>&1 &
            ;;
        *node_remove*)
            [ -f "$SOUND_CLOSE" ] && canberra-gtk-play --volume="$VOL" -f "$SOUND_CLOSE" >/dev/null 2>&1 &
            ;;
        *node_focus*)
            [ -f "$SOUND_FOCUS" ] && canberra-gtk-play --volume="$VOL" -f "$SOUND_FOCUS" >/dev/null 2>&1 &
            ;;
    esac
done
