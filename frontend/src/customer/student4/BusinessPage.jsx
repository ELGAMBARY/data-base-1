// 3.6a Business page: details, open now, rating and available products (+ favorites 3.6b).
import {Fragment,useState} from 'react';
import {Link,useParams} from 'react-router-dom';
import {ArrowLeft,Clock,Globe,Phone,Truck} from 'lucide-react';
import {ErrorState,Loading,StatusBadge,Toast} from '../../shared/ui';
import {businessPhoto,FavoriteButton,money,Stars,time,useData} from './common';
import AddToCart from '../student5/AddToCart';

export default function BusinessPage(){
  const {id}=useParams(),{data,error,loading,reload}=useData(`/customer/businesses/${id}`),[toast,setToast]=useState(''),[problem,setProblem]=useState('');
  const onFavorite=(on,message,err)=>{setProblem(err||'');if(message)setToast(message);reload();};
  if(loading)return <Loading/>;
  if(error)return <div className="workspace"><Link className="text-link" to="/customer/browse"><ArrowLeft size={15}/> Back to browsing</Link><ErrorState message={error} retry={reload}/></div>;
  const {business:b,phones,products}=data;
  return <div className="workspace"><Link className="text-link" to="/customer/browse"><ArrowLeft size={15}/> Back to browsing</Link>
    <div className="s4-hero" style={{'--photo':`url(${businessPhoto(b)})`}}><img className="s4-hero-photo" src={businessPhoto(b)} alt={b.business_name}/></div>
    <div className="page-heading"><div><p className="eyebrow">{b.business_type}{b.cuisine_type?` · ${b.cuisine_type}`:''}{b.pharmacy_type?` · ${b.pharmacy_type}`:''}</p><h1>{b.business_name}</h1></div>
      <FavoriteButton inline type="Business" id={b.business_id} active={b.is_favorite} name={b.business_name} onChange={onFavorite}/></div>
    <div className="identity"><StatusBadge value={b.is_open?'Open':'Closed'}/><Stars value={b.avg_rating} count={b.ratings_count}/><span>{b.zone_name}</span></div>
    {problem&&<p className="error" role="alert">{problem}</p>}
    {!b.has_address?<div className="s4-banner" style={{marginTop:18}}><p><b>You have no active address.</b> Add one to order from this business.</p><Link className="button primary" to="/customer/addresses">Add an address</Link></div>
      :!b.same_zone&&<p className="s4-warn" style={{marginTop:18}}>This business does not deliver to your active address. Change your active address or choose another business.</p>}
    {!b.is_open&&<p className="s4-warn" style={{marginTop:12}}>This business is closed right now ({time(b.opening_hour)}–{time(b.closing_hour)}). You can still look at the menu.</p>}
    <section className="panel s4-gap"><div className="panel-title"><h2>Details</h2></div><div className="s4-inset"><dl className="detail-list">
      {b.description&&<><dt>About</dt><dd>{b.description}</dd></>}
      <dt><Clock size={14}/> Opening hours</dt><dd>{time(b.opening_hour)} – {time(b.closing_hour)}</dd>
      <dt><Truck size={14}/> Delivery</dt><dd>About {b.expected_delivery_time} minutes · fee {money(b.delivery_fee)}</dd>
      <dt><Phone size={14}/> Phone</dt><dd>{phones.join(' · ')||'No phone number listed'}</dd>
      <dt><Globe size={14}/> Website</dt><dd>{b.link_website?<a href={/^https?:\/\//i.test(b.link_website)?b.link_website:'#'} target="_blank" rel="noreferrer noopener">{b.link_website}</a>:'Not provided'}</dd>
    </dl></div></section>
    <section className="panel s4-gap"><div className="panel-title"><h2>Available products</h2><span>{products.length} items</span></div>
      {!products.length&&<p className="s4-inset s4-muted">This business has no available products right now.</p>}
      {products.map((p,i)=>{const head=i===0||p.category!==products[i-1].category;return <Fragment key={p.product_id}>
        {head&&<div className="s4-cat">{p.category}</div>}
        <div className="s4-product"><div><strong>{p.product_name}</strong>{p.description&&<small>{p.description}</small>}</div>
          <div className="s4-price">{Number(p.discount_amount)>0&&<s>{money(p.price)}</s>}<span>{money(p.final_price)}</span>
            <FavoriteButton inline type="Product" id={p.product_id} active={p.is_favorite} name={p.product_name} onChange={onFavorite}/></div>
          <AddToCart product={p} disabled={!b.has_address||!b.same_zone} onDone={(message,err)=>{setProblem(err||'');if(message)setToast(message);}}/>
        </div></Fragment>;})}
    </section><Toast message={toast} onClose={()=>setToast('')}/></div>;
}
