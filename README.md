# WPS Office 12.1 en Español para Linux

Este repositorio contiene los archivos y el instalador automatizado para traducir **WPS Office 12.1** al **español** en sistemas **Linux**, incluyendo:

- Interfaz principal (`mui/es_ES` y `mui/es_MX`).
- Diccionarios ortográficos (`spellcheck/`), con **`es_NI` (Nicaragua) actualizado a RLA-ES v2.9** (56,743 palabras) y corregido.
- Traducción de complementos (`addons_es_ES/`):
  - **Inicio / WPS Docs y buscador** (`kstartpage.qm`, `kpromeaccountpanel.qm`).
  - **Barra lateral y filtros** (`khyperion.qm`).
  - **Diálogo Abrir/Guardar archivo** (`kcloudfiledialog.qm`).
  - **Menú Nuevo** (`kcreatefilepanel.qm` y `kcreatefilepanel.data`).
  - **Centro de configuración** (`kweboptioncenter` y `koptioncenter` con hashes SRI `sha384` actualizados).
  - **Pestaña Características especiales** (`res/commands/{wps,et,wpp}/ongmani/CT_WorkSpace.kuip`).
- Formatos de Microsoft Office (`.docx`, `.xlsx`, `.pptx`) configurados como formato predeterminado al guardar.
- Plantillas de **Documento nuevo** en español y formato estándar OOXML (`templates/`): `Documento.docx`, `Hoja de cálculo.xlsx` y `Presentación.pptx`.
- Palabras clave ocultas (`Keywords=`) en los lanzadores `.desktop` para que GNOME y KDE encuentren WPS al buscar **word**, **excel** o **powerpoint** sin cambiar el nombre de las aplicaciones.
- Corrección del borde `#d8d8d8` en los temas oscuros (`2018white_dark`, `2019dark`, `2020dark_pdf` → `#121212`) y claros (`2019white`, `2019gov` → `#F0F0F0`) en `wpsoffice.kuip` para que se funda con el fondo de la ventana incluso con escalado DPI (GNOME y KDE).
- Instalación automática de las fuentes oficiales **Microsoft Aptos** (`Aptos`, `Aptos Display`, `Aptos Narrow`, `Aptos Mono`, `Aptos Serif`) descargadas desde Microsoft y registradas con `fc-cache`.
- Configuración automática de `~/.config/Kingsoft/Office.conf`, modo multiventana, wrappers `~/.local/bin/`, lanzadores locales y `/usr/bin/{et,wps,wpp,wpspdf}` con `LANG=es_MX.UTF-8` para usar **miles con coma (`,`), decimales con punto (`.`) y símbolo `$`** de forma predeterminada (manteniendo la interfaz en español).

---

## 📝 Requisitos previos

