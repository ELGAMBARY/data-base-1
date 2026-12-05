// Public start page: a dark, scroll-told story of Quick Bite that ends at the four workspaces.
import {useEffect,useRef,useState} from 'react';
import {Link} from 'react-router-dom';
import {motion,useScroll,useSpring,useTransform,useReducedMotion} from 'motion/react';
import {ArrowRight,ArrowUp,ArrowUpRight,Bike,ChevronLeft,ChevronRight,Clock,Flame,MapPin,Pill,ShieldCheck,ShoppingBag,Soup,Store,Beef,Leaf} from 'lucide-react';
import {Brand} from './shared/Layout';
import './landing.css';

const roles=[
  {name:'Admin',icon:ShieldCheck,note:'Approve kitchens, run zones'},
  {name:'Customer',icon:ShoppingBag,to:'/customer/access',note:'Order from nearby kitchens'},
  {name:'Partner',icon:Store,to:'/partner/access',note:'Run your menu and sales'},
  {name:'Rider',icon:Bike,to:'/rider/access',note:'Pick up, deliver, earn'}
];
const kitchens=[
  {name:'Koshary El Tahrir',tag:'Koshary',line:'The Cairo classic, piled high.',img:'/images/businesses/koshary.jpg'},
  {name:'Pizza Roma',tag:'Pizza',line:'Stone-baked and still bubbling.',img:'/images/businesses/pizza.jpg'},
  {name:'Zamalek Grill',tag:'Grill',line:'Charcoal kofta, straight off the fire.',img:'/images/businesses/grill.jpg'},
  {name:'Cairo Burgers',tag:'Burgers',line:'Stacked tall, delivered hot.',img:'/images/businesses/burgers.jpg'},
  {name:'Green Bowl',tag:'Salads',line:'Crunchy, bright and made to order.',img:'/images/businesses/salads.jpg'},
  {name:'Seif Pharmacy',tag:'Pharmacy',line:'Everyday care, at your door.',img:'/images/businesses/pharmacy-2.jpg'}
];
const chips=[
  {label:'Koshary',icon:Soup,cls:'c1'},{label:'Grill',icon:Beef,cls:'c2'},
  {label:'Fresh greens',icon:Leaf,cls:'c3'},{label:'Pharmacy',icon:Pill,cls:'c4'}
];
const chapters=[['top','Fresh'],['track','Track'],['kitchens','Kitchens'],['route','Route'],['workspaces','Workspaces']];
const chapterIds=chapters.map(c=>c[0]);

function useActive(ids){
  const [active,setActive]=useState(ids[0]);
  useEffect(()=>{
    if(typeof IntersectionObserver==='undefined')return;
    const io=new IntersectionObserver(entries=>entries.forEach(e=>{if(e.isIntersecting)setActive(e.target.id);}),{rootMargin:'-45% 0px -50% 0px'});
    ids.forEach(id=>{const el=document.getElementById(id);if(el)io.observe(el);});
    return ()=>io.disconnect();
  },[ids]);
  return active;
}

// Reveal on scroll when the browser can watch scrolling; otherwise show the final state at once.
const reveal=(animate,from,to,transition,amount=.3)=>animate
  ?{initial:from,whileInView:to,viewport:{once:true,amount},transition}
  :{initial:false,animate:to,transition:{duration:0}};

