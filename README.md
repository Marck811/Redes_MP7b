# MP7b — Evil Twin, KARMA y Construcción de la Defensa en WPA2-Enterprise

Repositorio técnico y documentación experimental de la práctica **MP7b: «Evil Twin, KARMA y Construcción de la Defensa»** de la asignatura **Redes Inalámbricas (INGE-00100)**, Universidad de Cuenca.

| Campo | Detalle |
| :--- | :--- |
| **Institución** | Universidad de Cuenca — Cuenca, Ecuador |
| **Asignatura** | Redes Inalámbricas (INGE-00100) |
| **Práctica** | MP7b: Evil Twin, KARMA y Construcción de la Defensa (Manual, cap. 9) |
| **Docente** | Dr. Fabián Astudillo-Salinas |
| **Integrantes (Grupo 2)** | Marcos Japa, Eddison Espadero, Alfredo Tuza |
| **Fecha de ejecución** | 11, 13 y 15 de diciembre de 2026 |

> **Aviso académico y de seguridad:** Todas las pruebas se ejecutaron en un entorno controlado con autorización docente. La fase principal se realizó en memoria mediante radios virtuales (`mac80211_hwsim`) —adaptación autorizada por el docente ante la falta de equipamiento físico dedicado— y la validación complementaria se restringió exclusivamente al SSID de laboratorio `Lab-MP7b` sobre una interfaz física propia (`wlan0`) con un teléfono móvil del grupo. Este repositorio **no publica** configuraciones operativas de captura de credenciales, claves privadas, contraseñas reales, secretos RADIUS ni material MSCHAPv2 reutilizable.

---

## 1. Objetivos

- Analizar la exposición de material de autenticación en **WPA2-Enterprise (PEAP-MSCHAPv2)** cuando los clientes omiten la validación del certificado del servidor RADIUS y su dominio esperado.
- Evaluar mecanismos de detección de puntos de acceso no autorizados (SSID duplicado, BSSID no inventariado y capacidades RSN) mediante **Kismet** y análisis con **Tshark**.
- Implementar y verificar la defensa basada en **PKI propia**, validación estricta de CA/SAN, autenticación mutua **EAP-TLS** (RFC 5216) y protección obligatoria de tramas de gestión **PMF / IEEE 802.11w**.
- Validar la reproducibilidad de la defensa pasando de un cliente virtual a un **dispositivo móvil físico** sobre la interfaz inalámbrica real (`wlan0`).
- Proponer un plan de seguridad institucional alineado con **ABET-SO2**, estándares IEEE/RFC/NIST/ISO y valoración **CVSS v3.1**.

---

## 2. Topología del Laboratorio

El trabajo se desarrolló en dos fases complementarias sobre la misma infraestructura AAA (`FreeRADIUS` + PKI local `CA-MP7b-Local`):

```text
                      ┌─────────────────────────────────────────┐
                      │   Contenedor Docker: mp7b-radius        │
                      │   FreeRADIUS 3.2.3 (Ubuntu 24.04.5)     │
                      │   IP: 172.28.50.10 | UDP 1812           │
                      │   PKI: CA-MP7b-Local (SAN: radius.lab)  │
                      └───────────────────┬─────────────────────┘
                                          │ Docker bridge (172.28.50.0/24)
                                          │ GW: 172.28.50.1 (RTT medio: 0.069 ms)
             ┌────────────────────────────┴────────────────────────────┐
             │                                                         │
             ▼                                                         ▼
┌─────────────────────────────────────────┐     ┌─────────────────────────────────────────┐
│ FASE 1: Entorno Virtual (Autorizado)    │     │ FASE 2: Validación Física (Secuencial)  │
│ Modulo: mac80211_hwsim (2 -> 3 radios)  │     │ Interfaz real: wlan0 (4c:d5:77:64:cd:ad)│
│                                         │     │ DHCP: dnsmasq 2.91 (10.77.0.10-50)      │
│ - wlan1: AP legitimo (02:00:00:00:00:00)│     │ - Modo AP unico (1 perfil a la vez)     │
│ - wlan2: AP de prueba(02:00:00:00:01:00)│     │   1) Evil Twin academico                │
│ - wlan3: Cliente wpa_supplicant         │     │   2) AP legitimo (PEAP + CA)            │
│ - monlab0 / hwsim0: Kismet y Tshark     │     │   3) AP seguro (EAP-TLS + PMF)          │
│                                         │     │ - Cliente real: telefono movil          │
│                                         │     │   (MAC: ee:94:1d:64:47:ed)              │
└─────────────────────────────────────────┘     └─────────────────────────────────────────┘
```

