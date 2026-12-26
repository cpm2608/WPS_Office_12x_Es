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

echo "==> 1/10 Cerrando procesos en segundo plano de WPS Office..."
pkill -f "${OFFICE_DIR}/" 2>/dev/null || true
sleep 1

echo "==> 2/10 Instalando archivos de idioma (mui/es_ES y mui/es_MX)..."
sudo mkdir -p "${OFFICE_DIR}/mui"
sudo cp -r "${BASE_DIR}/mui/"* "${OFFICE_DIR}/mui/"

echo "==> 3/10 Instalando diccionarios de corrección ortográfica (spellcheck)..."
sudo mkdir -p "${OFFICE_DIR}/dicts/spellcheck"
sudo cp -r "${BASE_DIR}/spellcheck/"* "${OFFICE_DIR}/dicts/spellcheck/"
mkdir -p "${HOME}/.local/share/Kingsoft/office6/dicts/es_NI"
cp -f "${BASE_DIR}/spellcheck/es_NI/"* "${HOME}/.local/share/Kingsoft/office6/dicts/es_NI/"

echo "==> 4/10 Instalando traducciones de complementos y Características especiales..."
sudo bash "${BASE_DIR}/addons_es_ES/instalar_addons_es.sh"

echo "==> 5/10 Configurando ${HOME}/.config/Kingsoft/Office.conf..."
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
text = set_kv(text, "6.0", "wps\\Application%20Settings\\DefaultSaveFormat", "MSWORD12")
text = set_kv(text, "6.0", "et\\Application%20Settings\\SaveAsFileType", ".xlsx")
text = set_kv(text, "6.0", "wpp\\Application%20Settings\\SaveFilesAs", "2")
p.write_text(text, encoding="utf-8")
PY

echo "==> 6/10 Configurando wrappers en ~/.local/bin y lanzadores locales (LANG=es_MX.UTF-8)..."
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
python3 - "${HOME}/.local/share/applications" <<'PY'
from pathlib import Path
import re, sys

app_dir = Path(sys.argv[1])
kw_map = {
    "wps-office-wps.desktop": "word;doc;docx;wps docs;documento;texto;",
    "wps-office-et.desktop": "excel;xls;xlsx;sheets;wps sheets;hoja;calculo;cálculo;",
    "wps-office-wpp.desktop": "powerpoint;ppt;pptx;slides;wps slides;presentacion;presentación;",
}
for fname, kws in kw_map.items():
    p = app_dir / fname
    if not p.exists():
        continue
    text = p.read_text(encoding="utf-8")
    if re.search(r'^Keywords=', text, re.MULTILINE):
        text = re.sub(r'^Keywords=.*$', f'Keywords={kws}', text, count=1, flags=re.MULTILINE)
    else:
        text = re.sub(r'^\[Desktop Entry\]\s*$', f'[Desktop Entry]\nKeywords={kws}', text, count=1, flags=re.MULTILINE)
    p.write_text(text, encoding="utf-8")
PY
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "${HOME}/.local/share/applications" 2>/dev/null || true
command -v kbuildsycoca6 >/dev/null 2>&1 && kbuildsycoca6 --noincremental >/dev/null 2>&1 || true
command -v kbuildsycoca5 >/dev/null 2>&1 && kbuildsycoca5 --noincremental >/dev/null 2>&1 || true

echo "==> 7/10 Aplicando export LANG=es_MX.UTF-8 en /usr/bin/{et,wps,wpp,wpspdf}..."
for cmd in /usr/bin/et /usr/bin/wps /usr/bin/wpp /usr/bin/wpspdf; do
  if [[ -f "${cmd}" ]] && ! grep -q '^export LANG=es_MX.UTF-8$' "${cmd}"; then
    sudo sed -i '1a export LANG=es_MX.UTF-8' "${cmd}"
  fi
done

echo "==> 8/10 Instalando plantillas .docx/.xlsx/.pptx en español (Plantillas y /opt/kingsoft/wps-office/templates)..."
TEMPLATES_DIR="$(xdg-user-dir TEMPLATES 2>/dev/null || echo "${HOME}/Plantillas")"
install_spanish_templates() {
  local dir="$1"
  local use_sudo="${2:-0}"
  local old_files=(
    "WPS文字文档.wps"
    "WPS演示文稿.dps"
    "WPS表格工作表.et"
    "Documento WPS.wps"
    "Presentación WPS.dps"
    "Hoja de cálculo WPS.et"
    "Documento WPS.docx"
    "Hoja de cálculo WPS.xlsx"
    "Presentación WPS.pptx"
  )
  if [[ "${use_sudo}" -eq 1 ]]; then
    [[ -d "${dir}" ]] || return 0
    for old in "${old_files[@]}"; do
      sudo rm -f "${dir}/${old}"
    done
    sudo cp -f "${BASE_DIR}/templates/"* "${dir}/"
    sudo chmod 644 "${dir}/Documento.docx" "${dir}/Hoja de cálculo.xlsx" "${dir}/Presentación.pptx"
  else
    mkdir -p "${dir}"
    for old in "${old_files[@]}"; do
      rm -f "${dir}/${old}"
    done
    cp -f "${BASE_DIR}/templates/"* "${dir}/"
    chmod 644 "${dir}/Documento.docx" "${dir}/Hoja de cálculo.xlsx" "${dir}/Presentación.pptx"
  fi
  echo "  [OK] ${dir}: Documento.docx, Hoja de cálculo.xlsx, Presentación.pptx"
}
install_spanish_templates "${TEMPLATES_DIR}" 0
install_spanish_templates "/opt/kingsoft/wps-office/templates" 1

