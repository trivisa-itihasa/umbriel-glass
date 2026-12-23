#!/bin/sh
# A patterned background, then a terminal that draws nothing but its text.
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
kitten panel --edge=background --config NONE -o background=#16324f -o font_size=15 sh "$here/pattern.sh" &
sleep 2
exec kitty --config NONE --app-id glass-demo --title umbriel-glass -o background_opacity=0 \
  -o hide_window_decorations=yes -o window_padding_width=28 -o font_size=16 -o foreground=#ffffff \
  -o confirm_os_window_close=0 "$@"
