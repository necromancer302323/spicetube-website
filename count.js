// Vercel counts visits. Google counts presses of the download button, and loads only when someone reaches for it.
if(/(^|\.)spicetube\.in$/.test(location.hostname)){
  const GA='G-9KYQBGEG2D',add=src=>document.head.append(Object.assign(document.createElement('script'),{src,async:true}));
  add('/_vercel/insights/script.js');
  window.dataLayer=[];window.gtag=function(){dataLayer.push(arguments)};
  let on;const load=()=>{if(on)return;on=true;gtag('js',new Date());gtag('config',GA,{allow_google_signals:false,allow_ad_personalization_signals:false});add('https://www.googletagmanager.com/gtag/js?id='+GA)};
  const zip=e=>e.target.closest&&e.target.closest('#zip');
  for(const t of ['pointerover','focusin'])addEventListener(t,e=>zip(e)&&load());
  addEventListener('click',e=>{if(zip(e)){load();gtag('event','install_click')}},true);
}
