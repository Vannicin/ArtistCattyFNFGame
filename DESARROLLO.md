# Desarrollo de ArtistCatty

El mod está en `engine/mods/ArtistCatty`. Abre `Jugar.cmd` para probarlo. El ejecutable del motor se instala por separado. El HTML y LEEME.txt pertenecen al prototipo anterior.

## Canción y mapas

Looping the Rooms ft. Hatsune Miku de ルシノ (Rusino) usa 162 BPM. Inst.ogg contiene la mezcla completa del MP3 aportado. Los fallos no silencian la voz.

En `songs/looping-the-rooms/charts`, edita `normal.json` o `hard.json` con el Chart Editor. Los mapas son independientes. Diablo abre a la derecha (2,99 s) y Catty responde como jugadora a la izquierda (5,90 s). Normal tiene una velocidad de 2,70. Hard usa 3,15 y añade acordes de dos flechas y respuestas compartidas.

Los coros empiezan a los 38,571 y 85,978 segundos. El verso 3 se ajustó a partir de la voz estimada y la letra. Revisa a oído las entradas suaves y la pausa entre 109,6 y 121,5 segundos.

Para añadir otra canción crea su carpeta en `songs` con meta.json, charts, events.json y song/Inst.ogg. Agrega su identificador en `data/config/freeplaySonglist.txt`.

## Animaciones

Los tres GIF de canto y fallos de `contenidofnfartistcatty` son transparentes, de 1280 × 720 y 30 cuadros. Catty y Diablo comparten un ciclo de reposo de seis cuadros a 10 fps (0,6 segundos). Catty usa 10 fps en las notas cortas y los fallos. En los tramos sostenidos, catty-room.hx acelera la pose de canto a 16 fps para que tiemble al ritmo de Diablo. Las cuatro direcciones de Diablo_cabeceo_suave_HD.gif se reproducen a 16 fps. Rolo usa un GIF de 640 × 360. Vanni_cabeceo_sutil_HD.gif usa 1280 × 720 y conserva sus 30 cuadros a 10 fps. El escenario muestra a Vanni a escala 0,66. Ejecuta `node tools/import-sprites.cjs` con Node.js, FFmpeg y FFprobe para regenerar los atlas, los XML de los cantantes, los iconos y los fondos.

Catty y el diablito usan un lienzo de 504 × 432 por cuadro. El importador conserva las transparencias al reducir el tamaño. Las escalas en los XML y las posiciones en `data/stages/catty-room.xml` sitúan a Diablo a mayor escala que Catty. El diablito ya mira a Catty en todos sus gestos.

Para Catty, `Artistcatty_movimientos_bordes_delgados_HD.gif` y `Artistcatty_fallos_bordes_delgados_HD.gif` comparten los cortes de animación. Izquierda usa los cuadros 6–9, abajo 10–15, arriba 16–19 y derecha 20–25, contando desde cero. Las dos reacciones adicionales de fallo están disponibles como `scared` y `heyMiss`.

## Game Over

El importador genera el atlas catty-gameover a partir de Artistcatty_GameOver_HD.gif. El personaje usa los 30 cuadros de la caída y luego repite los cuadros 23 a 29 en una secuencia de sollozos con pausas. La secuencia se define en deathLoop en data/characters/catty-gameover.xml. El archivo data/artistcatty-gameover.hx configura la pantalla de derrota desde DEFAULT_GAMEOVER_SCRIPT en modpack.ini. Enter o un clic en RETRY reinician la canción. Esc vuelve al menú.

## Créditos

En Créditos → ArtistCatty, usa ↑ y ↓ para leer el cartel y Esc para regresar. El importador convierte paraponercreditos.jpg de la carpeta de contenido en menus/artistcatty/creditos.png. CreditsMain.hx agrega la opción y ArtistCattyCredits.hx muestra el cartel.

## Portada, cargas y barra de vida

El importador convierte `portada.png` y `pantalladecarga.png` de la carpeta de contenido al formato PNG del motor. La portada se configura en `data/titlescreen/titlescreen.xml` y el aviso de Enter en `data/states/TitleState.hx`. El mod usa `data/artistcatty-loading.hx` para las transiciones entre pantallas.

Cada archivo `images/icons/<personaje>/icon.png` contiene las caras normal, en desventaja y en ventaja, en ese orden. Si cambias los GIF, revisa los fotogramas y coordenadas en `expressions` dentro del importador.