echo "==> 9/10 Corrigiendo borde grueso (#d8d8d8) en temas oscuros y claros (border-linux y shadow_Border)..."
patch_skin_border() {
  local skin="$1"
  local color="$2"
  local skin_file="${OFFICE_DIR}/skins/${skin}/wpsoffice.kuip"
  [[ -f "${skin_file}" ]] || return 0
  if [[ ! -f "${skin_file}.bak" ]]; then
    sudo cp -a "${skin_file}" "${skin_file}.bak"
  fi
  sudo python3 - "${skin_file}" "${color}" <<'PY'
from pathlib import Path
import re, sys, xml.etree.ElementTree as ET

p = Path(sys.argv[1])
color = sys.argv[2]
text = p.read_text(encoding="utf-8")
updated = re.sub(
    r'<color name="shadow_Border" value="[^"]*"/>',
    f'<color name="shadow_Border" value="{color}"/>',
    text,
)
def repl(m):
    block = m.group(0)
    if 'name="border-linux"' in block:
        return re.sub(
            r'<color name="border-linux" value="[^"]*"/>',
            f'<color name="border-linux" value="{color}"/>',
            block,
        )
    return block.replace('</style>', f'<color name="border-linux" value="{color}"/></style>', 1)
updated = re.sub(r'<style class="KPromeMainWindow">.*?</style>', repl, updated, flags=re.S)
if updated != text:
    ET.fromstring(updated)
    p.write_text(updated, encoding="utf-8")
PY
  echo "  [OK] ${skin}/wpsoffice.kuip (${color})"
}
for skin in 2018white_dark 2019dark 2020dark_pdf; do
  patch_skin_border "${skin}" "#121212"
done
for skin in 2019white 2019gov; do
  patch_skin_border "${skin}" "#F0F0F0"
done

echo "==> 10/10 Instalando fuentes oficiales Microsoft Aptos (Aptos, Aptos Display, Serif, Mono, Narrow)..."
APTOS_URL="https://download.microsoft.com/download/8/6/0/860a94fa-7feb-44ef-ac79-c072d9113d69/Microsoft%20Aptos%20Fonts.zip"
APTOS_DIR="/usr/local/share/fonts/aptos"
if [[ -d "${APTOS_DIR}" ]] && find "${APTOS_DIR}" -maxdepth 1 -type f \( -iname '*.ttf' -o -iname '*.otf' \) | grep -q .; then
  echo "  [OK] Fuentes Microsoft Aptos ya estaban instaladas en ${APTOS_DIR}."
else
  APTOS_TMP="$(mktemp -d)"
  if curl -fsSL "${APTOS_URL}" -o "${APTOS_TMP}/aptos.zip"; then
    python3 - "${APTOS_TMP}/aptos.zip" "${APTOS_TMP}/extracted" <<'PY'
import os, sys, zipfile
from pathlib import Path

zip_path, out_dir = sys.argv[1], Path(sys.argv[2])
out_dir.mkdir(parents=True, exist_ok=True)
with zipfile.ZipFile(zip_path, "r") as zf:
    for info in zf.infolist():
        if info.is_dir():
            continue
        name = Path(info.filename).name
        if name.lower().endswith((".ttf", ".otf")):
            (out_dir / name).write_bytes(zf.read(info.filename))
PY
    if find "${APTOS_TMP}/extracted" -maxdepth 1 -type f \( -iname '*.ttf' -o -iname '*.otf' \) | grep -q .; then
      sudo mkdir -p "${APTOS_DIR}"
      sudo cp -f "${APTOS_TMP}/extracted/"* "${APTOS_DIR}/"
      sudo chmod 644 "${APTOS_DIR}/"*
      command -v fc-cache >/dev/null 2>&1 && sudo fc-cache -f "${APTOS_DIR}" >/dev/null 2>&1 || true
      echo "  [OK] Fuentes Microsoft Aptos instaladas en ${APTOS_DIR}."
    else
      echo "  [AVISO] No se encontraron archivos .ttf/.otf dentro del paquete de Aptos."
    fi
  else
    echo "  [AVISO] No se pudo descargar Microsoft Aptos Fonts (verifica tu conexión); puedes instalarlas luego desde https://www.microsoft.com/en-us/download/details.aspx?id=106087"
  fi
  rm -rf "${APTOS_TMP}"
fi

echo ""
echo "¡Instalación completada!"
echo "Ya puedes abrir WPS Office desde el menú de aplicaciones o ejecutando 'wps' / 'et'."
