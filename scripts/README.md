# Scripts de Verificación, Análisis y Operación Defensiva (`scripts/`)

Estos scripts consolidan en formato reproducible los comandos de verificación, análisis con `tshark`, empaquetado de certificados y operación defensiva sobre `wlan0` ejecutados durante la práctica MP7b. Ningún script ejecuta captura de credenciales ni ataques de desautenticación.

| Script | Propósito |
| :--- | :--- |
| `verificar_entorno.sh` | Comprueba interfaces `iw dev`, modos soportados (`iw list`), estado del contenedor `mp7b-radius`, conectividad hacia `172.28.50.10` y estado de `NetworkManager`. |
| `analizar_captura_rsn_beacons.sh` | Analiza capturas `.pcapng` con `tshark` para detectar BSSIDs no inventariados frente al AP legítimo (`02:00:00:00:00:00`), verificar intervalos de beacon (`100 TU = 102.4 ms`), inspeccionar bits RSN PMF (`MFPC`/`MFPR`: `0x0080` vs. `0x00c0`) y contar tramas de desautenticación/gestión. |
| `exportar_certs_movil.sh` | Genera `CA-MP7b-Local.crt` y el archivo PKCS#12 (`estudiante-mp7b.p12`) con `openssl pkcs12 -legacy -export` para instalarlos en el teléfono móvil físico. |
| `levantar_ap_fisico_defensivo.sh` | Libera `wlan0` de `NetworkManager`, configura `10.77.0.1/24` + `dnsmasq` (`10.77.0.10--50`) y arranca `hostapd` en modo `legitimo` o `seguro`. |
| `restaurar_interfaz_wlan0.sh` | Detiene `dnsmasq`, limpia la IP temporal de `wlan0`, devuelve el control a `NetworkManager` y reescanea redes Wi-Fi. |