function LiveOrder({animate}){
  const view=reveal(animate,{opacity:0,y:40},{opacity:1,y:0},{duration:.6});
  return <motion.div className="qb-order glass" {...view}>
    <div className="qb-order-top"><span className="pill"><Flame size={15}/> Order #1042</span>
      <span className="qb-ring"><svg viewBox="0 0 44 44" aria-hidden="true"><circle cx="22" cy="22" r="19"/>
        <motion.circle cx="22" cy="22" r="19" className="fill" {...reveal(animate,{pathLength:0},{pathLength:.78},{duration:1.4,ease:'easeOut'})}/></svg><b>78%</b></span>
      <span className="pill ghost">On its way</span></div>
    <div className="qb-order-eta"><div><small>Picked up</small><strong>7:42</strong></div><div className="right"><small>Arriving</small><strong>7:58</strong></div></div>
    <div className="qb-track" aria-hidden="true"><motion.i {...reveal(animate,{width:'8%'},{width:'78%'},{duration:1.6,ease:'easeOut'})}/></div>
    <div className="qb-order-items"><dl><dt>Koshary El Tahrir</dt><dd>Koshary large × 2</dd><dt>Pizza Roma</dt><dd>Pepperoni × 1</dd><dt>Rider</dt><dd>Ahmed · Motorcycle</dd></dl>
      <img src="/images/businesses/koshary.jpg" alt=""/><img src="/images/businesses/pizza.jpg" alt=""/></div>
  </motion.div>;
}

function Kitchens({animate}){
  const [index,setIndex]=useState(0),[paused,setPaused]=useState(false),n=kitchens.length;
  useEffect(()=>{if(!animate||paused)return;const t=setInterval(()=>setIndex(i=>(i+1)%n),4200);return ()=>clearInterval(t);},[animate,paused,n]);
  const go=d=>setIndex(i=>(i+d+n)%n);
  return <div className="qb-carousel" onMouseEnter={()=>setPaused(true)} onMouseLeave={()=>setPaused(false)} onFocus={()=>setPaused(true)} onBlur={()=>setPaused(false)}>
    <div className="qb-slides">{kitchens.map((k,i)=>{
      let off=i-index;if(off>n/2)off-=n;if(off<-n/2)off+=n;
      const center=off===0,visible=Math.abs(off)<=1;
      return <motion.article key={k.name} className={'qb-slide'+(center?' center':'')} aria-hidden={!center} inert={!center}
        initial={false} animate={{x:`${off*78}%`,scale:center?1:.82,opacity:visible?(center?1:.45):0,filter:center?'blur(0px)':'blur(3px)',zIndex:center?2:1}}
        transition={animate?{type:'spring',stiffness:170,damping:26}:{duration:0}}>
        <img src={k.img} alt=""/><div className="qb-slide-text"><span className="pill">{k.tag}</span><h3>{k.name}</h3><p>{k.line}</p>
          <Link className="qb-btn" to="/customer/access"><span className="dot"><ArrowRight size={15}/></span>View menu</Link></div>
      </motion.article>;})}
    </div>
    <div className="qb-carousel-nav"><button type="button" onClick={()=>go(-1)} aria-label="Previous kitchen"><ChevronLeft/></button>
      <div className="dots" aria-hidden="true">{kitchens.map((k,i)=><i key={k.name} className={i===index?'on':''}/>)}</div>
      <button type="button" onClick={()=>go(1)} aria-label="Next kitchen"><ChevronRight/></button></div>
    <p className="sr-only" aria-live="polite">{kitchens[index].name}</p>
  </div>;
}

const stops=[{x:90,y:250,label:'Kitchen',text:'Your order is cooked fresh the moment you check out.',icon:Store},
  {x:330,y:120,label:'Pick-up',text:'The nearest available rider in your zone collects it.',icon:Bike},
  {x:560,y:210,label:'Your door',text:'Track it live and rate the delivery when it lands.',icon:MapPin}];
