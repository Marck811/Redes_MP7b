# Evidencias Experimentales (`evidencias/`)

Las evidencias están organizadas en dos subcarpetas según la fase de ejecución:
- `evidencias/virtual/`: Capturas y registros del entorno virtual (`mac80211_hwsim`, 11 y 13 de diciembre de 2026).
- `evidencias/fisica/`: Capturas del 15 de diciembre de 2026 y extracto sanitizado de la salida de terminal en la validación física sobre `wlan0`.

## Política de sanitización aplicada
1. **Valores MSCHAPv2 (`challenge`, `response`, `jtr NETNTLM`, `hashcat NETNTLM`):** Ocultos/reemplazados por `<REDACTED>` en registros de texto y en las capturas del informe (`registro_mschapv2.png`).
2. **Claves privadas y secretos RADIUS:** Excluidos del repositorio mediante `.gitignore`.
3. **Capturas gráficas locales:** En este paquete base se incluyen los índices exactos de cada captura referenciada en `informe.tex` y el log de terminal sanitizado de la fase física; antes del `git push`, copie sus archivos `.png` originales (verificando que no expongan hashes ni contraseñas en claro) en `evidencias/virtual/` y `evidencias/fisica/` siguiendo `docs/guia_github.md`.
