# Imagen base oficial de Python (variante slim)
FROM python:3.12-slim

# Directorio de trabajo
WORKDIR /app

# Copiar requirements.txt e instalar dependencias ANTES de copiar el código
# (para aprovechar la caché de Docker ante cambios en app.py)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copiar el código de la aplicación
COPY app.py .

# Exponer el puerto 8000
EXPOSE 8000

# Arrancar la app con uvicorn escuchando en 0.0.0.0:8000
CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "8000"]

