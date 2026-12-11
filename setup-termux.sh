#!/data/data/com.termux/files/usr/bin/bash

# ==========================================
# TERMUX SETUP
# Networking Laboratory
# ==========================================

set -Eeuo pipefail

# Comprobar que se ejecuta en Termux
if [[ ! -d /data/data/com.termux/files/usr ]]; then
    echo "Este instalador requiere Termux."
    exit 1
fi

echo "=================================="
echo "       TERMUX SETUP"
echo "=================================="

# 1. Actualización
echo "[1/7] Actualizando paquetes..."

pkg update -y
pkg upgrade -y

# 2. Instalar herramientas
echo "[2/7] Instalando herramientas..."

PACKAGES=(
    openssh
    termux-api
    atuin
    curl
    fastfetch
    nano
    htop
    tmux
)

pkg install -y "${PACKAGES[@]}"

# 3. Contraseña SSH
echo "[3/7] Configuración SSH"

read -r -p "¿Configurar contraseña SSH? [s/N]: " answer

if [[ "$answer" =~ ^[sS]$ ]]; then
    passwd
fi

# 4. Preparar SSH
echo "[4/7] Preparando SSH..."

# Genera únicamente las host keys que falten
ssh-keygen -A

# Iniciar SSH si todavía no está ejecutándose
if ! pgrep -x sshd >/dev/null 2>&1; then
    sshd
fi

# 5. Almacenamiento
echo "[5/7] Solicitando permiso de almacenamiento..."

termux-setup-storage || true

# 6. Atuin
echo "[6/7] Configurando Atuin..."

if [[ ! -f "$HOME/.bash-preexec.sh" ]]; then
    curl -fsSL \
      https://raw.githubusercontent.com/rcaloras/bash-preexec/master/bash-preexec.sh \
      -o "$HOME/.bash-preexec.sh"
fi

touch "$HOME/.bashrc"

if ! grep -qF '# >>> Atuin setup >>>' "$HOME/.bashrc"; then
    cat >> "$HOME/.bashrc" <<'EOF'

# >>> Atuin setup >>>
[[ -f "$HOME/.bash-preexec.sh" ]] && source "$HOME/.bash-preexec.sh"
eval "$(atuin init bash)"
# <<< Atuin setup <<<
EOF
fi

# 7. Información
echo "[7/7] Comprobando configuración..."

echo ""
echo "Usuario: $(whoami)"
echo "Puerto SSH: 8022"
echo "Atuin: $(atuin --version)"

echo ""
echo "=================================="
echo "       INSTALACION COMPLETA"
echo "=================================="

echo "Reinicia Termux para cargar Atuin."
echo "Recuerda instalar la app Termux:API."
