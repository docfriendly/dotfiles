# x230-kitty (Stand 06.11.2026)

Sicherung der kitty-Einrichtung des x230 (Hostname `harrys-x230`), bewusst **kein**
chezmoi-Ziel (steht in `.chezmoiignore`), weil die x220-`kitty.conf` unter
`dot_config/kitty/` eine andere, 2740 Zeilen lange Datei ist.

- `kitty.conf` – schlanke x230-Config: Font, Cursor, `allow_remote_control`, `listen_on`,
  Strg+Umschalt+F9..F12 = Theme-Slot 1..4, `env PATH` mit `~/.local/bin`
- `current-theme.conf` – Startthema (Gruvbox Dark)
- `themes/` – `slot1..4.conf` (Gruvbox Dark, Tokyo Night, Catppuccin-Mocha, Nord) und die Dumps
- `kslot` selbst liegt als `dot_local/bin/executable_kslot` (wird mit `chezmoi apply` nach `~/.local/bin` gelegt)

Wiederherstellung nach Neuinstallation (nach `chezmoi apply`, wegen kslot):

    mkdir -p ~/.config/kitty/themes
    cp x230-kitty/kitty.conf x230-kitty/current-theme.conf ~/.config/kitty/
    cp x230-kitty/themes/*.conf ~/.config/kitty/themes/

Danach kitty einmal komplett neu starten (`env PATH` wirkt nur beim Start).
Falls `kitten` anders liegt: `kslot` fällt auf `command -v kitten` zurück.
