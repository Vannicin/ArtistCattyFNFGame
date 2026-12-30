var artwork:FlxSprite;
var elapsedTime = 0.0;
var completed = false;

function create(event) {
    artwork = new FlxSprite().loadGraphic(Paths.image("menus/artistcatty/pantalladecarga"));
    event.cancel();
    artwork.scrollFactor.set();
    artwork.antialiasing = true;
    artwork.alpha = event.transOut ? 0 : 1;
    fitArtwork();
    add(artwork);
}

function fitArtwork() {
    var w = transitionCamera.width;
    var h = transitionCamera.height;
    var zoom = Math.max(w / artwork.frameWidth, h / artwork.frameHeight);
    artwork.scale.set(zoom, zoom);
    artwork.updateHitbox();
    artwork.setPosition((w - artwork.width) / 2, (h - artwork.height) / 2);
}

function onResize(event) {
    if (artwork != null) fitArtwork();
}

function update(elapsed) {
    if (completed) return;
    elapsedTime += elapsed;
    if (transOut) artwork.alpha = Math.min(1, elapsedTime / 0.2);
    else artwork.alpha = Math.min(1, Math.max(0, (0.42 - elapsedTime) / 0.32));
    if (elapsedTime >= (transOut ? 0.38 : 0.42)) {
        completed = true;
        finish();
    }
}
