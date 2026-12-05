// 3.5c Save a card. The browser sends the number once; every screen only ever shows the last 4 digits.
import {useState} from 'react';
import {CreditCard,Lock} from 'lucide-react';
import {api} from '../../shared/api';
import {Button,ErrorState,Input,Loading,StatusBadge,Toast,EmptyState} from '../../shared/ui';
import {monthYear,useData} from './common';

const group=v=>v.replace(/\D/g,'').slice(0,16).replace(/(.{4})/g,'$1 ').trim();
export default function Cards(){
  const list=useData('/customer/cards'),[number,setNumber]=useState(''),[error,setError]=useState(''),[busy,setBusy]=useState(false),[toast,setToast]=useState('');
  const now=new Date(),minMonth=now.getFullYear()+'-'+String(now.getMonth()+1).padStart(2,'0');
  async function submit(e){
    e.preventDefault();setError('');
    const form=e.currentTarget,v=Object.fromEntries(new FormData(form)),digits=number.replace(/\s/g,'');
    if(!/^\d{16}$/.test(digits))return setError('Enter all 16 digits of the card number.');
    if(!v.card_holder_name.trim())return setError('Enter the card holder name exactly as printed on the card.');
    if(!v.expiry)return setError('Choose the expiry month and year of the card.');
    setBusy(true);
    try{const r=await api('/customer/cards',{card_no:digits,card_holder_name:v.card_holder_name,expiry:v.expiry});setToast(r.message);setNumber('');form.reset();list.reload();}
    catch(x){setError(x.message);}finally{setBusy(false);}
  }
  if(list.loading)return <Loading/>;
  if(list.error)return <div className="workspace"><ErrorState message={list.error} retry={list.reload}/></div>;
  return <div className="workspace"><p className="eyebrow">Payment</p><h1>Saved cards</h1>
    <section className="panel"><div className="panel-title"><h2>My cards</h2><span>{list.data.length} saved</span></div>
      {!list.data.length?<EmptyState text="No cards saved yet. Save one below to pay by card at checkout."/>:
      <div className="s4-grid">{list.data.map(c=><article key={c.card_id} className="s4-card"><h3><CreditCard size={16}/> {c.card_holder_name}</h3>
        <div className="s4-card-no" aria-label={`Card ending in ${c.last4}`}>•••• •••• •••• {c.last4}</div>
        <div className="s4-row"><span className="s4-muted">Expires {monthYear(c.expiration_date)}</span>{c.is_expired&&<StatusBadge value="Expired"/>}</div></article>)}</div>}
    </section>
    <section className="panel s4-gap"><div className="panel-title"><h2>Save a new card</h2><p className="field-note"><Lock size={13}/> Only the last 4 digits are ever shown after saving.</p></div>
      <form className="s4-form" onSubmit={submit} noValidate>
        <div className="form-grid">
          <Input label="Card number (16 digits)" name="card_no" inputMode="numeric" autoComplete="cc-number" placeholder="0000 0000 0000 0000" value={number} onChange={e=>setNumber(group(e.target.value))} maxLength={19} required/>
          <Input label="Card holder name" name="card_holder_name" autoComplete="cc-name" maxLength={100} required/>
          <Input label="Expiry (month and year)" name="expiry" type="month" min={minMonth} autoComplete="cc-exp" required/>
        </div>
        {error&&<p className="error" role="alert">{error}</p>}
        <div className="actions"><Button type="submit" disabled={busy}>{busy?'Saving…':'Save card'}</Button></div>
      </form></section>
    <Toast message={toast} onClose={()=>setToast('')}/></div>;
}
