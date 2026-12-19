# Índice de Evidencias — Fase Física (`wlan0` + Teléfono Móvil Real)

Coloque en esta carpeta las 4 capturas originales tomadas el **15 de diciembre de 2026** (verificando previamente que cualquier hash NetNTLM o contraseña de prueba quede censurado) junto al registro sanitizado ya incluido:

| Archivo | Fecha / Hora | Figura en informe | Contenido verificado |
| :--- | :--- | :--- | :--- |
| `Screenshot_2026-12-15_14_39_16.png` | 15/12/2026 14:39 | Fig. 12 | Caso 1: evaluación de Evil Twin en `wlan0` con teléfono móvil (`ee:94:1d:64:47:ed`) y recuperación offline con `hashcat`. |
| `Screenshot_2026-12-15_14_40_57.png` | 15/12/2026 14:40 | Fig. 13 | Caso 2: conexión del teléfono al AP legítimo (`hostapd-legitimo-real.conf`) con PEAP + CA instalada y asignación DHCP en `dnsmasq`. |
| `Screenshot_2026-12-15_14_41_53.png` | 15/12/2026 14:41 | Fig. 14 | Servidor AAA: depuración de `freeradius -X` procesando las solicitudes desde `wlan0`. |
| `Screenshot_2026-12-15_14_45_46.png` | 15/12/2026 14:45 | Fig. 15 | Caso 3: AP endurecido (`hostapd-seguro-real.conf`, PMF obligatorio) autenticando el teléfono por EAP-TLS (`.p12`) sin contraseña. |
| `registro_terminal_fisica_sanitizado.log` | 15/12/2026 | Incluido en el repo | Salida de terminal verificada de `iw dev`, `iw list`, evento MSCHAPv2 redactado, arranque de `dnsmasq`/`hostapd` y limpieza de `wlan0`. |
