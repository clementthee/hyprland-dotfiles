#!/usr/bin/env bash
# =============================================================================
# alc222-wp-resync.sh — Reset WirePlumber PCI routes after HDA model change
# EN: Backs up and strips stale alsa_card.pci-0000_04_00.6 lines so WP re-probes.
# ES (GT): Después del fix HDA, WirePlumber a veces se aferra a rutas viejas del
#     jack — backup y limpieza PCI, restart, usb-headset-fix pa' USB vs frontal, cuate.
# =============================================================================
set -euo pipefail

WP_STATE="${XDG_STATE_HOME:-$HOME/.local/state}/wireplumber"
PCI_CARD="alsa_card.pci-0000_04_00.6"
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
STAMP=$(date +%Y%m%d-%H%M%S)

log() { printf '%s\n' "$*"; }

for f in default-profile default-routes; do
    src="$WP_STATE/$f"
    [ -f "$src" ] || continue
    cp -a "$src" "${src}.bak-resync-$STAMP"
    rg -v "$PCI_CARD" "$src" > "${src}.tmp" || true
    if [ -s "${src}.tmp" ]; then
        mv "${src}.tmp" "$src"
    else
        rm -f "${src}.tmp"
        log "WARN: $f quedaría vacío — solo se hizo backup"
    fi
    log "Limpiado $PCI_CARD en $f (backup *.bak-resync-$STAMP)"
done

log "Reiniciando PipeWire…"
systemctl --user restart wireplumber pipewire pipewire-pulse
sleep 1
bash "$SCRIPT_DIR/usb-headset-fix.sh"
log "Listo. Corré: bash $SCRIPT_DIR/audio-selftest.sh"
