# Peliculas App

App movil Flutter para descubrir peliculas, autenticarse y recomendar contenido mediante QR geolocalizado. Integra backend propio con login, registro y CRUD de heroes; consume TMDB para catalogo y detalle; permite generar/leer QR, compartir, ver puntos en mapa, calcular distancia/ruta real y guardar historial de lecturas.

## Caracteristicas

- Login y registro con backend propio.
- CRUD completo de heroes conectado al backend.
- Catalogo de peliculas y detalles usando TMDB.
- Generacion, escaneo (camara/galeria) y comparticion de QR.
- Visualizacion de puntos en mapa, distancia y ruta real.
- Historial local de lecturas QR.

## Configuracion rapida

1. Crear archivo .env con la variable:
   - TMDB_API_KEY=tu_api_key
   - IMGBB_API_KEY=tu_api_key
2. Ejecutar:
   - flutter pub get
   - flutter run
