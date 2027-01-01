import flixel.text.FlxText;

var poster;
var hint;
var offset = 0.0;
var limit = 0.0;

function create() {
    add(new FlxSprite().makeGraphic(FlxG.width, FlxG.height, 0xFF170D2C));
    poster = new FlxSprite().loadGraphic(Paths.image("menus/artistcatty/creditos"));
    poster.antialiasing = true;
    var ratio = FlxG.width / poster.frameWidth;
    poster.scale.set(ratio, ratio);
    poster.updateHitbox();
    add(poster);

    // Leave out the blank margins when scrolling between the title and QR.
    limit = Math.max(0, poster.height * 0.72 - (FlxG.height - 44));
    add(new FlxSprite(0, FlxG.height - 44).makeGraphic(FlxG.width, 44, 0xFF170D2C));
    hint = new FlxText(0, FlxG.height - 36, FlxG.width, "", 21);
    hint.font = Paths.font("vcr.ttf");
    hint.alignment = "center";
    add(hint);
    hint.text = "ARRIBA / ABAJO   Desplazar        ESC   Volver";
    scrollPoster(0);
}

function scrollPoster(delta) {
    offset = Math.max(0, Math.min(limit, offset + delta));
    poster.y = -Math.round(poster.height * 0.14 + offset);
}

function update(elapsed) {
    if (controls.BACK) {
        close();
        return;
    }
    var direction = (controls.DOWN ? 1 : 0) - (controls.UP ? 1 : 0);
    if (direction != 0) scrollPoster(direction * elapsed * 440);
}
