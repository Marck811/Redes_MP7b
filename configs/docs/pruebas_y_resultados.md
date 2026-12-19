# Documentación de Pruebas y Resultados — MP7b

Este documento organiza las pruebas ejecutadas durante la práctica **MP7b**, diferenciando claramente la **Fase 1 (Entorno Virtual con `mac80211_hwsim`, autorizada por el docente)** de la **Fase 2 (Validación Física sobre `wlan0` con un teléfono móvil real)**, e indicando en cada caso qué cuenta con captura gráfica y qué corresponde a registro en bitácora.

---

## 1. Fase 1: Laboratorio Virtual (`mac80211_hwsim`)

**Justificación académica:** Ante la falta de tarjetas Wi-Fi y puntos de acceso físicos dedicados para operar múltiples emisores simultáneos y monitoreo paralelo, el docente autorizó sustituir las radios físicas por interfaces virtuales mediante `mac80211_hwsim` sobre Kali Linux (USB persistente), manteniendo un servidor real **FreeRADIUS 3.2.3** en Docker (`mp7b-radius`, `172.28.50.10/24`, RTT medio `0.069 ms`, 0 % pérdidas).

### 1.1 Línea base y PKI (11/12/2026)
- **PKI creada:** CA raíz RSA-4096 (`CA-MP7b-Local`), certificado de servidor RSA-2048 con SAN `radius.lab` y certificado de cliente RSA-2048.
- **AP legítimo:** `wlan1`, BSSID `02:00:00:00:00:00`, SSID `Lab-MP7b`, canal 6, WPA2-Enterprise, CCMP, PMF inicialmente opcional (`ieee80211w=1`).
- **Resultado:** Estación virtual autenticada correctamente mediante PEAP contra FreeRADIUS (`UDP 1812`).
- **Evidencia:** `ap_interfaz.png`, `peap_legitimo.png` (Fig. 2 del informe).

### 1.2 Evaluación de Evil Twin y validación TLS (13/12/2026, 16:36–16:44)
- **PEAP sin validación de CA:** Al asociarse a un AP Enterprise no autorizado con el mismo SSID `Lab-MP7b`, el cliente expuso material del intercambio MSCHAPv2 (`16:36:46`). Esto demuestra exposición de reto/respuesta —no transmisión de contraseña en texto claro ni acceso autorizado a la red legítima.
  - *Evidencia:* `registro_mschapv2.png` (con valores sensibles ocultos, Fig. 3 del informe).
  - *Evaluación offline (bitácora, 16:40–16:41):* Primera prueba sin recuperación; segunda prueba con diccionario controlado reportó recuperación en `< 1 s` de cómputo (`~2 s` totales). En la fase virtual este resultado quedó consignado en bitácora sin captura final adjunta (posteriormente verificado en vivo en la fase física).
- **PEAP con validación de CA y nombre del servidor (`16:43–16:44`):**
  - *CA desconocida (`cliente-peap-ca-incorrecta.conf`):* Asociación inicial 802.11 seguida de fallo TLS por CA no confiable; la fase interna MSCHAPv2 no se ejecutó.
  - *Dominio incorrecto (`cliente-peap-dominio-incorrecto.conf`):* Certificado del servidor legítimo rechazado por discrepancia de SAN/dominio esperado.
  - *Evidencia:* `ca_rechazada.png`, `rechazo_dominio.png` (Fig. 4 del informe).

### 1.3 Detección de AP no autorizado con Kismet y Tshark (11/12/2026)
- **Línea base:** Inventario inicial en Kismet con el AP legítimo (`02:00:00:00:00:00`).
- **Detección:** Aparición de un segundo anunciante de `Lab-MP7b` con BSSID no inventariado (`02:00:00:00:01:00`) y configuración WPA2-PSK diferente del Enterprise legítimo.
- **Análisis de balizas (`04_ssid_duplicado.pcapng`):** 96 balizas registradas de ambos APs; intervalo anunciado de `100 TU` (`102.4 ms`).
- **Comportamiento del cliente Enterprise:** Descarte del AP PSK por incompatibilidad de autenticación.
- **Alertas observadas:** `BCASTDISCON` (asociable al cierre de un AP) y `ROOTUSER` (ejecución del sensor como administrador, no amenaza inalámbrica).
- **Limitación documentada:** El RSSI simulado en `mac80211_hwsim` no representa propagación física real y no se implementó WLC.
- **Evidencia:** `kismet_base.png`, `kismet_ssid.png`, `kismet_aps.png`, `rechazo_psk.png`, `kismet_alertas.png` (Figs. 5, 6 y 7 del informe) y `04_ssid_duplicado.pcapng`.

### 1.4 Remediación: EAP-TLS y PMF obligatorio (11/12 y 13/12/2026, 16:47–16:52)
- **Autenticación mutua EAP-TLS:** Cliente `cliente-tls.conf` autenticó mediante método EAP tipo 13 (`TLS`), estado `COMPLETED` y protección `MFP` activa en la estación y en el AP (`eaptls_pmf.png`, `ap_estacion.png`, Fig. 8).
- **Capacidades RSN en balizas:**
  - PMF opcional (`ieee80211w=1`): `MFPC=1`, `MFPR=0` (`RSN 0x0080`, `rsn_opcional.png`).
  - PMF obligatorio (`ieee80211w=2`): `MFPC=1`, `MFPR=1` (`RSN 0x00c0`, `rsn_obligatorio.png`, Fig. 9).
