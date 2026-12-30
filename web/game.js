// Last Bar: drawing, sound, controls and the order of play. Copyright (c) 2026 Shahal806. MIT licence.
{
const $=id=>document.getElementById(id),W=160,H=120,OX=4,OY=15;
const ctx=$('c').getContext('2d'),low=document.createElement('canvas');low.width=W;low.height=H;
const lx=low.getContext('2d'),img=lx.createImageData(W,H),out=new Uint32Array(img.data.buffer),buf=new Uint8Array(W*H);
const INK=['1b1230','5b4688','f6dfa4','e5484d'].map(h=>{const n=parseInt(h,16);return (255<<24|(n&255)<<16|(n&0xff00)|n>>16)>>>0});
const BAYER=[0,8,2,10,12,4,14,6,3,11,1,9,15,7,13,5].map(v=>(v+.5)/16);
const calm=matchMedia('(prefers-reduced-motion:reduce)');
const GLYPH={A:'010101111101101',B:'110101110101110',C:'011100100100011',D:'110101101101110',E:'111100110100111',F:'111100110100100',G:'011100101101011',H:'101101111101101',L:'100100100100111',R:'110101110101101',S:'011100010001110',T:'111010010010010',U:'101101101101111'};
const TENS={'-':'000000111000000',0:'010101101101010',1:'010110010010111',2:'110001010100111',3:'110001010001110',4:'101101111001001',5:'111100110001110',6:'011100111101111',7:'111001010010010',8:'111101111101111',9:'111101111001110'};
const put=(x,y,c)=>{x|=0;y|=0;if(x>=0&&y>=0&&x<W&&y<H)buf[y*W+x]=c};
const rect=(x,y,w,h,c)=>{for(let j=0;j<h;j++)for(let i=0;i<w;i++)put(x+i,y+j,c)};
function word(t,y,k,c){let x=Math.round((W-(t.length*4-1)*k)/2);
  for(const ch of t){const g=GLYPH[ch];if(g)for(let i=0;i<15;i++)if(g[i]==='1')rect(x+i%3*k,y+(i/3|0)*k,k,k,c);x+=4*k}}
const sprite=(rows,x,y,map)=>rows.forEach((r,j)=>[...r].forEach((ch,i)=>{if(map[ch]!==undefined)put(x+i,y+j,map[ch])}));
const HERO=['.oooo.','oooooo','oeooeo','oooooo','.oooo.','.o..o.'];
const THING=['r..rr..r','.rrrrrr.','rrerrerr','rrrrrrrr','rnrnrnrr','rrrrrrrr','r.rr.r.r'];
const PLUG=['.o..o.','.o..o.','oooooo','oooooo','.oooo.','..oo..','..oo..'];

let run=newRun(),mode='title',clock=0,beat=0,pulse=0,shake=0,endAt=0,played=1,next=1,open=1,best=Array(LEVELS).fill(0),room=-1,seen=false,litFor=0,hits=0,ouch=0;
try{seen=localStorage.getItem('lastbar.lessons')==='1';const k=JSON.parse(localStorage.getItem('lastbar.levels')||'{}');open=next=Math.max(1,Math.min(LEVELS,Math.floor(+k.open)||1));best=best.map((_,i)=>Math.max(0,Math.min(100,Math.floor(+k.best?.[i])||0)))}catch{}
const glow=new Float32Array(W*H);

function castLight(cx,cy,range){
  const next=new Float32Array(W*H);
  for(let a=0;a<720;a++){const c=Math.cos(a*Math.PI/360),s=Math.sin(a*Math.PI/360);let deep=0;
    for(let r=0;r<range;r+=.7){const x=cx+c*r|0,y=cy+s*r|0,tx=(x-OX)>>3,ty=(y-OY)>>3;
      if(x<OX||y<OY||tx>=T.W||ty>=T.H)break;
      const v=1-r/range,i=y*W+x;if(v>next[i])next[i]=v;
      if(run.g[at(tx,ty)]&&++deep>7)break}}
  return next;
}
function draw(dt){
  buf.fill(0);
  const s=run,k=s.move?s.move.k:1,fx=s.move?s.move.x:s.p.x,fy=s.move?s.move.y:s.p.y;
  const hx=OX+(fx+(s.p.x-fx)*k)*8+4,hy=OY+(fy+(s.p.y-fy)*k)*8+4;
  let lamp=null;
  if(mode==='title')lamp=calm.matches?castLight(80,96,44):castLight(80+56*Math.sin(clock*.7),76+34*Math.sin(clock*1.1),40);
  else if(mode==='play'&&s.lit)lamp=castLight(hx,hy,s.t.range*(calm.matches?1:.97+.03*Math.sin(clock*31)));
  if(mode==='play'&&room>=0&&ROOMS[room].free){lamp=new Float32Array(W*H);
    for(let y=0;y<T.H;y++)for(let x=0;x<T.W;x++){let near=false;for(let j=-1;j<2;j++)for(let i=-1;i<2;i++)if(s.g[at(x+i,y+j)]===0)near=true;
      if(near)for(let j=0;j<8;j++)lamp.fill(1,(OY+y*8+j)*W+OX+x*8,(OY+y*8+j)*W+OX+x*8+8)}}
  const fade=Math.exp(-dt*6);
  for(let i=0;i<glow.length;i++)glow[i]=lamp?lamp[i]:glow[i]*fade;
  const shown=mode==='over';
  for(let y=OY;y<OY+T.H*8;y++)for(let x=OX;x<OX+T.W*8;x++){
    const tx=(x-OX)>>3,ty=(y-OY)>>3,wall=s.g[at(tx,ty)],v=glow[y*W+x]*2.1,b=BAYER[(y&3)*4+(x&3)];
    if(wall){const seam=((y-OY)&3)===3||((x-OX+((y-OY)&4))&7)===7;
      if(shown||(v>b&&!(seam&&v>.5)))buf[y*W+x]=1}
    else if(!shown&&v>b)buf[y*W+x]=2}
  if(shown)for(const [x,y] of s.trail)rect(OX+x*8+3,OY+y*8+3,2,2,2);
  const lamped=(x,y)=>glow[(y|0)*W+(x|0)]>.12;
  // charger: its lamp blinks even in the dark
  const gx=OX+s.goal.x*8,gy=OY+s.goal.y*8;
  if(s.free&&mode==='play'&&clock%1>.55);else if(shown||lamped(gx+4,gy+4))sprite(PLUG,gx+1,gy,{o:shown?2:0});
  else if(mode==='play'&&clock%1<.55)rect(gx+3,gy+3,2,2,2);
  if(mode!=='title'){
    const mk=Math.min(1,s.stride/.18),mx=OX+(s.m.px+(s.m.x-s.m.px)*mk)*8,my=OY+(s.m.py+(s.m.y-s.m.py)*mk)*8;
    if(s.alone);else if(shown||lamped(mx+4,my+4))sprite(THING,mx,my,{r:3,e:2,n:0});
    else if(s.lit||s.heard>0||(s.stride<.5&&run.trail.length>1)){rect(mx+2,my+2,1,2,3);rect(mx+5,my+2,1,2,3)}
    const seen=glow[(hy|0)*W+(hx|0)]>.4;
    if(s.over!=='caught')sprite(HERO,hx-3,hy-3,shown?{o:2,e:0}:seen?{o:0,e:2}:{e:2});
    if(ouch>0)[...('-'+s.t.knock)].forEach((c,i)=>{const g=TENS[c],y=Math.max(16,hy-12-(.8-ouch)*6);for(let n=0;n<15;n++)if(g[n]==='1')put(Math.min(W-13,hx+4)+i*4+n%3,y+(n/3|0),3)});
    if(mode==='play'&&room===0&&s.trail.length<4){rect(20,86,30,10,2);rect(30,76,10,30,2);if(calm.matches||clock%1<.6)rect(43,89,4,4,3)}
    if(mode==='play'&&room===1&&!litFor&&(calm.matches||clock%1<.6)){const x=hx-5,y=hy-18;rect(x+2,y,6,10,3);rect(x,y+2,10,6,3);rect(x+4,y+3,2,4,2)}
  }
  if(mode==='title'){rect(10,34,140,32,0);word('LAST BAR',40,4,2)}
  else if(shown&&s.over)word({won:'CHARGED',flat:'FLAT',caught:'CAUGHT'}[s.over],2,2,s.over==='won'?2:3);
  else{ // the battery is the whole interface
    const low=s.charge<=25,edge=pulse>0?3:1;
    rect(4,2,148,10,edge);rect(152,5,3,4,edge);rect(5,3,146,8,0);
    for(let n=0;n<4;n++){const w=Math.round(Math.max(0,Math.min(1,s.charge/25-n))*34);
      if(w&&!(low&&!calm.matches&&clock%.5>.38))rect(6+n*36,4,w,6,low?3:2)}
  }
  for(let i=0;i<buf.length;i++)out[i]=INK[buf[i]];
  lx.putImageData(img,0,0);ctx.imageSmoothingEnabled=false;ctx.fillStyle='#1b1230';ctx.fillRect(0,0,640,480);
  const j=shake>0&&!calm.matches?(Math.random()<.5?-4:4):0;ctx.drawImage(low,j,0,640,480);
}

// ---- sound ----
let ac,noise,hum,sound=true;
function wake(){
  if(!ac)try{ac=new (window.AudioContext||window.webkitAudioContext)();
    noise=ac.createBuffer(1,ac.sampleRate*.3,ac.sampleRate);const d=noise.getChannelData(0);for(let i=0;i<d.length;i++)d[i]=Math.random()*2-1;
    hum=ac.createGain();hum.gain.value=0;hum.connect(ac.destination);
    for(const f of[100,201]){const o=ac.createOscillator();o.type='triangle';o.frequency.value=f;o.connect(hum);o.start()}
  }catch{ac=null}
  if(ac&&ac.state==='suspended')ac.resume().catch(()=>{});
}
function tone(f,to,len,vol,type='sine',wait=0){if(!ac||!sound)return;const t=ac.currentTime+wait,o=ac.createOscillator(),g=ac.createGain();
  o.type=type;o.frequency.setValueAtTime(f,t);o.frequency.exponentialRampToValueAtTime(to,t+len);g.gain.setValueAtTime(vol,t);g.gain.exponentialRampToValueAtTime(.001,t+len);o.connect(g).connect(ac.destination);o.start(t);o.stop(t+len)}
function hiss(freq,len,vol){if(!ac||!sound)return;const t=ac.currentTime,n=ac.createBufferSource(),f=ac.createBiquadFilter(),g=ac.createGain();
  n.buffer=noise;f.type='lowpass';f.frequency.value=freq;g.gain.setValueAtTime(vol,t);g.gain.exponentialRampToValueAtTime(.001,t+len);n.connect(f).connect(g).connect(ac.destination);n.start(t);n.stop(t+len)}
const SFX={step:()=>hiss(700+Math.random()*300,.06,.16),knock:()=>{tone(120,45,.16,.5);hiss(400,.1,.4);shake=.12;try{navigator.vibrate?.(35)}catch{}},
  creep:()=>hiss(1800,.12,.07),won:()=>[392,523,659,784].forEach((f,i)=>tone(f,f,.22,.16,'square',i*.09)),
  flat:()=>tone(300,40,.9,.3,'triangle'),caught:()=>{tone(700,60,.6,.3,'sawtooth');hiss(3000,.3,.4);shake=.3}};

// ---- input ----
const held=[],KEYS={ArrowUp:[0,-1],w:[0,-1],ArrowRight:[1,0],d:[1,0],ArrowDown:[0,1],s:[0,1],ArrowLeft:[-1,0],a:[-1,0]};
let flash=false,tapped=null,lightKey=false,lightTouch=false,lightPad=false,padDir=null,joyDir=null,wasLight=false,armed=true;
const press=(id,d)=>{if(!held.some(h=>h.id===id)){held.unshift({id,d});tapped=d}};
const lift=id=>{const i=held.findIndex(h=>h.id===id);if(i>=0)held.splice(i,1)};
const keyOf=e=>e.key.length===1?e.key.toLowerCase():e.key;
addEventListener('keydown',e=>{if(e.ctrlKey||e.metaKey||e.altKey)return;const k=keyOf(e);
  if(KEYS[k]){e.preventDefault();wake();if(!e.repeat)press(k,KEYS[k])}
  else if((k===' '&&!e.target.closest?.('button:not(#light)'))||(k==='Enter'&&e.target.id==='light')){e.preventDefault();wake();lightKey=flash=true}});
addEventListener('keyup',e=>{const k=keyOf(e);if(KEYS[k])lift(k);if(k===' '||k==='Enter')lightKey=false});
function letGo(){flash=false;held.length=0;tapped=null;lightKey=lightTouch=false;padDir=joyDir=null;$('pad').dataset.d=''}
addEventListener('blur',letGo);document.addEventListener('visibilitychange',()=>document.hidden&&letGo());
const pad=$('pad');
function releasePad(){lift('pad');padDir=null;pad.dataset.d=''}
function aim(e){const r=pad.getBoundingClientRect(),x=e.clientX-r.left-r.width/2,y=e.clientY-r.top-r.height/2;
  if(Math.hypot(x,y)<14)return releasePad();
  const d=Math.abs(x)>Math.abs(y)?[Math.sign(x),0]:[0,Math.sign(y)];
  if(padDir!==d.join()){padDir=d.join();lift('pad');press('pad',d);pad.dataset.d=padDir}}
pad.addEventListener('pointerdown',e=>{e.preventDefault();wake();pad.setPointerCapture(e.pointerId);aim(e)});
pad.addEventListener('pointermove',e=>{if(pad.hasPointerCapture(e.pointerId))aim(e)});
for(const t of['pointerup','pointercancel','lostpointercapture'])pad.addEventListener(t,releasePad);
const lb=$('light');
lb.addEventListener('pointerdown',e=>{e.preventDefault();wake();lb.setPointerCapture(e.pointerId);lightTouch=flash=true});
for(const t of['pointerup','pointercancel','lostpointercapture'])lb.addEventListener(t,()=>lightTouch=false);
document.querySelector('.unit').addEventListener('contextmenu',e=>e.preventDefault());
let stick=null;
function readStick(x,y){ // on at half tilt, off at a third, and steady near a diagonal
  let ax=Math.abs(x),ay=Math.abs(y);
  if(Math.max(ax,ay)<=(stick?.35:.5))return stick=null;
  if(stick)stick[0]?ax+=.15:ay+=.15;
  return stick=ax>ay?[Math.sign(x),0]:[0,Math.sign(y)];
}
function readPad(){let g=null;try{const all=[...navigator.getGamepads()].filter(Boolean);g=all.find(p=>p.buttons.some(b=>b.pressed)||Math.abs(p.axes[0])>.5||Math.abs(p.axes[1])>.5)||all[0]}catch{}
  if(!g){lightPad=false;stick=null;if(joyDir){joyDir=null;lift('joy')}return}
  const b=i=>g.buttons[i]?.pressed,x=g.axes[0]||0,y=g.axes[1]||0;
  const s=readStick(x,y),d=b(12)?[0,-1]:b(13)?[0,1]:b(14)?[-1,0]:b(15)?[1,0]:s,k=d&&d.join();
  if(k!==joyDir){joyDir=k;lift('joy');if(d)press('joy',d)}
  lightPad=!!(b(0)||b(1))}

// ---- flow ----
const say=t=>$('say').textContent=t;
function reset(next){run=next;mode='play';glow.fill(0);beat=litFor=hits=ouch=0;tapped=null;armed=false;
  $('teach').textContent=room>=0?'Skip lessons':'How to play';$('pad').classList.toggle('hint',room===0);$('light').classList.toggle('hint',room===1)}
function begin(){room=-1;played=next;reset(newRun(Math.random,level(played)));levels();say(`Level ${played}. Find the blinking charger.`)}
function levels(){$('lv').textContent=`Level ${next}`;$('down').disabled=next<=1;$('up').disabled=next>=open}
for(const [id,d] of[['down',-1],['up',1]])$(id).addEventListener('click',e=>{wake();learned();next=Math.max(1,Math.min(open,next+d));begin();e.currentTarget.blur()});
levels();
function learn(i){room=i;reset(roomRun(i));say(`Lesson ${i+1} of ${ROOMS.length}. ${ROOMS[i].say}`)}
function learned(){seen=true;try{localStorage.setItem('lastbar.lessons','1')}catch{}}
$('teach').addEventListener('click',e=>{wake();if(room>=0){learned();begin()}else learn(0);e.currentTarget.blur()});
function why(){return run.over==='flat'?`The battery died. Light on for ${litFor.toFixed(1)} seconds, ${hits} wall ${hits===1?'hit':'hits'}.`:{light:'It reached you while your light was on.',noise:'It heard you hit a wall and found you.',walked:'You walked into it.'}[run.how]}
function finish(){mode='over';endAt=clock;if(room>=0){say(run.over==='won'?(room<ROOMS.length-1?'Good. Next lesson.':"That's all of it. Now a real maze."):why()+' Same lesson again.');return}const left=Math.max(1,Math.round(run.charge));
  if(run.over==='won'){const top=left>best[played-1];if(top)best[played-1]=left;next=Math.min(LEVELS,played+1);open=Math.max(open,next);
    try{localStorage.setItem('lastbar.levels',JSON.stringify({open,best}))}catch{}levels();
    say(`Level ${played} done with ${left}% left. ${top?"That's your best.":`Your best is ${best[played-1]}%.`} `+(played<LEVELS?`Press Light for level ${next}.`:'That was the last level. Press Light to play it again.'))}
  else say(why()+` Press Light to try level ${played} again.`)}
$('new').addEventListener('click',e=>{wake();learned();begin();e.currentTarget.blur()});
$('snd').addEventListener('click',e=>{sound=!sound;wake();e.currentTarget.textContent=sound?'Sound on':'Sound off';e.currentTarget.setAttribute('aria-pressed',sound);e.currentTarget.blur()});
function frame(dt){
  clock+=dt;pulse-=dt;shake-=dt;ouch-=dt;readPad();
  const light=lightKey||lightTouch||lightPad||flash;flash=false;
  lb.classList.toggle('on',light);
  if(!light)armed=true;
  if(mode==='over'&&room>=0){if(clock-endAt>(run.over==='won'?1.1:2.2)){
    if(run.over!=='won')learn(room);else if(room<ROOMS.length-1)learn(room+1);else{learned();begin()}armed=true;}}
  else if(mode!=='play'){if(light&&!wasLight&&(mode==='title'||clock-endAt>.6)){if(seen)begin();else learn(0)}}
  else{
    const dirs=held.map(h=>h.d);if(!dirs.length&&tapped)dirs.push(tapped);
    const idle=!run.move||run.move.k+dt/T.step>=1;
    tick(run,dt,{dirs,light:light&&armed&&!run.free});if(run.lit)litFor+=dt;if(idle)tapped=null;
    const far=distances(run.g,run.p.x,run.p.y)[at(run.m.x,run.m.y)];
    beat-=dt;if(far>=0&&far<=12&&beat<=0){beat=.32+far*.07;pulse=.12;tone(62,38,.13,.75*(1-far/14));tone(55,34,.13,.5*(1-far/14),'sine',.15)}
    for(const e of run.events.splice(0)){SFX[e]?.();if(e==='knock'&&!run.lit&&!run.free){hits++;ouch=.8}}
    if(run.over)finish();
  }
  wasLight=light;
  if(hum)hum.gain.setTargetAtTime(sound&&mode==='play'&&run.lit?.035:0,ac.currentTime,.03);
  draw(dt);
}
let last=performance.now();
requestAnimationFrame(function loop(t){const dt=Math.min(.05,Math.max(0,(t-last)/1000));last=t;frame(dt);requestAnimationFrame(loop)});
}
