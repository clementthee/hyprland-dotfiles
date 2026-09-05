#!/usr/bin/env bash
# Configura Timeshift con destino en /mnt/datos/backups (requiere sudo)
set -euo pipefail

BACKUP_DIR="/mnt/datos/backups/timeshift"

if ! command -v timeshift >/dev/null; then
    echo "Instala timeshift: sudo pacman -S timeshift"
    exit 1
fi

sudo mkdir -p "$BACKUP_DIR"
sudo timeshift --create --comments "Snapshot inicial" --tags O 2>/dev/null || true

cat <<EOF

Timeshift listo. Configura la GUI una vez:

  sudo timeshift-gtk

Ajustes recomendados:
  - Tipo: RSYNC
  - Ubicación: $BACKUP_DIR
  - Schedule: daily (1 snapshot)
  - Usuario: incluir /home/clementthee

O edita /etc/timeshift/timeshift.json manualmente.

EOF
