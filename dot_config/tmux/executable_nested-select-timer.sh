#!/usr/bin/env bash
# Timer fuer nested-select.tmux: bricht die wartende INNERE Ebene ab, wenn nach
# dem zweiten Prefix-Tap keine Taste kam.
#
#   nested-select-timer.sh arm <pane_id> <client_name>
#
# Wird synchron per run-shell aus der Prefix-Bindung gestartet (damit das Token
# gesetzt ist, bevor die naechste Taste verarbeitet wird) und kehrt sofort
# zurueck. Die Taste danach entschaerft den Timer (set -gu @nsel_armed in der
# nsel_fwd-Bindung). Ein neuer arm ueberschreibt das Token -> aeltere Timer
# werden wirkungslos.
# Option: @nested-timeout (Sekunden, Default 3, 0 = aus).

[ "${1:-}" = arm ] || exit 0
pane=$2
client=$3

timeout=$(tmux show-option -gqv @nested-timeout)
timeout=${timeout:-3}
[ "$timeout" = 0 ] && exit 0

token=$(date +%s%N)
tmux set-option -g @nsel_armed "$token"

(
  sleep "$timeout"
  [ "$(tmux show-option -gqv @nsel_armed)" = "$token" ] || exit 0
  tmux set-option -gu @nsel_armed
  tmux send-keys -t "$pane" Escape
  # Aeussere Ebene nur zuruecksetzen, wenn sie noch auf die durchzureichende
  # Taste wartet (nicht, wenn der Nutzer inzwischen ein neues Prefix tippte).
  if [ "$(tmux display-message -p -c "$client" '#{client_key_table}' 2>/dev/null)" = nsel_fwd ]; then
    tmux switch-client -c "$client" -T root
  fi
) </dev/null >/dev/null 2>&1 &
