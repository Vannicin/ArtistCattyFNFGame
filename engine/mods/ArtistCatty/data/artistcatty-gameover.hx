import flixel.text.FlxText;
import flixel.text.FlxTextBorderStyle;
import openfl.display.Sprite;
import openfl.display.BitmapData;

var elapsedFall = 0.0;
var retry;
var caption;
var leaving = false;
var mouseWasVisible;
var ink = 0x100920;

function create(event) {
    event.character = "catty-gameover";
    event.x = 108;
    event.y = 142;
    mouseWasVisible = FlxG.mouse.visible;
}

function paint(shape, w, h, px, py) {
    var pixels = new BitmapData(w, h, true, 0);
    pixels.draw(shape);
    var sprite = new FlxSprite(px, py).loadGraphic(pixels);
    sprite.antialiasing = true;
    add(sprite);
    return sprite;
}

function label(px, py, width, size, value, color, tilt, border) {
    var txt = new FlxText(px, py, width, value, size);
    txt.font = Paths.font("vcr.ttf");
    txt.alignment = "center";
    txt.color = color;
    txt.angle = tilt;
    txt.antialiasing = true;
    txt.setBorderStyle(FlxTextBorderStyle.OUTLINE, 0xFF100920, border);
    add(txt);
    return txt;
}

function backdrop() {
    var art = new Sprite();
    var g = art.graphics;
    g.beginFill(0x211237);
    g.drawRect(0,0,1280,720);
    g.endFill();
    g.beginFill(0x382054);
    for (row in 0...31) for (col in 0...55)
        g.drawCircle(col*24+(row%2)*12,row*24,2+row*0.1);
    g.endFill();
    g.lineStyle(9,ink);
    g.beginFill(0x130E24);
    g.drawCircle(360,360,317);
    g.endFill();
    g.lineStyle(2,0x392751);
    for (j in 0...21) g.drawCircle(360,360,161+j*7);
    g.lineStyle(8,ink);
    g.beginFill(0xB62965);
    g.drawCircle(360,360,157);
    g.endFill();
    g.lineStyle(3,0xFF5690);
    g.drawCircle(360,360,141);
    paint(art,1280,720,0,0);
}

function catButton() {
    var art = new Sprite();
    var g = art.graphics;
    g.lineStyle(10,ink);
    g.beginFill(0xFA3979);
    g.drawRoundRect(17,53,420,111,52,52);
    g.endFill();
    g.beginFill(0x52E8FA);
    g.moveTo(40,68); g.lineTo(46,8); g.lineTo(122,51);
    g.moveTo(321,51); g.lineTo(393,8); g.lineTo(400,68);
    g.endFill();
    g.beginFill(0x52E8FA);
    g.drawRoundRect(9,40,420,111,52,52);
    g.endFill();
    g.lineStyle(0,ink,0);
    g.beginFill(ink);
    g.drawEllipse(53,90,48,35);
    for (i in 0...4) g.drawCircle(45+i*21, i==0 || i==3 ? 86 : 72, 9);
    g.endFill();
    g.beginFill(0xFFDE51);
    g.drawEllipse(59,96,36,22);
    g.endFill();
    retry = paint(art,452,180,718,371);
    caption = label(831,422,294,76,"RETRY",0xFFFFE359,0,5);
}

function keycap(px, width, key, accent) {
    var art = new Sprite();
    var g = art.graphics;
    g.lineStyle(4, ink);
    g.beginFill(accent);
    g.drawRoundRect(3, 9, width - 6, 43, 16, 16);
    g.endFill();
    g.beginFill(0xFFFAF5);
    g.drawRoundRect(3, 3, width - 6, 40, 14, 14);
    g.endFill();
    paint(art, width, 56, px, 565);
    label(px, 573, width, 25, key, 0xFF1C102F, 0, 0);
}

function postCreate() {
    FlxG.camera.target = null;
    FlxG.camera.zoom = 1;
    FlxG.camera.scroll.set(0,0);
    remove(character,true);
    backdrop();
    add(character);
    character.animation.curAnim.frameRate = 12.5;
    label(670,102,520,131,"GAME",0xFFFF4382,-6,9);
    label(670,90,520,131,"GAME",0xFFFFFFFF,-6,9);
    label(710,221,520,131,"OVER",0xFFBE2671,4,9);
    label(710,209,520,131,"OVER",0xFF54EBFF,4,9);
    catButton();
    keycap(720, 100, "ENTER", 0x52E8FA);
    label(829, 578, 145, 22, "REINTENTAR", 0xFFFFFFFF, 0, 2);
    keycap(998, 70, "ESC", 0xFF4382);
    label(1077, 578, 90, 22, "VOLVER", 0xFFFFFFFF, 0, 2);
    FlxG.mouse.visible = true;
}

function deathStart(event) {
    if (elapsedFall < 2.32) event.cancel();
}

function update(elapsed) {
    elapsedFall += elapsed;
    if (leaving) return;
    var hover = FlxG.mouse.overlaps(retry);
    var bob = Math.sin(elapsedFall * 4) * 4 - (hover ? 6 : 0);
    retry.y = 371 + bob;
    caption.y = 422 + bob;
    caption.color = hover ? 0xFFFFFFFF : 0xFFFFE359;
    if (hover && FlxG.mouse.justPressed) endBullshit();
}

function onEnd(event) {
    leaving = true;
    caption.color = 0xFFFFFFFF;
    caption.y += 8;
    retry.y += 8;
}

function destroy() {
    FlxG.mouse.visible = mouseWasVisible;
}
