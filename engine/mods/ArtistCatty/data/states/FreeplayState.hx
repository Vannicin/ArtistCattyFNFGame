import flixel.text.FlxText;
import openfl.display.BitmapData;
import openfl.display.Sprite;

var ink = 0x110A20;
var cyan = 0xFF62F9FF;
var gold = 0xFFFFDC4B;
var hot = 0xFFFF4382;
var clockTime = 0.0;
var recordDisc;
var modeText;
var bestText;
var songPanel;
var songTitle;
var artistText;
var bpmText;
var orderText;
var face;
var upSong;
var downSong;
var meters = [];
var dreams = [];
var previousSong = -1;
var previousDiff = -1;
var slide = 0.0;

function graphic(shape, w, h, x, y) {
    var pixels = new BitmapData(w, h, true, 0);
    pixels.draw(shape);
    var item = new FlxSprite(x, y).loadGraphic(pixels);
    item.antialiasing = true;
    add(item);
    return item;
}

function block(x, y, w, h, color) {
    var item = new FlxSprite(x, y).makeGraphic(w, h, color);
    add(item);
    return item;
}

function label(x, y, w, size, value, tint) {
    var item = new FlxText(x, y, w, value, size);
    item.font = Paths.font("vcr.ttf");
    item.alignment = "center";
    item.color = tint;
    item.wordWrap = false;
    item.antialiasing = true;
    add(item);
    return item;
}

function disc() {
    var shape = new Sprite();
    var g = shape.graphics;
    g.lineStyle(6, ink);
    g.beginFill(0x191429);
    g.drawCircle(98,98,92);
    g.endFill();
    for (i in 0...9) {
        g.lineStyle(2,0x493C67);
        g.drawCircle(98,98,43+5*i);
    }
    g.lineStyle(4,0x967AAF);
    g.moveTo(45,36); g.lineTo(67,61);
    g.moveTo(55,29); g.lineTo(74,57);
    g.moveTo(135,136); g.lineTo(158,156);
    g.lineStyle(4,ink);
    g.beginFill(0xFF3981); g.drawCircle(98,98,37); g.endFill();
    g.beginFill(0xFFE952); g.drawCircle(98,98,15); g.endFill();
    g.beginFill(ink); g.drawCircle(98,98,4); g.endFill();
    return graphic(shape,196,196,503,116);
}

function card() {
    var shape = new Sprite();
    var g = shape.graphics;
    g.lineStyle(6,ink);
    g.beginFill(0xE43775); g.drawRoundRect(13,14,521,120,38,38); g.endFill();
    g.beginFill(0xFFCF48); g.drawRoundRect(4,4,521,120,38,38); g.endFill();
    g.lineStyle(3,0xFFF799);
    g.beginFill(0x201334); g.drawRoundRect(16,15,496,65,24,24); g.endFill();
    return graphic(shape,540,140,349,282);
}

