# Plan: Kavita en Blood

**Objetivo:** reescribir en Blood el servidor de Kavita, de forma que la web original de Kavita funcione encima sin cambios.

**Referencia fija:** Kavita `v0.9.2` (commit `4eac603f61e17a9813dd26f0b5bdd5f519a1bd52`) y Blood `0.0.25`. Ninguna de las dos versiones se cambia a mitad de una fase.

## Decisiones

| Tema | Decisión |
|---|---|
| Web | Se usa la original ya compilada (Angular). No se reescribe. |
| API | Mismas rutas, mismos JSON y mismos códigos de error que `v0.9.2`. |
| Base de datos | SQLite con el mismo esquema (86 tablas). Una instalación nueva crea ese esquema directamente; no se portan las 231 migraciones antiguas. |
| Bibliotecas existentes | Se acepta una base de datos solo si está en `v0.9.2`. Si no, el servidor se niega a arrancar y pide actualizar antes con Kavita. Siempre se hace copia antes de abrirla. |
| Vuelta atrás | La base de datos debe seguir abriéndose con el Kavita original. Los usuarios solo tendrían que volver a iniciar sesión. |
| Kavita+ | Fuera. Sus rutas responden "sin licencia" para que la web no falle. |
| Librerías en C | Solo donde Blood no llega: PDFium (páginas de PDF) y libarchive (CBR y CB7). |
| Licencia | GPL-3.0, igual que Kavita. |
| Uso | Red local. Blood es pre-alpha y su criptografía no está auditada; si se expone, detrás de Caddy o nginx con HTTPS. |

## Qué está ya comprobado

Pruebas hechas el 2026-12-28 con Blood 0.0.25 en Linux x86-64:

- [x] Blood se instala, compila, pasa tests y ejecuta.
- [x] Su motor SQLite lee una base de datos creada por Kavita `v0.9.2`.
- [x] Su motor SQLite crea el esquema completo de Kavita, y SQLite lo da por íntegro.
- [x] Verifica una contraseña guardada por Kavita, y rechaza una incorrecta.
- [x] El Kavita original arranca en el entorno de desarrollo, así que sirve para comparar respuestas.

Añadido en la fase 0, con los tests en `native/` y `spikes/`:

- [x] Servidor HTTP: `/api/health` es igual que en el original, cabeceras incluidas.
- [x] Archivos con rangos (`206 Partial Content`). Se envían desde memoria, con un tope de 16 MiB por respuesta.
- [x] JWT HS512: un token emitido por Kavita se acepta; uno caducado o con otra clave, no.
- [x] Página de un CBZ convertida en miniatura WebP.
- [x] CBR y CB7 con libarchive, y PDF con PDFium. Un archivo dañado da error sin tumbar el proceso.
- [x] SignalR con el cliente oficial, usando SSE en vez de WebSocket.

**Sin probar:** vigilancia de carpetas y archivos mayores de 16 MiB.

## Cómo trabajamos

Cada fase se divide en pasos pequeños. Cada paso sigue el mismo ciclo:

1. Se graba la respuesta del Kavita original.
2. Se escribe un test que la exige.
3. Se porta el código (subagente con Sonnet) y se revisa aparte.
4. Se compara con el original. Solo se ignoran valores que cambian siempre: fechas, tokens, claves e identificadores de traza.
5. Se guarda en Git.

El progreso paso a paso está en [PROGRESS.md](PROGRESS.md). El detalle de la fase 1 está en [phases/phase-1/plan.md](phases/phase-1/plan.md).

**Las fases se encadenan sin parar**, salvo bloqueo o decisión que corresponda a Mario. El detalle técnico de cada fase se escribe al empezarla, con lo aprendido en la anterior. Aquí solo está detallada la primera.

## Estructura del código

```text
workspace.blood        versión de Blood y permisos
server/src/            el servidor, con los tests junto a cada archivo
  main.blood           arranque
  config/              appsettings.json y carpetas
  db/                  esquema, datos iniciales y consultas por tabla
  auth/                contraseñas, tokens, claves API y permisos
  api/                 una unidad por controlador de Kavita
  scanner/             nombres de archivo, escaneo y metadatos
  media/               ZIP, EPUB, PDF, RAR/7z e imágenes
  jobs/                cola y tareas programadas
  realtime/            SignalR
native/                enlace con libarchive y PDFium
spikes/                pruebas de viabilidad de la fase 0
tests/data/            archivos de ejemplo
tests/scenarios/       peticiones que se comparan con el original
tools/                 instalación, Kavita de referencia y comparador
```

## Fases

### Fase 0. Cimientos
- [x] Proyecto Blood con licencia GPL-3.0, README y aviso de que deriva de Kavita.
- [x] Script que descarga y arranca el Kavita `v0.9.2` de referencia.
- [x] Comparador de respuestas entre los dos servidores.
- [x] Servidor HTTP mínimo con `GET /api/health`.
- [x] Pruebas cortas de lo no comprobado: SignalR, archivos con rangos, JWT HS512, miniatura desde un ZIP y una llamada a libarchive y a PDFium.

