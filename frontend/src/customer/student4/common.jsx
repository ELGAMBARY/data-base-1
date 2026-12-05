// Student 4 helpers: data loading, formatting, rating stars and the favorite (heart) button.
/* eslint-disable react-refresh/only-export-components */
import {useEffect,useState} from 'react';
import {Heart,Star} from 'lucide-react';
import {api} from '../../shared/api';
import './student4.css';

export function useData(path){
  const [state,setState]=useState({data:null,error:'',loading:true}),[version,setVersion]=useState(0);
  useEffect(()=>{
    let live=true;
    api(path).then(data=>{if(live)setState({data,error:'',loading:false});}).catch(e=>{if(live)setState({data:null,error:e.message,loading:false});});
    return ()=>{live=false;};
  },[path,version]);
  return {...state,reload:()=>setVersion(n=>n+1)};
}
const blank=v=>v===null||v===undefined||v==='';
export const money=v=>blank(v)?'—':Number(v).toLocaleString('en-US',{minimumFractionDigits:2,maximumFractionDigits:2})+' EGP';
export const time=v=>{
  if(blank(v))return '';
  if(typeof v==='string'&&/^\d{2}:\d{2}/.test(v))return v.slice(0,5);
  const d=new Date(v);return isNaN(d)?String(v):d.toISOString().slice(11,16); // SQL TIME arrives as 1970-01-01Thh:mm in UTC
};
export const monthYear=v=>{const d=new Date(v);return isNaN(d)?'—':String(d.getUTCMonth()+1).padStart(2,'0')+'/'+d.getUTCFullYear();};

export function Stars({value,count}){
  if(!count)return <span className="s4-rating s4-muted">No ratings yet</span>;
  const v=Number(value);
  return <span className="s4-rating" aria-label={`Rated ${v.toFixed(1)} out of 5 from ${count} ratings`}><Star size={15} fill="currentColor"/> <b>{v.toFixed(1)}</b> <span className="s4-muted">({count})</span></span>;
}

// Adds/removes a favorite through Toggle_Favorite. onChange gets the new state and the message to show.
export function FavoriteButton({type,id,active,onChange,name,inline=false}){
  const [busy,setBusy]=useState(false);
  async function toggle(e){
    e.preventDefault();e.stopPropagation();setBusy(true);
    try{const r=await api('/customer/favorites/toggle',{item_id:id,item_type:type});onChange(r.is_favorite,r.message,null);}
    catch(x){onChange(active,'',x.message);}
    finally{setBusy(false);}
  }
  const label=(active?'Remove ':'Add ')+name+(active?' from favorites':' to favorites');
  return <button type="button" className={'s4-heart'+(active?' on':'')+(inline?' inline':'')} aria-pressed={!!active} aria-label={label} title={label} disabled={busy} onClick={toggle}><Heart size={19} fill={active?'currentColor':'none'}/></button>;
}
