# Configuración paso a paso

Esta guía conecta la plataforma con Supabase (cuentas y datos) y Google Drive (fotos y archivos).

## 1. Crear el proyecto en Supabase

1. Entrá a <https://supabase.com/dashboard> y creá una cuenta.
2. **New project**: elegí nombre, contraseña de base de datos y región (por ejemplo, São Paulo).
3. Esperá a que termine de crearse.
4. En **Project Settings > API** copiá:
   - **Project URL** (termina en <code>.supabase.co</code>)
   - **anon public key**
5. En **SQL Editor > New query**, pegá todo el contenido de <code>supabase/schema.sql</code> y presioná **Run**. Debe terminar sin errores.

### Autenticación

1. Andá a **Authentication > Providers > Email** y dejá habilitado Email.
2. Para probar rápido podés desactivar **Confirm email** en **Authentication > Sign In / Providers**. En producción conviene dejarlo activado.
3. En **Authentication > URL Configuration**:
   - **Site URL**: <https://sanluismarket.github.io/Tiendas-Digitales/>
   - **Redirect URLs**: agregá
     - <http://localhost:5173/**>
     - <https://sanluismarket.github.io/Tiendas-Digitales/**>

La app usa rutas con almohadilla (por ejemplo <code>#/panel</code>). Los comodines <code>/**</code> cubren esos enlaces.

## 2. Completar las credenciales locales

En la carpeta del proyecto:

    Copy-Item .env.example .env

Editá <code>.env</code> con:

    VITE_SUPABASE_URL=https://tu-proyecto.supabase.co
    VITE_SUPABASE_ANON_KEY=eyJ...
    VITE_GOOGLE_CLIENT_ID=...

Reiniciá <code>npm run dev</code> después de cambiar el archivo.

## 3. Conectar Google Drive (fotos y archivos)

1. Entrá a <https://console.cloud.google.com/>.
2. Creá un proyecto nuevo, por ejemplo **Tiendas Digitales**.
3. En **APIs y servicios > Biblioteca**, buscá **Google Drive API** y presioná **Habilitar**.
4. En **APIs y servicios > Pantalla de consentimiento de OAuth**:
   - Tipo de usuario: **Externo**.
   - Nombre de la app: **Tiendas Digitales**.
   - Correo de asistencia: tu correo.
   - En **Permisos o alcances**, agregá: <code>https://www.googleapis.com/auth/drive.file</code>
   - En **Usuarios de prueba**, agregá tu correo de Google (y los de tus primeros vendedores).
5. En **APIs y servicios > Credenciales > Crear credenciales > ID de cliente de OAuth**:
   - Tipo: **Aplicación web**.
   - **Orígenes de JavaScript autorizados**:
     - <code>http://localhost:5173</code>
     - <code>https://sanluismarket.github.io</code>
   - No hace falta cargar URI de redireccionamiento.
   - Copiá el **Client ID** y pegalo en <code>.env</code> como <code>VITE_GOOGLE_CLIENT_ID</code>.

### Cómo funciona

- El vendedor entra a **Mi panel > Mi tienda y Drive** y presiona **Conectar Google Drive**.
- Google le muestra una ventana para autorizar solo archivos creados por esta app (<code>drive.file</code>).
- Al subir una foto o un PDF, el archivo se crea en su Drive y se marca como lectura pública para poder mostrarlo en la tienda.
- El permiso dura alrededor de una hora. Si vence, se vuelve a conectar.

### Modo de prueba de Google

Mientras la app esté en estado **Testing**, solo los usuarios de prueba pueden conectar Drive. Para abrirla a cualquier vendedor, publicá la app en **Pantalla de consentimiento de OAuth > Publicar app**. El alcance <code>drive.file</code> es limitado y normalmente no requiere verificación extensiva.

## 4. Publicar en GitHub Pages

### Opción A: desde la raíz del repositorio (la más simple)

1. Compilá:

       npm run build

2. Subí los cambios a GitHub, incluyendo la carpeta <code>docs/</code>.
3. En GitHub: **Settings > Pages > Build and deployment**:
   - Source: **Deploy from a branch**
   - Branch: <code>main</code> (o <code>master</code>), carpeta **/ (root)**
4. Listo. El <code>index.html</code> de la raíz redirige a <code>docs/</code>, donde está la app.

Cada vez que cambies el código, repetí <code>npm run build</code> antes de hacer commit.

### Opción B: GitHub Actions (automático)

1. En **Settings > Pages**, elegí Source: **GitHub Actions**.
2. En **Settings > Secrets and variables > Actions**, creá:
   - <code>VITE_SUPABASE_URL</code>
   - <code>VITE_SUPABASE_ANON_KEY</code>
   - <code>VITE_GOOGLE_CLIENT_ID</code>
3. Hacé push a <code>main</code> o <code>master</code>. El workflow <code>.github/workflows/deploy.yml</code> compila y publica automáticamente.

### Opción C: servir solo /docs

En **Settings > Pages**, elegí la rama y la carpeta **/docs**. También funciona.

## 5. Probar

1. Abrí la web publicada.
2. **Publicar mi tienda** > **Crear cuenta**.
3. Confirmá el correo si está activado.
4. Completá los datos de la tienda y guardá.
5. En **Mi tienda y Drive**, conectá Google Drive.
6. Cargá un producto con foto.
7. Abrí **Ver mi tienda**, agregá productos al carrito y probá **Enviar pedido por WhatsApp**.

## Problemas frecuentes

- **“Faltan las tablas en Supabase”**: no se ejecutó el SQL. Ejecutá <code>supabase/schema.sql</code> completo.
- **“Ese enlace ya está en uso”**: el slug está repetido. Elegí otro nombre de enlace.
- **No llega el correo de confirmación**: revisá spam o desactivá Confirm email para probar.
- **“Google todavía no cargó”**: esperá unos segundos y reintentá.
- **“No se pudo hacer público”**: usá una cuenta personal de Google, no una cuenta corporativa con restricciones.
- **La foto de Drive no se ve**: el archivo no es público; volvé a subirla desde el panel.
- **Error de CORS en Google**: agregá el dominio exacto en Google Cloud.
- **La web publicada muestra el directorio viejo**: Pages apunta a la rama o carpeta incorrecta. Publicá desde <code>/ (root)</code> o <code>/docs</code>.

## Notas

- La aplicación no procesa pagos: todo se coordina por WhatsApp.
- Las descripciones y precios viven en Supabase; las fotos y archivos, en Drive.
- Podés probar todo sin credenciales usando el **modo demo** (los datos quedan solo en tu navegador).