**Terminada cuando:** `/api/health` responde igual que el original y cada prueba corta tiene resultado escrito. Si una falla, se corrige este plan antes de seguir.

### Fase 1. Base de datos, usuarios y login
- [ ] Crear la base de datos nueva y abrir una existente.
- [ ] Registro del primer administrador, login y bloqueo por intentos fallidos.
- [ ] Sesiones con JWT, renovación y claves API.
- [ ] Roles, invitaciones, edición y borrado de usuarios.
- [ ] Preferencias de usuario.

**Terminada cuando:** se puede entrar con un usuario creado en el Kavita original, y el original puede abrir la base de datos después.

### Fase 2. La web original funcionando
- [ ] Servir la web, con rutas internas y compresión.
- [ ] Ajustes del servidor, idiomas, temas e información del servidor.
- [ ] SignalR: negociación, conexión y mensajes básicos.
- [ ] Respuestas "sin licencia" de Kavita+.
- [ ] Barra lateral y portada de inicio vacías.

**Terminada cuando:** entras desde el navegador y ves el inicio y los ajustes sin errores.

### Fase 3. Bibliotecas y escaneo
- [ ] Crear, editar y borrar bibliotecas, y explorar carpetas.
- [ ] Reconocer series, volúmenes y capítulos por el nombre de archivo, portando los casos de prueba de Kavita.
- [ ] Leer `ComicInfo.xml` y los metadatos de EPUB.
- [ ] Escaneo completo e incremental en segundo plano, con progreso en la web.
- [ ] Vigilancia de carpetas y escaneos programados.

**Terminada cuando:** una misma carpeta produce las mismas series, volúmenes y capítulos en los dos servidores.

### Fase 4. Portadas y fichas
- [ ] Extraer, redimensionar y guardar portadas, incluidos colores de fondo.
- [ ] Listado de series con permisos y límite de edad.
- [ ] Fichas de serie, volumen, capítulo y persona.
- [ ] Editar metadatos y subir portadas propias.

**Terminada cuando:** se navega por la biblioteca completa desde la web.

### Fase 5. Lector de cómics y progreso
- [ ] Páginas de CBZ y carpetas de imágenes, con caché.
- [ ] Progreso, siguiente y anterior, marcadores, y marcar como leído.
- [ ] Perfiles de lectura y descargas.

**Terminada cuando:** se lee un CBZ de principio a fin y el progreso se conserva.

### Fase 6. Lector de EPUB
- [ ] Índice, capítulos, imágenes y estilos limitados al lector.
- [ ] Limpieza del HTML del libro, para que no pueda ejecutar código en la web.
- [ ] Fuentes, anotaciones y recuento de palabras.

**Terminada cuando:** varios EPUB distintos se leen igual que en el original.

### Fase 7. Organización y búsqueda
- [ ] Filtros y filtros guardados.
- [ ] Colecciones, listas de lectura y archivos CBL.
- [ ] Pendientes, valoraciones y reseñas.
- [ ] Búsqueda, y personalización del inicio y la barra lateral.

**Terminada cuando:** los mismos filtros devuelven los mismos resultados en los dos servidores.

### Fase 8. PDF, CBR y CB7
- [ ] Páginas y portadas de PDF con PDFium, y sus metadatos.
- [ ] CBR y CB7 con libarchive, solo en lectura.
- [ ] Límites de tamaño y tiempo ante archivos dañados o maliciosos.

**Terminada cuando:** los tres formatos se escanean y se leen, y un archivo dañado no tumba el servidor.

### Fase 9. Otras aplicaciones y dispositivos
- [ ] OPDS.
- [ ] KOReader, Tachiyomi/Mihon y Panels.
- [ ] Sincronización con Kobo, incluida la conversión a KEPUB.
- [ ] Envío por correo a dispositivos.

**Terminada cuando:** se prueba con al menos un cliente OPDS y KOReader. Kobo necesita un aparato real.

### Fase 10. Estadísticas y mantenimiento
- [ ] Estadísticas, historial y actividad.
- [ ] Copias de seguridad, limpieza y tareas programadas.
- [ ] Registros y errores de archivos.
- [ ] Inicio de sesión externo (OIDC), si se necesita: a Blood le falta RSA y haría falta otra librería.

**Terminada cuando:** el servidor pasa varios días encendido sin intervención.

### Fase 11. Paso a uso real
- [ ] Prueba con una copia de la biblioteca real.
- [ ] Comparación de velocidad y memoria con el original.
- [ ] Repaso de seguridad.
- [ ] Imagen Docker y guía para instalar, migrar y volver atrás.

**Terminada cuando:** Mario decide cambiar, con una vuelta atrás ya ensayada.

## Reparto de la API

Rutas por controlador, contadas en el código de `v0.9.2`. Las fases 0, 8 y 11 no añaden controladores.

