// Run from the repository root with Node.js and FFmpeg.
const fs = require('node:fs');
const {execFileSync} = require('node:child_process');
const root = 'engine/mods/ArtistCatty';
const src = 'contenidofnfartistcatty';
const out = root+'/images/characters';
const ff = (args, input) => execFileSync('ffmpeg',['-v','error','-y',...args],{input,maxBuffer:128*1024*1024});
const raw = (w,h) => ['-f','rawvideo','-pixel_format','rgba','-video_size',w+'x'+h,'-framerate','10','-i','pipe:0'];
function png(name,w,h,buf) {
  ff([...raw(w,h),'-frames:v','1',out+'/'+name+'.png'],buf);
}
function clip(data,stride,x,y,w,h){
  const result=Buffer.alloc(w*h*4);
  for(let r=0;r<h;r++){
    const start=((y+r)*stride+x)*4;
    data.copy(result,r*w*4,start,start+w*4);
  }
  return result;
}
function atlas(name,w,h,cols,frames){
  const width=(w+4)*cols,height=(h+4)*Math.ceil(frames.length/cols);
  const sheet=Buffer.alloc(width*height*4);
  const tags=frames.map(({id,buf},i)=>{
    const x=2+i%cols*(w+4),y=2+Math.floor(i/cols)*(h+4);
    for(let j=0;j<h;j++)buf.copy(sheet,((y+j)*width+x)*4,j*w*4,(j+1)*w*4);
    return '  <SubTexture name="'+id+'" x="'+x+'" y="'+y+'" width="'+w+'" height="'+h+'"/>';
  });
  png(name,width,height,sheet);
  fs.writeFileSync(out+'/'+name+'.xml','<TextureAtlas imagePath="'+name+'.png">\n'+tags.join('\n')+'\n</TextureAtlas>\n');
}
// A fixed canvas keeps feet and microphones aligned, with 8 columns under 4096 px.
const w=504,h=432;
function cleanMatte(buf,w,h){
  const size=w*h;
  const original=Buffer.from(buf);
  const around=[-w-1,-w,-w+1,-1,1,w-1,w,w+1];
  for(let i=0;i<size;i++){
    const p=i*4;
    if(!original[p+3]){buf.writeUInt32LE(0,p);continue;}
    const light=Math.min(original[p],original[p+1],original[p+2]);
    if(light<42)continue;
    let edge=false, dark=255;
    for(const d of around){
      const j=(i+d)*4;
      if(!original[j+3])edge=true;
      else dark=Math.min(dark,Math.max(original[j],original[j+1],original[j+2]));
    }
    if(!edge)continue;
    // Undo white blending on antialiased outlines, keeping coloured fire and smoke.
    if(light>225){buf.writeUInt32LE(0,p);continue;}
    if(dark>135)continue;
    const white=Math.max(0,light-25);
    const alpha=1-white/255;
    for(let c=0;c<3;c++)buf[p+c]=Math.min(255,Math.round((original[p+c]-white)/alpha));
    buf[p+3]=Math.round(255*alpha);
  }
}
function moves(name,x,y,width,height,sourceWidth=640){
  const path=src+'/'+name+'.gif';
  const info=JSON.parse(execFileSync('ffprobe',['-v','error','-show_streams','-of','json',path])).streams[0];
  const resize=x===undefined;
  const stride=resize?1280:sourceWidth,rows=stride*9/16;
  if(info.width!==stride || info.height!==rows || Number(info.nb_frames)!==30)
    throw Error(name+': unexpected dimensions or frame count');
  // Scale the transparent GIF in premultiplied colour to prevent white fringes.
  const filter=resize?['-vf','crop=840:720:220:0,format=gbrap,premultiply=inplace=1,scale=504:432:flags=area,unpremultiply=inplace=1']:[];
  const data=ff(['-i',path,...filter,'-fps_mode','passthrough','-pix_fmt','rgba','-f','rawvideo','pipe:1']);
  const bytes=resize?w*h*4:stride*rows*4;
  if(data.length!==bytes*30)throw Error('Incomplete GIF: '+name);
  return Array.from({length:30},(_,i)=>{
    const buf=resize?data.subarray(i*bytes,(i+1)*bytes):clip(data,stride,x,i*rows+y,width,height);
    if(stride===640)cleanMatte(buf,width,height);
    let visible=0;
    for(let a=3;a<buf.length;a+=4)if(buf[a])visible++;
    if(!visible || visible===buf.length/4)throw Error(name+': check transparency of frame '+i);
    return buf;
  });
}
const miss=moves('Artistcatty_fallos_bordes_delgados_HD');
for(const player of [true,false]){
  const name=player?'catty':'devil';
  const frames=moves(player?'Artistcatty_movimientos_bordes_delgados_HD':'Diablo_cabeceo_suave_HD');
  const cuts=player?[0,6,10,16,20,26,30]:[0,6,12,18,24,30];
  const anims=[],entries=[];
  function add(action,images){
    const fps = (player || action === 'idle') ? 10 : 16;
    const prefix=action+'_';
    images.forEach((buf,i)=>entries.push({buf,id:prefix+String(i).padStart(4,'0')}));
    anims.push('  <anim name="'+action+'" anim="'+prefix+'" fps="'+fps+'" loop="'+(action==='idle')+'"/>');
  }
  const actions=['idle','singLEFT','singDOWN','singUP','singRIGHT'];
  if(player)actions.push('hey');
  actions.forEach((a,i)=>add(a,frames.slice(cuts[i],cuts[i+1])));
  if(player){
    ['LEFT','DOWN','UP','RIGHT'].forEach((dir,i)=>add('sing'+dir+'miss',miss.slice(cuts[i+1],cuts[i+2])));
    add('scared',miss.slice(0,6));
    add('heyMiss',miss.slice(26));
  }
  atlas(name,w,h,player?8:6,entries);
  // HealthIcon: neutral, losing, winning.
  const expressions=player
    ? [[frames[0],202,119,65,60],[miss[12],188,149,75,68],[frames[27],195,104,65,61]]
    : [[frames[0],201,72,58,57],[frames[12],162,138,56,65],[frames[27],252,74,64,52]];
  const strip=Buffer.alloc(450*150*4);
  expressions.forEach(([frame,cx,cy,rx,ry],index)=>{
    for(let y=-ry;y<=ry;y++)for(let x=-rx;x<=rx;x++){
      if(y>ry*0.53 && (x/rx)**2+((y/ry-0.53)/0.47)**2>1)continue;
      if(!player && y>17 && x>22 && x>65-y*0.85)continue;
      // Exclude the microphone and flames at the edge of the new portraits.
      if(!player && index===1 && y>38 && x< -10)continue;
      if(!player && index===2 && ((x< -60 && y>12) || (x>0 && y>36)))continue;
      const from=(Math.round((cy+y)*1.2)*w+Math.round((cx+x)*1.2))*4;
      const to=((75+y)*450+150*index+75+x)*4;
      strip.writeUInt32LE(frame.readUInt32LE(from),to);
    }
  });
  const folder=root+'/images/icons/'+name;
  fs.mkdirSync(folder,{recursive:true});
  ff([...raw(450,150),'-frames:v','1',folder+'/icon.png'],strip);
  fs.writeFileSync(folder+'/data.xml','<icon facing="'+(player?'left':'right')+'" scale="0.88" />\n');
  const color=player?'#47DFFA':'#FF3858';
  const xml='<!DOCTYPE codename-engine-character>\n<character sprite="'+name+'" scale="'+(player?'1.216667':'1.30')+'" icon="'+name+'" color="'+color+'" isPlayer="'+player+'" flipX="'+player+'">\n';
  fs.writeFileSync(root+'/data/characters/'+name+'.xml',xml+anims.join('\n')+'\n</character>\n');
}
for(const [id,source,x,y,width,height,sourceWidth] of [
  ['rolo','rolodemiefnfsecondary',200,30,240,280],
  ['vanni','Vanni_cabeceo_sutil_HD',480,80,340,600,1280]
]){
  const frames=moves(source,x,y,width,height,sourceWidth);
  atlas(id,width,height,6,frames.map((buf,i)=>({id:'idle_'+String(i).padStart(4,'0'),buf})));
}
ff(['-i',src+'/backgroundfnf.png','-frames:v','1',out+'/room.png']);
fs.mkdirSync(root+'/images/menus/artistcatty',{recursive:true});
for (const id of ['portada','pantalladecarga']) {
  ff(['-i',src+'/'+id+'.png','-frames:v','1',root+'/images/menus/artistcatty/'+id+'.png']);
}
ff(['-i',src+'/paraponercreditos.jpg','-frames:v','1',root+'/images/menus/artistcatty/creditos.png']);
const defeat=moves('Artistcatty_GameOver_HD');
atlas('catty-gameover',w,h,6,defeat.map((buf,i)=>({id:'fall_'+String(i).padStart(4,'0'),buf})));
