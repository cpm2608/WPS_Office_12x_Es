#!/usr/bin/env bash
set -euo pipefail

# Instala (o restaura con --restore) las traducciones al español de los complementos
# y menús de WPS Office 12.1 (Inicio/kstartpage, barra lateral/khyperion, menú Nuevo/kcreatefilepanel,
# Centro de configuración/kweboptioncenter, koptioncenter, panel de cuenta/kpromeaccountpanel
# y Características especiales/CT_WorkSpace.kuip).

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OFFICE_DIR="/opt/kingsoft/wps-office/office6"
ADDONS_DIR="${OFFICE_DIR}/addons"
RES_DIR="${OFFICE_DIR}/res"

if [[ "${EUID}" -ne 0 ]]; then
  echo "Ejecuta este script con sudo:"
  echo "  sudo bash \"$0\" $*"
  exit 1
fi

if [[ ! -d "${ADDONS_DIR}" ]]; then
  echo "No se encontró ${ADDONS_DIR}. ¿Está instalado WPS Office?"
  exit 1
fi

backup_and_copy() {
  local src="$1"
  local dst="$2"
  mkdir -p "$(dirname "${dst}")"
  if [[ -f "${dst}" && ! -f "${dst}.bak" ]]; then
    cp -a "${dst}" "${dst}.bak"
  fi
  cp -f "${src}" "${dst}"
  chmod 644 "${dst}"
  echo "  [OK] ${dst}"
}

restore_file() {
  local dst="$1"
  if [[ -f "${dst}.bak" ]]; then
    mv -f "${dst}.bak" "${dst}"
    echo "  [RESTAURADO] ${dst}"
  elif [[ -f "${dst}" ]]; then
    rm -f "${dst}"
    echo "  [ELIMINADO] ${dst}"
  fi
}

if [[ "${1:-}" == "--restore" ]]; then
  echo "Restaurando archivos originales..."
  restore_file "${ADDONS_DIR}/kweboptioncenter/entry/index.html"
  restore_file "${ADDONS_DIR}/kweboptioncenter/entry/static/js/entry.js"
  restore_file "${ADDONS_DIR}/koptioncenter/mui/default/htmllinux/index.html"
  restore_file "${ADDONS_DIR}/koptioncenter/mui/default/htmllinux/static/js/app.js"
  restore_file "${ADDONS_DIR}/koptioncenter/mui/es_ES/koptioncenter.qm"
  restore_file "${ADDONS_DIR}/kpromeaccountpanel/mui/es_ES/kpromeaccountpanel.qm"
  restore_file "${ADDONS_DIR}/kstartpage/mui/es_ES/kstartpage.qm"
  restore_file "${ADDONS_DIR}/kcreatefilepanel/mui/es_ES/kcreatefilepanel.qm"
  restore_file "${ADDONS_DIR}/kcreatefilepanel/mui/default/kcreatefilepanel.data"
  restore_file "${ADDONS_DIR}/khyperion/mui/es_ES/khyperion.qm"
  restore_file "${ADDONS_DIR}/kcloudfiledialog/mui/es_ES/kcloudfiledialog.qm"
  restore_file "${RES_DIR}/commands/wps/ongmani/CT_WorkSpace.kuip"
  restore_file "${RES_DIR}/commands/et/ongmani/CT_WorkSpace.kuip"
  restore_file "${RES_DIR}/commands/wpp/ongmani/CT_WorkSpace.kuip"
  echo "Listo. Reinicia WPS Office para aplicar los cambios."
  exit 0
fi

echo "Instalando traducciones al español para complementos y cinta de WPS Office..."
backup_and_copy "${BASE_DIR}/kweboptioncenter/entry/index.html" "${ADDONS_DIR}/kweboptioncenter/entry/index.html"
backup_and_copy "${BASE_DIR}/kweboptioncenter/entry/static/js/entry.js" "${ADDONS_DIR}/kweboptioncenter/entry/static/js/entry.js"
backup_and_copy "${BASE_DIR}/koptioncenter/mui/default/htmllinux/index.html" "${ADDONS_DIR}/koptioncenter/mui/default/htmllinux/index.html"
backup_and_copy "${BASE_DIR}/koptioncenter/mui/default/htmllinux/static/js/app.js" "${ADDONS_DIR}/koptioncenter/mui/default/htmllinux/static/js/app.js"
backup_and_copy "${BASE_DIR}/koptioncenter/mui/es_ES/koptioncenter.qm" "${ADDONS_DIR}/koptioncenter/mui/es_ES/koptioncenter.qm"
backup_and_copy "${BASE_DIR}/kpromeaccountpanel/mui/es_ES/kpromeaccountpanel.qm" "${ADDONS_DIR}/kpromeaccountpanel/mui/es_ES/kpromeaccountpanel.qm"
backup_and_copy "${BASE_DIR}/kstartpage/mui/es_ES/kstartpage.qm" "${ADDONS_DIR}/kstartpage/mui/es_ES/kstartpage.qm"
backup_and_copy "${BASE_DIR}/kcreatefilepanel/mui/es_ES/kcreatefilepanel.qm" "${ADDONS_DIR}/kcreatefilepanel/mui/es_ES/kcreatefilepanel.qm"
backup_and_copy "${BASE_DIR}/kcreatefilepanel/mui/default/kcreatefilepanel.data" "${ADDONS_DIR}/kcreatefilepanel/mui/default/kcreatefilepanel.data"
backup_and_copy "${BASE_DIR}/khyperion/mui/es_ES/khyperion.qm" "${ADDONS_DIR}/khyperion/mui/es_ES/khyperion.qm"
backup_and_copy "${BASE_DIR}/kcloudfiledialog/mui/es_ES/kcloudfiledialog.qm" "${ADDONS_DIR}/kcloudfiledialog/mui/es_ES/kcloudfiledialog.qm"
backup_and_copy "${BASE_DIR}/res/commands/wps/ongmani/CT_WorkSpace.kuip" "${RES_DIR}/commands/wps/ongmani/CT_WorkSpace.kuip"
backup_and_copy "${BASE_DIR}/res/commands/et/ongmani/CT_WorkSpace.kuip" "${RES_DIR}/commands/et/ongmani/CT_WorkSpace.kuip"
backup_and_copy "${BASE_DIR}/res/commands/wpp/ongmani/CT_WorkSpace.kuip" "${RES_DIR}/commands/wpp/ongmani/CT_WorkSpace.kuip"

echo ""
echo "Instalación completada. Cierra y vuelve a abrir WPS Office para ver los cambios."
echo "Para revertir en cualquier momento: sudo bash \"$0\" --restore"