const blocks=[[40,40,120,70],[200,30,90,60],[420,50,140,80],[60,150,100,60],[230,200,120,90],[440,250,150,60],[600,90,40,80]];
function Route({animate}){
  return <div className="qb-route">
    <svg viewBox="0 0 650 330" aria-hidden="true">
      <defs><pattern id="qb-grid" width="26" height="26" patternUnits="userSpaceOnUse"><path d="M26 0H0V26" fill="none" stroke="rgb(255 255 255/.06)"/></pattern>
        <filter id="qb-glow"><feGaussianBlur stdDeviation="5" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter></defs>
      <rect width="650" height="330" fill="url(#qb-grid)"/>
      {blocks.map(([x,y,w,h])=><rect key={`${x}-${y}`} x={x} y={y} width={w} height={h} rx="6" className="block"/>)}
      <motion.path d="M90 250 C 160 250, 180 140, 240 130 S 300 120, 330 120 C 400 120, 420 210, 480 210 S 540 210, 560 210" className="road" filter="url(#qb-glow)"
        {...reveal(animate,{pathLength:0},{pathLength:1},{duration:2.2,ease:'easeInOut'},.4)}/>
      {stops.map((s,i)=><motion.g key={s.label} {...reveal(animate,{opacity:0,scale:.4},{opacity:1,scale:1},{delay:.4+i*.7})} style={{transformOrigin:`${s.x}px ${s.y}px`}}>
        <circle cx={s.x} cy={s.y} r="18" className="halo"/><circle cx={s.x} cy={s.y} r="8" className="stop"/></motion.g>)}
    </svg>
    <ol className="qb-route-cards">{stops.map(({label,text,icon:Icon},i)=><motion.li key={label} className="glass" {...reveal(animate,{opacity:0,y:24},{opacity:1,y:0},{delay:.5+i*.7})}>
      <span className="pill"><Icon size={15}/> {String(i+1).padStart(2,'0')}</span><strong>{label}</strong><p>{text}</p></motion.li>)}</ol>
  </div>;
}

