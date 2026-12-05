import {useState} from 'react';
import {MessageSquare,Bike} from 'lucide-react';
import {api} from '../../shared/api';
import {Button,EmptyState,ErrorState,Input,Loading,Modal,Toast} from '../../shared/ui';
import {money,useData} from '../student4/common';
import {StarPicker,dateTime} from './common';
import './student5.css';

function FeedbackForm({delivery,onClose,onSaved}){
  const [rating,setRating]=useState(0),[busy,setBusy]=useState(false),[error,setError]=useState('');
  async function submit(e){
    e.preventDefault();
    if(!rating){setError('Choose a rating from 1 to 5 stars.');return;}
    setBusy(true);setError('');
    const v=Object.fromEntries(new FormData(e.currentTarget));
    try{const r=await api(`/customer/deliveries/${delivery.suborder_id}/feedback`,{headline:v.headline,description:v.description,rating});onSaved(r.message);}
    catch(x){setError(x.message);}finally{setBusy(false);}
  }
  return <Modal title={'Feedback for '+delivery.business_name} onClose={onClose} busy={busy}>
    <form className="form-panel" onSubmit={submit}>
      <Input label="Headline" name="headline" maxLength={100} required placeholder="Sum it up in a few words"/>
      <label className="field"><span>What happened (optional)</span>
        <textarea name="description" maxLength={500} rows={4} placeholder="Tell the business what was good or what went wrong"/></label>
      <label className="field"><span>Your rating</span><StarPicker value={rating} onChange={setRating} disabled={busy} label="Rating for the business"/></label>
      {error&&<p className="error" role="alert">{error}</p>}
      <div className="actions"><Button variant="secondary" onClick={onClose} disabled={busy}>Cancel</Button>
        <Button type="submit" disabled={busy}>{busy?'Sending…':'Send feedback'}</Button></div>
    </form></Modal>;
}

function RiderForm({delivery,onClose,onSaved}){
  const [rating,setRating]=useState(0),[busy,setBusy]=useState(false),[error,setError]=useState('');
  async function submit(e){
    e.preventDefault();
    if(!rating){setError('Choose a rating from 1 to 5 stars.');return;}
    setBusy(true);setError('');
    try{const r=await api(`/customer/deliveries/${delivery.suborder_id}/rate-rider`,{rider_rating:rating});onSaved(r.message);}
    catch(x){setError(x.message);}finally{setBusy(false);}
  }
  return <Modal title={'Rate '+(delivery.rider_name||'your rider')} onClose={onClose} busy={busy}>
    <form className="form-panel" onSubmit={submit}>
      <p>How was the delivery of your order from {delivery.business_name}?</p>
      <StarPicker value={rating} onChange={setRating} disabled={busy} label="Rating for the rider"/>
      {error&&<p className="error" role="alert">{error}</p>}
      <div className="actions"><Button variant="secondary" onClick={onClose} disabled={busy}>Cancel</Button>
        <Button type="submit" disabled={busy}>{busy?'Sending…':'Send rating'}</Button></div>
    </form></Modal>;
}

export default function Feedback(){
  const list=useData('/customer/deliveries');
  const [feedbackFor,setFeedbackFor]=useState(null),[riderFor,setRiderFor]=useState(null),[toast,setToast]=useState('');
  const done=message=>{setFeedbackFor(null);setRiderFor(null);setToast(message);list.reload();};

  if(list.loading)return <Loading/>;
  if(list.error)return <div className="workspace"><ErrorState message={list.error} retry={list.reload}/></div>;
  const deliveries=list.data;

  return <div className="workspace">
    <div className="page-heading"><div><p className="eyebrow">Ordering</p><h1>Feedback</h1></div></div>
    <section className="panel"><div className="panel-title"><h2>My delivered orders</h2><span>{deliveries.length} delivered</span></div>
      {!deliveries.length?<EmptyState text="Nothing has been delivered yet. You can leave feedback once an order arrives."/>:
        deliveries.map(d=><div key={d.suborder_id} className="s5-line">
          <div><strong>{d.business_name} · order #{d.order_id}</strong>
            <small>Delivered {dateTime(d.delivered_at)} · {money(d.total_price)} · rider {d.rider_name||'—'}</small>
            {d.feedback_id&&<small>Your feedback: “{d.headline}” · {d.business_rating}/5</small>}
            {d.rider_rating&&<small>You rated the rider {d.rider_rating}/5</small>}</div>
          <div className="s5-right">
            <Button variant="secondary" disabled={!!d.feedback_id} onClick={()=>setFeedbackFor(d)}>
              <MessageSquare size={15}/> {d.feedback_id?'Feedback sent':'Leave feedback'}</Button>
            <Button variant="secondary" disabled={!!d.rider_rating||!d.rider_name} onClick={()=>setRiderFor(d)}>
              <Bike size={15}/> {d.rider_rating?'Rider rated':'Rate rider'}</Button>
          </div></div>)}
    </section>
    {feedbackFor&&<FeedbackForm delivery={feedbackFor} onClose={()=>setFeedbackFor(null)} onSaved={done}/>}
    {riderFor&&<RiderForm delivery={riderFor} onClose={()=>setRiderFor(null)} onSaved={done}/>}
    <Toast message={toast} onClose={()=>setToast('')}/>
  </div>;
}
