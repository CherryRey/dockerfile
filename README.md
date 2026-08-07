# Despliegue de FastAPI en Azure con Docker y Azure CLI (plantilla)

Plantilla del reto: contenerizar la API FastAPI proporcionada (`app.py`) y
automatizar por scripts bash su publicacion en Azure Container Registry (ACR) y su
despliegue en una Azure Web App, sin usar el portal grafico.

Los tres scripts ya arrancan (imprimen su TODO); busca los `TODO`:

- `Dockerfile`: imagen slim, dependencias cacheables, puerto 8000, uvicorn.
- `build-image.sh`: build + doble tag (version semantica y latest).
- `push-to-acr.sh`: crear ACR si no existe, login, re-tag y push de ambas tags.
- `deploy-webapp.sh`: resource group + plan Linux + Web App con la imagen del ACR,
  WEBSITES_PORT=8000, CORS y URL final.

## Preparacion

```bash
docker --version
az --version
az login
az account show

chmod +x build-image.sh push-to-acr.sh deploy-webapp.sh
```

## Prueba local antes de desplegar

```bash
docker build -t fastapi-app:1.0.0 .
docker run -p 8000:8000 fastapi-app:1.0.0
# http://localhost:8000 y http://localhost:8000/health
```

Recuerda: `ACR_NAME` y `WEBAPP_NAME` deben ser globalmente unicos en Azure. Al
terminar, borra el resource group para no consumir credito:

```bash
az group delete --name rg-fastapi-deploy --yes --no-wait
```