export default function Landing(){
  const reduced=useReducedMotion(),animate=!reduced&&typeof IntersectionObserver!=='undefined';
  const hero=useRef(null),active=useActive(chapterIds);
  const {scrollYProgress}=useScroll(),progress=useSpring(scrollYProgress,{stiffness:200,damping:32});
  const {scrollYProgress:travel}=useScroll({target:hero,offset:['start start','end start']});
  const foodY=useTransform(travel,[0,1],['0%','22%']),foodRotate=useTransform(travel,[0,1],[-4,10]),foodScale=useTransform(travel,[0,1],[1,.86]);
  const lidY=useTransform(travel,[0,1],['0%','-60%']);
  const rise=(i=0)=>animate?{initial:{opacity:0,y:36},whileInView:{opacity:1,y:0},viewport:{once:true,amount:.2},transition:{duration:.55,delay:i*.08}}:{};

  return <div className="qb"><a className="skip" href="#workspaces">Skip to workspaces</a>
    <motion.div aria-hidden="true" className="qb-meter" style={{scaleX:reduced?scrollYProgress:progress}}/>
    <header className="qb-nav"><Brand/>
      <nav aria-label="Site menu" className="qb-links"><a href="#kitchens">Kitchens</a><a href="#route">How it works</a><a href="#workspaces">Workspaces</a></nav>
      <div className="qb-nav-cta"><Link className="qb-text-link" to="/login">Admin sign in</Link>
        <Link className="qb-btn" to="/customer/access"><span className="dot"><ArrowRight size={15}/></span>Order now</Link></div></header>

    <nav className="qb-chapters" aria-label="Page sections">{chapters.map(([id,label])=><a key={id} href={'#'+id} className={active===id?'on':''} aria-current={active===id?'true':undefined}><span>{label}</span><i/></a>)}</nav>

    <main>
      <section id="top" ref={hero} className="qb-hero" tabIndex={-1}>
        <div className="qb-glow" aria-hidden="true"/>
        <motion.p className="pill eyebrow" {...(animate?{initial:{opacity:0,y:-12},animate:{opacity:1,y:0}}:{})}><Flame size={15}/> Cairo's kitchens, minutes away</motion.p>
        <h1 aria-label="Good food. Zero wait.">{['Good food.','Zero wait.'].map((line,i)=><span className="mask" key={line}>
          <motion.span initial={animate?{y:'105%'}:false} animate={{y:0}} transition={{duration:.7,delay:.1+i*.12,ease:[.2,.7,.2,1]}}>{i?<em>{line}</em>:line}</motion.span></span>)}</h1>
        <div className="qb-stage">
          <motion.div className="qb-lid" aria-hidden="true" style={animate?{y:lidY}:undefined}/>
          <motion.img className="qb-food" src="/images/hot-honey.webp" alt="Hot-honey chicken burger on sesame brioche" width="1254" height="1254" fetchPriority="high"
            style={animate?{y:foodY,rotate:foodRotate,scale:foodScale}:undefined}
            {...(animate?{initial:{opacity:0},animate:{opacity:1},transition:{duration:.9,delay:.25}}:{})}/>
          {chips.map(({label,icon:Icon,cls},i)=><motion.span key={label} className={'qb-chip glass '+cls} aria-hidden="true"
            {...(animate?{initial:{opacity:0,scale:.6},animate:{opacity:1,scale:1,y:[0,-10,0]},transition:{opacity:{delay:.7+i*.12},scale:{delay:.7+i*.12},y:{duration:3.6+i*.4,repeat:Infinity,ease:'easeInOut',delay:i*.3}}}:{})}>
            <b><Icon size={16}/></b>{label}</motion.span>)}
        </div>
        <div className="qb-hero-foot">
          <div><div className="tags"><span>Fast</span><span>Fresh</span><span>Local</span></div>
            <h2>From their kitchen<br/>to your door</h2><p>Restaurants and pharmacies in your zone, one cart, one rider, live tracking.</p></div>
          <a className="qb-btn big" href="#kitchens"><span className="dot"><ArrowRight size={17}/></span>See what's cooking</a>
        </div>
      </section>

      <section id="track" className="qb-split" tabIndex={-1}>
        <motion.div className="qb-copy" {...rise()}><p className="pill">Live tracking</p><h2>Watch every bite<br/><em>head your way.</em></h2>
          <p>Every order splits by kitchen, gets its own rider, and shows you exactly where it is, from the grill to your door.</p>
          <ul className="qb-stats"><li><strong>4</strong><span>zones</span></li><li><strong>2</strong><span>kinds of kitchen</span></li><li><strong>1</strong><span>cart for all</span></li></ul></motion.div>
        <LiveOrder animate={animate}/>
      </section>

      <section id="kitchens" className="qb-kitchens" tabIndex={-1}>
        <Kitchens animate={animate}/>
        <motion.h2 className="qb-big-title" {...rise()}>Made for your cravings,<br/>built for your day.</motion.h2>
      </section>

      <section id="route" className="qb-split route" tabIndex={-1}>
        <motion.div className="qb-copy" {...rise()}><p className="pill"><Clock size={15}/> How it works</p><h2>Three stops.<br/><em>Zero wait.</em></h2>
          <p>Quick Bite matches your order to the kitchens and riders in your zone, so the distance stays short and the food stays hot.</p></motion.div>
        <Route animate={animate}/>
      </section>

      <section id="workspaces" className="qb-roles" tabIndex={-1}>
        <motion.div className="qb-copy center" {...rise()}><p className="pill">Workspaces</p><h2>Pick your <em>side</em> of the table.</h2></motion.div>
        <div className="qb-role-grid">{roles.map(({name,icon:Icon,to,note},i)=><motion.div key={name} {...rise(i)}>
          <Link className={'qb-role glass '+name.toLowerCase()} to={to||'/login'}><span className="icon"><Icon strokeWidth={1.6}/></span><strong>{name}</strong><small>{note}</small><span className="card-action">{to?'Login / Register':'Sign in'} <ArrowUpRight size={16}/></span></Link>
        </motion.div>)}</div>
      </section>
    </main>

    <footer className="qb-footer">
      <div className="qb-footer-cols"><div><strong>Explore</strong><a href="#kitchens">Kitchens</a><a href="#route">How it works</a><a href="#workspaces">Workspaces</a></div>
        <div><strong>Quick Bite</strong><span>Team 147 · CSEN501</span><span>Milestone 3</span></div>
        <div className="end"><strong>Good food.</strong><span>Zero wait.</span></div></div>
      <p className="qb-wordmark" aria-hidden="true">Quick Bite</p>
      <div className="qb-footer-base"><span>© 2026 Quick Bite · Team 147</span><a className="qb-top" href="#top" aria-label="Back to top"><ArrowUp/></a></div>
    </footer>
  </div>;
}
