# Progreso

Este archivo dice qué está hecho y qué toca. Cualquier sesión nueva puede seguir desde aquí.

## Reglas

- Un paso cabe en unos 10 minutos, deja todas las pruebas en verde y termina con `tools/step.sh`, que comprueba, guarda y sube a GitHub. Si algo se corta, se pierde como mucho un paso.
- Si un paso crece, se divide aquí antes de seguir.
- La casilla se marca en el mismo commit que el trabajo.
- Rama de trabajo: `claude/exciting-allen-vpty7j`. A `main` solo llega lo revisado, con avance simple y sin forzar.
- Los pasos con la misma letra de grupo pueden ir en paralelo, cada uno en su copia de trabajo.
- Cada fase empieza escribiendo aquí sus pasos pequeños.

## Cómo reanudar

1. `git clone`, cambiar a la rama de trabajo y ejecutar `sh tools/setup.sh`.
2. `tools/reference/sources.sh` baja el código de Kavita y de Blood a `.reference/src/`.
3. `blood check && blood test` debe pasar.
4. Leer este archivo y `docs/phases/phase-1/ledger.md` (decisiones tomadas). Las reglas técnicas están en `docs/phases/phase-1/plan.md`.
5. Seguir por el primer paso sin marcar. Si había un agente a medias, se repite ese paso desde el último commit.

## Cuota

Mario no quiere agotarla. Mientras haya trabajo en marcha se mira cada 10 minutos, y también cada vez que termina un agente.

- **Dónde:** el último `rate_limit_event` de la sesión, campo `unifiedWindows`: `five_hour` y `seven_day`, con `utilization` (de 0 a 1) y `resetsAt`. Si `resetsAt` ya ha pasado, esa ventana está renovada.
- **Desde el 80 %** de cualquiera de las dos: no se empieza ningún paso nuevo; los que están en marcha terminan y se guardan.
- **Al 90 %:** los agentes guardan lo que tengan y se paran. Se apunta aquí dónde se quedó, se guarda en GitHub y se programa la reanudación para cuando se renueve.
- Sin datos recientes, se trabaja con un solo agente a la vez.

**Excepción de Mario para la noche del 28 al 29 de diciembre de 2026** (hora de Madrid):
- De 23:00 a 9:00 se puede gastar toda la cuota; no se aplican los límites de arriba.
- Se trabaja hasta el final: a las 8:53 se guarda todo y a las 9:00 está parado.
- **Desde las 9:00 no se gasta nada hasta que Mario lo diga**, aunque se haya renovado la cuota semanal.

## Fase 0. Cimientos: hecha, en `main`

## Fase 1. Base de datos, usuarios y login

**1. Configuración y base de datos**
- [x] 1.1 Leer y completar `appsettings.json`
- [x] 1.2 Crear la base de datos y sus datos iniciales
- [x] 1.3 Abrir una existente, con copia previa
- [x] 1.4 Corregir los fallos de la revisión
- [x] 1.5 Conservar solo las 10 copias de arranque más recientes
- [x] 1.6 Actualizar puerto y carpetas al arrancar
- [x] 1.7 Segunda revisión
- [x] 1.8 No perder copias antiguas si el servidor se reinicia en bucle
- [x] 1.9 Mensajes claros con el disco lleno y limpieza de restos
- [x] 1.10 Comprobar esas correcciones
- [x] 1.11 Copias ilegibles o con fecha futura, y no borrar archivos ajenos
- [x] 1.12 Comprobar la 1.11
- [x] 1.13 Arrancar también con copias antiguas protegidas contra escritura
- [x] 1.14 Comprobar la 1.13

**2. Contraseñas y sesiones**
- [x] 2.1 Contraseñas · 2.2 Tokens · 2.3 Formatos antiguos · 2.4 Revisión

**3. Respuestas y permisos**
- [x] 3.1 Respuestas · 3.2 Mensajes en 43 idiomas · 3.3 Revisión
- [x] 3.4 Quién llama · 3.5 Tabla de rutas · 3.6 Rutas sin distinguir mayúsculas
- [x] 3.7 Corregir los fallos de la revisión
- [x] 3.8 Segunda revisión
- [x] 3.9 Llevar 1, 2 y 3 a `main`

