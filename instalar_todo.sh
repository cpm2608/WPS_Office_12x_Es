#!/usr/bin/env bash
set -euo pipefail

# Instalador completo de WPS Office 12.1 en Español (incluye diccionarios es_NI v2.9,
# complementos traducidos, pestaña Características especiales, moneda/separadores
# con LANG=es_MX.UTF-8 y lanzadores locales).

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OFFICE_DIR="/opt/kingsoft/wps-office/office6"

if [[ "${EUID}" -eq 0 ]]; then
  echo "Ejecuta este script sin sudo (el script pedirá sudo solo cuando sea necesario):"
  echo "  bash \"$0\""
  exit 1
fi

if [[ ! -d "${OFFICE_DIR}" ]]; then
  echo "Error: No se encontró WPS Office en ${OFFICE_DIR}."
  echo "Instala primero el paquete .deb (Debian/Ubuntu) o .rpm (Red Hat/Fedora) desde https://www.wps.cn"
  exit 1
fi

echo "==> 1/8 Cerrando procesos en segundo plano de WPS Office..."
pkill -f "${OFFICE_DIR}/" 2>/dev/null || true
sleep 1

echo "==> 2/8 Instalando archivos de idioma (mui/es_ES y mui/es_MX)..."
sudo mkdir -p "${OFFICE_DIR}/mui"
sudo cp -r "${BASE_DIR}/mui/"* "${OFFICE_DIR}/mui/"

echo "==> 3/8 Instalando diccionarios de corrección ortográfica (spellcheck)..."
sudo mkdir -p "${OFFICE_DIR}/dicts/spellcheck"
sudo cp -r "${BASE_DIR}/spellcheck/"* "${OFFICE_DIR}/dicts/spellcheck/"
mkdir -p "${HOME}/.local/share/Kingsoft/office6/dicts/es_NI"
cp -f "${BASE_DIR}/spellcheck/es_NI/"* "${HOME}/.local/share/Kingsoft/office6/dicts/es_NI/"

echo "==> 4/8 Instalando traducciones de complementos y Características especiales..."
sudo bash "${BASE_DIR}/addons_es_ES/instalar_addons_es.sh"

echo "==> 5/8 Configurando ${HOME}/.config/Kingsoft/Office.conf..."
CONF_DIR="${HOME}/.config/Kingsoft"
CONF_FILE="${CONF_DIR}/Office.conf"
mkdir -p "${CONF_DIR}"
if [[ -f "${CONF_FILE}" && ! -f "${CONF_FILE}.bak" ]]; then
  cp -a "${CONF_FILE}" "${CONF_FILE}.bak"
fi
python3 - "${CONF_FILE}" <<'PY'
from pathlib import Path
import re, sys

p = Path(sys.argv[1])
text = p.read_text(encoding="utf-8") if p.exists() else ""

def set_kv(content: str, section: str, key: str, value: str) -> str:
    sec_re = re.compile(rf'^\[{re.escape(section)}\]\s*$', re.MULTILINE)
    kv_re = re.compile(rf'^{re.escape(key)}=.*$', re.MULTILINE)
    m = sec_re.search(content)
    if not m:
        prefix = f"[{section}]\n{key}={value}\n"
        return (prefix + "\n" + content) if content else prefix
    # Limit search to this section only
    next_sec = re.search(r'^\[', content[m.end():], re.MULTILINE)
    end = (m.end() + next_sec.start()) if next_sec else len(content)
    body = content[m.end():end]
    if kv_re.search(body):
        body = kv_re.sub(lambda _: f"{key}={value}", body, count=1)
    else:
        body = f"\n{key}={value}" + body
    return content[:m.end()] + body + content[end:]

text = set_kv(text, "General", "languages", "es_ES")
text = set_kv(text, "6.0", "common\\DefaultLanguage", "3082")
text = set_kv(text, "6.0", "common\\Local\\UILanguage", "3082")
text = set_kv(text, "6.0", "common\\Local\\RegionLanguage", "es_MX")
text = set_kv(text, "6.0", "wpsoffice\\Application%20Settings\\AppComponentMode", "prome_independ")
text = set_kv(text, "6.0", "wpsoffice\\Application%20Settings\\AppComponentModeInstall", "prome_independ")
p.write_text(text, encoding="utf-8")
PY

echo "==> 6/8 Configurando wrappers en ~/.local/bin y lanzadores locales (LANG=es_MX.UTF-8)..."
mkdir -p "${HOME}/.local/bin"
for cmd in et wps wpp wpspdf; do
  printf '#!/bin/sh\nexport LANG=es_MX.UTF-8\nexec /usr/bin/%s "$@"\n' "${cmd}" > "${HOME}/.local/bin/${cmd}"
  chmod +x "${HOME}/.local/bin/${cmd}"
done

mkdir -p "${HOME}/.local/share/applications"
for f in wps-office-et.desktop wps-office-wps.desktop wps-office-wpp.desktop wps-office-pdf.desktop wps-office-prometheus.desktop; do
  if [[ -f "/usr/share/applications/${f}" ]]; then
    cp -f "/usr/share/applications/${f}" "${HOME}/.local/share/applications/${f}"
    sed -i 's|^Exec=|Exec=env LANG=es_MX.UTF-8 |' "${HOME}/.local/share/applications/${f}"
  fi
done
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "${HOME}/.local/share/applications" 2>/dev/null || true

echo "==> 7/8 Aplicando export LANG=es_MX.UTF-8 en /usr/bin/{et,wps,wpp,wpspdf}..."
for cmd in /usr/bin/et /usr/bin/wps /usr/bin/wpp /usr/bin/wpspdf; do
  if [[ -f "${cmd}" ]] && ! grep -q '^export LANG=es_MX.UTF-8$' "${cmd}"; then
    sudo sed -i '1a export LANG=es_MX.UTF-8' "${cmd}"
  fi
done

echo "==> 8/8 Traduciendo plantillas de documento nuevo (Plantillas y /opt/kingsoft/wps-office/templates)..."
TEMPLATES_DIR="$(xdg-user-dir TEMPLATES 2>/dev/null || echo "${HOME}/Plantillas")"
translate_templates_dir() {
  local dir="$1"
  local use_sudo="${2:-0}"
  [[ -d "${dir}" ]] || return 0
  local pairs=(
    "WPS文字文档.wps:Documento WPS.wps"
    "WPS演示文稿.dps:Presentación WPS.dps"
    "WPS表格工作表.et:Hoja de cálculo WPS.et"
  )
  for pair in "${pairs[@]}"; do
    local src="${dir}/${pair%%:*}"
    local dst="${dir}/${pair##*:}"
    if [[ -f "${src}" ]]; then
      if [[ "${use_sudo}" -eq 1 ]]; then
        sudo mv -f "${src}" "${dst}"
        sudo chmod 644 "${dst}"
      else
        cp -f "${src}" "${dst}" && rm -f "${src}"
        chmod 644 "${dst}"
      fi
      echo "  [OK] ${dst}"
    fi
  done
}
translate_templates_dir "${TEMPLATES_DIR}" 0
translate_templates_dir "/opt/kingsoft/wps-office/templates" 1

echo ""
echo "¡Instalación completada!"
echo "Ya puedes abrir WPS Office desde el menú de aplicaciones o ejecutando 'wps' / 'et'."
