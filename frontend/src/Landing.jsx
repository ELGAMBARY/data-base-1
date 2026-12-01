import {useRef} from 'react';
import {Link} from 'react-router-dom';
import {motion,useScroll,useTransform,useSpring,useReducedMotion} from 'motion/react';
import {ArrowRight,ArrowDownRight,ArrowUpRight,Store,Bike,ShoppingBag,ShieldCheck,Plus} from 'lucide-react';
import {Brand} from './shared/Layout';
import './campaign.css';

const roles=[
  {name:'Admin',icon:ShieldCheck},
  {name:'Customer',icon:ShoppingBag,note:'Customer login and registration will appear here when the customer workspace is connected.'},
  {name:'Partner',icon:Store,note:'Business partners will be able to register and sign in here once their workspace is connected.'},
  {name:'Rider',icon:Bike,note:'Rider sign-in and registration are pending. This workspace is not open yet.'}
];
function TicketArt({icon:Icon}) {
  return <div className="ticket-art" aria-hidden="true"><i/><Icon strokeWidth={1.45}/></div>;
}
export default function Landing(){
  const hero=useRef(null),reduced=useReducedMotion();
  const animate=!reduced && typeof IntersectionObserver!=='undefined';
  const {scrollYProgress}=useScroll();
  const {scrollYProgress:travel}=useScroll({target:hero,offset:['start start','end start']});
  const progress=useSpring(scrollYProgress,{stiffness:220,damping:34});
  const y=useTransform(travel,[0,1],['0%','9%']);
  const scale=useTransform(travel,[0,1],[1,.93]);
  const rotate=useTransform(travel,[0,1],[-6,3]);
  const drift=useTransform(travel,[0,1],['0%','-18%']);
  const enter=i=>animate?{initial:{y:32,rotate:i%2?1.7:-1.7},whileInView:{y:0,rotate:0},viewport:{once:true,amount:.15},transition:{duration:.52,delay:i*.045}}:{};
  return <div className="public campaign"><a className="skip" href="#workspaces">Skip to workspaces</a>
    <motion.div aria-hidden="true" className="scroll-meter" style={{scaleX:reduced?scrollYProgress:progress}}/>
    <header className="public-nav"><Brand/><nav aria-label="Site menu"><a href="#workspaces">Workspaces</a><Link className="nav-login" to="/login">Admin sign in <ArrowUpRight size={17}/></Link></nav></header>
    <main><section ref={hero} className="cover"><div className="cover-type"><h1 aria-label="Good food. Zero wait.">{['Good','food.','Zero wait.'].map((line,i)=>
      <span className="headline-mask" key={line}><motion.span initial={animate?{y:'80%'}:false} animate={{y:0}} transition={{duration:.5,delay:i*.06}}>{i===2?<em>{line}</em>:line}</motion.span></span>)}</h1>
      <a className="button cover-cta" href="#workspaces">Explore workspaces <ArrowDownRight/></a></div>
      <div className="food-stage"><motion.div className="grill-disc" aria-hidden="true" style={{y:animate?drift:0}}/><div className="heat-mark" aria-hidden="true">✳</div>
      <motion.img className="signature-food" src="/images/hot-honey.webp" alt="Hot-honey chicken on sesame brioche with dill pickles and purple slaw" width="1254" height="1254" fetchPriority="high" style={animate?{y,scale,rotate}:undefined}/>
      <div className="food-caption"><i aria-hidden="true"/>Hot-honey chicken <span>Sesame brioche · Dill pickle</span></div></div></section>
    <section id="workspaces" tabIndex={-1}><div className="section-head"><h2>Pick your <br/>workspace<span>.</span></h2></div><div className="role-deck">
    {roles.map(({name,icon,note},i)=><motion.div {...enter(i)} className={'role-piece '+name.toLowerCase()} key={name}>
      {i===0?<Link to="/login"><TicketArt icon={icon}/><strong>Admin</strong><span className="card-action">Sign in <ArrowRight/></span></Link>:
      <details><summary><TicketArt icon={icon}/><strong>{name}</strong><small>Pending integration</small><span className="card-action">Login / Register <Plus size={16}/></span></summary><p>{note}</p></details>}</motion.div>)}</div></section></main>
    <footer><Brand/><p>Good food. Zero wait.</p><a href="#workspaces">Workspaces ↑</a></footer></div>;
}

