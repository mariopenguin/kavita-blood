# kavita-blood

El servidor de [Kavita](https://github.com/Kareadita/Kavita) reescrito en [Blood](https://github.com/anomalyco/blood). El objetivo es que la web original de Kavita funcione encima sin cambios.

**En desarrollo: todavía no sirve para leer.** El plan está en [docs/PLAN.md](docs/PLAN.md) y el progreso en [docs/PROGRESS.md](docs/PROGRESS.md).

## Desarrollo

En Ubuntu o Debian x86-64, como root:

```sh
sh tools/setup.sh
export PATH="$HOME/.blood/bin:$PATH"
blood check && blood test
blood run kavita.main                              # http://127.0.0.1:5000
tools/compare/run.sh tests/scenarios/phase0.json   # compara con el Kavita original
```

Antes de que este servidor abra una base de datos del Kavita original, detén el Kavita original.

## Seguridad

Blood es pre-alpha y su criptografía no está auditada. Úsalo solo en una red de confianza y con copias de tus datos.

## Licencia

GPL-3.0, como Kavita. Es una obra derivada de Kavita `v0.9.2`, © Kareadita y colaboradores. Los archivos `comicinfo.*` de `tests/data` vienen de sus tests.
Los mensajes de `server/src/api/i18n` son los de `Kavita.Server/I18N`, incrustados con `tools/i18n.py`.
