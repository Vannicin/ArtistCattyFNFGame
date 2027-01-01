import flixel.text.FlxText;

function onCameraMove(event) {
    event.position.set(curCameraTarget == 1 ? 620 : 660, 360);
}
// Cada tramo sostenido reinicia la pose. A 16 fps se ve el segundo
// fotograma antes del siguiente tramo, igual que en Diablo.
var heldPose = null;
var originalFps = 0.0;
var holdUntil = 0.0;

function cattyHit(event) {
    var note = event.note;
    holdUntil = (note.isSustainNote || note.sustainLength > 0)
        ? Conductor.songPosition + Conductor.stepCrochet : 0;
}

function updateCattyHold() {
    var pose = boyfriend.animation.curAnim;
    var holding = holdUntil > 0 && Conductor.songPosition < holdUntil && pose != null
        && ["singLEFT", "singDOWN", "singUP", "singRIGHT"].indexOf(pose.name) >= 0;
    if (heldPose != null && (!holding || heldPose != pose)) {
        heldPose.frameRate = originalFps;
        heldPose = null;
    }
    if (holding && heldPose == null) {
        heldPose = pose;
        originalFps = pose.frameRate;
        pose.frameRate = 16;
    }
}

function laneLabel(line, caption, color) {
    var label = new FlxText(0, 0, 448, caption, 19);
    label.alignment = "center";
    label.color = color;
    label.cameras = [camHUD];
    label.scrollFactor.set();
    label.x = line.members[0].x;
    label.y = line.members[0].y > 300 ? 680 : 12;
    add(label);
}

function postCreate() {
    var player = strumLines.members[1];
    var rival = strumLines.members[0];
    player.cpu = false;
    player.onHit.add(cattyHit);
    rival.cpu = true;
    healthBar.flipX = true;
}

var labeled = false;
function postUpdate(elapsed) {
    updateCattyHold();
    var player = strumLines.members[1];
    var rival = strumLines.members[0];
    if (!labeled && player.members.length >= 4 && rival.members.length >= 4) {
        labeled = true;
        laneLabel(player, "CATTY  /  TU", 0xFF47DFFA);
        laneLabel(rival, "DIABLITO  /  CPU", 0xFFFF8294);
    }
    // El motor coloca P1 a la derecha en cada fotograma.
    var split = healthBar.x + healthBar.width * healthBar.percent / 100;
    iconP1.x = split - iconP1.width + 10;
    iconP2.x = split - 10;
}
