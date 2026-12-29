# ArtistCatty

Abre Jugar.cmd en Windows. El lanzador carga ArtistCatty directamente. Entra a Freeplay → Looping the Rooms ft. Hatsune Miku → Normal. Si abres el ejecutable del motor por separado, usa Tab en el menú principal para elegir ArtistCatty. El modo desarrollador es opcional.

El mod está en engine/mods/ArtistCatty. Para trasladarlo a otro equipo copia esa carpeta dentro de mods de Codename Engine 1.0.1. La instalación local queda excluida de Git. El HTML y LEEME.txt pertenecen al prototipo anterior.

## Primera canción

Looping the Rooms ft. Hatsune Miku de ルシノ / rusino. Inst.ogg contiene la mezcla completa del MP3 aportado. Los fallos no silencian la voz. El mapa Normal conserva 162 BPM como referencia. El mapa combina 21 frases estimadas a partir de la voz separada localmente y dos coros para Catty. Cada coro tiene 56 notas, distribuidas en cuatro bloques de 8, 20, 8 y 20. Las entradas son 38,571 s y 85,978 s. Se ajustó la última repetición al corte del audio. Catty abre a los 2,99 segundos en los cuatro carriles izquierdos. La CPU responde a la derecha a los 8,94 segundos. Revisar a oído las entradas suaves y los sostenidos en el Chart Editor antes de publicar.

Para añadir otra canción crea otra carpeta en songs y agrega su identificador en data/config/freeplaySonglist.txt. Cada canción tiene meta.json, charts/normal.json, events.json y song/Inst.ogg.

## Arte en desarrollo

images/characters/poses.xml referencia 23 cuadros de la guía original convertida a PNG. El escenario de ensayo usa fondo blanco para integrar las poses. Catty juega a la izquierda. El demonio responde a la derecha. El sol y el chico de morado son sprites del escenario sin carriles de canto.

Para la siguiente versión exportar un GIF transparente por acción con encuadre y apoyo de pies estables, o secuencias PNG con alfa. Priorizar idle, singLEFT, singDOWN, singUP y singRIGHT de cada cantante. Para los espectadores bastan danceLeft y danceRight. Reservar el fondo limpio sin interfaz ni personajes. Los iconos y los gestos de fallo son provisionales.

