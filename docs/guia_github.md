# Guía para Crear el Repositorio Privado en GitHub y Subir los Archivos

Sigue estos pasos en tu equipo Kali Linux (o en el equipo donde tengas las capturas originales) para publicar `MP7b-Seguridad-WiFi-Grupo2` de forma privada y segura, sin exponer credenciales ni claves privadas.

---

## Paso 1: Descomprimir el paquete y copiar tus capturas sanitizadas

1. Descomprime `MP7b-Seguridad-WiFi-Grupo2.zip`:
   ```bash
   unzip MP7b-Seguridad-WiFi-Grupo2.zip
   cd MP7b-Seguridad-WiFi-Grupo2
   ```

2. Copia tus **capturas gráficas reales** desde tu carpeta de Overleaf / Kali hacia `evidencias/`:
   - **Fase virtual** (verifica que `registro_mschapv2.png` tenga los valores sensibles ocultos):
     ```bash
     cp ~/ruta/a/tus/figures/{ap_interfaz,peap_legitimo,registro_mschapv2,ca_rechazada,rechazo_dominio,kismet_base,kismet_ssid,kismet_aps,rechazo_psk,kismet_alertas,eaptls_pmf,ap_estacion,rsn_opcional,rsn_obligatorio,rechazo_pmf,rechazo_clave,eaptls_ap,deauth_captura}.png evidencias/virtual/
     ```
   - **Fase física (15/12/2026)** — *revisa que ninguna captura muestre hashes NetNTLM completos ni contraseñas que no deban quedar visibles; censura los valores sensibles antes de copiar*:
     ```bash
     cp ~/ruta/a/tus/figures/Screenshot_2026-12-15_14_{39_16,40_57,41_53,45_46}.png evidencias/fisica/
     ```

3. *(Opcional)* Si deseas incluir el archivo `04_ssid_duplicado.pcapng` sanitizado (solo balizas de laboratorio, sin datos sensibles), puedes forzarlo puntualmente con `git add -f evidencias/virtual/04_ssid_duplicado.pcapng` — por defecto `.gitignore` excluye `*.pcapng` por seguridad.

---

## Paso 2: Crear el repositorio privado en GitHub

1. Inicia sesión en [https://github.com](https://github.com).
2. Haz clic en **New repository** (botón `+` -> *New repository*).
3. Completa los campos:
   - **Repository name:** `MP7b-Seguridad-WiFi-Grupo2`
   - **Description:** `Práctica MP7b — Evil Twin, KARMA y Construcción de la Defensa en WPA2-Enterprise (Redes Inalámbricas, Universidad de Cuenca).`
   - **Visibility:** selecciona **Private**.
   - **NO** marques *Add a README*, *Add .gitignore* ni *Choose a license* (ya están incluidos en el paquete).
4. Haz clic en **Create repository**.

---

## Paso 3: Inicializar Git y auditar que no existan secretos antes de subir

```bash
git init -b main
git config user.name "Marcos Japa"
git config user.email "<tu-correo-institucional>"

# Agrega todos los archivos respetando .gitignore
git add .

# AUDITORIA OBLIGATORIA: revisa la lista completa antes de hacer commit
git status
```

Verifica en la salida de `git status` que **NO** aparezca ningún archivo `.key`, `.p12`, `.pem`, `.hash`, `hostapd-wpe.log`, `eviltwin*.conf`, `clients.conf` real ni `authorize` real.

---

## Paso 4: Primer commit y subida a GitHub

Reemplaza `<TU_USUARIO_GITHUB>` por tu nombre de usuario real de GitHub:

```bash
git commit -m "Entrega MP7b: configuraciones defensivas, scripts, documentacion y evidencias sanitizadas"
git remote add origin https://github.com/<TU_USUARIO_GITHUB>/MP7b-Seguridad-WiFi-Grupo2.git
git push -u origin main
```

> **Nota sobre autenticación HTTPS en GitHub:** GitHub no acepta la contraseña de tu cuenta en `git push`. Usa un **Personal Access Token (PAT)** con permiso `repo` (en *Settings -> Developer settings -> Personal access tokens*) o configura una clave **SSH** (`git@github.com:<TU_USUARIO_GITHUB>/MP7b-Seguridad-WiFi-Grupo2.git`).

---

## Paso 5: Dar acceso al docente y actualizar la última página del informe

1. Como el repositorio es **privado**, entra en tu repositorio en GitHub -> **Settings** -> **Collaborators** -> **Add people** e invita al usuario de GitHub del docente (**Dr. Fabián Astudillo-Salinas**) y a los integrantes del grupo (**Eddison Espadero**, **Alfredo Tuza**).
2. En la última página de tu informe LaTeX (`docs/informe/informe.tex` y en Overleaf), reemplaza `<TU_USUARIO_GITHUB>` en el enlace del repositorio:
   ```latex
   \url{https://github.com/<TU_USUARIO_GITHUB>/MP7b-Seguridad-WiFi-Grupo2}
   ```
3. Si actualizaste las capturas locales dentro de `evidencias/`, vuelve a empaquetar el ZIP para adjuntarlo al informe sin la carpeta `.git`:
   ```bash
   cd ..
   zip -r MP7b-Seguridad-WiFi-Grupo2.zip MP7b-Seguridad-WiFi-Grupo2 -x "*/.git/*"
   ```
