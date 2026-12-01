// Student 2 helpers: data loading, formatting and small charts in the Quick Bite style.
/* eslint-disable react-refresh/only-export-components */
import {useEffect,useState} from 'react';
import {api} from '../../shared/api';
import './student2.css';

export function useData(path){
  const [state,setState]=useState({data:null,error:''}), [version,setVersion]=useState(0);
  useEffect(()=>{
    if(!path)return;
    let live=true;
    setState(s=>({...s,error:''}));
    api(path).then(data=>{if(live)setState({data,error:''});}).catch(e=>{if(live)setState({data:null,error:e.message});});
    return ()=>{live=false;};
  },[path,version]);
  return {...state,reload:()=>setVersion(n=>n+1)};
}

const blank=v=>v===null||v===undefined||v==='';
export const money=v=>blank(v)?'—':Number(v).toLocaleString('en-US',{minimumFractionDigits:2,maximumFractionDigits:2})+' EGP';
export const num=(v,d=0)=>blank(v)?'—':Number(v).toLocaleString('en-US',{maximumFractionDigits:d});
export const minutes=v=>blank(v)?'—':num(v,1)+' min';
export function date(v){
  if(blank(v))return '—';
  const d=new Date(v);
  return isNaN(d)?String(v):d.toLocaleDateString('en-GB',{timeZone:'UTC',day:'numeric',month:'short',year:'numeric'});
}
export const discountText=v=>v.is_percentage===true||v.is_percentage===1?num(v.amount,2)+'% off':money(v.amount)+' off';
const pad=n=>String(n).padStart(2,'0');
const local=d=>d.getFullYear()+'-'+pad(d.getMonth()+1)+'-'+pad(d.getDate());
export const today=()=>local(new Date());
export const daysAgo=n=>local(new Date(Date.now()-n*864e5));

// Colours from the Quick Bite tokens (forest, tangerine, accent, lime …).
export const PALETTE=['#18231c','#ff7448','#8fb339','#9a3918','#e3a64a','#2f5d50','#c4d64a','#6b766d'];

// Horizontal bars; the value is always written next to the bar.
export function Bars({data,format=v=>v,color='#18231c',empty='No data to chart yet.'}){
  if(!data?.length)return <p className="s2-note">{empty}</p>;
  const top=Math.max(...data.map(d=>Number(d.value)||0),0);
  return <ul className="s2-bars">{data.map((d,i)=>{
    const v=Number(d.value)||0, pct=top>0?Math.max(v/top*100,v>0?2:0):0;
    return <li key={i}><span title={d.label}>{d.label}</span><span className="s2-track"><i style={{width:pct+'%',background:d.color||color}}/></span><b>{format(d.value)}</b></li>;
  })}</ul>;
}

// Donut with a legend of values and percentages.
export function Donut({data,format=v=>v,centerValue,centerLabel}){
  const items=(data||[]).filter(d=>Number(d.value)>0);
  if(!items.length)return <p className="s2-note">No data to chart yet.</p>;
  const total=items.reduce((s,d)=>s+Number(d.value),0), r=70, c=2*Math.PI*r;
  let offset=0;
  return <div className="s2-donut"><svg viewBox="0 0 180 180" role="img" aria-label={centerLabel}><g transform="rotate(-90 90 90)">
    <circle cx="90" cy="90" r={r} fill="none" stroke="#eaece3" strokeWidth="22"/>
    {items.map((d,i)=>{const len=Number(d.value)/total*c;const seg=<circle key={i} cx="90" cy="90" r={r} fill="none" stroke={PALETTE[i%PALETTE.length]} strokeWidth="22"
      strokeDasharray={Math.max(len-2,.5)+' '+c} strokeDashoffset={-offset}><title>{d.label+': '+format(d.value)}</title></circle>;offset+=len;return seg;})}
  </g>{centerValue&&<><text x="90" y="88" textAnchor="middle" className="s2-donut-value">{centerValue}</text><text x="90" y="108" textAnchor="middle" className="s2-donut-label">{centerLabel}</text></>}</svg>
  <ul>{items.map((d,i)=><li key={i}><i style={{background:PALETTE[i%PALETTE.length]}}/><span>{d.label}</span><b>{format(d.value)}</b><small>{Math.round(Number(d.value)/total*100)}%</small></li>)}</ul></div>;
}

// Five stars filled to the average rating, with the number.
export function Stars({value}){
  if(value===null||value===undefined)return <small>No ratings</small>;
  return <span className="s2-stars" title={num(value,2)+' out of 5'}><span><span>★★★★★</span><span style={{width:Number(value)/5*100+'%'}}>★★★★★</span></span>{num(value,2)}</span>;
}

// A small stat tile used on the dashboard and reports.
export function Stat({label,value,tone}){return <div className={'s2-stat'+(tone?' '+tone:'')}><span>{label}</span><strong>{value}</strong></div>;}

// Date range filter used by the Zone and Rider insights.
export function RangeForm({range,onSubmit,busy}){
  return <form className="s2-range" onSubmit={e=>{e.preventDefault();const v=Object.fromEntries(new FormData(e.currentTarget));onSubmit(v);}}>
    <label className="field"><span>From</span><input type="date" name="from" defaultValue={range.from} max={today()} required/></label>
    <label className="field"><span>To</span><input type="date" name="to" defaultValue={range.to} max={today()} required/></label>
    <button type="submit" className="button primary" disabled={busy}>{busy?'Loading…':'Show'}</button>
  </form>;
}
