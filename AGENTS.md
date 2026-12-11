# Reglas del Proyecto BrandMeister Venezuela

## Experiencia DMR
- **Fondo de Cabecera Oficial**: Todas las páginas y secciones que pertenezcan a la categoría **"Experiencia DMR"** (Noticias/Blog, Galería, Consulta RadioID, Generador CSV y cualquier nueva vista que se agregue a este menú) deben utilizar obligatoriamente la misma imagen de fondo oficial:
  - **Desktop**: `/assets/news-motorola-bg.webp`
  - **Móvil (≤768px)**: `/assets/news-motorola-bg-m.webp`
  - Tanto en la propiedad `heroImage` del componente `<Layout>` como en los estilos CSS de su sección de cabecera/hero.

## Nuevas rutas con vista (SEO e IA)
Cada vez que se cree una nueva ruta con vista (una página en `src/pages/`), en el mismo cambio:
- **`public/sitemap.xml`**: agregar una entrada `<url>` con `<loc>`, `<lastmod>` (fecha del cambio), `<changefreq>` y `<priority>`.
- **`public/llms.txt`**: agregar un enlace en la sección que corresponda (servicios, monitoreo o enlaces).
- **`public/llms-full.txt`**: agregar una sección con la URL y la funcionalidad de la página, en la numeración que corresponda.
- Validar el XML del sitemap (`xmllint --noout public/sitemap.xml`) antes de terminar.

No aplica a rutas de administración (`/admin`), plantillas (`/plantillas`) ni a las rutas dinámicas de Petra por TG que ya están en el sitemap.
