# WPS Office 12.1 en Español para Linux

Este repositorio contiene los archivos necesarios para traducir **WPS Office 12.1** al idioma **español** en sistemas **Linux**. Incluye las carpetas `es_ES` y `es_MX`.
*Para un versión de WPS Office completa y actualizada se recomienda descargar el instalador desde el sitio chino.*

---

## 📝 Requisitos previos

- El idioma de la distribución debe ser español España
- Instalador de **WPS Office** para tu distribución Linux (descárgalo desde el [sitio oficial chino (ver. 12.x)](https://www.wps.cn)
- Permisos de superusuario (`sudo`)
- Este repositorio clonado o descargado localmente

---

## 📦 Instalación y configuración

1. 🛠️ **Instala el paquete según tu distribución**

      Para sistemas basados en Debian/Ubuntu
      ```bash
      sudo dpkg -i wps-office*.deb
      ```

      Para sistemas basados en Red Hat/Fedora
      ```bash
      sudo dnf install wps-office*.rpm
      ```

2. 📂 **Copia las carpetas es_ES y es_MX**

      Ejecuta el siguiente comando desde la raíz (donde está la carpeta mui/)

      ```bash
      sudo cp -r mui/* /opt/kingsoft/wps-office/office6/mui/
      ```
      
3. ⚙️ **Cambia el idioma en la configuración y el modo multi ventana**
      
      Edita el archivo de configuración de usuario para activar los cambios:
      ```bash
      nano ~/.config/Kingsoft/Office.conf
      ```

      Busca y modifica las líneas en las secciones [General] y [6.0] para que queden con estos valores exactos:
      ```bash
      [General]
      languages=es_ES
      [6.0]
      common\DefaultLanguage=3082
      common\Local\UILanguage=3082
      wpsoffice\Application%20Settings\AppComponentMode=prome_independ
      wpsoffice\Application%20Settings\AppComponentModeInstall=prome_independ
      ```
4. 🏗️ **Copia los diccionarios de español**

   Ejecuta el siguiente comando desde la raíz (donde está la carpeta spellcheck/):
   ```bash
   sudo cp -r spellcheck/* /opt/kingsoft/wps-office/office6/dicts/spellcheck/
   ```
___
## 🚀 Resultado final

Una vez terminado el proceso la interfaz estará en español ✨

![imagen](https://github.com/user-attachments/assets/686b8367-afbb-4487-a999-e61eef9d74c7)

![imagen](https://github.com/user-attachments/assets/6898a1e5-2caf-48a8-9136-a05217f24906)

![imagen](https://github.com/user-attachments/assets/d5ea0f02-e6d9-4b36-a739-fabd37626cd3)

___
## 🧠 Corrección ortográfica en español

Después de instalar WPS Office, puedes habilitar la corrección ortográfica para varios dialectos del español usando los diccionarios que ya están incluidos en este repositorio.

5. 🧩 **Activa la corrección ortográfica en español**

   ![imagen](https://github.com/user-attachments/assets/a297b315-32e8-42ba-a1cf-3d1383ac9a13)

   ![imagen](https://github.com/user-attachments/assets/ea83a4c3-27b0-4667-ac46-f00c28c77b0e)

### 🇳🇮 Español (Nicaragua) — `es_NI` actualizado (RLA-ES v2.9)

El diccionario `spellcheck/es_NI/` de este fork está actualizado a **RLA-ES v2.9** (56,743 palabras frente a las 55,678 anteriores), con las siguientes correcciones:

- `main.aff` y `main.dic` actualizados desde `sbosio/rla-es` (`v2.9`).
- Corregido tabulador en `PFX w 0 ex .` (`main.aff`).
- Corregida barra sobrante en `rosar/RED` (`main.dic`).
- `dict.conf` actualizado con nombres en español (`Español (Nicaragua)`) para `es_ES`, `es_NI` y `es_MX`.

**Instalación sin `sudo` (prioritaria sobre `/opt/kingsoft/...`):**
```bash
mkdir -p ~/.local/share/Kingsoft/office6/dicts/
cp -r spellcheck/es_NI ~/.local/share/Kingsoft/office6/dicts/
```

> **⚠️ Nota técnica sobre WPS Office 12.1.2.30327:**  
> Aunque `libhunspell.so` carga y valida `es_NI` correctamente (incluyendo voseo como `tenés` y errores como `corazon` → `corazón`), WPS Writer **omite ejecutar `Hunspell_spell`** cuando el texto del documento tiene etiqueta de idioma `<w:lang w:val="es-NI"/>` (ocurre lo mismo con otras variantes regionales como `es-AR`).  
> - En documentos **sin** etiqueta `<w:lang>`, `locale_wps=es_NI` sí revisa con `es_NI`.
> - Si tus documentos o plantillas etiquetan el texto como `es-ES` o `es-MX`, puedes usar el diccionario de Nicaragua copiando los mismos archivos en `~/.local/share/Kingsoft/office6/dicts/es_ES/` (o `es_MX/`) y manteniendo el idioma de revisión en `es_ES` (o `es_MX`).
> - Si prefieres conservar `es_ES` separado, cambia el idioma del texto a `es_ES` / `es_MX` en **Revisar → Revisión ortográfica → Establecer idioma**.

### 🧩 Traducción de complementos (Inicio, Centro de configuración, menú Nuevo y Características especiales)

La carpeta `addons_es_ES/` traduce y corrige las secciones de WPS Office 12.1.2.30327 que no cubre `mui/es_ES/`:

- **Inicio / WPS Docs y buscador** (`kstartpage.qm`, `kpromeaccountpanel.qm`).
- **Barra lateral y filtros** (`khyperion.qm`).
- **Menú Nuevo** (`kcreatefilepanel.qm` y `kcreatefilepanel.data` `qres` v2 reconstruido con los 27 JSON en español).
- **Centro de configuración (`设置中心`)** (`kweboptioncenter/entry/{index.html,static/js/entry.js}`, `koptioncenter/mui/default/htmllinux/{index.html,static/js/app.js}` con hashes SRI `sha384` actualizados y `koptioncenter.qm`).
- **Pestaña Características especiales** (`res/commands/{wps,et,wpp}/ongmani/CT_WorkSpace.kuip`, reemplazando claves `@app_*`/`@RB_*` sin traducir).

**Instalación (crea respaldo `.bak` automático):**
```bash
sudo bash addons_es_ES/instalar_addons_es.sh
```

**Para revertir los cambios:**
```bash
sudo bash addons_es_ES/instalar_addons_es.sh --restore
```

> **Nota:** Las tarjetas del panel lateral derecho (*Recomendaciones destacadas* como `稻壳资源`, `拆分合并器`, `图片转PDF`, `图片转文字`, `批量工具箱`) provienen del servidor remoto de Kingsoft en chino y no dependen de archivos `.qm` locales.

### 💵 Moneda (`$` / `C$`) y separadores (`,` miles y `.` decimales) en WPS Spreadsheets

En WPS Office 12.1.2.30327, `libkrt.so` tiene la entrada `localeInfo` de `es_NI` (`0x4c0a`, al igual que `es_CR`, `es_GT` y `es_HN`) sin completar `(1252, 29, 0, 0, 0, 0)`:

- Con `LANG=es_ES.UTF-8`: pone `€` y formato europeo (`50.000,00 €`).
- Con `LANG=es_NI.UTF-8`: usa `,` para miles y `.` para decimales (`5,000.00`), pero el botón rápido **Moneda** cae a **`£`**.
- Con `LANG=es_MX.UTF-8` y `common\Local\RegionLanguage=es_MX`: usa **`,` para miles**, **`.` para decimales** y **`$` (`$5,000.00`)** en el botón rápido **Moneda**, manteniendo la interfaz en español (`languages=es_ES`).

**1. Configura la región en `~/.config/Kingsoft/Office.conf` (sección `[6.0]`):**
```ini
[General]
languages=es_ES

[6.0]
common\DefaultLanguage=3082
common\Local\UILanguage=3082
common\Local\RegionLanguage=es_MX
```

**2. Crea wrappers en `~/.local/bin/` (para terminal, sin `sudo`):**
```bash
mkdir -p ~/.local/bin
for cmd in et wps wpp wpspdf; do
  printf '#!/bin/sh\nexport LANG=es_MX.UTF-8\nexec /usr/bin/%s "$@"\n' "$cmd" > "$HOME/.local/bin/$cmd"
  chmod +x "$HOME/.local/bin/$cmd"
done
```

**3. Crea lanzadores locales en `~/.local/share/applications/` (menú, archivos y dock, sin `sudo`):**
```bash
mkdir -p ~/.local/share/applications
for f in wps-office-et.desktop wps-office-wps.desktop wps-office-wpp.desktop wps-office-pdf.desktop wps-office-prometheus.desktop; do
  cp "/usr/share/applications/$f" "$HOME/.local/share/applications/$f"
  sed -i 's|^Exec=|Exec=env LANG=es_MX.UTF-8 |' "$HOME/.local/share/applications/$f"
done
update-desktop-database ~/.local/share/applications 2>/dev/null || true
```

**4. Si el menú de GNOME usa la caché antigua (`LANG=es_ES.UTF-8`), fuerza `es_MX.UTF-8` en los scripts `/usr/bin/*`:**
```bash
sudo sed -i '1a export LANG=es_MX.UTF-8' /usr/bin/et /usr/bin/wps /usr/bin/wpp /usr/bin/wpspdf
```
*(Nota: al actualizar WPS Office se sobrescriben `/usr/bin/*`, pero los wrappers de `~/.local/bin/` y los lanzadores de `~/.local/share/applications/` se mantienen.)*

**5. Cierra procesos antiguos de WPS en segundo plano y vuelve a abrir:**
```bash
pkill -f /opt/kingsoft/wps-office/office6/
et
```

*(Opcional para todo el sistema: `sudo localectl set-locale LANG=es_MX.UTF-8` y cerrar sesión una vez.)*

> **Córdoba nicaragüense (`C$` / `NIO`):** en cualquier celda o estilo personalizado (**Inicio → Estilos de celda → Nuevo estilo de celda**), usa **Formato de celdas → Moneda → `C$ Spanish(Nicaragua)`** o el formato personalizado `"C$"#,##0.00`.
   
---

🙌 

   Este tutorial fue creado para instalar WPS Office en español. Si te resultó útil, no dudes en dejar una estrella ⭐ en el repositorio o compartirlo con otros usuarios.