| Fase | Controladores (rutas) | Rutas |
|---|---|---|
| 1 | Account (29), Admin (1), Health (1), Users (15) | 46 |
| 2 | Settings (27), Server (24), Locale (1), Theme (7), Fallback (0) | 59 |
| 3 | Library (26), Manage (2) | 28 |
| 4 | Series (34), Volume (4), Chapter (6), Image (15), Metadata (14), ColorScape (6), Person (10), Upload (13) | 102 |
| 5 | Reader (39), ReadingProfile (16), Download (12) | 67 |
| 6 | Book (4), Font (5), Annotation (12) | 21 |
| 7 | Collection (12), ReadingList (27), CBL (14), WantToRead (4), Filter (12), Search (4), Stream (17), Rating (4), Review (6) | 100 |
| 9 | OPDS (22), Koreader (3), Kobo (26), KoboAnnotation (3), KoboFallback (1), Tachiyomi (2), Panels (2), Plugin (5), Device (10), Email (1) | 75 |
| 10 | Stats (34), Activity (1), Oidc (2) | 37 |
| Fuera | License (13), Scrobbling (19), KavitaPlusAudit (6), OAuth (2) | 40 |
| | **Total** | **575** |

Algunos controladores se adelantan en parte: la fase 2 necesita lo básico de Stream y License, y las rutas de Users sobre Kobo esperan a la fase 9.

## Riesgos

| Riesgo | Qué hacemos |
|---|---|
| Blood cambia y rompe el código | Versión fijada. Actualizar es una tarea aparte. |
| Fallos de Blood con datos reales | Trabajar siempre sobre copias y verificar la integridad de la base de datos en los tests. |
| El SQLite de Blood no admite todo (`WITH RECURSIVE`, `RIGHT JOIN`, comparaciones de texto propias) | Reescribir esas consultas. Las más difíciles son los filtros de la fase 7. |
| No hemos visto un lector tolerante de HTML ni de CSS en Blood | Escribir uno pequeño en la fase 6. Es el mayor trozo de código nuevo. |
| Blood solo genera WebP sin pérdida, y no AVIF | Portadas en PNG, JPEG o WebP sin pérdida. |
| Un error interno de Blood (índice fuera de rango, desbordamiento) cierra **todo** el proceso, no solo la petición | Usar siempre las operaciones que devuelven error con datos de fuera, y reinicio automático en Docker. |
| Un escaneo largo bloquea la web | Escanear en un hilo aparte desde la fase 3. |
| Reconocimiento de nombres distinto | Portar los casos de prueba de Kavita, no solo el código. |
| Enviar correo necesita TLS | Usar un servidor de correo local que lo reenvíe si TLS no es fiable. |

## Detalle de la fase 1

Se escribe como tareas cerradas porque es la siguiente después de los cimientos.

**1.1 Base de datos** (`src/db/`)
- Crear: ejecutar el esquema grabado de `v0.9.2`, insertar las 231 filas de `__EFMigrationsHistory` y los datos iniciales (9 roles, 43 ajustes, 1 tema, 28 fuentes).
- Abrir: copiar primero el archivo y comprobar que la última migración es la de `v0.9.2`.
- Tests: base vacía, base de Kavita válida, base de otra versión (rechazada sin modificarla) y archivo dañado.

**1.2 Contraseñas** (`src/auth/password`)
- Formato de Kavita: ASP.NET Identity v3, PBKDF2-HMAC-SHA512, 100.000 iteraciones, sal de 16 bytes y clave de 32.
- Tests: una contraseña guardada por el original, una incorrecta, texto corrupto y longitud de 6 a 256.

**1.3 Sesiones** (`src/auth/token`)
- JWT HS512 con `name`, `nameid`, `SecurityStamp` y `role`; caduca a los 3 días.
- Token de renovación propio, aleatorio, de un solo uso y con 30 días de vida.
- Cambiar la contraseña o los roles invalida las sesiones abiertas.
- Tests: token caducado, firma falsa, algoritmo cambiado, usuario borrado y renovación repetida.

**1.4 Registro y login** (`src/api/account`)
- `register`, `login`, `refresh-token`, `refresh-account`, `GET /api/account` y `admin/exists`.
- 5 fallos bloquean la cuenta 10 minutos. Usuario inexistente y contraseña mala dan el mismo mensaje.
- El registro solo funciona mientras no haya administrador, también con dos peticiones a la vez.

**1.5 Claves API** (`src/auth/apikey`)
- Por parámetro `apiKey`, cabecera o ruta. Crear, renovar, renovar todas, borrar y caducidad.

**1.6 Usuarios** (`src/api/users`)
- Listar, invitar, confirmar, editar, borrar, roles y límite de edad.
- La invitación devuelve un enlace; el correo llega en la fase 9.
- Tests de permisos: un usuario normal recibe un rechazo en cada ruta de administración.

**1.7 Preferencias** (`src/api/users`)
- Leer y guardar, con los mismos valores por defecto que el original.

**1.8 Cierre**
- Comparador completo sobre las rutas de la fase.
- Prueba de ida y vuelta: crear en Kavita, usar en Blood y volver a abrir en Kavita.
