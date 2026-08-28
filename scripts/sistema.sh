#!/usr/bin/env bash

# TP13A - Automatización y Tríada CIA
# Backup de la aplicación y reportes de salud del sistema

set -euo pipefail

BASE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"

BACKUP_DIR="$BASE_DIR/backups"
REPORT_DIR="$BACKUP_DIR/reportes"

FECHA="$(date +"%Y%m%d-%H%M%S")"

mkdir -p "$BACKUP_DIR" "$REPORT_DIR"

crear_backup() {
    echo "Creando backup..."

    BACKUP_TEMP="/tmp/notes_app-$FECHA.tar.gz"
    BACKUP_FINAL="$BACKUP_DIR/notes_app-$FECHA.tar.gz"

    tar \
       --exclude="./backups" \
       --exclude="./.git" \
       --exclude="./backend/node_modules" \
       --exclude="./frontend/node_modules" \
       -czf "$BACKUP_TEMP" \
       -C "$BASE_DIR" .

    mv "$BACKUP_TEMP" "$BACKUP_FINAL"

# Copia con nombre fijo para la auditoría CIA
    cp "$BACKUP_FINAL" "$BACKUP_DIR/notes_app.tar.gz"

    echo "Backup creado: $BACKUP_FINAL"

}

reporte_cpu() {
    echo "Generando reporte de CPU..."

    {
        echo "==============================="
        echo "REPORTE DE CPU"
        echo "Fecha: $(date)"
        echo "==============================="
        echo
        uptime
        echo
        lscpu
    } > "$REPORT_DIR/cpu-$FECHA.txt"

    echo "Reporte CPU creado."
}

reporte_disco() {
    echo "Generando reporte de disco..."

    {
        echo "==============================="
        echo "REPORTE DE DISCO"
        echo "Fecha: $(date)"
        echo "==============================="
        echo
        df -h
    } > "$REPORT_DIR/disco-$FECHA.txt"

    echo "Reporte de disco creado."
}

crear_backup
reporte_cpu
reporte_disco

echo
echo "Mantenimiento terminado correctamente."
