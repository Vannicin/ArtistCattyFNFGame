import flixel.text.FlxText;

var prompt:FlxText;
var pulse = 0.0;

function postCreate() {
    skipIntro();
    FlxG.camera.stopFX();
    titleText.visible = false;
    add(new FlxSprite(0, 648).makeGraphic(1280, 72, 0xEB190F29));
    prompt = new FlxText(0, 664, 1280, "PULSA ENTER PARA INICIAR", 30);
    prompt.alignment = "center";
    add(prompt);
}

function postUpdate(elapsed) {
    pulse += elapsed;
    prompt.alpha = 0.85 + 0.15 * Math.cos(pulse * 4);
}
