# Índice de Evidencias — Fase Virtual (`mac80211_hwsim`)

Coloque en esta carpeta las 18 capturas originales generadas en el entorno virtual (11 y 13 de diciembre de 2026) y referenciadas en el informe LaTeX:

| Archivo | Fecha / Hora | Figura en informe | Contenido verificado |
| :--- | :--- | :--- | :--- |
| `ap_interfaz.png` | 11/12/2026 | Fig. 2(a) | Interfaz del AP legítimo `wlan1` (`02:00:00:00:00:00`, canal 6). |
| `peap_legitimo.png` | 11/12/2026 | Fig. 2(b) | Estación virtual autorizada en prueba base PEAP. |
| `registro_mschapv2.png` | 13/12/2026 16:36 | Fig. 3 | Registro MSCHAPv2 con valores de autenticación ocultos. |
| `ca_rechazada.png` | 13/12/2026 16:43 | Fig. 4(a) | Rechazo TLS por CA desconocida/no confiable. |
| `rechazo_dominio.png` | 13/12/2026 16:44 | Fig. 4(b) | Rechazo TLS por discrepancia en nombre/SAN del servidor. |
| `kismet_base.png` | 11/12/2026 | Fig. 5(a) | Inventario inicial de Kismet (AP legítimo). |
| `kismet_ssid.png` | 11/12/2026 | Fig. 5(b) | Detección de dos anunciantes para el SSID `Lab-MP7b`. |
| `kismet_aps.png` | 11/12/2026 | Fig. 6(a) | Comparación de BSSID y seguridad (Enterprise vs. PSK). |
| `rechazo_psk.png` | 11/12/2026 | Fig. 6(b) | Descarte del AP PSK por cliente Enterprise. |
| `kismet_alertas.png` | 11/12/2026 | Fig. 7 | Alertas `BCASTDISCON` y `ROOTUSER` registradas en Kismet. |
| `eaptls_pmf.png` | 11/12/2026 | Fig. 8(a) | Estado del cliente: EAP tipo 13 (`TLS`), `COMPLETED`, PMF activo. |
| `ap_estacion.png` | 11/12/2026 | Fig. 8(b) | Estado de la estación asociada y autorizada desde el AP. |
| `rsn_opcional.png` | 11/12/2026 | Fig. 9(a) | Baliza con PMF opcional (`MFPC=1`, `MFPR=0`, RSN `0x0080`). |
| `rsn_obligatorio.png` | 11/12/2026 | Fig. 9(b) | Baliza con PMF obligatorio (`MFPC=1`, `MFPR=1`, RSN `0x00c0`). |
| `rechazo_pmf.png` | 11/12/2026 | Fig. 10(a) | Prueba negativa: cliente sin PMF frente a AP obligatorio. |
| `rechazo_clave.png` | 11/12/2026 | Fig. 10(b) | Prueba negativa: cliente EAP-TLS sin clave privada. |
| `eaptls_ap.png` | 13/12/2026 16:47 | Fig. 11(a) | Autenticación y negociación de claves en el AP legítimo. |
| `deauth_captura.png` | 13/12/2026 16:52 | Fig. 11(b) | Tramas de gestión registradas durante prueba de desautenticación. |

**Captura de referencia de balizas:** `04_ssid_duplicado.pcapng` (96 balizas de ambos APs, intervalo `100 TU = 102.4 ms`). Excluida por defecto en `.gitignore` para evitar subir tráfico crudo sin revisión previa.
