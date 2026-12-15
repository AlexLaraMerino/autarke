# Autarké web · W0/W1

Primera versión local. Dominio previsto `autarkeproject.org`. Revisión con datos ficticios. El sitio usa HTML estático, CSS local, tipografías del sistema y cero JavaScript en cliente.

## Compilación y vista local

Desde `website/`, usa Node.js 20 o posterior. El servidor de vista previa requiere Python 3.

```sh
npm run build
npm test
npm run preview
```

Abre `http://127.0.0.1:4173/`. También puedes abrir `dist/index.html` como archivo local. Para servir una copia archivada, conserva todos los archivos de `dist/` juntos. No hay paso de instalación npm ni conectividad obligatoria para compilar.

Si se autoriza el alojamiento más adelante, el directorio raíz de la web es `website/`, el comando de compilación es `npm run build` y la salida estática es `dist/`. La compilación también funciona en GitHub u otro entorno con Node. Los enlaces relativos preservan navegación y recursos bajo un subdirectorio. La versión de revisión lleva `noindex, nofollow`, que limita el indexado por rastreadores que lo respeten y no controla el acceso.

## Privacidad del alojamiento

Un alojamiento HTTP externo puede conservar registros operativos con IP, hora, URL solicitada o datos del navegador. Antes de publicar, deben revisarse quién puede acceder a esos registros y sus plazos de conservación. Esa exposición pertenece al sitio alojado. El funcionamiento offline de la aplicación es un asunto propio del software y sus pruebas.

## Inventario

| Ruta | Contenido |
| --- | --- |
| `src/content.mjs` | Contenido de portada, manifiesto, soberanía digital, aplicaciones, protocolo, recuperación y donaciones EN/ES |
| `src/site.css` | Diseño adaptable, contraste, temas del sistema y estilos de navegación |
| `brand/` | Guía de marca bilingüe y favicon temporal |
| `knowledge/{es,en}/` | Seis guías fuente versionadas y prompt Virgil por idioma |
| `scripts/build.mjs` | Generador local HTML, Markdown, texto y ZIP |
| `scripts/check.mjs` | Comprobaciones estáticas del resultado |
| `dist/` | Vista estática, guías, índices LLM y kits EN/ES |
| `W0-W1.md` | Informe, pruebas, hoja de ruta y decisiones de integración pendientes |
