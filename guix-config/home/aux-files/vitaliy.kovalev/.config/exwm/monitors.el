(provide 'monitors)

(defvar exwm-randr-plist '(0 "HDMI-1"
                           1 "HDMI-1"
                           2 "HDMI-1"
                           3 "HDMI-1"
                           4 "HDMI-1"
                           5 "HDMI-1"
                           6 "HDMI-1"
                           7 "HDMI-1"
                           8 "HDMI-1"
                           9 "HDMI-2"))
(defun exwm-change-screen ()
  (start-process
   "xrandr" nil "xrandr" "--output" "HDMI-2" "--right-of" "HDMI-2" "--rotate" "right" "--auto"))
