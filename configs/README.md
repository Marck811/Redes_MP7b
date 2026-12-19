# Configuraciones Defensivas (`configs/`)

Este directorio contiene las plantillas de configuración defensiva utilizadas en FreeRADIUS, Hostapd y `wpa_supplicant` durante la práctica MP7b.

## Política de sanitización
- Todos los secretos compartidos NAS–RADIUS fueron sustituidos por `<REEMPLAZAR_SECRETO_RADIUS>`.
- Las contraseñas de prueba fueron sustituidas por `<REEMPLAZAR_CONTRASENA_PRUEBA>`.
- Las claves privadas (`.key`), almacenes PKCS#12 (`.p12`) y certificados locales no se almacenan en el repositorio (excluidos en `.gitignore`).
- **No se incluyen** configuraciones de `hostapd-wpe` ni perfiles diseñados para captura de credenciales.

## Inventario de archivos

### FreeRADIUS (`configs/freeradius/`)
- `clients.conf.example`: Definición del puente Docker (`172.28.50.0/24`) y el AP como clientes NAS autorizados.
- `eap.example`: Configuración de los métodos `peap` y `tls` usando la PKI institucional `CA-MP7b-Local` y el certificado del servidor con SAN `radius.lab`.
- `authorize.example`: Plantilla de cuentas de laboratorio (`estudiante-peap`, `usuario-peap`) sin contraseñas reales.

### Hostapd (`configs/hostapd/`)
- `hostapd-legitimo.conf`: Perfil virtual en `wlan1` con WPA2-Enterprise (CCMP) y PMF opcional (`ieee80211w=1`, RSN `0x0080`).
- `hostapd-seguro.conf`: Perfil virtual endurecido en `wlan1` con PMF obligatorio (`ieee80211w=2`, RSN `0x00c0`).
- `hostapd-legitimo-real.conf`: Adaptación a la interfaz física `wlan0` (sin `bssid=` fijo) para validación con teléfono móvil.
- `hostapd-seguro-real.conf`: Adaptación endurecida a `wlan0` con PMF obligatorio (`ieee80211w=2`) para autenticación EAP-TLS desde el teléfono móvil.

### Clientes `wpa_supplicant` (`configs/clientes/`)
- `cliente-peap-ca.conf`: Perfil PEAP-MSCHAPv2 con validación estricta de CA (`ca.pem`) y sufijo de dominio (`radius.lab`).
- `cliente-peap-ca-incorrecta.conf`: Perfil de prueba negativa para verificar el rechazo TLS ante una CA no confiable.
- `cliente-peap-dominio-incorrecto.conf`: Perfil de prueba negativa para verificar el rechazo TLS por discrepancia de SAN/dominio.
- `cliente-tls.conf`: Perfil objetivo con autenticación mutua **EAP-TLS** (certificado individual + CA) y **PMF obligatorio** (`ieee80211w=2`).
