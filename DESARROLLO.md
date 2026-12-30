# Desarrollo de ArtistCatty

El mod está en `engine/mods/ArtistCatty`. Abre `Jugar.cmd` para probarlo. El ejecutable del motor se instala por separado. El HTML y LEEME.txt pertenecen al prototipo anterior.

## Canción y mapas

Looping the Rooms ft. Hatsune Miku de ルシノ (Rusino) usa 162 BPM. Inst.ogg contiene la mezcla completa del MP3 aportado. Los fallos no silencian la voz.

En `songs/looping-the-rooms/charts`, edita `normal.json` o `hard.json` con el Chart Editor. Los mapas son independientes. Conserva a Catty a la izquierda y al diablito a la derecha. Normal tiene una velocidad de 2,70. Hard usa 3,15 y añade acordes de dos flechas y respuestas compartidas.

Los coros empiezan a los 38,571 y 85,978 segundos. El verso 3 se ajustó a partir de la voz estimada y la letra. Revisa a oído las entradas suaves y la pausa entre 109,6 y 121,5 segundos.

Para añadir otra canción crea su carpeta en `songs` con meta.json, charts, events.json y song/Inst.ogg. Agrega su identificador en `data/config/freeplaySonglist.txt`.

## Animaciones

Los GIF originales de 640 × 360 y 30 fotogramas a 10 fps están en `contenidofnfartistcatty`. El juego carga los atlas PNG y XML de `images/characters`. Rolo y Vanni se animan en bucle. Ajusta sus posiciones en `data/stages/catty-room.xml`.

Ejecuta `node tools/import-sprites.cjs` desde la raíz con Node.js, FFmpeg y FFprobe para regenerar los atlas, los XML de los cantantes, los iconos y los fondos. Se conservan los originales. El importador limpia el halo exterior de los cuatro personajes. Para que el diablito mire a la izquierda se invierten los cuadros 0 a 4 y 15 a 29.

Los fallos usan `artistcattyconfondo.gif`. El importador elimina el fondo blanco exterior y separa los cuadros 2 a 9, 10 a 16, 17 a 22 y 23 a 29 en las cuatro direcciones. Los dos primeros son de reposo. El archivo `artistcattyfailsfnf.gif` de un solo cuadro se conserva como referencia.

## Portada, cargas y barra de vida

El importador convierte `portada.png` y `pantalladecarga.png` de la carpeta de contenido al formato PNG del motor. La portada se configura en `data/titlescreen/titlescreen.xml` y el aviso de Enter en `data/states/TitleState.hx`. El mod usa `data/artistcatty-loading.hx` para las transiciones entre pantallas.

Cada archivo `images/icons/<personaje>/icon.png` contiene las caras normal, en desventaja y en ventaja, en ese orden. Si cambias los GIF, revisa los fotogramas y coordenadas en `expressions` dentro del importador.