### Restricción de hardware documentada en la Fase 2
La inspección del controlador de `wlan0` mediante `iw list` confirmó soporte para modo `AP`, pero sin combinaciones de múltiples interfaces AP simultáneas. Por ello, las pruebas de coexistencia multi-AP y detección con Kismet se ejecutaron en la fase virtual (`mac80211_hwsim`), mientras que en la fase física se validaron los tres perfiles de forma secuencial sobre `wlan0` con un teléfono móvil real.

---

## 3. Herramientas y Versiones Utilizadas

| Componente | Herramienta / Versión | Rol en la práctica |
| :--- | :--- | :--- |
| Sistema anfitrión | Kali Linux (USB persistente) | Estación de laboratorio, AP y cliente |
| Servidor AAA | FreeRADIUS 3.2.3 en Docker (`Ubuntu 24.04.5`) | Autenticación IEEE 802.1X (PEAP / EAP-TLS) en `172.28.50.10:1812` |
| PKI interna | OpenSSL (`CA-MP7b-Local` RSA-4096) | Emisión de certificados RSA-2048 (`radius.lab`, cliente y exportación `.p12`) |
| Radio virtual | `mac80211_hwsim` | Simulación de radios Wi-Fi (autorizada por el docente) |
| Punto de acceso | `hostapd` 2.11 | AP legítimo (PMF opcional) y AP endurecido (PMF obligatorio) |
| Suplicante virtual | `wpa_supplicant` 2.11 | Perfiles de prueba PEAP (CA/dominio) y EAP-TLS |
| Servicio DHCP físico | `dnsmasq` 2.91 | Asignación IP `10.77.0.10--10.77.0.50` para el cliente móvil en `wlan0` |
| Monitoreo y captura | Kismet 2023.07.R2 / Tshark 4.4.7 | Detección de SSID duplicado, análisis RSN (`0x0080`/`0x00c0`) y tramas |

---

## 4. Metodología

Se siguieron las etapas de **PTES** adaptadas al laboratorio:
1. **Alcance y línea base:** Despliegue de FreeRADIUS en Docker, generación de la PKI propia y verificación de conectividad (0 % pérdida, RTT medio `0.069 ms`) y autenticación PEAP legítima en el SSID `Lab-MP7b` (canal 6, WPA2-Enterprise, CCMP).
2. **Evaluación de Evil Twin (nivel académico):** Contraste entre un cliente PEAP sin validación de certificado (exposición de reto/respuesta MSCHAPv2) y perfiles con validación estricta de CA y nombre del servidor (`radius.lab`).
3. **Detección inalámbrica:** Registro de línea base en Kismet, identificación de BSSID no inventariado (`02:00:00:00:01:00`) con SSID duplicado y contraste de capacidades RSN en captura de 96 balizas (`04_ssid_duplicado.pcapng`, intervalo `100 TU = 102.4 ms`).
4. **Remediación y hardening:** Migración a autenticación mutua **EAP-TLS** (método EAP 13), activación de **PMF obligatorio** (`ieee80211w=2`, RSN `0x00c0` con `MFPC=1` y `MFPR=1`) y ejecución de pruebas negativas (cliente sin PMF y cliente sin clave privada).
5. **Validación física complementaria:** Replicación secuencial de los tres casos principales sobre la interfaz física `wlan0` con un teléfono móvil real provisto de `CA-MP7b-Local.crt` y `estudiante-mp7b.p12`.
6. **Plan de seguridad ABET-SO2:** Valoración CVSS v3.1 (7.3 para validación PEAP incorrecta; 6.5 para asociación sin PMF) y arquitectura híbrida segmentada por VLAN.

---

## 5. Resumen de Resultados

| Escenario | Entorno Virtual (`mac80211_hwsim`) | Validación Física (`wlan0` + móvil) | Conclusión técnica |
| :--- | :--- | :--- | :--- |
| **PEAP sin validación de CA** | Asociación y exposición de intercambio MSCHAPv2 (`13/12 16:36`); recuperación offline consignada en bitácora. | Teléfono (`ee:94:1d:64:47:ed`) aceptó certificado no confiable y expuso intercambio MSCHAPv2 (`15/12 14:15`); recuperación offline verificada en laboratorio. | El cifrado WPA2 no protege si el cliente confía en un servidor no autenticado. |
| **PEAP con CA y dominio (`radius.lab`)** | Rechazo TLS antes de la fase interna ante CA desconocida o dominio incorrecto (`13/12 16:43--16:44`). | Con `CA-MP7b-Local.crt` instalada, autenticación exitosa contra FreeRADIUS (`Access-Accept`) y concesión DHCP en `10.77.0.10--50`. | Validar CA + SAN detiene la exposición de credenciales ante suplantación. |
| **EAP-TLS + PMF obligatorio (`ieee80211w=2`)** | EAP tipo 13 `COMPLETED`, `MFP` activo, RSN `0x00c0` (`MFPC=1, MFPR=1`); pruebas negativas confirmadas. | Con `CA-MP7b-Local.crt` y `estudiante-mp7b.p12`, autenticación mutua sin contraseña y dirección IP válida vía `dnsmasq`. | Elimina credenciales MSCHAPv2 reutilizables y protege tramas robustas de gestión. |
| **Detección (Kismet / Tshark)** | Dos anunciantes de `Lab-MP7b`, BSSID no inventariado y discrepancia Enterprise vs. PSK en 96 balizas. | No ejecutada en simultáneo por restricción de 1 AP activo en `wlan0`. | Se requiere inventario autorizado + WIDS físico distribuido en producción. |