- **Pruebas negativas:**
  - Perfil sin PMF frente a AP con PMF obligatorio: incompatibilidad previa a la asociación (`rechazo_pmf.png`).
  - Perfil EAP-TLS sin clave privada: fallo local al inicializar el método EAP (`rechazo_clave.png`, Fig. 10).
- **Desautenticación y continuidad (`16:47–16:52`):** Registro de autenticación legítima y tramas de gestión capturadas (`eaptls_ap.png`, `deauth_captura.png`, Fig. 11). La bitácora reportó permanencia de la conexión; se documentó explícitamente que PMF protege tramas robustas tras el establecimiento de claves, pero no elimina todas las amenazas de disponibilidad (interferencia RF o eventos previos a claves).

---

## 2. Fase 2: Validación Física Complementaria (`wlan0` + Teléfono Móvil Real)

**Fecha y ventana de ejecución:** 15 de diciembre de 2026, 14:15–14:46.  
**Hardware utilizado:** Tarjeta Wi-Fi interna del portátil (`wlan0`, MAC `4c:d5:77:64:cd:ad`) y un teléfono móvil real del grupo (MAC `ee:94:1d:64:47:ed`).  
**Restricción técnica comprobada:** `iw list` confirmó modo `AP` soportado pero sin combinaciones multi-AP simultáneas; en consecuencia, los tres casos se ejecutaron de manera **secuencial** (deteniendo cada instancia con `Ctrl + C` antes de iniciar la siguiente).

### 2.1 Preparación
- Descarga de `mac80211_hwsim`, desconexión controlada de `wlan0` respecto a `NetworkManager` (`nmcli device set wlan0 managed no`) y desbloqueo con `rfkill unblock wifi`.
- Incorporación de `dnsmasq 2.91` (`--port=0`, rango `10.77.0.10--10.77.0.50`, lease `12h`, puerta de enlace `10.77.0.1/24` en `wlan0`) para otorgar direccionamiento IP al teléfono real.
- Instalación en el teléfono móvil de la CA raíz (`CA-MP7b-Local.crt`) y del paquete de certificado de usuario PKCS#12 (`estudiante-mp7b.p12`).
- Registro temporal en FreeRADIUS de la cuenta controlada `usuario-peap` para las pruebas desde el dispositivo móvil.

### 2.2 Resultados de los 3 casos físicos

| Caso | Configuración activa en `wlan0` | Configuración en teléfono (`ee:94:1d:64:47:ed`) | Resultado observado | Evidencia (`15/12/2026`) |
| :--- | :--- | :--- | :--- | :--- |
| **Caso 1 — Evil Twin físico** | AP de evaluación en canal 6 (`Lab-MP7b`) sin FreeRADIUS | PEAP aceptando certificado no confiable (`usuario-peap`) | Exposición de intercambio MSCHAPv2 a las `14:15:12` y recuperación offline con diccionario de laboratorio (`Status: Cracked`). | `Screenshot_2026-12-15_14_39_16.png` y log sanitizado |
| **Caso 2 — AP legítimo (PEAP + CA)** | `hostapd-legitimo-real.conf` + `dnsmasq` + `freeradius -X` | Olvido previo de red; PEAP + MSCHAPV2 + `CA-MP7b-Local.crt` + dominio `radius.lab` | `Sent Access-Accept` en FreeRADIUS, asociación estable en `hostapd` y concesión DHCP en `10.77.0.10--50`. | `Screenshot_2026-12-15_14_40_57.png` y `Screenshot_2026-12-15_14_41_53.png` |
| **Caso 3 — AP seguro (EAP-TLS + PMF)** | `hostapd-seguro-real.conf` (`ieee80211w=2`) + `dnsmasq` + `freeradius -X` | Olvido previo de red; EAP-TLS + `CA-MP7b-Local.crt` + `estudiante-mp7b.p12` + dominio `radius.lab` | Autenticación mutua sin contraseña (`EAP type: 13 (TLS)`), `Sent Access-Accept` y concesión DHCP operativa. | `Screenshot_2026-12-15_14_45_46.png` |

### 2.3 Cierre y restauración
Al concluir las pruebas físicas se detuvieron `hostapd` y `dnsmasq`, se eliminó la dirección `10.77.0.1/24` de `wlan0` (`ip addr flush dev wlan0`) y se devolvió la interfaz a `NetworkManager` (`nmcli device set wlan0 managed yes`), recuperando la conectividad normal del portátil.

---

## 3. Matriz Comparativa Final (Cuadro 9.2 Consolidado)

| Escenario | ¿Se asocia? | ¿Exposición de credenciales? | Sustento experimental |
| :--- | :--- | :--- | :--- |
| **PEAP sin CA** | Sí | Sí (reto/respuesta MSCHAPv2 expuesto y recuperable offline) | Fase virtual (`registro_mschapv2.png`) + Fase física (`Screenshot_2026-12-15_14_39_16.png`). |
| **PEAP con CA y dominio explícitos** | Sí inicialmente ante AP falso | No se completa la fase interna ante Evil Twin | Rechazo TLS virtual (`ca_rechazada.png`, `rechazo_dominio.png`); conexión legítima física (`14_40_57`, `14_41_53`). |
| **EAP-TLS + PMF obligatorio** | No observada ante AP falso | No existe intercambio MSCHAPv2 | Fase virtual (`eaptls_pmf.png`, `rsn_obligatorio.png`) + Fase física con `.p12` (`14_45_46`). |
