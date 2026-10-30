#!/usr/bin/env bash
# tmux-nested-select-plugin: Prefix-Feedback fuer verschachtelte tmux-Sessions.
#
# - Solange eine Ebene auf die Folgetaste nach dem Prefix wartet
#   (client_key_table = prefix), wird der Kasten des aktiven Fensters
#   hervorgehoben (window-status-current-style). Die Leiste behaelt ihre Farbe.
# - "prefix prefix" reicht das Prefix nach innen; die aeussere Ebene reicht
#   danach genau eine Taste roh durch (Tabelle nsel_fwd).
# - Kommt nach dem zweiten Tap keine Taste, bricht ein Timer die innere Ebene
#   ab (nested-select-timer.sh), damit ihre Markierung nicht haengen bleibt.
#
# Muss NACH `bind <prefix> send-prefix` und window-status-current-style geladen
# werden. Optionen (vor dem Laden setzen):
#   @nested-wait-style  Zusatz-Style waehrend des Wartens   (Default "reverse")
#   @nested-timeout     Sekunden bis Abbruch innen, 0 = aus (Default 3)

dir=$(cd "$(dirname "$0")" && pwd)

wait_style=$(tmux show-option -gqv @nested-wait-style)
wait_style=${wait_style:-reverse}

# --- Original-Style merken (Neuladen bleibt idempotent) -----------------------
orig=$(tmux show-option -gqv @nsel_orig_style)
if [ -z "$orig" ]; then
  style=$(tmux show-option -gwv window-status-current-style)
  if [[ "$style" == '#{?client_prefix,'* ]]; then
    orig=${style##*,} # alte Bedingung: "#{?client_prefix,<orig> <wait>,<orig>}"
    orig=${orig%\}}
  else
    orig=${style//,/ } # Kommas wuerden die #{?}-Bedingung zerreissen
  fi
  tmux set-option -g @nsel_orig_style "$orig"
fi
tmux set-option -gw window-status-current-style \
  "#{?#{==:#{client_key_table},prefix},${orig} ${wait_style//,/ },${orig}}"

# --- Prefix durchreichen + Timer ---------------------------------------------
pfx=$(tmux show-option -gv prefix)
if [ -n "$pfx" ] && [ "$pfx" != None ]; then
  # '\;' (Backslash + Semikolon) als EIN Argument: sonst trennt tmux schon den
  # bind-key-Aufruf selbst an dieser Stelle auf.
  tmux bind-key -T prefix "$pfx" \
    send-prefix '\;' \
    run-shell "'$dir/nested-select-timer.sh' arm '#{pane_id}' '#{client_name}'" '\;' \
    switch-client -T nsel_fwd
  # Mausereignisse (mouse_x gesetzt) nur schlucken und weiter warten; jede echte
  # Taste entschaerft den Timer und wird roh nach innen gereicht.
  tmux bind-key -T nsel_fwd Any if-shell -F '#{mouse_x}' \
    'switch-client -T nsel_fwd' \
    'set-option -gu @nsel_armed ; send-keys'
fi
