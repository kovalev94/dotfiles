#!/usr/bin/env python3

import os
from urllib.request import urlopen

# Load existing settings made via :set
config.load_autoconfig()
config.set("url.searchengines", {"DEFAULT": "https://google.com/search?q={}"})
config.set("url.start_pages", ["https://google.com"])
config.set("scrolling.smooth", True)


if not os.path.exists(config.configdir / "theme.py"):
    theme = "https://raw.githubusercontent.com/catppuccin/qutebrowser/main/setup.py"
    with urlopen(theme) as themehtml:
        with open(config.configdir / "theme.py", "a") as file:
            file.writelines(themehtml.read().decode("utf-8"))

if os.path.exists(config.configdir / "theme.py"):
    import theme
    theme.setup(c, "mocha", True)
