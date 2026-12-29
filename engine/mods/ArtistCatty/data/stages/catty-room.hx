import flixel.text.FlxText;

function onCameraMove(event) {
    event.position.set(curCameraTarget == 1 ? 620 : 660, 360);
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
    rival.cpu = true;
    healthBar.flipX = true;
    iconP1.color = 0xFF47DFFA;
    iconP2.color = 0xFFFF3858;
}

var labeled = false;
function postUpdate(elapsed) {
    var player = strumLines.members[1];
    var rival = strumLines.members[0];
    if (!labeled && player.members.length >= 4 && rival.members.length >= 4) {
        labeled = true;
        laneLabel(player, "CATTY  /  TU", 0xFF47DFFA);
        laneLabel(rival, "DIABLITO  /  CPU", 0xFFFF8294);
    }
    // El motor coloca P1 a la derecha en cada fotograma.
    var split = healthBar.x + healthBar.width * healthBar.percent / 100;
    iconP1.x = split - iconP1.width + 26;
    iconP2.x = split - 26;
}


