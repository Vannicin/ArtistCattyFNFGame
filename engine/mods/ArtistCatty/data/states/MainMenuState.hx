function postCreate() {
    // Keep the menu and the selection flash on the same illustration.
    for (layer in [bg, magenta]) {
        layer.loadGraphic(Paths.image("menus/artistcatty/pantalladecarga"));
        layer.scrollFactor.set(0, 0);
        var ratio = Math.max(FlxG.width / layer.frameWidth, FlxG.height / layer.frameHeight);
        layer.scale.set(ratio, ratio);
        layer.updateHitbox();
        layer.screenCenter();
    }
}
