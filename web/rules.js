// Last Bar: mazes, rules and lessons. Copyright (c) 2026 Shahal806. MIT licence.
// Game rules only: no drawing, no sound. Tuning numbers live in T.
const T={drain:10,knock:10,noise:4,burn:.25,step:.15,hunt:.35,W:19,H:13,range:44,near:26,far:42,blind:8,loops:.6};
// Ten levels: every number moves in a straight line from the first to the last.
const LEVELS=10;
function level(n){
  const mix=(a,b)=>a+(b-a)*(n-1)/9,whole=(a,b)=>Math.round(mix(a,b));
  return {...T,drain:mix(8,12.5),knock:whole(6,15),noise:whole(2,8),hunt:mix(.5,.25),range:whole(52,36),near:whole(22,34),far:whole(32,54),blind:whole(6,10)};
}
const DIRS=[[0,-1],[1,0],[0,1],[-1,0]];
const at=(x,y)=>y*T.W+x;

function distances(g,x,y,blocked=-1){
  const d=new Int16Array(T.W*T.H).fill(-1),q=[[x,y]];d[at(x,y)]=0;
  for(let i=0;i<q.length;i++){const [a,b]=q[i];
    for(const [dx,dy] of DIRS){const n=at(a+dx,b+dy);
      if(!g[n]&&d[n]<0&&n!==blocked){d[n]=d[at(a,b)]+1;q.push([a+dx,b+dy])}}}
  return d;
}
function carve(rng,t){
  const g=new Uint8Array(T.W*T.H).fill(1),pick=a=>a[Math.floor(rng()*a.length)];
  const inside=(x,y)=>x>0&&y>0&&x<T.W-1&&y<T.H-1,st=[[1,1]];g[at(1,1)]=0;
  while(st.length){const [x,y]=st[st.length-1];
    const o=DIRS.filter(([a,b])=>inside(x+2*a,y+2*b)&&g[at(x+2*a,y+2*b)]);
    if(!o.length){st.pop();continue}
    const [a,b]=pick(o);g[at(x+a,y+b)]=0;g[at(x+2*a,y+2*b)]=0;st.push([x+2*a,y+2*b])}
  // Open most dead ends so there is a way round the creature.
  for(let y=1;y<T.H;y+=2)for(let x=1;x<T.W;x+=2){
    const shut=DIRS.filter(([a,b])=>g[at(x+a,y+b)]);
    if(shut.length===3&&rng()<t.loops){const o=shut.filter(([a,b])=>inside(x+2*a,y+2*b));if(o.length){const [a,b]=pick(o);g[at(x+a,y+b)]=0}}}
  return g;
}
// Walls hit by a walker with perfect memory who never uses the light.
function gropeCost(g,p,goal){
  const known=new Uint8Array(g.length);let x=p.x,y=p.y,hits=0,d=null;
  for(let i=0;i<known.length;i++){const a=i%T.W,b=i/T.W|0;if(!a||!b||a===T.W-1||b===T.H-1||(a%2===0&&b%2===0))known[i]=1}
  for(let n=0;n<400&&(x!==goal.x||y!==goal.y);n++){
    d=d||distances(known,goal.x,goal.y);let best=null;
    for(const [a,b] of DIRS){const v=d[at(x+a,y+b)];if(v>=0&&(!best||v<best.v))best={v,a,b}}
    if(g[at(x+best.a,y+best.b)]){known[at(x+best.a,y+best.b)]=1;hits++;d=null}else{x+=best.a;y+=best.b}
  }
  return hits;
}
function newRun(rng=Math.random,t=T){
  for(;;){
    const g=carve(rng,t),p={x:1,y:T.H-2},goal={x:T.W-2,y:1},d=distances(g,p.x,p.y),end=at(goal.x,goal.y);
    if(d[end]<t.near||d[end]>t.far||gropeCost(g,p,goal)<t.blind)continue;
    // No single tile may be the only way through, or the creature could seal the maze.
    let ok=true;
    for(let c=goal,left=d[end]-1;left>0&&ok;left--){ // a tile like that is always on the shortest way
      const [a,b]=DIRS.find(([a,b])=>d[at(c.x+a,c.y+b)]===left);c={x:c.x+a,y:c.y+b};
      if(distances(g,p.x,p.y,at(c.x,c.y))[end]<0)ok=false}
    if(!ok)continue;
    const e=distances(g,goal.x,goal.y),spots=[];
    for(let y=1;y<T.H;y+=2)for(let x=1;x<T.W;x+=2)if(d[at(x,y)]>=14&&e[at(x,y)]>=8)spots.push({x,y});
    if(!spots.length)continue;
    const m=spots[Math.floor(rng()*spots.length)];
    return {t,g,p,goal,m:{x:m.x,y:m.y,px:m.x,py:m.y},charge:100,lit:false,hunt:0,heard:0,burn:0,wake:0,stride:9,how:'',move:null,knock:'',over:'',trail:[[p.x,p.y]],events:[]};
  }
}
// Teaching rooms: h start, c charger, m creature. They use the same rules as a real maze.
const ROOMS=[
 {free:true,say:'Walk to the blinking charger.',m:['###################','###################','###################','###################','###################','###h...........c###']},
 {say:'Too dark. Hold Light to see the way.',m:['###################','###################','###################','########......c####','########.##########','########.##########','########.##########','########.##########','########.##########','###h.....##########']},
 {say:'Look, let go, then walk from memory. Walls cost 10.',m:['###################','###.......c########','###.###############','###.###.....#######','###.....###.#######','###.#######.#######','###.#######.#######','###.....###.#######','#######.###.#######','###h....###.....###','#######.#######.###','#######.........###']},
 {say:'Something is in here. Light lets it move. Hitting a wall calls it.',m:['###################','#########m#########','#########.#########','#########.###...c##','#########.###.#####','####......###.#####','####.####.....#####','####.####.#########','####.####.#########','###h......#########']}];
