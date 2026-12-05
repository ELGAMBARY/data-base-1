/* eslint-disable react-refresh/only-export-components */
import {Star} from 'lucide-react';
import './student5.css';

export const dateTime=v=>{
  if(!v)return '—';
  const d=new Date(v);
  return isNaN(d)?String(v):d.toLocaleString('en-GB',{day:'2-digit',month:'short',year:'numeric',hour:'2-digit',minute:'2-digit'});
};
export const clock=v=>{
  if(!v)return '—';
  const d=new Date(v);
  return isNaN(d)?String(v):d.toLocaleTimeString('en-GB',{hour:'2-digit',minute:'2-digit'});
};

const STEPS=['Placed','Assigned','Picked Up','Delivered'];
export function Steps({status}){
  if(status==='Cancelled')return <span className="s5-step">Cancelled</span>;
  const reached=STEPS.indexOf(status);
  return <span className="s5-steps">{STEPS.map((s,i)=><span key={s} className={'s5-step'+(i<=reached?' done':'')}>{s}</span>)}</span>;
}

export function StarPicker({value,onChange,disabled,label}){
  return <div className="s5-stars" role="group" aria-label={label}>
    {[1,2,3,4,5].map(n=><button key={n} type="button" disabled={disabled} className={n<=value?'on':''}
      aria-label={n+(n===1?' star':' stars')} aria-pressed={n===value} onClick={()=>onChange(n)}>
      <Star size={22} fill={n<=value?'currentColor':'none'}/></button>)}
  </div>;
}
