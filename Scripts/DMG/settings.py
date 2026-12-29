import os

root = defines["root"]
files = [os.path.join(root, "SmartTouchBar.app")]
symlinks = {"Applications": "/Applications"}
icon_locations = {"SmartTouchBar.app": (157, 191), "Applications": (463, 191)}
window_rect = ((240, 160), (620, 392))
icon_size = 96
text_size = 13
background = os.path.join(root, "background.png")
icon = os.path.join(files[0], "Contents/Resources/SmartTouchBar.icns")
format = "UDZO"
size = "32m"
