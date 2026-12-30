// Run from the repository root with Node.js and FFmpeg.
const fs = require('node:fs');
const {execFileSync} = require('node:child_process');
const root = 'engine/mods/ArtistCatty';
const src = 'contenidofnfartistcatty';
const out = root+'/images/characters';
const ff = (args, input) => execFileSync('ffmpeg',['-v','error','-y',...args],{input,maxBuffer:128*1024*1024});
const decode = path => ff(['-i',path,'-pix_fmt','rgba','-f','rawvideo','pipe:1']);
const raw = (w,h) => ['-f','rawvideo','-pixel_format','rgba','-video_size',w+'x'+h,'-framerate','10','-i','pipe:0'];
function png(name,w,h,buf) {
  ff([...raw(w,h),'-frames:v','1',out+'/'+name+'.png'],buf);
}
function clip(data,stride,x,y,w,h,mirror=false){
  const result=Buffer.alloc(w*h*4);
  for(let r=0;r<h;r++){
    const start=((y+r)*stride+x)*4;
    data.copy(result,r*w*4,start,start+w*4);
  }

  if(mirror){
    for(let i=0;i<h;i++)for(let j=0;j<w/2;j++){
      const a=(i*w+j)*4,b=(i*w+w-j-1)*4;
      const pixel=result.readUInt32LE(a);
      result.writeUInt32LE(result.readUInt32LE(b),a);
      result.writeUInt32LE(pixel,b);
    }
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
const w=420,h=360;
// Build an exterior matte for each animation frame. Interior highlights stay opaque.
function cleanMatte(buf,w,h,whiteBackground){
  const size=w*h, queue=new Int32Array(size), visited=new Uint8Array(size);
  let tail=0;
  function visit(i){
    if(visited[i])return;
    visited[i]=1;
    const p=i*4;
    if(buf[p+3] && Math.min(buf[p],buf[p+1],buf[p+2])<218)return;
    buf.writeUInt32LE(0,p);
    queue[tail++]=i;
  }
  if(whiteBackground){
    for(let x=0;x<w;x++){visit(x);visit(size-w+x);}
    for(let y=0;y<h;y++){visit(y*w);visit(y*w+w-1);}
    for(let k=0;k<tail;k++){
      const i=queue[k];
      if(i%w)visit(i-1);
      if(i%w<w-1)visit(i+1);
      if(i>=w)visit(i-w);
      if(i<size-w)visit(i+w);
    }
  }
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
    if(dark>135 && !whiteBackground)continue;
    const white=Math.max(0,light-25);
    const alpha=1-white/255;
    for(let c=0;c<3;c++)buf[p+c]=Math.min(255,Math.round((original[p+c]-white)/alpha));
    buf[p+3]=Math.round(255*alpha);
  }
  // Discard isolated, faint remnants of the matte, keeping ink and impact lines.
  if(!whiteBackground)return;
  visited.fill(0);
  for(let start=0;start<size;start++){
    if(visited[start] || !buf[start*4+3])continue;
    tail=1;
    queue[0]=start;
    visited[start]=1;
    let opaque=0;
    for(let k=0;k<tail;k++){
      const i=queue[k];
      if(buf[i*4+3]>185)opaque++;
      for(const d of around){
        const j=i+d;
        if(!visited[j] && buf[j*4+3]){
          queue[tail++]=j;
          visited[j]=1;
        }
      }
    }
    if(opaque<3 || tail<8){
      for(let k=0;k<tail;k++)buf.writeUInt32LE(0,queue[k]*4);
    }
  }
}
function moves(name,x=110,y=0,width=w,height=h){
  const path=src+'/'+name+'.gif';
  const info=JSON.parse(execFileSync('ffprobe',['-v','error','-show_streams','-of','json',path])).streams[0];
  const count=Number(info.nb_frames);
  if(info.width!==640 || info.height!==360 || count!==30)
    throw Error(name+": expected 640x360, 30 frames");
  const data=ff(['-i',path,'-fps_mode','passthrough','-pix_fmt','rgba','-f','rawvideo','pipe:1']);
  if(data.length!==640*360*count*4) throw Error('Incomplete GIF: '+name);
  return Array.from({length:count},(_,i)=>{
    // LEFT and DOWN already face Catty.
    const flip=name==='diablofnfmoves' && (i<5||i>=15);
    const buf=clip(data,640,x,i*360+y,width,height,flip);
    cleanMatte(buf,width,height,name==='artistcattyconfondo');
    let visible=0;
    for(let a=3;a<buf.length;a+=4)if(buf[a])visible++;
    if(!visible || visible===width*height)throw Error(name+': check transparency of frame '+i);
    return buf;
  });
}
const miss=moves('artistcattyconfondo');
for(const player of [true,false]){
  const name=player?'catty':'devil';
  const frames=moves(player?'artistcattyfnfmoves':'diablofnfmoves');
  const cuts=player?[0,6,10,16,20,26,30]:[0,5,10,15,21,25,30];
  const anims=[],entries=[];
  function add(action,images){
    const prefix=action+'_';
    images.forEach((buf,i)=>entries.push({buf,id:prefix+String(i).padStart(4,'0')}));
    anims.push('  <anim name="'+action+'" anim="'+prefix+'" fps="10" loop="'+(action==='idle')+'"/>');
  }
  ['idle','singLEFT','singDOWN','singUP','singRIGHT','hey'].forEach((a,i)=>add(a,frames.slice(cuts[i],cuts[i+1])));
  if(player){
    const poses=[miss.slice(2,10),miss.slice(10,17),miss.slice(17,23),miss.slice(23)];
    ['LEFT','DOWN','UP','RIGHT'].forEach((dir,i)=>add('sing'+dir+'miss',poses[i]));
  }
  atlas(name,w,h,player?8:6,entries);
  // HealthIcon: neutral, losing, winning.
  const expressions=player
    ? [[frames[0],202,119,65,60],[miss[14],197,143,75,62],[frames[27],195,104,65,61]]
    : [[frames[0],216,75,51,57],[frames[12],173,125,49,57],[frames[27],242,77,53,57]];
  const strip=Buffer.alloc(450*150*4);
  expressions.forEach(([frame,cx,cy,rx,ry],index)=>{
    for(let y=-ry;y<=ry;y++)for(let x=-rx;x<=rx;x++){
      if(y>ry*0.53 && (x/rx)**2+((y/ry-0.53)/0.47)**2>1)continue;
      if(!player && y>17 && x>20 && x>52-y*0.8)continue;
      const from=((cy+y)*w+cx+x)*4;
      const to=((75+y)*450+150*index+75+x)*4;
      strip.writeUInt32LE(frame.readUInt32LE(from),to);
    }
  });
  const folder=root+'/images/icons/'+name;
  fs.mkdirSync(folder,{recursive:true});
  ff([...raw(450,150),'-frames:v','1',folder+'/icon.png'],strip);
  fs.writeFileSync(folder+'/data.xml','<icon facing="'+(player?'left':'right')+'" scale="0.88" />\n');
  const color=player?'#47DFFA':'#FF3858';
  const xml='<!DOCTYPE codename-engine-character>\n<character sprite="'+name+'" scale="'+(player?'1.46':'1.40')+'" icon="'+name+'" color="'+color+'" isPlayer="'+player+'" flipX="'+player+'">\n';
  fs.writeFileSync(root+'/data/characters/'+name+'.xml',xml+anims.join('\n')+'\n</character>\n');
}
for(const [id,source,x,y,width,height] of [
  ['rolo','rolodemiefnfsecondary',200,30,240,280],
  ['vanni','vannifnfsecondary',240,40,170,300]
]){
  const frames=moves(source,x,y,width,height);
  atlas(id,width,height,6,frames.map((buf,i)=>({id:'idle_'+String(i).padStart(4,'0'),buf})));
}
ff(['-i',src+'/backgroundfnf.png','-frames:v','1',out+'/room.png']);
fs.mkdirSync(root+'/images/menus/artistcatty',{recursive:true});
for (const id of ['portada','pantalladecarga']) {
  ff(['-i',src+'/'+id+'.png','-frames:v','1',root+'/images/menus/artistcatty/'+id+'.png']);
}