function postCreate() {
    // Keep the engine's selection, score lookup, preview and input handling.
    bg.visible = false;
    grpSongs.visible = false;
    for (item in iconArray) item.visible = false;
    scoreBG.visible = scoreText.visible = diffText.visible = coopText.visible = false;
    var scene = new FlxSprite().loadGraphic(Paths.image("menus/artistcatty/freeplay"));
    scene.setGraphicSize(1280,720);
    scene.updateHitbox();
    scene.antialiasing = true;
    add(scene);
    block(0,0,1280,57,0xFF090710);
    label(545,8,190,36,"FREEPLAY",0xFFFFFFFF);
    label(884,15,377,22,"ARTISTCATTY   /   VOL. 01",gold);
    block(0,57,1280,4,hot);

    label(32,86,284,20,"DIFICULTAD",0xFF27122E);
    block(43,124,264,65,0xFF160A22);
    modeText = label(42,134,264,40,"",gold);
    label(0,130,46,45,"<",0xFF170A22);
    label(301,130,46,45,">",0xFF170A22);
    label(901,78,350,23,"MEJOR PUNTAJE",gold);
    bestText = label(897,102,358,54,"0000000",cyan);

    recordDisc = disc();
    upSong = label(400,87,420,22,"",0xFFB09CD4);
    songPanel = card();
    face = new FlxSprite();
    add(face);
    songTitle = label(429,307,416,33,"",cyan);
    artistText = label(432,372,268,21,"",0xFF21142C);
    bpmText = label(705,372,143,21,"",0xFF21142C);
    orderText = label(422,441,371,21,"",0xFFFFE97D);
    downSong = label(405,483,410,22,"",0xFFB09CD4);

    for (i in 0...3) {
        var z = label(0,0,40,18+i*5,"Z",0xFFFFFFFF);
        z.angle = -14;
        dreams.push(z);
    }
    for (i in 0...25) meters.push(block(471+i*11,548,7,44,i%3==0 ? hot : cyan));
    block(0,663,1280,57,0xF5090710);
    label(24,678,251,22,"[ESC] VOLVER",0xFFFFFFFF);
    label(344,678,521,22,songs.length>1 ? "ARRIBA/ABAJO  PISTA   < >  DIFICULTAD" : "[<] [>] DIFICULTAD",gold);
    label(947,675,310,26,"[ENTER] JUGAR",cyan);
    refreshSong();
}

function refreshSong() {
    if (curSong == null) return;
    previousSong = curSelected;
    previousDiff = curDifficulty;
    var mode = curDifficulties[curDifficulty].toUpperCase();
    modeText.text = mode;
    modeText.color = mode=="HARD" ? hot : gold;
    var title = curSong.displayName;
    var parts = title.split(" ft. ");
    songTitle.size = Std.int(Math.min(34, 640 / Math.max(1,parts[0].length)));
    songTitle.text = parts[0].toUpperCase();
    artistText.text = parts.length>1 ? "ft. "+parts[1] : "ARTISTCATTY";
    bpmText.text = Math.round(curSong.bpm)+" BPM";
    orderText.text = "PISTA  " + (curSelected+1) + " / " + songs.length;
    upSong.text = curSelected>0 ? songs[curSelected-1].displayName : "";
    downSong.text = curSelected+1<songs.length ? songs[curSelected+1].displayName : "";
    face.loadGraphic(Paths.image("icons/"+curSong.icon+"/icon"),true,150,150);
    face.setGraphicSize(116,116);
    face.updateHitbox();
    face.antialiasing = true;
    slide = 30;
}

function postUpdate(elapsed) {
    if (curSong == null) return;
    if (curSelected!=previousSong || curDifficulty!=previousDiff) refreshSong();
    var score = Std.string(Math.round(lerpScore));
    while (score.length < 7) score = "0"+score;
    if (bestText.text!=score) bestText.text = score;
    clockTime += elapsed;
    for (i in 0...dreams.length) {
        var phase = (clockTime*0.44+i/3) % 1;
        var z = dreams[i];
        z.alpha = Math.sin(phase*Math.PI);
        z.x = 903+phase*40+6*Math.sin(phase*Math.PI*2);
        z.y = 467-84*phase;
    }
    recordDisc.angle = (clockTime * 105) % 360;
    slide *= Math.exp(-elapsed*14);
    songPanel.x = 349+slide;
    songTitle.x = 429+slide;
    artistText.x = 432+slide;
    bpmText.x = 705+slide;
    face.x = 313+slide;
    face.y = 279+4*Math.sin(clockTime*curSong.bpm*Math.PI/30);
    for (i in 0...meters.length) {
        var bar = meters[i];
        bar.scale.y = 0.19+0.4*Math.abs(Math.sin(i*0.67+clockTime*4))+0.4*Math.abs(Math.cos(i*0.4-clockTime*curSong.bpm*Math.PI/60));
        bar.y = 548+(1-bar.scale.y)*22;
    }
}
