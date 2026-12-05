// 3.6a Search businesses by name or browse by product category.
import {useState} from 'react';
import {Link,useSearchParams} from 'react-router-dom';
import {Clock,Search,Truck} from 'lucide-react';
import {Button,EmptyState,ErrorState,Input,Loading,StatusBadge,Toast} from '../../shared/ui';
import {businessPhoto,FavoriteButton,money,Stars,useData} from './common';

export function BusinessCard({b,onFavorite}){
  return <article className="s4-card link"><FavoriteButton type="Business" id={b.business_id} active={b.is_favorite} name={b.business_name} onChange={onFavorite}/>
    <img className="s4-card-photo" src={businessPhoto(b)} alt="" loading="lazy"/>
    <h3>{b.business_name}</h3>
    {b.description&&<p className="s4-muted" style={{margin:0,fontSize:'.88rem'}}>{b.description}</p>}
    <div className="s4-row"><StatusBadge value={b.is_open?'Open':'Closed'}/><Stars value={b.avg_rating} count={b.ratings_count}/></div>
    <div className="s4-row s4-muted"><span><Clock size={14}/> ~{b.expected_delivery_time} min</span><span><Truck size={14}/> {money(b.delivery_fee)}</span><span>{b.zone_name}</span></div>
    {b.same_zone===false&&<p className="s4-warn" style={{margin:0}}>Does not deliver to your active address.</p>}
    <Link className="s4-card-link" to={`/customer/business/${b.business_id}`} aria-label={`Open ${b.business_name}`}/></article>;
}
export default function Browse(){
  const [params,setParams]=useSearchParams(),q=params.get('q')||'',category=params.get('category')||'';
  const [text,setText]=useState(q),[toast,setToast]=useState(''),[error,setError]=useState('');
  const query=new URLSearchParams();if(q)query.set('q',q);else if(category)query.set('category',category);
  const cats=useData('/customer/categories'),list=useData('/customer/businesses?'+query);
  function search(e){e.preventDefault();const v=text.trim();setParams(v?{q:v}:{});}
  function pick(c){setText('');setParams(c&&c!==category?{category:c}:{});}
  const onFavorite=(on,message,err)=>{setError(err||'');if(message)setToast(message);list.reload();};
  const businesses=list.data?.businesses||[];
  return <div className="workspace"><p className="eyebrow">Discover</p><h1>Browse businesses</h1>
    <section className="panel"><div className="panel-title"><h2>Find a business</h2><p className="field-note">Results are limited to what you can order from your active address, plus other zones when you pick a category.</p></div>
      <form className="s4-search" onSubmit={search} role="search"><Input label="Search by business name" type="search" value={text} onChange={e=>setText(e.target.value)} maxLength={100} placeholder="e.g. Pizza"/><Button type="submit"><Search size={16}/> Search</Button>{q&&<Button variant="secondary" onClick={()=>{setText('');setParams({});}}>Clear</Button>}</form>
      <div className="s4-chips" role="group" aria-label="Product categories"><button type="button" className="s4-chip" aria-pressed={!q&&!category} onClick={()=>pick('')}>All nearby</button>
        {(cats.data||[]).map(c=><button key={c} type="button" className="s4-chip" aria-pressed={category===c&&!q} onClick={()=>pick(c)}>{c}</button>)}</div>
      {error&&<p className="error s4-inset" role="alert">{error}</p>}
      {list.loading?<Loading/>:list.error?<ErrorState message={list.error} retry={list.reload}/>:
        list.data.needs_address?<div className="s4-banner"><p><b>Choose an active address first.</b> Businesses are shown for the address you deliver to.</p><Link className="button primary" to="/customer/addresses">Manage addresses</Link></div>:
        !businesses.length?<EmptyState text={q?`No business matches "${q}". Check the spelling or try a shorter name.`:category?`No open business sells "${category}" right now. Try another category.`:'No active business delivers to your address yet. Change your active address to see more.'}/>:
        <div className="s4-grid" aria-live="polite">{businesses.map(b=><BusinessCard key={b.business_id} b={b} onFavorite={onFavorite}/>)}</div>}
    </section><Toast message={toast} onClose={()=>setToast('')}/></div>;
}