- **WPS Office 12.x** instalado (descárgalo desde el [sitio oficial chino](https://www.wps.cn)):
  - **Debian/Ubuntu:** `sudo dpkg -i wps-office*.deb`
  - **Red Hat/Fedora:** `sudo dnf install wps-office*.rpm`
- Permisos de superusuario (`sudo`).

---

## ⚡ Instalación en un solo comando

El comando descarga este repositorio en una carpeta temporal, ejecuta todo el proceso de instalación y configuración, y **elimina automáticamente los archivos descargados** al finalizar (incluso si ocurre un error).

### Debian / Ubuntu
```bash
(sudo apt-get update -qq && sudo apt-get install -y curl tar python3 && TMP="$(mktemp -d)" && trap 'rm -rf "$TMP"' EXIT && curl -fsSL https://github.com/cpm2608/WPS_Office_12x_Es/archive/refs/heads/main.tar.gz | tar -xz -C "$TMP" && bash "$TMP/WPS_Office_12x_Es-main/instalar_todo.sh")
```

### Red Hat / Fedora
```bash
(sudo dnf install -y curl tar python3 && TMP="$(mktemp -d)" && trap 'rm -rf "$TMP"' EXIT && curl -fsSL https://github.com/cpm2608/WPS_Office_12x_Es/archive/refs/heads/main.tar.gz | tar -xz -C "$TMP" && bash "$TMP/WPS_Office_12x_Es-main/instalar_todo.sh")
```

> **¿Qué hace `instalar_todo.sh`?**
> 1. Cierra procesos en segundo plano de WPS (`pkill -f /opt/kingsoft/wps-office/office6/`).
> 2. Copia `mui/*` en `/opt/kingsoft/wps-office/office6/mui/`.
> 3. Copia `spellcheck/*` en `/opt/kingsoft/wps-office/office6/dicts/spellcheck/` y `spellcheck/es_NI` en `~/.local/share/Kingsoft/office6/dicts/es_NI/`.
> 4. Ejecuta `addons_es_ES/instalar_addons_es.sh` (crea respaldos `.bak` automáticos).
> 5. Configura `~/.config/Kingsoft/Office.conf` (`languages=es_ES`, `common\DefaultLanguage=3082`, `common\Local\UILanguage=3082`, `common\Local\RegionLanguage=es_MX`, `AppComponentMode=prome_independ`, y formatos de guardado predeterminados de Microsoft Office: `wps\Application%20Settings\DefaultSaveFormat=MSWORD12`, `et\Application%20Settings\SaveAsFileType=.xlsx`, `wpp\Application%20Settings\SaveFilesAs=2`).
> 6. Crea wrappers en `~/.local/bin/{et,wps,wpp,wpspdf}` y lanzadores en `~/.local/share/applications/` con `LANG=es_MX.UTF-8`, añade `Keywords=` para buscar `word` / `excel` / `powerpoint` en GNOME y KDE sin cambiar los nombres, y actualiza la base de datos de menú.
> 7. Añade `export LANG=es_MX.UTF-8` a `/usr/bin/{et,wps,wpp,wpspdf}` (para evitar cachés de GNOME) sin duplicar la línea.
> 8. Elimina las plantillas antiguas (`.wps`, `.et`, `.dps` en chino o español y las anteriores con `WPS` en el nombre) e instala las plantillas en español con formato estándar (`Documento.docx`, `Hoja de cálculo.xlsx`, `Presentación.pptx`) tanto en `~/Plantillas/` (`xdg-user-dir TEMPLATES`, sin candado) como en `/opt/kingsoft/wps-office/templates/`.
> 9. Corrige el borde `#d8d8d8` de la ventana sin maximizar tanto en temas oscuros (`2018white_dark`, `2019dark`, `2020dark_pdf` → `#121212`) como en temas claros (`2019white`, `2019gov` → `#F0F0F0`), con respaldo `.bak`.
> 10. Descarga e instala las fuentes oficiales **Microsoft Aptos** en `/usr/local/share/fonts/aptos/` (extraídas con `python3`) y actualiza la caché de fuentes (`fc-cache`).

---

## 🛠️ Notas y detalles técnicos

### Ortografía en Español (Nicaragua) — `es_NI`
- Actualizado a **RLA-ES v2.9** (`sbosio/rla-es`): 56,743 palabras, corregido el tabulador en `PFX w 0 ex .` (`main.aff`), la barra sobrante en `rosar/RED` (`main.dic`) y actualizado `dict.conf` con nombres en español.
- **Bug conocido en WPS Office 12.1.2.30327:** aunque `libhunspell.so` valida `es_NI` correctamente (incluyendo voseo), WPS Writer omite llamar a `Hunspell_spell` cuando el texto tiene la etiqueta `<w:lang w:val="es-NI"/>` (ocurre igual con `es-AR`).
  - En documentos **sin** `<w:lang>` sí se usa `es_NI`.
  - Si quieres usar el diccionario de Nicaragua en documentos etiquetados como `es-ES` o `es-MX`, copia `~/.local/share/Kingsoft/office6/dicts/es_NI/*` dentro de `~/.local/share/Kingsoft/office6/dicts/es_ES/` (o `es_MX/`) y elige ese idioma en **Revisar → Revisión ortográfica → Establecer idioma**.

### Moneda (`$` / `C$`) y separadores (`,` miles / `.` decimales)
- En WPS Office 12.1.2.30327, `libkrt.so` tiene incompletos los datos de moneda/separadores para `es_NI`, `es_CR`, `es_GT` y `es_HN` `(1252, 29, 0, 0, 0, 0)`, por lo que el botón rápido **Moneda** cae a `£`.
- Por eso el instalador usa `LANG=es_MX.UTF-8` + `common\Local\RegionLanguage=es_MX`: mantiene la interfaz en español (`languages=es_ES`), usa **`,` para miles**, **`.` para decimales** y **`$` (`$5,000.00`)** en el botón rápido **Moneda**.
- **Córdoba nicaragüense (`C$` / `NIO`):** en cualquier celda o estilo personalizado (**Inicio → Estilos de celda → Nuevo estilo de celda**), elige **Formato de celdas → Moneda → `C$ Spanish(Nicaragua)`** o usa el formato personalizado `"C$"#,##0.00`.
- **Opcional (todo el sistema):** `sudo localectl set-locale LANG=es_MX.UTF-8` y cerrar sesión una vez.

### Panel lateral derecho (*Recomendaciones destacadas*)
Las tarjetas remotas (`稻壳资源`, `拆分合并器`, `图片转PDF`, `图片转文字`, `批量工具箱`) provienen del servidor de Kingsoft en chino y no dependen de archivos `.qm` locales.

### Revertir complementos
Si tienes el repositorio descargado localmente, puedes restaurar los respaldos `.bak` de los complementos y `CT_WorkSpace.kuip` con:
```bash
sudo bash addons_es_ES/instalar_addons_es.sh --restore
```

---

## 🚀 Resultado final

Una vez terminado el proceso la interfaz estará en español ✨

![imagen](https://github.com/user-attachments/assets/686b8367-afbb-4487-a999-e61eef9d74c7)

![imagen](https://github.com/user-attachments/assets/6898a1e5-2caf-48a8-9136-a05217f24906)

![imagen](https://github.com/user-attachments/assets/d5ea0f02-e6d9-4b36-a739-fabd37626cd3)

---

🙌

Este tutorial fue creado para instalar WPS Office en español. Si te resultó útil, no dudes en dejar una estrella ⭐ en el repositorio o compartirlo con otros usuarios.
