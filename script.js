(() => {
const $=s=>document.querySelector(s),$$=s=>[...document.querySelectorAll(s)],R=document.documentElement;
const K=['m','s','p','c','t','u','a'];
const T=(n,l,k,by)=>({n,l,by,k:k.split(' ')});
const base=T('Default','','030303 030303 1a1a1a 212121 ffffff aaaaaa ff0033');
const themes=[
T('Floating Panels','float','070a16 11162a 11162a 1d2542 eef2ff a3aed0 7c9cff'),
T('Magazine','mag','12110f 12110f 1a1917 262420 f4f1ea a8a398 e9523f'),
T('Soft','soft','231815 2a1d19 33241f 41302a fff1ea d3b3a6 ffb59b'),
T('Terminal','term','060a07 060a07 060a07 0e1710 b8f5c0 6fae7a 4dff7c'),
T('Material You','pill','0a1615 0a1615 162624 20302e dee7e5 b3c1bf 65dfd1','PASSSALOT'),
T('White','','f8f8f8 f8f8f8 f8f8f8 e3e3e3 0a0a0a 4f4f4f dc143c','seba970423'),
T('NieR Automata','','0d0d0a 0d0d0a 181711 23211a f3edcf b3a262 d7bd58','anthonykour'),
T('Pear Dark','','101114 121318 181a20 23262e f4f5f7 acb1bc a6c8ff','Insthic'),
T('Modern','','030303 030303 0f0f11 212121 ffffff aaaaaa ffffff','walm-git')];
const schemes=`Catppuccin Mocha 1e1e2e 181825 181825 313244 cdd6f4 a6adc8 cba6f7
Nord 2e3440 2b303b 3b4252 434c5e eceff4 d8dee9 88c0d0
Dracula 282a36 21222c 21222c 44475a f8f8f2 bfc4d9 ff79c6
Gruvbox 282828 1d2021 1d2021 3c3836 ebdbb2 bdae93 fe8019
Tokyo Night 1a1b26 16161e 16161e 292e42 c0caf5 9aa5ce 7aa2f7
Rose Pine 191724 1f1d2e 1f1d2e 26233a e0def4 908caa ebbcba
Spotify Green 121212 000000 181818 282828 ffffff b3b3b3 1db954
Midnight Black 000000 000000 0a0a0a 1c1c1c ffffff b0b0b0 ffffff
One Dark 282c34 21252b 21252b 3a3f4b dcdfe4 abb2bf 61afef
Everforest 2d353b 232a2e 232a2e 3d484d d3c6aa b4bdac a7c080
Kanagawa 1f1f28 16161d 16161d 2a2a37 dcd7ba b0ab92 7e9cd8
Solarized Dark 002b36 00212b 00212b 073642 eee8d5 a3b1b1 2aa198
Monokai 272822 1e1f1c 1e1f1c 3e3d32 f8f8f2 c0bda9 a6e22e
Night Owl 011627 010e1a 010e1a 0b2942 d6deeb a2b4c4 82aaff
Ayu Dark 0f1419 0b0e14 0b0e14 1f2630 e6e1cf a0a6b0 ffb454
Synthwave 262335 1e1a2b 1e1a2b 3b3357 ffffff c3b8dc ff7edb
Cyberpunk 0d0221 090118 090118 1e0f45 f5f3ff a9a6c9 fcee0a
Ocean 0b1d2a 081620 081620 15344a e3f2fd a3c0d6 4dd0e1
Forest 141f17 0e1711 0e1711 24362a e8f0e4 a9bda4 7ccf8a
Sunset 2a1520 200f18 200f18 452436 fff1e6 d9b8b0 ff8a5c
Cherry Blossom 241a21 1b1319 1b1319 3b2a35 ffeef5 d9b3c5 ff9ec4
Coffee 221a16 1a1310 1a1310 382c25 f3e9dc c4b09a d9a066
Crimson 170b0d 100709 100709 331a1e f7ecec c2a5a5 ff5c6c`.split('\n').map(l=>{const w=l.split(' ');return T(w.slice(0,-7).join(' '),'',w.slice(-7).join(' '))});
const songs=[
{n:'Low Tide Radio',b:'Marlow Pier',g:['#c9402c','#e08a3c'],w:['Salt on the dashboard, sun in the glass','Lights come on along the bay','Leave the radio on low','We were halfway home by then']},
{n:'Night Bus Home',b:'Ada Fenn',g:['#1c7f8c','#24508a'],w:['Last seat, top deck, window down','Every stop a little song','Count the corners till it’s mine','Night bus, carry me along']},
{n:'Paper Lanterns',b:'Sunday Cassettes',g:['#c22f4e','#d98352'],w:['You hung the evening on a string','It leaned a little in the wind','Hold it steady, hold it still','Let the slow part begin']},
{n:'Cactus Season',b:'Dry County Club',g:['#d18a1f','#a8401f'],w:['Nothing grows here but the heat','And the two of us, I guess','Pour the water, take a seat','Call it better, call it rest']},
{n:'Glasshouse',b:'Iva Moss',g:['#2f8f86','#3f7a4c'],w:['Rain keeps time above the leaves','I was only passing through','Green light falling on my sleeves','Everything in here is new']}];
const groups={
Playback:[['Phone Sync','Play, pause and skip from your phone'],['Equalizer','Six bands and presets'],['Playback Speed','From 0.5x to 2x'],['Loopy Loop','Repeat one part of a song'],['Shuffle+','A true random shuffle'],['Sleep Timer','Stop after a time or a song'],['Never Pause','Answers “Are you still listening?”'],['Audio Quality','Shows the bitrate you’re getting']],
Playlists:[['Spotify Import','Built in: bring a playlist over from a link'],['Save to Several Playlists','Add a song to many at once'],['Playlist Folders','Tidy the playlists in your sidebar'],['Playlist Sort and Filter','Search and sort inside a playlist']],
'Lyrics and now playing':[['Synced Lyrics','Follows the song line by line'],['Full App Display','A full-window view with large artwork'],['Mini Player','A small window on top of other apps']],
Skipping:[['Auto Skip Explicit','Skips songs marked explicit'],['Auto Skip Video','Plays only official audio'],['Skip Non-Music Parts','Jumps over talking and long intros'],['Trashbin','Never hear a song or artist again']],
'Everyday tools':[['Quick Search','Cmd+K, type, Enter'],['Keyboard Shortcuts','Press ? to see them all'],['Bookmark','Save a page or a moment in a song'],['Copy Song Link','A clean link, no tracking'],['Listening Stats','Top songs and artists, kept on your computer'],['Song Notifications','Shows each new song while you’re in another app']],
'Look and feel':[['Spotify Player Bar','Controls in the middle'],['Glass','The album cover, blurred behind it all'],['Dynamic Colors','Colours that follow the artwork'],['Rotating Cover Art','A spinning record'],['Rounded Artwork','Softer corners on covers'],['Slim Scrollbar','Thin, in your theme’s colours'],['Volume Percentage','The exact volume as you slide'],['Hide Comments Tab','One tab less']]};
const cov=i=>`<span class="cov"><svg viewBox="0 0 100 100"><use href="#c${i}"/></svg></span>`;
const ic={prev:'M6 6h2v12H6zM20 6v12L9.500 12z',next:'M16 6h2v12h-2zM4 6v12l10.500-6z',play:'M7 4v16l13-8z',pause:'M6 4h4v16H6zM14 4h4v16h-4z'};
const sv=k=>`<svg viewBox="0 0 24 24"><path d="${ic[k]}"/></svg>`;
const app=live=>{const B=live?'button':'span',L=t=>live?` aria-label="${t}"`:'';return `<div class="glass"></div>
<div class="top"><svg><use href="#fl"/></svg><b>Music</b><span class="find">Search songs, albums, artists</span></div>
<div class="side"><span class="x">Home</span><span>Explore</span><span>Library</span><span>Marketplace</span><hr><span>Sunday slow</span><span>Long drives</span><span>Focus</span></div>
<div class="main"><div class="pg"><div class="chips"><span>For you</span><span>Relax</span><span>Focus</span><span>Workout</span><span>Commute</span></div><h4>Made for tonight</h4>
<div class="row">${songs.map((s,i)=>`<div>${cov(i)}<b>${s.n}</b><i>${s.b}</i></div>`).join('')}</div>
<div class="list">${[3,1].map(i=>`<div>${cov(i)}<b>${songs[i].n}</b><span>${songs[i].b}</span><span>3:${i}8</span></div>`).join('')}</div></div>${live?'<div class="lyr"><span class="cov big"></span><ol></ol></div>':''}</div>
<div class="bar"><div class="prog"><i></i></div><div class="ctl"><${B}${L('Previous song')} class="pv">${sv('prev')}</${B}><${B}${L('Play')} class="pl">${sv(live?'play':'pause')}</${B}><${B}${L('Next song')} class="nx">${sv('next')}</${B}></div><div class="now">${cov(0)}<div><b>${songs[0].n}</b><i>${songs[0].b}</i></div></div><div class="end">1:12 / 3:28</div></div>`};
const lum=h=>{const n=parseInt(h.replace('#',''),16);return((n>>16)*.299+(n>>8&255)*.587+(n&255)*.114)/255};
const vars=t=>K.map((k,i)=>`--${k}:#${t.k[i]}`).join(';')+`;--fs:#${t.k[1]};--on:${lum(t.k[6])>.58?'#0a0a0a':'#fff'}`;

/* hero player */
$('#hero').innerHTML=`<div class="app hero ly sp gl">${app(true)}</div>`;
const H=$('.hero');let cur=0,line=1,playing=false,seen=true;
const still=matchMedia('(prefers-reduced-motion:reduce)').matches;
const lineTo=()=>{H.querySelectorAll('.lyr li').forEach((l,i)=>l.className=i===line?'on':'');H.style.setProperty('--k',(line+1)/5);const s=52*(line+1)-32;H.querySelector('.end').textContent=`${s/60|0}:${String(s%60).padStart(2,'0')} / 3:28`};
const song=i=>{cur=(i+songs.length)%songs.length;const s=songs[cur];H.querySelector('.now .cov').innerHTML=H.querySelector('.big').innerHTML=`<svg viewBox="0 0 100 100"><use href="#c${cur}"/></svg>`;H.querySelector('.now b').textContent=s.n;H.querySelector('.now i').textContent=s.b;H.querySelector('.lyr ol').innerHTML=s.w.map(w=>`<li>${w}</li>`).join('');H.style.setProperty('--g1',s.g[0]);H.style.setProperty('--g2',s.g[1]);lineTo();if(sect==='song')glow()};
const play=v=>{playing=v;H.classList.toggle('play',v&&seen);const b=H.querySelector('.pl');b.innerHTML=sv(v?'pause':'play');b.setAttribute('aria-label',v?'Pause':'Play')};
setInterval(()=>{if(!playing||!seen||document.hidden)return;if(++line>3){line=0;song(cur+1)}else lineTo()},2600);
H.querySelector('.pl').onclick=()=>play(!playing);
H.querySelector('.pv').onclick=()=>{line=0;song(cur-1)};H.querySelector('.nx').onclick=()=>{line=0;song(cur+1)};
const watch=new IntersectionObserver(e=>{seen=e[0].isIntersecting;H.classList.toggle('play',playing&&seen)});watch.observe(H);
$('#try').insertAdjacentHTML('beforeend',[['ly','Synced Lyrics',1],['gl','Glass',1],['sp','Rotating Cover Art',1],['sb','Spotify Player Bar',0]].map(([k,n,o])=>`<button class="tog" data-k="${k}" aria-pressed="${!!o}">${n}</button>`).join(''));
$$('.tog').forEach(b=>b.onclick=()=>b.setAttribute('aria-pressed',H.classList.toggle(b.dataset.k)));

/* fading light: colour follows the song, the theme or the section */
let sect='song',lay=0;const gl=$$('.glow i'),tone={teal:['#14707a','#7a4a12'],rose:['#a3244f','#1f5f7a'],ember:['#c2341d','#8a5a14']};
const glow=()=>{const g=sect==='song'?songs[cur].g:sect==='accent'?['var(--a)','var(--c)']:tone[sect];const n=gl[lay^=1],o=gl[lay^1];n.style.setProperty('--g1',g[0]);n.style.setProperty('--g2',g[1]);n.classList.add('on');o.classList.remove('on')};
const spy=new IntersectionObserver(es=>es.forEach(e=>{if(e.isIntersecting&&e.target.dataset.g!==sect){sect=e.target.dataset.g;glow()}}),{rootMargin:'-49% 0px -49% 0px'});
$$('[data-g]').forEach(s=>spy.observe(s));

/* themes */
$('#slide').innerHTML=themes.map((t,i)=>`<li><button data-t="${i}" aria-pressed="false" aria-label="Wear ${t.n}"><div class="app" data-l="${t.l}" style="${vars(t)};--f:Figtree,system-ui,sans-serif;--h:var(--f);--sel:#${t.k[6]}">${app(false)}</div></button><div class="cap"><b>${t.n}</b><small>${t.by?'by '+t.by:'Built in, '+(t.l==='mag'?3:4)+' colour sets'}</small></div></li>`).join('');
$('#sw').innerHTML=schemes.map((t,i)=>`<button data-s="${i}" aria-pressed="false" style="--bg:#${t.k[0]};--fg:#${t.k[4]};--ac:#${t.k[6]}">${t.n}</button>`).join('');
const fields=[['Background',0],['Sidebar and player',1],['Cards',3],['Text',4],['Quiet text',5],['Accent',6]];
$('#pick').innerHTML=fields.map(([n,i])=>`<label for="col${i}">${n}<input type="color" id="col${i}"></label>`).join('');
let now=base,ready=false;
const wear=(t,from)=>{now=t;R.style.cssText=vars(t)+`;color-scheme:${lum(t.k[0])>.5?'light':'dark'}`;R.dataset.l=t.l;H.dataset.l=t.l;
fields.forEach(([,i])=>{if(from!=='pick')$('#col'+i).value='#'+t.k[i]});
$('#ini').textContent=`[${t===base||t.n==='My theme'?'My theme':t.n}]\ntext = ${t.k[4]}\nsubtext = ${t.k[5]}\nmain = ${t.k[0]}\nsidebar = ${t.k[1]}\nplayer = ${t.k[2]}\ncard = ${t.k[3]}\nbutton = ${t.k[6]}`;
$$('[data-t]').forEach(b=>b.setAttribute('aria-pressed',themes[b.dataset.t]===t));$$('[data-s]').forEach(b=>b.setAttribute('aria-pressed',schemes[b.dataset.s]===t));
note(t===base?'':'Wearing '+t.n,'Reset');
if(ready)try{t===base?localStorage.removeItem('spicetube-theme'):localStorage.setItem('spicetube-theme',JSON.stringify(t))}catch{}};
const W=$('#worn');let tid;
const note=(m,b)=>{clearTimeout(tid);if(m)W.firstChild.textContent=m;W.lastChild.hidden=!b;W.style.paddingRight=b?'':'20px';W.style.minHeight='50px';W.classList.toggle('on',!!m)};
const flash=m=>{note(m);tid=setTimeout(()=>note(now===base?'':'Wearing '+now.n,'Reset'),2600)};
W.lastChild.onclick=()=>wear(base);
$('#slide').onclick=e=>{const b=e.target.closest('[data-t]');if(b)wear(themes[b.dataset.t])};
$('#sw').onclick=e=>{const b=e.target.closest('[data-s]');if(b)wear(schemes[b.dataset.s])};
$('#pick').oninput=()=>{const k=[...now.k];fields.forEach(([,i])=>k[i]=$('#col'+i).value.slice(1));k[2]=k[1];wear({n:'My theme',l:now.l,k},'pick')};
const S=$('#slide'),go=d=>S.scrollBy({left:d*(S.firstChild.offsetWidth+20),behavior:still?'auto':'smooth'});
$('#prev').onclick=()=>go(-1);$('#next').onclick=()=>go(1);
S.onkeydown=e=>{const d={ArrowLeft:-1,ArrowRight:1}[e.key];if(d){e.preventDefault();go(d)}};

$('#all').innerHTML=Object.entries(groups).map(([g,l])=>`<div class="in"><h3>${g}</h3><ul>${l.map(([n,d])=>`<li><b>${n}</b><span>${d}</span></li>`).join('')}</ul></div>`).join('');
$('#run').onclick=()=>{line=0;song(cur+1);flash(songs[cur].n)};
$$('[data-copy]').forEach(b=>b.onclick=async()=>{const el=$('#'+b.dataset.copy);try{await navigator.clipboard.writeText(el.textContent);b.textContent='Copied'}catch{getSelection().selectAllChildren(el);b.textContent='Selected'}setTimeout(()=>b.textContent='Copy',1600)});

/* only the installer for this computer; phones, Linux and pages without JavaScript see both */
const ua=navigator.userAgent,os=/iPhone|iPad|Android/.test(ua)||(/Mac/.test(ua)&&navigator.maxTouchPoints>1)?'':/Windows/.test(ua)?'win':/Macintosh/.test(ua)?'mac':'';
if(os)$$('[data-os]').forEach(e=>e.hidden=e.dataset.os!==os);
if(os==='mac'){$('#get').href='#install';$('#get').textContent='Install Spicetube'}
/* the newest version number; without an answer the line stays hidden */
fetch('https://api.github.com/repos/necromancer302323/spicetube/releases/latest').then(r=>r.ok?r.json():0).then(r=>{if(/^v[\d.]+$/.test(r?.tag_name)){$('#ver').textContent=`The latest version is ${r.tag_name.slice(1)}. `;$('#ver').hidden=false}}).catch(()=>{});
$('#get').addEventListener('click',()=>$('#install').scrollIntoView());

wear(base);song(0);glow();if(!still)play(true);
/* remember the chosen theme on this device */
try{const t=JSON.parse(localStorage.getItem('spicetube-theme'));if(t&&Array.isArray(t.k)&&t.k.length===7&&t.k.every(x=>/^[0-9a-f]{6}$/i.test(x)))wear([...themes,...schemes].find(x=>x.n===t.n)||{n:'My theme',l:['float','mag','soft','term','pill'].includes(t.l)?t.l:'',k:t.k})}catch{}
ready=true;
})();
