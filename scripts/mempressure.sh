#!/usr/bin/env bash
# Waybar custom module: memory pressure (PSI) from /proc/pressure/memory
# "full avg10" = % of the last 10s that ALL non-idle tasks were stalled
# waiting on memory -> the direct "am I thrashing right now" signal.
# Emits Waybar JSON: {text, tooltip, class}.
exec awk '
/^some/ { s10=$2; s60=$3; s300=$4; sub(/avg10=/,"",s10); sub(/avg60=/,"",s60); sub(/avg300=/,"",s300) }
/^full/ { f10=$2; f60=$3; f300=$4; sub(/avg10=/,"",f10); sub(/avg60=/,"",f60); sub(/avg300=/,"",f300) }
END {
  cls  = (f10+0 >= 10) ? "critical" : ((f10+0 >= 1 || s60+0 >= 20) ? "warning" : "normal")
  text = sprintf("⏳%.1f%%", f10)
  tip  = sprintf("Memory pressure \xe2\x80\x94 %% of time stalled\\n         avg10  avg60  avg300\\nsome     %5.1f  %5.1f  %6.1f\\nfull     %5.1f  %5.1f  %6.1f", s10,s60,s300, f10,f60,f300)
  printf("{\"text\":\"%s\",\"tooltip\":\"%s\",\"class\":\"%s\"}\n", text, tip, cls)
}' /proc/pressure/memory