**4. Registro y login**
- [x] 4.1 Leer usuarios y roles de la base de datos
- [x] 4.2 Crear un usuario con todas sus filas por defecto
- [x] 4.3 Comparar esas filas con las que crea el original
- [x] 4.4 JSON del usuario
- [x] 4.5a Leer el cuerpo de una petición como el original (400 y 415)
- [x] 4.5b Revisión de 4.1 a 4.5, para poder avanzar `main`
- [x] 4.5c Contraseñas en blanco, preferencias vacías y registro sin administrador
- [x] 4.5d Mensajes de error con JSON mal formado
- [x] 4.5e Comprobar esas correcciones
- [x] 4.5 `admin/exists` y `register`, también con dos registros a la vez
- [x] 4.6 `login`: correcto, incorrecto y usuario inexistente
- [x] 4.7 Bloqueo tras 5 fallos
- [x] 4.8 Actualizar al entrar las contraseñas con formato antiguo
- [x] 4.8b Revisión de 4.6 a 4.8
- [x] 4.8c Entrada con contraseña desactivada, contador dañado y cambios a mitad de la comprobación
- [x] 4.8e Comprobar la 4.8c
- [x] 4.9 Guardar, usar una sola vez y caducar el token de renovación
- [x] 4.10 `refresh-token` y `refresh-account`
- [x] 4.11 `GET account`, `roles` y las rutas de solo lectura
- [x] 4.11b Revisión de 4.9 a 4.11, junto con la 4.8e
- [x] 4.11c Mantener la sesión abierta en varios dispositivos a la vez
- [x] 4.11d Comprobar la 4.11c y avanzar `main`
- [x] 4.11e Tokens de renovación firmados, sin límite de sesiones abiertas
- [x] 4.8d-1 Hacer seguro lo que daba por hecho un solo hilo
- [x] 4.8d-2 Comprobar las contraseñas en hilos aparte, con cola limitada
- [x] 4.8d-3 Medir con `tools/compare/stall.sh` que el servidor no se para
- [x] 4.11e Que recargar la web muchas veces no cierre la sesión de otros dispositivos
- [ ] 4.12 Comparador con el original (`account.json`)
- [ ] 4.13 Revisión, correcciones y `main`

**5. Claves API** (grupo A)
- [x] 5.1 `auth-keys`, `opds-url` y `kobo-sync-url`
- [x] 5.2 Crear y borrar
- [x] 5.3 Renovar una y renovar todas
- [x] 5.4 Comparador
- [x] 5.5a Que una cabecera rara no apague el servidor, y dirección base al arrancar
- [x] 5.5b Buscar el mismo error en todo el código
- [x] 5.5 Revisión y correcciones (irá a `main` con el resto de la fase)

**6. Gestión de usuarios** (grupo A)
- [x] 6.1 Listar usuarios y nombres
- [x] 6.2 Perfil y consultas de acceso
- [x] 6.3 Borrar un usuario
- [x] 6.4 Editar roles y bibliotecas
- [x] 6.5 Límite de edad
- [ ] 6.6 Cambiar nombre y correo
- [ ] 6.7 Cambiar contraseña
- [x] 6.8 Invitar y ver el enlace
- [x] 6.9 Confirmar invitación y cambio de correo
- [x] 6.10 Contraseña olvidada
- [x] 6.11 Reenviar confirmación y resto de rutas
- [ ] 6.12 Un usuario normal recibe un rechazo en cada ruta de administración
- [ ] 6.13 Comparador
- [ ] 6.14 Revisión, correcciones y `main`

**7. Preferencias** (grupo A)
- [x] 7.1 Leer
- [x] 7.2 Guardar, con los límites del original
- [x] 7.3 Comparador
- [x] 7.4a Que una petición enorme de preferencias no pare el servidor
- [x] 7.4 Revisión y correcciones (irá a `main` con el resto de la fase)

**8. Cierre**
- [ ] 8.1 Ida y vuelta: crear en Kavita, usar aquí y volver a abrir en Kavita
- [ ] 8.2 Todos los comparadores de la fase seguidos
- [ ] 8.3 Revisión del conjunto y `main`
- [x] 8.4 Escribir los pasos pequeños de la fase 2

## Fase 2. La web original en el navegador

Detalle en [phases/phase-2/plan.md](phases/phase-2/plan.md). Empieza cuando la fase 1 esté en `main`; las tareas A, B, C y D pueden ir a la vez.

**A. Servir la web**
- [ ] 2.1 Archivos con su tipo y sus cabeceras
- [ ] 2.2 Rutas internas de la web y dirección base
- [ ] 2.3 Compresión y rangos
- [ ] 2.4 Revisión de seguridad de las rutas de archivos

**B. Ajustes del servidor**
- [ ] 2.5 Leer los ajustes
- [ ] 2.6 Guardar los ajustes, con las comprobaciones del original
- [ ] 2.7 Ajustes de metadatos y OIDC
- [ ] 2.8 Rutas pequeñas de ajustes y comparador

**C. Temas, fuentes e idiomas**
- [ ] 2.9 Temas
- [ ] 2.10 Fuentes
- [ ] 2.11 Idiomas, edades y comparador

**D. Información del servidor**
- [ ] 2.12 Versión, estado y tareas
- [ ] 2.13 Dispositivos
- [ ] 2.14 Correo, actividad, estadísticas de dispositivos y comparador

**E. Inicio y barra lateral** (después de B)
- [ ] 2.15 Leer el inicio y la barra lateral
- [ ] 2.16 Ordenar, ocultar y mostrar
- [ ] 2.17 Listas vacías y respuestas sin licencia de Kavita+

**F. Tiempo real** (después de A)
- [ ] 2.18 Negociación y conexión
- [ ] 2.19 Envío a un usuario, a los administradores o a todos
- [ ] 2.20 Avisos pendientes de la fase 1

**G. En el navegador**
- [ ] 2.21 Recorrer la web entera sin errores nuevos
- [ ] 2.22 Dos pestañas que renuevan la sesión a la vez
- [ ] 2.23 Revisión del conjunto y `main`

## Fases 3 a 11

Están en [PLAN.md](PLAN.md). Sus pasos pequeños se escriben aquí al empezar cada una.
