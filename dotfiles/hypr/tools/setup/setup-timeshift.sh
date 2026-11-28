#!/usr/bin/env bash
# =============================================================================
# setup-timeshift.sh — Timeshift RSYNC → /mnt/datos/backups (needs sudo once)
# EN: Example config: hypr/timeshift.json.example.
# ES (GT): Backups Timeshift — corre una vez con sudo; no te quedes sin pisto de respaldo, de ley.
# =============================================================================
set -euo pipefail

BACKUP_DIR="/mnt/datos/backups/timeshift"
EXAMPLE="${HOME}/.config/hypr/timeshift.json.example"
TIMESHIFT_CONF="/etc/timeshift/timeshift.json"

if ! command -v timeshift >/dev/null; then
    echo "Instala timeshift: sudo pacman -S timeshift"
    exit 1
fi

if [ ! -d "/mnt/datos" ]; then
    echo "ERROR: /mnt/datos no está montado."
    exit 1
fi

sudo mkdir -p "$BACKUP_DIR"

if [ -f "$EXAMPLE" ]; then
    echo "==> Instalando config Timeshift (RSYNC → $BACKUP_DIR)..."
    sudo cp "$EXAMPLE" "$TIMESHIFT_CONF"
    sudo sed -i "s|\"backup_location\": \".*\"|\"backup_location\": \"${BACKUP_DIR}\"|" "$TIMESHIFT_CONF"
    sudo sed -i 's|"backup_type": ".*"|"backup_type": "rsync"|' "$TIMESHIFT_CONF"
fi

# Solo crear snapshot si no hay uno reciente
existing=$(sudo timeshift --list 2>/dev/null | grep -c '>' || true)
if [ "${existing:-0}" -lt 1 ]; then
    echo "==> Creando snapshot RSYNC inicial..."
    sudo timeshift --create --comments "Snapshot inicial (RSYNC → /mnt/datos)" --tags O \
        --scripted 2>/dev/null || \
        echo "WARN: snapshot falló. Configura manualmente: sudo timeshift-gtk"
else
    echo "==> Ya existen snapshots, omitiendo creación."
    sudo timeshift --list 2>/dev/null | tail -8
fi

cat <<EOF

Timeshift configurado:
  - Tipo: RSYNC
  - Ubicación: $BACKUP_DIR
  - Verifica: sudo timeshift --list

EOF
