#!/usr/bin/env bash
# Script de push de la imagen a Azure Container Registry (ACR).
set -euo pipefail

# ── Variables reutilizables ────────────────────────────────────────────────
VERSION="${VERSION:-1.0.0}"
IMAGE_NAME="${IMAGE_NAME:-fastapi-app}"
ACR_NAME="${ACR_NAME:-tunombreunico}"        # globalmente unico, solo minusculas/numeros
RESOURCE_GROUP="${RESOURCE_GROUP:-rg-fastapi-deploy}"
LOCATION="${LOCATION:-westeurope}"

ACR_SERVER="${ACR_NAME}.azurecr.io"

echo "=================================================="
echo "Iniciando proceso de subida (push) a Azure Container Registry"
echo "ACR Name: ${ACR_NAME}"
echo "Resource Group: ${RESOURCE_GROUP}"
echo "Location: ${LOCATION}"
echo "Imagen: ${IMAGE_NAME}:${VERSION}"
echo "=================================================="

# 1. Crear el resource group si no existe (az group create es idempotente)
echo "[1/6] Verificando/creando el Resource Group '${RESOURCE_GROUP}'..."
az group create --name "${RESOURCE_GROUP}" --location "${LOCATION}" --output table

# 2. Crear el ACR si no existe
echo "[2/6] Verificando/creando el Azure Container Registry '${ACR_NAME}'..."
if ! az acr show --name "${ACR_NAME}" --resource-group "${RESOURCE_GROUP}" &>/dev/null; then
    echo "El ACR '${ACR_NAME}' no existe. Creándolo..."
    az acr create \
        --resource-group "${RESOURCE_GROUP}" \
        --name "${ACR_NAME}" \
        --sku Basic \
        --admin-enabled true \
        --output table
else
    echo "El ACR '${ACR_NAME}' ya existe."
fi

# 3. Login en el ACR
echo "[3/6] Iniciando sesión en ACR '${ACR_NAME}'..."
az acr login --name "${ACR_NAME}"

# 4. Re-etiquetar la imagen local para el registro ACR
echo "[4/6] Re-etiquetando imágenes locales para ACR (${ACR_SERVER})..."
docker tag "${IMAGE_NAME}:${VERSION}" "${ACR_SERVER}/${IMAGE_NAME}:${VERSION}"
docker tag "${IMAGE_NAME}:latest" "${ACR_SERVER}/${IMAGE_NAME}:latest"

# 5. Push de ambas tags a ACR
echo "[5/6] Subiendo imágenes a ACR..."
echo "Subiendo tag '${VERSION}'..."
docker push "${ACR_SERVER}/${IMAGE_NAME}:${VERSION}"
echo "Subiendo tag 'latest'..."
docker push "${ACR_SERVER}/${IMAGE_NAME}:latest"

# 6. Mostrar las imágenes subidas
echo "[6/6] Verificando etiquetas subidas al repositorio '${IMAGE_NAME}' en ACR..."
az acr repository show-tags --name "${ACR_NAME}" --repository "${IMAGE_NAME}" --output table

echo "=================================================="
echo "Push a ACR completado exitosamente!"
echo "=================================================="

