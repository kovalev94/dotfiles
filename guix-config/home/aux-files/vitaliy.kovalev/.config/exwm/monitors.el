(provide 'monitors)

(defvar exwm-randr-plist '(0 "HDMI-1"
                           1 "HDMI-1"
                           2 "HDMI-1"
                           3 "HDMI-1"
                           4 "HDMI-1"
                           5 "HDMI-1"
                           6 "HDMI-1"
                           7 "HDMI-1"
                           8 "HDMI-2"
                           9 "HDMI-2"))

(defun exwm-change-screen ()
  (interactive)
  (start-process-shell-command
   "screen-setup" nil
   "xrandr --output HDMI-2 --right-of HDMI-1 --rotate right --auto && feh --no-fehbg --bg-scale ~/Pictures/natural-winter-illustration.jpg"))
