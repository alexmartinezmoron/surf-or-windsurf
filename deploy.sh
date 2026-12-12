#!/usr/bin/env bash
# Despliega el sitio estático a un servidor por SSH.
#
# La configuración (host, usuario, ruta, clave) vive en un fichero .env que NO
# se versiona. Copia .env.example a .env y rellena tus valores.
#
# Uso:
#   ./deploy.sh            # sube los ficheros del sitio al servidor
#   ./deploy.sh --restart  # además reinicia el contenedor (requiere sudo interactivo)
set -euo pipefail
cd "$(dirname "$0")"

# Carga la configuración sensible desde .env (no versionado).
if [ -f .env ]; then set -a; . ./.env; set +a; fi

: "${DEPLOY_USER:?Define DEPLOY_USER en .env (copia .env.example a .env)}"
: "${DEPLOY_HOST:?Define DEPLOY_HOST en .env}"
: "${DEPLOY_DIR:?Define DEPLOY_DIR en .env}"
DEPLOY_KEY="${DEPLOY_KEY:-$HOME/.ssh/id_rsa}"
DEPLOY_CONTAINER="${DEPLOY_CONTAINER:-}"

# Ficheros que forman el sitio (no se sube el andamiaje del proyecto).
SITE_FILES=(
  index.html
  manifest.webmanifest
  sw.js
  logo.svg
  apple-touch-icon.png
  icon-192.png
  icon-512.png
  icon-512-maskable.png
)

SSH="ssh -i $DEPLOY_KEY ${DEPLOY_USER}@${DEPLOY_HOST}"

echo "==> Subiendo sitio a ${DEPLOY_USER}@${DEPLOY_HOST}:${DEPLOY_DIR}"
$SSH "mkdir -p '$DEPLOY_DIR'"
for f in "${SITE_FILES[@]}"; do
  if [ -f "$f" ]; then
    # cat sobre SSH: binario-seguro y sin depender de rsync/sftp local.
    $SSH "cat > '$DEPLOY_DIR/$f'" < "$f"
    echo "    OK  $f"
  else
    echo "    !!  falta $f (omitido)"
  fi
done

if [ "${1:-}" = "--restart" ]; then
  if [ -z "$DEPLOY_CONTAINER" ]; then
    echo "==> DEPLOY_CONTAINER no definido en .env; nada que reiniciar."
  else
    echo "==> Reiniciando contenedor '$DEPLOY_CONTAINER' (sudo, pedirá contraseña)..."
    $SSH -t "sudo docker restart $DEPLOY_CONTAINER"
  fi
fi
echo "==> Hecho."
