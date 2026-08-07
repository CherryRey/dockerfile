#!/usr/bin/env bash
# Script de build y tag de la imagen Docker.
set -euo pipefail

# ── Variables reutilizables (versionamiento semantico) ────────────────────
VERSION="${VERSION:-1.0.0}"
IMAGE_NAME="${IMAGE_NAME:-fastapi-app}"

echo "=================================================="
echo "Iniciando build de la imagen Docker..."
echo "Imagen: ${IMAGE_NAME}"
echo "Versión: ${VERSION}"
echo "=================================================="

echo "[1/2] Construyendo e instalando la imagen con tags ${IMAGE_NAME}:${VERSION} y ${IMAGE_NAME}:latest..."
docker build -t "${IMAGE_NAME}:${VERSION}" -t "${IMAGE_NAME}:latest" .

echo "[2/2] Verificando imágenes creadas en Docker local..."
docker images "${IMAGE_NAME}"

echo "=================================================="
echo "Build completado exitosamente!"
echo "Tags disponibles:"
echo "  - ${IMAGE_NAME}:${VERSION}"
echo "  - ${IMAGE_NAME}:latest"
echo "=================================================="