---

## 6. Estructura del Repositorio

```text
MP7b-Seguridad-WiFi-Grupo2/
├── README.md                                  # Documentacion general del proyecto
├── .gitignore                                 # Exclusion de claves, secretos, logs y capturas crudas
├── configs/
│   ├── README.md                              # Guia de uso y sanitizacion de plantillas
│   ├── freeradius/
│   │   ├── clients.conf.example               # Plantilla defensiva de clientes NAS/RADIUS
│   │   ├── eap.example                        # Configuracion TLS/PEAP/EAP-TLS con PKI propia
│   │   └── authorize.example                  # Plantilla de usuarios de prueba (sin claves reales)
│   ├── hostapd/
│   │   ├── hostapd-legitimo.conf              # AP virtual WPA2-Enterprise (PMF opcional, wlan1)
│   │   ├── hostapd-seguro.conf                # AP virtual endurecido (PMF obligatorio, wlan1)
│   │   ├── hostapd-legitimo-real.conf         # AP fisico WPA2-Enterprise (PMF opcional, wlan0)
│   │   └── hostapd-seguro-real.conf           # AP fisico endurecido (PMF obligatorio, wlan0)
│   └── clientes/
│       ├── cliente-peap-ca.conf               # Cliente PEAP con validacion estricta de CA y SAN
│       ├── cliente-peap-ca-incorrecta.conf    # Perfil de prueba negativa (CA no confiable)
│       ├── cliente-peap-dominio-incorrecto.conf # Perfil de prueba negativa (dominio distinto)
│       └── cliente-tls.conf                   # Cliente endurecido EAP-TLS + PMF obligatorio
├── scripts/
│   ├── README.md                              # Explicacion de scripts defensivos y de analisis
│   ├── verificar_entorno.sh                   # Diagnostico de radios, Docker y conectividad RADIUS
│   ├── analizar_captura_rsn_beacons.sh        # Analisis con tshark de BSSID, beacons y bits RSN/PMF
│   ├── exportar_certs_movil.sh                # Empaquetado PKCS#12 (.p12) para cliente movil
│   ├── levantar_ap_fisico_defensivo.sh        # Arranque seguro de wlan0 + dnsmasq + hostapd
│   └── restaurar_interfaz_wlan0.sh            # Cierre de laboratorio y restauracion de NetworkManager
├── docs/
│   ├── pruebas_y_resultados.md                # Detalle tecnico de pruebas virtuales vs. fisicas
│   ├── guia_github.md                         # Instrucciones para crear y subir el repo privado
│   └── informe/
│       └── informe.tex                        # Codigo fuente LaTeX actualizado del informe MP7b
└── evidencias/
    ├── README.md                              # Politica de sanitizacion e inventario general
    ├── virtual/
    │   └── INDICE_VIRTUAL.md                  # Catalogo de las 18 capturas virtuales y .pcapng
    └── fisica/
        ├── INDICE_FISICA.md                   # Catalogo de las 4 capturas del 15/12/2026
        └── registro_terminal_fisica_sanitizado.log # Extracto de terminal fisica con hashes redactados
```

---

## 7. Referencia Rápida de Reproducción Defensiva

1. Copiar las plantillas `configs/freeradius/*.example` dentro del contenedor `mp7b-radius` sustituyendo `<REEMPLAZAR_SECRETO_RADIUS>` y las contraseñas de laboratorio.
2. Verificar el entorno con `./scripts/verificar_entorno.sh`.
3. Para el entorno físico defensivo sobre `wlan0`, ejecutar `sudo ./scripts/levantar_ap_fisico_defensivo.sh legitimo` o `seguro`, y al finalizar restaurar la interfaz con `sudo ./scripts/restaurar_interfaz_wlan0.sh`.
4. Para inspeccionar capturas de balizas y capacidades PMF (`MFPC`/`MFPR`), ejecutar `./scripts/analizar_captura_rsn_beacons.sh <archivo.pcapng>`.

Consulte [docs/pruebas_y_resultados.md](docs/pruebas_y_resultados.md) para el detalle completo de pruebas y [docs/guia_github.md](docs/guia_github.md) para la publicación privada en GitHub.
