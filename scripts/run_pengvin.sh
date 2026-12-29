#!/bin/bash
# PengVIn (nativo, sin Proton). Código y programa en ~/pengvin-revision/src; ajustes en ~/.config/PengVIn/config.toml;
# partidas en ~/.local/share/PengVIn/saves; caché en ~/.cache/PengVIn; registros en ~/.local/state/PengVIn/runs.
exec "$HOME/pengvin-revision/src/target/release/pengvin" run "$@"
