// The private numbers page at /stats. Needs STATS_PASSWORD, VERCEL_API_TOKEN, GA_PROPERTY and GA_KEY (a Google service account's JSON key).
const {createHash,createSign,timingSafeEqual}=require('crypto');
const DAYS=30,DAY=864e5,hash=s=>createHash('sha256').update(s).digest(),b64=o=>Buffer.from(JSON.stringify(o)).toString('base64url');
const get=async(url,o)=>{const r=await fetch(url,{...o,signal:AbortSignal.timeout(8000)});if(!r.ok)throw Error(`${new URL(url).host} ${r.status} ${(await r.text()).slice(0,300)}`);return r.json()};

async function visits(since,until){
  const q=new URLSearchParams({projectId:process.env.VERCEL_PROJECT_ID||'prj_Ku6HfKvbnyejxeKc33e3frh90Tle',teamId:'team_ZWPFCvJSkheZV0CKDP81FNU5',by:'day',limit:100,since,until});
  const {data}=await get('https://api.vercel.com/v1/query/web-analytics/visits/aggregate?'+q,{headers:{authorization:'Bearer '+process.env.VERCEL_API_TOKEN}});
  return {days:Object.fromEntries(data.map(d=>[d.timestamp.slice(0,10),d.visitors]))};
}

async function downloads(since,until){
  const key=JSON.parse(process.env.GA_KEY),now=Math.floor(Date.now()/1000),aud='https://oauth2.googleapis.com/token';
  const jwt=b64({alg:'RS256',typ:'JWT'})+'.'+b64({iss:key.client_email,scope:'https://www.googleapis.com/auth/analytics.readonly',aud,iat:now,exp:now+600});
  const {access_token}=await get(aud,{method:'POST',body:new URLSearchParams({grant_type:'urn:ietf:params:oauth:grant-type:jwt-bearer',assertion:jwt+'.'+createSign('RSA-SHA256').update(jwt).sign(key.private_key,'base64url')})});
  const ask=(what,body)=>get(`https://analyticsdata.googleapis.com/v1beta/properties/${process.env.GA_PROPERTY}:${what}`,{method:'POST',headers:{authorization:'Bearer '+access_token},body:JSON.stringify({...body,dimensionFilter:{filter:{fieldName:'eventName',stringFilter:{value:'install_click'}}}})});
  const [r,live]=await Promise.all([ask('runReport',{dateRanges:[{startDate:since,endDate:until}],dimensions:[{name:'date'}],metrics:[{name:'totalUsers'}]}),ask('runRealtimeReport',{metrics:[{name:'eventCount'}]})]);
  return {days:Object.fromEntries((r.rows||[]).map(x=>[x.dimensionValues[0].value.replace(/(....)(..)(..)/,'$1-$2-$3'),+x.metricValues[0].value])),live:+(live.rows?.[0]?.metricValues[0].value||0)};
}

const nice=d=>new Date(d).toLocaleDateString('en-GB',{day:'numeric',month:'short',timeZone:'UTC'});
function card(title,got,dates){
  if(!got)return `<section><h2>${title}</h2><p>Couldn’t load this right now. It tries again every minute.</p></section>`;
  const n=dates.map(d=>got.days[d]||0),max=Math.max(...n,1),sum=n.reduce((a,b)=>a+b);
  return `<section><h2>${title}</h2><b>${sum.toLocaleString('en')}</b>${got.live===undefined?`<p>${n.at(-1)} today</p>`:`<p>Live: pressed ${got.live} time${got.live===1?'':'s'} in the last 30 minutes</p><p>Google adds new presses to the total and chart a day or two later</p>`}
<div class="chart" role="img" aria-label="${title} each day: ${dates.map((d,i)=>nice(d)+' '+n[i]).join(', ')}">${n.map((v,i)=>`<i tabindex="0" data-tip="${nice(dates[i])}: ${v}"><u style="height:${v?Math.max(v/max*100,3):0}%"></u></i>`).join('')}</div>
<div class="ends"><span>${nice(dates[0])}</span><span>Today</span></div></section>`;
}

// ponytail: Vercel's days are UTC and Google's use the property's time zone; fetch by the hour if the few hours around midnight ever matter
module.exports=async(req,res)=>{
  const want=process.env.STATS_PASSWORD,gave=Buffer.from((req.headers.authorization||'').replace(/^Basic /,''),'base64').toString().replace(/^[^:]*:/,'');
  res.setHeader('Cache-Control','private, no-store');res.setHeader('X-Robots-Tag','noindex');
  if(!want||!timingSafeEqual(hash(gave),hash(want))){res.setHeader('WWW-Authenticate','Basic realm="Spicetube numbers", charset="UTF-8"');res.statusCode=401;return res.end('Private page')}
  const dates=Array.from({length:DAYS},(_,i)=>new Date(Date.now()-(DAYS-1-i)*DAY).toISOString().slice(0,10)),span=[dates[0],dates.at(-1)];
  const [v,d]=await Promise.all([visits,downloads].map(f=>f(...span).catch(e=>{console.error(e.message)})));
  res.setHeader('Content-Type','text/html; charset=utf-8');
  res.end(`<!doctype html><html lang="en"><meta charset="utf-8"><title>Spicetube numbers</title><meta name="viewport" content="width=device-width,initial-scale=1"><meta http-equiv="refresh" content="60"><link rel="icon" href="/favicon.svg">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Gabarito:wght@700;800&family=Instrument+Sans:wght@400;600&display=swap">
<style>*{box-sizing:border-box}body{margin:0 auto;max-width:1000px;min-height:100svh;padding:32px 20px;display:grid;align-content:center;gap:20px;background:#fff1ee;color:#160706;font:400 16px/1.4 "Instrument Sans",system-ui,sans-serif}
main{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,340px),1fr));gap:20px}section{display:flex;flex-direction:column;background:#fff;border-radius:24px;padding:28px}h1,h2,p{margin:0}h1{font:800 26px Gabarito,sans-serif}h1+p,section p,.ends{color:#5e4340}section p:last-of-type{margin-bottom:44px}h2{font-size:16px;font-weight:600}b{display:block;font:800 72px/1.1 Gabarito,sans-serif}
.chart{display:flex;height:180px;margin-top:auto;border-bottom:1px solid #efc8c2}.chart i{flex:1;display:flex;align-items:end;padding:0 1px;position:relative;outline:0}u{width:100%;background:#e00000;border-radius:4px 4px 0 0}i:is(:hover,:focus-visible){background:#fff1ee}
i:is(:hover,:focus-visible)::after{content:attr(data-tip);position:absolute;bottom:calc(100% + 4px);left:50%;translate:-50%;padding:4px 10px;border-radius:8px;background:#160706;color:#fff;font:600 14px "Instrument Sans",sans-serif;white-space:nowrap}i:nth-child(-n+4)::after{left:0!important;translate:0!important}i:nth-last-child(-n+4)::after{left:auto!important;right:0;translate:0!important}
.ends{display:flex;justify-content:space-between;font-size:14px;margin-top:8px}</style>
<header><h1>Spicetube</h1><p>Last ${DAYS} days</p></header><main>${card('People who visited',v,dates)}${card('People who pressed Download',d,dates)}</main></html>`);
};
