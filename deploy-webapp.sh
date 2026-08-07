#!/usr/bin/env bash
# Script de despliegue de la Web App a partir de la imagen del ACR.
set -euo pipefail

# ── Variables reutilizables ────────────────────────────────────────────────
VERSION="${VERSION:-1.0.0}"
IMAGE_NAME="${IMAGE_NAME:-fastapi-app}"
ACR_NAME="${ACR_NAME:-tunombreunico}"
RESOURCE_GROUP="${RESOURCE_GROUP:-rg-fastapi-deploy}"
LOCATION="${LOCATION:-westeurope}"
PLAN_NAME="${PLAN_NAME:-plan-fastapi-deploy}"
WEBAPP_NAME="${WEBAPP_NAME:-tuwebappunica}"  # globalmente unico (forma parte de la URL)

ACR_SERVER="${ACR_NAME}.azurecr.io"
FULL_IMAGE_NAME="${ACR_SERVER}/${IMAGE_NAME}:${VERSION}"

echo "=================================================="
echo "Iniciando despliegue de Web App en Azure"
echo "Resource Group: ${RESOURCE_GROUP}"
echo "Ubicación: ${LOCATION}"
echo "App Service Plan: ${PLAN_NAME}"
echo "Web App Name: ${WEBAPP_NAME}"
echo "Imagen ACR: ${FULL_IMAGE_NAME}"
echo "=================================================="

# 1. Crea el resource group si no existe.
echo "[1/7] Verificando/creando el Resource Group '${RESOURCE_GROUP}'..."
az group create --name "${RESOURCE_GROUP}" --location "${LOCATION}" --output table

# 2. Crea un App Service Plan Linux (tier B1 o F1) si no existe.
echo "[2/7] Verificando/creando App Service Plan '${PLAN_NAME}'..."
if ! az appservice plan show --name "${PLAN_NAME}" --resource-group "${RESOURCE_GROUP}" &>/dev/null; then
    echo "Creando App Service Plan en Linux (SKU: B1)..."
    az appservice plan create \
        --name "${PLAN_NAME}" \
        --resource-group "${RESOURCE_GROUP}" \
        --is-linux \
        --sku B1 \
        --location "${LOCATION}" \
        --output table
else
    echo "El App Service Plan '${PLAN_NAME}' ya existe."
fi

# 3. Obtén las credenciales de admin del ACR.
echo "[3/7] Asegurando acceso admin y obteniendo credenciales del ACR '${ACR_NAME}'..."
az acr update --name "${ACR_NAME}" --admin-enabled true --output table
ACR_USERNAME=$(az acr credential show --name "${ACR_NAME}" --query "username" -o tsv)
ACR_PASSWORD=$(az acr credential show --name "${ACR_NAME}" --query "passwords[0].value" -o tsv)

# 4. Crea la Web App basada en contenedor con la imagen del ACR.
echo "[4/7] Verificando/creando la Web App '${WEBAPP_NAME}'..."
if ! az webapp show --name "${WEBAPP_NAME}" --resource-group "${RESOURCE_GROUP}" &>/dev/null; then
    echo "Creando Web App basada en contenedor..."
    az webapp create \
        --resource-group "${RESOURCE_GROUP}" \
        --plan "${PLAN_NAME}" \
        --name "${WEBAPP_NAME}" \
        --deployment-container-image-name "${FULL_IMAGE_NAME}" \
        --output table
else
    echo "La Web App '${WEBAPP_NAME}' ya existe."
fi

echo "Configurando la imagen y credenciales del registro en la Web App..."
az webapp config container set \
    --name "${WEBAPP_NAME}" \
    --resource-group "${RESOURCE_GROUP}" \
    --docker-custom-image-name "${FULL_IMAGE_NAME}" \
    --docker-registry-server-url "https://${ACR_SERVER}" \
    --docker-registry-server-user "${ACR_USERNAME}" \
    --docker-registry-server-password "${ACR_PASSWORD}" \
    --output table

# 5. Configura el puerto con WEBSITES_PORT=8000
echo "[5/7] Configurando la variable de entorno WEBSITES_PORT=8000..."
az webapp config appsettings set \
    --resource-group "${RESOURCE_GROUP}" \
    --name "${WEBAPP_NAME}" \
    --settings WEBSITES_PORT=8000 \
    --output table

# 6. Habilita CORS para cualquier origen
echo "[6/7] Habilitando CORS para permitir origen '*'..."
az webapp cors add \
    --resource-group "${RESOURCE_GROUP}" \
    --name "${WEBAPP_NAME}" \
    --allowed-origins "*" \
    --output table

# 7. Muestra la URL final
APP_URL="https://${WEBAPP_NAME}.azurewebsites.net"
echo "=================================================="
echo "Despliegue completado con éxito!"
echo "URL principal: ${APP_URL}"
echo "Endpoint health: ${APP_URL}/health"
echo "=================================================="