function roomRun(i){
  const g=new Uint8Array(T.W*T.H).fill(1),o={};
  ROOMS[i].m.forEach((row,y)=>[...row].forEach((c,x)=>{if(c!=='#')g[at(x,y)]=0;if(c!=='#'&&c!=='.')o[c]={x,y}}));
  const m=o.m||{x:0,y:0};
  return {t:T,g,p:o.h,goal:o.c,m:{x:m.x,y:m.y,px:m.x,py:m.y},alone:!o.m,free:ROOMS[i].free,charge:100,lit:false,hunt:0,heard:0,burn:0,wake:0,stride:9,how:'',move:null,knock:'',over:'',trail:[[o.h.x,o.h.y]],events:[]};
}
// input: {dirs:[newest held direction, older ones...], light}
function stalk(s){ // one step towards the player
  const d=distances(s.g,s.p.x,s.p.y),here=d[at(s.m.x,s.m.y)];let best=null;
  for(const [a,b] of DIRS){const v=d[at(s.m.x+a,s.m.y+b)];if(v>=0&&(!best||v<best.v))best={v,a,b}}
  s.m.px=s.m.x;s.m.py=s.m.y;s.stride=0;
  if(best&&here>0){s.m.x+=best.a;s.m.y+=best.b;s.events.push('creep');return true}
  return false;
}
function tick(s,dt,input){
  if(s.over)return;
  if(input.light&&!s.lit)s.burn=T.burn; // once lit, it stays on for a moment
  s.lit=input.light||s.burn>0;s.burn-=dt;s.stride+=dt;
  let moved='';
  if(s.lit){
    s.charge-=s.t.drain*dt;s.hunt+=dt;
    if(s.hunt>=s.t.hunt){s.hunt-=s.t.hunt;if(stalk(s))moved='light'}}
  if(!moved&&s.heard>0){ // it heard a wall hit and comes looking, even in the dark
    s.wake+=dt;if(s.wake>=.22){s.wake=0;s.heard--;if(stalk(s))moved='noise'}}
  if(s.move){s.move.k+=dt/T.step;if(s.move.k>=1)s.move=null}
  const home=!s.move&&s.p.x===s.goal.x&&s.p.y===s.goal.y;
  if(!s.move&&!home){
    const want=input.dirs[0]; // only the newest direction counts
    if(want&&!s.g[at(s.p.x+want[0],s.p.y+want[1])]){
      s.move={x:s.p.x,y:s.p.y,k:0};s.p.x+=want[0];s.p.y+=want[1];s.knock='';s.trail.push([s.p.x,s.p.y]);s.events.push('step');
    }else if(want){
      const k=want.join();
      if(s.knock!==k){s.knock=k;s.events.push('knock');if(!s.lit&&!s.free){s.charge-=s.t.knock;s.heard=s.t.noise;s.wake=0}}
    }else s.knock='';
  }
  const swapped=moved&&s.move&&s.move.x===s.m.x&&s.move.y===s.m.y&&s.p.x===s.m.px&&s.p.y===s.m.py;
  if((s.p.x===s.m.x&&s.p.y===s.m.y)||swapped){s.over='caught';s.how=moved||'walked'}
  else if(home)s.over='won';
  else if(s.charge<=0){s.charge=0;s.over='flat'}
  if(s.over)s.events.push(s.over);
}
