(() => {
  const style = document.createElement('style');
  style.textContent = `
  @keyframes goldSpin { to { rotate:360deg } }
  html.cdLayout .dMf_PkfPVTEuSmc11MZp {padding-top:var(--cd-height)!important;box-sizing:border-box}
  html.cdLayout .G0r21Xb5HbCgpzJwqiev {
    grid-area:right-sidebar!important;align-self:start!important;min-width:0!important;
    height:auto!important;margin:0!important;padding:0!important;background:none!important;
    display:flex!important;flex-direction:column;align-items:stretch;z-index:6!important}
  html.cdLayout :is([data-testid="now-playing-bar"],.dhrE1Mg11rVzWEJ5Xy84,.Fv_NJY1uLWlqyJ8IKpAP,._rXd41iaM5t1x5IDLxCJ,.zLTrg3jm_nxRmUloSZEs) {
    width:100%!important;min-width:0!important;max-width:none!important;height:auto!important;
    background:none!important;border:none!important;box-shadow:none!important;margin:0!important;padding:0!important}
  html.cdLayout .dhrE1Mg11rVzWEJ5Xy84 {display:flex!important;flex-direction:column!important;align-items:center;gap:6px}
  html.cdLayout .GT3btISbKLXrhHILRLON {display:none!important}
  html.cdLayout .V1Clhdwn1s7efEC06TCK {flex-direction:column-reverse!important;gap:5px}
  html.cdLayout ._rXd41iaM5t1x5IDLxCJ {display:flex!important;justify-content:center!important}
  #cdHead {text-align:center;padding:4px 0 8px;flex:none}
  #cdHead div.cdLabel {margin:auto;max-width:90%;overflow:hidden;white-space:nowrap;text-overflow:ellipsis;font-weight:700;font-size:15px}
  #cdHead div.cdArtist {font-weight:400;font-size:12px;opacity:.75}
  .goldDeck {position:relative;width:min(64%,25vh);aspect-ratio:1;margin:0 auto 4px}
  .goldDeck img.goldArt {position:absolute;inset:3%;width:94%!important;height:94%!important;border-radius:50%!important;object-fit:cover;animation:goldSpin 26s linear infinite paused!important}
  .goldDeck.playDisc img.goldArt {animation-play-state:running!important}
  #goldDisc {position:absolute;inset:0;pointer-events:none}
  #goldDisc svg {width:100%;height:100%;display:block;overflow:visible}
  #goldDisc .seek {pointer-events:stroke;cursor:pointer;touch-action:none}
  #goldDisc:hover .tip {r:2.2}
  `;
  document.head.append(style);
  const disc = document.createElement('div');
  disc.id='goldDisc';
  disc.innerHTML=`<svg viewBox="0 0 100 100" fill="none">
    <circle cx="50" cy="50" r="48" stroke="currentColor" opacity=".22" stroke-width="1"/>
    <circle class="arc" cx="50" cy="50" r="48" transform="rotate(-90 50 50)" pathLength="1" stroke-dasharray="1" stroke="currentColor" stroke-width="1.25"/>
    <circle class="tip" r="1.45" fill="currentColor"/>
    <circle class="seek" cx="50" cy="50" r="48" stroke="transparent" stroke-width="9"/>
  </svg>`;
  const arc=disc.querySelector('.arc'), tip=disc.querySelector('.tip'), seek=disc.querySelector('.seek');
  let art, deck, drag=null;
  function draw(p) {
    arc.setAttribute('stroke-dashoffset',1-p);
    tip.setAttribute('cx',50+48*Math.sin(p*2*Math.PI));
    tip.setAttribute('cy',50-48*Math.cos(p*2*Math.PI));
  }
  function preview(e) {
    const b=disc.getBoundingClientRect();
    drag=(1+Math.atan2(e.clientX-b.left-b.width/2,b.top+b.height/2-e.clientY)/(2*Math.PI))%1;
    draw(drag);
  }
  seek.onpointerdown=e=>{
    if(e.button!==0)return;
    e.stopPropagation(); e.preventDefault(); seek.setPointerCapture(e.pointerId); preview(e);
  };
  seek.onpointermove=e=>{if(drag!==null)preview(e)};
  seek.onpointerup=e=>{
    if(drag===null)return;
    const ms=Math.round(drag*Spicetify.Player.getDuration());
    drag=null;
    if(Number.isFinite(ms))Spicetify.Player.seek(ms);
  };
  seek.onlostpointercapture=()=>drag=null;
  seek.onclick=e=>{e.stopPropagation();e.preventDefault()};

  const head=document.createElement('div');
  head.id='cdHead';
  head.innerHTML='<div class="goldDeck"><img class="goldArt" alt=""></div><div class="cdLabel"></div><div class="cdLabel cdArtist"></div>';
  deck=head.firstChild;
  art=deck.firstChild;
  deck.append(disc);
  const root=document.documentElement;
  function mount() {
    const side=document.querySelector('.dMf_PkfPVTEuSmc11MZp');
    const bar=document.querySelector('.G0r21Xb5HbCgpzJwqiev');
    const widget=bar?.querySelector('.GT3btISbKLXrhHILRLON');
    const meta=window.Spicetify?.Player?.data?.item?.metadata;
    const cover=Array.from(side?.querySelectorAll('img') || []).find(i=>i.clientWidth>180 && i.getBoundingClientRect().top-side.getBoundingClientRect().top<550);
    const src=meta?.image_xlarge_url || meta?.image_large_url || cover?.currentSrc || meta?.image_url || widget?.querySelector('img')?.src;
    const active=!!(bar && widget && side?.clientWidth>=285 && side.clientHeight>550 && src && !document.fullscreenElement);
    root.classList.toggle('cdLayout',active);
    if(!active){head.remove();return}
    if(head.parentElement!==bar)bar.prepend(head);
    const url=src.replace('spotify:image:','https://i.scdn.co/image/');
    if(art.src!==url)art.src=url;
    const links=widget.querySelectorAll('a');
    const title=meta?.title || links[0]?.textContent || '';
    const artist=meta?.artist_name || links[1]?.textContent || '';
    if(head.children[1].textContent!==title)head.children[1].textContent=title;
    if(head.children[2].textContent!==artist)head.children[2].textContent=artist;
    const height=bar.offsetHeight+12+'px';
    if(root.style.getPropertyValue('--cd-height')!==height)root.style.setProperty('--cd-height',height);
  }
  setInterval(mount,500);
  setInterval(()=>{
    const player=window.Spicetify?.Player;
    if(!disc.isConnected || !player?.data?.item)return;
    deck.classList.toggle('playDisc',player.isPlaying());
    if(drag===null)draw(Math.max(0,Math.min(1,player.getProgressPercent()||0)));
  },200);
})();
