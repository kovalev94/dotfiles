#!/bin/sh

ENABLE_PICOM=true
TOUCHPAD_DEV_NAME="GXTP7863:00 27C6:01E0 Touchpad"
TOUCHSCREEN_DEV_NAME="GXTP738X:00 27C6:0114"

[ -f /etc/xprofile ] && . /etc/xprofile
[ -f ~/.xprofile ] && . ~/.xprofile

# Setup touchpad
xinput set-prop "$TOUCHPAD_DEV_NAME" "libinput Tapping Enabled" 1
xinput set-prop "$TOUCHPAD_DEV_NAME" "libinput Natural Scrolling Enabled" 1
xinput set-prop "$TOUCHPAD_DEV_NAME" "libinput Click Method Enabled" 0 1
xinput set-prop "$TOUCHSCREEN_DEV_NAME" "Device Enabled" 0

#turn on picom
if $ENABLE_PICOM; then
	picom \
		--blur-method=gaussian \
		--blur-size=8 \
		--blur-deviation=4 \
		--backend=glx \
		--fading \
		--fade-in-step=0.03 \
		--fade-out-step=0.03 \
		--fade-delta=5 \
		-b
fi

xrandr --output eDP-1 --dpi 192
xrdb -merge ~/.Xresources

exwm -mm
