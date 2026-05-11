#!/usr/bin/env bash
# Terminar la ejecución si ocurre algún error
set -e

echo "Descargando Flutter SDK (canal stable)..."
if [ ! -d "flutter" ]; then
  git clone https://github.com/flutter/flutter.git -b stable --depth 1
fi

# Añadir flutter al PATH temporalmente
export PATH="$PATH:`pwd`/flutter/bin"

echo "Versión de Flutter:"
flutter --version

echo "Instalando dependencias..."
flutter pub get

echo "Construyendo la aplicación web..."
flutter build web --release

echo "¡Construcción finalizada con éxito!"