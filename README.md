# Tiendas Digitales

Plataforma para que comercios locales creen su propia tienda online, estilo Tienda Nube, **sin pagos online**. Los clientes arman el pedido en la web y lo envían directo por **WhatsApp**.

- Login y datos: **Supabase** (correo + contraseña o enlace mágico).
- Fotos y archivos: **Google Drive del vendedor**.
- Pedidos: **WhatsApp**, con el carrito ya escrito.
- Hosting: **GitHub Pages** (sitio estático).

## Qué incluye

- Directorio público de tiendas con búsqueda, categorías y orden.
- Página de tienda con portada, catálogo, buscador y carrito.
- Carrito que arma un mensaje de WhatsApp con productos, cantidades, total y nota.
- Panel del vendedor: crear/editar tienda, cargar/editar/ocultar/eliminar productos.
- Subida de fotos y archivos a Google Drive (se guardan como enlaces públicos de lectura).
- Modo demo: se puede probar todo sin configurar nada.
- Diseño responsive para celular.

## Arrancar en tu computadora

Requisitos: Node.js 20 o superior.

    npm install
    copy .env.example .env
    npm run dev

En Mac/Linux el segundo comando es <code>cp .env.example .env</code>.

Abrí <http://localhost:5173>. Sin credenciales, la app arranca en **modo demo**.

## Configurar Supabase y Google Drive

Seguí la guía paso a paso: **[CONFIGURACION.md](CONFIGURACION.md)**.

Resumen:

1. Crear proyecto en Supabase y ejecutar <code>supabase/schema.sql</code>.
2. Completar <code>VITE_SUPABASE_URL</code> y <code>VITE_SUPABASE_ANON_KEY</code> en <code>.env</code>.
3. Crear un OAuth Client ID en Google Cloud, habilitar Google Drive API y completar
   <code>VITE_GOOGLE_CLIENT_ID</code> en <code>.env</code>.
4. Agregar los dominios en Supabase Auth y en Google Cloud.

## Compilar y publicar

    npm run build

El sitio compilado queda en <code>docs/</code>. El <code>index.html</code> de la raíz redirige a <code>docs/</code>, así que GitHub Pages puede publicar desde la raíz del repositorio sin cambiar nada. También podés elegir la carpeta <code>/docs</code> como fuente, o usar GitHub Actions (incluido en <code>.github/workflows/deploy.yml</code>).

Para GitHub Actions, cargá estos secretos en el repositorio (Settings > Secrets and variables > Actions):

- <code>VITE_SUPABASE_URL</code>
- <code>VITE_SUPABASE_ANON_KEY</code>
- <code>VITE_GOOGLE_CLIENT_ID</code>

## Estructura

    src/
      App.jsx                 rutas por hash (#/, #/tienda/slug, #/panel)
      pages/
        Home.jsx              directorio y landing
        StorePage.jsx         tienda pública + carrito + WhatsApp
        Dashboard.jsx         login, panel, tienda y productos
      components/
        Layout.jsx            header, footer, aviso demo
        UI.jsx                modal, selector de imagen, toast, loader
      lib/
        supabase.js           cliente de Supabase
        api.js                acceso a datos + modo demo
        auth.jsx              sesión de Supabase / sesión demo
        drive.js              conexión y subida a Google Drive
        utils.js              formato, WhatsApp, enlaces de Drive
      data/demo.js            tiendas y productos de ejemplo
    supabase/schema.sql       tablas, permisos y RLS
    docs/                     build listo para publicar
    legacy/                   directorio anterior, como respaldo

## Seguridad

- La <code>anon key</code> de Supabase es pública por diseño. La protección real está en las políticas RLS de <code>supabase/schema.sql</code>.
- **Nunca** pongas la <code>service_role key</code> en el frontend ni en <code>.env</code> con prefijo <code>VITE_</code>.
- Los archivos de Drive se marcan como “cualquiera con el enlace puede leer” para poder mostrarlos en la tienda. No subas información privada.
- El token de Google Drive dura aproximadamente una hora y se guarda solo en la sesión del navegador; no se guarda en Supabase.
