// 3.6b Favorite products and businesses, and the products recommended for me.
import {useState} from 'react';
import {Link} from 'react-router-dom';
import {ErrorState,EmptyState,Loading,StatusBadge,Toast} from '../../shared/ui';
import {FavoriteButton,money,useData} from './common';
import {BusinessCard} from './Browse';

function ProductRow({p,onFavorite,note}){
  return <div className="s4-product"><div><strong>{p.product_name}</strong><small>from <Link to={`/customer/business/${p.business_id}`}>{p.business_name}</Link>{p.category?` · ${p.category}`:''}</small></div>
    <div className="s4-price">{note}<span>{money(p.final_price)}</span><FavoriteButton inline type="Product" id={p.product_id} active={p.is_favorite??true} name={p.product_name} onChange={onFavorite}/></div></div>;
}
export default function Favorites(){
  const fav=useData('/customer/favorites'),rec=useData('/customer/recommended'),[toast,setToast]=useState(''),[error,setError]=useState('');
  const onFavorite=(on,message,err)=>{setError(err||'');if(message)setToast(message);fav.reload();rec.reload();};
  if(fav.loading||rec.loading)return <Loading/>;
  if(fav.error||rec.error)return <div className="workspace"><ErrorState message={fav.error||rec.error} retry={()=>{fav.reload();rec.reload();}}/></div>;
  const {products,businesses}=fav.data;
  return <div className="workspace"><p className="eyebrow">Saved for you</p><h1>Favorites</h1>
    {error&&<p className="error" role="alert">{error}</p>}
    <section className="panel"><div className="panel-title"><h2>Favorite products</h2><span>{products.length} saved</span></div>
      {!products.length?<EmptyState text="No favorite products yet. Tap the heart on any product on a business page."/>:
        products.map(p=><ProductRow key={p.product_id} p={{...p,is_favorite:true}} onFavorite={onFavorite} note={!p.is_orderable&&<StatusBadge value="Unavailable"/>}/>)}</section>
    <section className="panel s4-gap"><div className="panel-title"><h2>Favorite businesses</h2><span>{businesses.length} saved</span></div>
      {!businesses.length?<EmptyState text="No favorite businesses yet. Tap the heart on a business card to save it."/>:
        <div className="s4-grid">{businesses.map(b=><BusinessCard key={b.business_id} b={b} onFavorite={onFavorite}/>)}</div>}</section>
    <section className="panel s4-gap"><div className="panel-title"><h2>Recommended for you</h2><p className="field-note">Based on the categories you order most, in your active zone.</p></div>
      {rec.data.needs_address?<div className="s4-banner" style={{margin:'0 24px 24px'}}><p><b>Choose an active address</b> to get recommendations for your zone.</p><Link className="button primary" to="/customer/addresses">Manage addresses</Link></div>
      :!rec.data.products.length?<EmptyState text="No recommendations yet. Place an order and we will suggest more products you may like."/>:
        rec.data.products.map(p=><ProductRow key={p.product_id} p={p} onFavorite={onFavorite}/>)}</section>
    <Toast message={toast} onClose={()=>setToast('')}/></div>;
}
