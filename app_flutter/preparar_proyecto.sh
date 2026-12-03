#!/usr/bin/env bash
# ============================================================
#  UniRoom - prepara el proyecto Flutter (macOS / Linux)
#     bash preparar_proyecto.sh
# ============================================================
set -e
cd "$(dirname "$0")"
echo "[1/3] Creando carpetas de Android, iOS y Web (no borra tu código)..."
flutter create --project-name universidad_ti --org com.uniroom --platforms=android,ios,web .
echo "[2/3] Descargando dependencias..."
flutter pub get
echo "[3/3] Listo. Conecta tu celular Android (o abre un emulador) y ejecuta: flutter run"
