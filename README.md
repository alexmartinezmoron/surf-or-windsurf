# 🏄 Spots Almería — ¿Surf o Windsurf?

App web ligera (PWA) que dice, de un vistazo, si hoy toca **surf** o **windsurf**
en los spots de la costa de Almería. Cruza la previsión de **viento** y **oleaje**
por horas y puntúa cada día para cada disciplina.

**🔗 Demo en vivo:** https://surf.amartinez.duckdns.org

> Sin build, sin framework, sin API key: es HTML + CSS + JavaScript vanilla en un
> único fichero. Los datos vienen de la API pública y gratuita de
> [Open-Meteo](https://open-meteo.com/).

## Características

- **Puntuación surf vs. windsurf** por día (0–100) a partir de viento, rachas,
  altura y periodo de la ola.
- **Mejores horas** del día para cada disciplina y **tabla horaria** desplegable
  (viento, racha, dirección y olas hora a hora).
- **Multi-spot**: Almerimar, El Zapillo, Aguadulce y Cabo de Gata (se añaden/editan
  en un array al principio del `<script>`).
- **Cámara en vivo** del spot cuando está disponible (Almerimar, vía
  [SkylineWebcams](https://www.skylinewebcams.com/)).
- **PWA instalable y offline**: service worker que cachea la app y la última
  previsión descargada.
- **Mobile-first** y con **modo claro/oscuro** automático.

## Cómo funciona

Para el spot seleccionado se piden dos endpoints de Open-Meteo:

- **Forecast** (`api.open-meteo.com`): `wind_speed_10m`, `wind_gusts_10m`,
  `wind_direction_10m` (en nudos).
- **Marine** (`marine-api.open-meteo.com`): `wave_height`, `wave_period`,
  `swell_wave_height`, `swell_wave_period`.

Se agrupan las horas diurnas (8:00–20:00) por día y se calculan dos puntuaciones:

- **Windsurf**: premia viento de ~15–25 kn; penaliza flojo (<8 kn) y excesivo (>35 kn).
- **Surf**: premia altura y periodo de swell; penaliza el viento fuerte.

El veredicto del día (`Surf`, `Windsurf`, `Surf y windsurf` o `Día flojo`) sale de
comparar ambas puntuaciones.

## Ejecutar en local

No necesita dependencias. Basta servir la carpeta por HTTP (el service worker y las
rutas relativas necesitan `http://`, no `file://`):

```bash
python -m http.server 8899
# abre http://127.0.0.1:8899
```

## Despliegue

`deploy.sh` sube los ficheros del sitio a un servidor por SSH. La configuración
sensible (host, usuario, ruta, clave) va en un fichero **`.env`** que no se versiona:

```bash
cp .env.example .env    # y edita tus valores
./deploy.sh             # sube el sitio
./deploy.sh --restart   # sube y reinicia el contenedor (si usas Docker)
```

## Estructura

| Fichero | Qué es |
|---|---|
| `index.html` | Toda la app (HTML + CSS + JS en un fichero). |
| `sw.js` | Service worker (cache-first para la app, network-first para la API). |
| `manifest.webmanifest` | Manifiesto PWA. |
| `icon-*.png`, `apple-touch-icon.png` | Iconos de la PWA. |
| `deploy.sh` + `.env.example` | Script de despliegue por SSH y plantilla de configuración. |

## Créditos

- Datos meteorológicos y marinos: [Open-Meteo](https://open-meteo.com/).
- Cámara en directo: [SkylineWebcams](https://www.skylinewebcams.com/).
- Hecho por [Alexander Martínez Morón](https://amartinez.duckdns.org/).

## Licencia

[MIT](LICENSE) © 2026 Alexander Martínez Morón.
