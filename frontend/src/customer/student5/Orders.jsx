// 3.6c My orders (progress and estimated arrival), 3.6d cancel and reorder, 3.6e feedback and rider rating.
import {useState} from 'react';
import {Link,useLocation,useNavigate} from 'react-router-dom';
import {Clock,RotateCcw,XCircle,MessageSquare,Bike} from 'lucide-react';
import {api} from '../../shared/api';
import {Button,Confirmation,EmptyState,ErrorState,Input,Loading,Modal,Select,StatusBadge,Toast} from '../../shared/ui';
import {money,useData} from '../student4/common';
import {useCustomer} from '../CustomerContext';
import {StarPicker} from './common';
import './student5.css';

const STEPS=['Placed','Assigned','Picked Up','Delivered'];
const when=v=>v?new Date(v).toLocaleString([], {dateStyle:'medium',timeStyle:'short'}):'';
const clock=v=>new Date(v).toLocaleTimeString([], {hour:'2-digit',minute:'2-digit'});

function Progress({part}){
  const cancelled=part.status==='Cancelled',reached=STEPS.indexOf(part.status);
  const stamp={Placed:part.order_date,Assigned:part.assigned_at,'Picked Up':part.picked_up_at,Delivered:part.delivered_at};
  return <ol className={'s5-steps'+(cancelled?' cancelled':'')} aria-label={`Progress of the ${part.business_name} part: ${part.status}`}>
    {STEPS.map((s,i)=><li key={s} className={!cancelled&&i<=reached?'done':''}>{s}{!cancelled&&i<=reached&&stamp[s]&&<><br/><span className="s4-muted">{clock(stamp[s])}</span></>}</li>)}
  </ol>;
}

function FeedbackForm({part,onClose,onSaved}){
  const [rating,setRating]=useState(0),[riderRating,setRiderRating]=useState(0),[busy,setBusy]=useState(false),[error,setError]=useState('');
  const review=part.can_review,rider=part.can_rate_rider;
  async function submit(e){
    e.preventDefault();setError('');
    const v=Object.fromEntries(new FormData(e.currentTarget));
    if(review&&!rating)return setError('Choose a rating from 1 to 5 stars for the business.');
    if(review&&!v.headline?.trim())return setError('Write a short headline for your feedback.');
    if(!review&&rider&&!riderRating)return setError('Choose a rating from 1 to 5 stars for the rider.');
    setBusy(true);const done=[];
    try{
      if(review){await api(`/customer/suborders/${part.suborder_id}/feedback`,{headline:v.headline.trim(),description:v.description?.trim()||null,rating});done.push('feedback');}
      if(rider&&riderRating){await api(`/customer/suborders/${part.suborder_id}/rate-rider`,{rider_rating:riderRating});done.push('rider rating');}
      onSaved(`Thank you. Your ${done.join(' and ')} ${done.length>1?'were':'was'} saved.`);
    }catch(x){setError(done.length?`Your ${done.join(' and ')} was saved, but: ${x.message}`:x.message);if(done.length)onSaved('',true);}
    finally{setBusy(false);}
  }
  return <Modal title={`Rate your ${part.business_name} delivery`} onClose={onClose} busy={busy}><form className="form-panel" onSubmit={submit}>
    {review&&<><StarPicker label="How was the business?" value={rating} onChange={setRating}/>
      <Input label="Headline" name="headline" maxLength={100} required placeholder="e.g. Hot and on time"/>
      <label className="field"><span>Comment (optional)</span><textarea name="description" maxLength={500} rows={3}/></label></>}
    {rider&&<StarPicker label={`How was your rider${part.rider_name?`, ${part.rider_name}`:''}?${review?' (optional)':''}`} value={riderRating} onChange={setRiderRating}/>}
    {error&&<p className="error" role="alert">{error}</p>}
    <div className="actions"><Button variant="secondary" onClick={onClose} disabled={busy}>Cancel</Button><Button type="submit" disabled={busy}>{busy?'Sending…':'Send'}</Button></div>
  </form></Modal>;
}

function ReorderForm({order,addresses,onClose,onSaved}){
  const same=addresses.filter(a=>a.zone_id===order.parts[0]?.zone_id);
  const [addressId,setAddressId]=useState(String((same.find(a=>a.is_active)||same[0])?.address_id||'')),[busy,setBusy]=useState(false),[error,setError]=useState('');
  async function submit(e){e.preventDefault();setBusy(true);setError('');try{onSaved((await api(`/customer/orders/${order.order_id}/reorder`,{address_id:Number(addressId)})).message);}catch(x){setError(x.message);}finally{setBusy(false);}}
  return <Modal title={`Reorder order #${order.order_id}`} onClose={onClose} busy={busy}><form className="form-panel" onSubmit={submit}>
    <p>The products that are still available go into a new cart for the address you choose. That address becomes your active address, and you review the cart before paying.</p>
    {same.length?<Select label={`Deliver to (addresses in ${order.zone_name})`} value={addressId} onChange={e=>setAddressId(e.target.value)} required>
      {same.map(a=><option key={a.address_id} value={a.address_id}>{a.description}{a.is_active?' (active)':''}</option>)}</Select>
      :<p className="s4-warn">You have no address in {order.zone_name}, where this order was delivered. <Link to="/customer/addresses">Add an address</Link> in that zone first.</p>}
    {error&&<p className="error" role="alert">{error}</p>}
    <div className="actions"><Button variant="secondary" onClick={onClose} disabled={busy}>Cancel</Button><Button type="submit" disabled={busy||!same.length}>{busy?'Creating cart…':'Create the cart'}</Button></div>
  </form></Modal>;
}

function Order({order,onCancel,onReorder,onFeedback}){
  const active=!['Delivered','Cancelled'].includes(order.status);
  return <article className="s5-order">
    <div className="s5-order-head"><div><h3>Order #{order.order_id}</h3><span className="s4-muted">{when(order.order_date)} · {order.address_description} · {order.zone_name}</span></div>
      <div className="s4-row" style={{display:'flex',gap:10,alignItems:'center',flexWrap:'wrap'}}>
        {active&&order.eta&&<span className="s5-eta"><Clock size={15}/> Arrives by about {clock(order.eta)}</span>}
        <StatusBadge value={order.status}/><strong>{money(order.total_amount)}</strong></div></div>
    {order.parts.map(p=><div className="s5-part" key={p.suborder_id}>
      <div style={{display:'flex',justifyContent:'space-between',gap:10,flexWrap:'wrap'}}>
        <div><strong>{p.business_name}</strong> <span className="s4-muted">· {money(p.total_price)} + {money(p.delivery_fee)} delivery</span>
          <div className="s4-muted" style={{fontSize:'.86rem'}}>{p.items.map(i=>`${i.quantity}× ${i.product_name}`).join(', ')}</div></div>
        <StatusBadge value={p.status}/></div>
      <Progress part={p}/>
      <div className="s4-row" style={{display:'flex',gap:'6px 16px',flexWrap:'wrap',fontSize:'.86rem'}}>
        {p.rider_name&&<span><Bike size={14}/> Rider: {p.rider_name}{p.rider_rating!=null&&` · you rated ${p.rider_rating}★`}</span>}
        {p.estimate&&<span title={`Estimated from ${p.estimate.basis}.`}><Clock size={14}/> Expected around {clock(p.estimate.eta)} (about {p.estimate.minutes_left} min). Based on {p.estimate.basis}.</span>}
        {p.status==='Delivered'&&p.tracking_time!=null&&<span>Delivered {p.tracking_time} min after pickup</span>}
        {p.feedback_id&&<span>Your feedback: {p.feedback_rating}★ “{p.feedback_headline}”</span>}
      </div>
      {(p.can_review||p.can_rate_rider)&&<div><Button variant="secondary" onClick={()=>onFeedback(p)}><MessageSquare size={15}/> {p.can_review?'Leave feedback':'Rate the rider'}</Button></div>}
    </div>)}
    <div className="s5-part" style={{background:'#fbfcf7'}}>
      <div className="s4-row" style={{display:'flex',gap:'6px 16px',flexWrap:'wrap',fontSize:'.86rem'}}>
        <span>Paid by {order.payment_method||'—'}</span>{Number(order.discount_amount)>0&&<span>Voucher discount {money(order.discount_amount)}</span>}
        {Number(order.refunded_amount)>0&&<span>Refunded {money(order.refunded_amount)}</span>}</div>
      <div className="s4-actions">
        {order.can_cancel&&<Button variant="secondary" onClick={()=>onCancel(order)}><XCircle size={15}/> Cancel order</Button>}
        <Button variant="secondary" onClick={()=>onReorder(order)}><RotateCcw size={15}/> Reorder</Button></div></div>
  </article>;
}

export default function Orders(){
  const {data,error,loading,reload}=useData('/customer/orders'),{reloadHome}=useCustomer(),location=useLocation(),navigate=useNavigate();
  const [toast,setToast]=useState(location.state?.toast||''),[cancelling,setCancelling]=useState(null),[reordering,setReordering]=useState(null),[feedback,setFeedback]=useState(null);
  const [busy,setBusy]=useState(false),[confirmError,setConfirmError]=useState('');
  const done=(message,keepOpen)=>{if(!keepOpen){setCancelling(null);setReordering(null);setFeedback(null);}if(message)setToast(message);reload();reloadHome();};
  async function cancel(){setBusy(true);setConfirmError('');try{done((await api(`/customer/orders/${cancelling.order_id}/cancel`,{})).message);}catch(x){setConfirmError(x.message);}finally{setBusy(false);}}
  if(loading)return <Loading/>;
  if(error)return <div className="workspace"><ErrorState message={error} retry={reload}/></div>;
  const orders=data.orders,live=orders.filter(o=>!['Delivered','Cancelled'].includes(o.status)),past=orders.filter(o=>['Delivered','Cancelled'].includes(o.status));
  return <div className="workspace"><div className="page-heading"><div><p className="eyebrow">Orders</p><h1>My orders</h1></div><Button variant="secondary" onClick={reload}><RotateCcw size={15}/> Refresh</Button></div>
    <p className="s4-question">Where is my order now, and when will it arrive?</p>
    <section className="panel"><div className="panel-title"><h2>On the way</h2><span>{live.length}</span></div>
      {!live.length?<EmptyState text="You have no orders on the way."/>:live.map(o=><Order key={o.order_id} order={o} onCancel={x=>{setConfirmError('');setCancelling(x);}} onReorder={setReordering} onFeedback={setFeedback}/>)}</section>
    <section className="panel s4-gap"><div className="panel-title"><h2>Past orders</h2><span>{past.length}</span></div>
      {!past.length?<EmptyState text="No delivered or cancelled orders yet."/>:past.map(o=><Order key={o.order_id} order={o} onCancel={setCancelling} onReorder={setReordering} onFeedback={setFeedback}/>)}</section>
    {cancelling&&<Confirmation title={`Cancel order #${cancelling.order_id}?`} confirmLabel="Cancel order" busy={busy} error={confirmError} onConfirm={cancel} onClose={()=>setCancelling(null)}
      description={`All ${cancelling.parts.length} part${cancelling.parts.length===1?'':'s'} of this order will be cancelled and this cannot be undone. `+
        (cancelling.payment_method==='Cash'?'You paid cash, so there is nothing to refund.':`${money(cancelling.refund_amount)} will be refunded to your wallet.`)+
        (Number(cancelling.discount_amount)>0?' Your voucher will be returned so you can use it again.':'')}/>}
    {reordering&&<ReorderForm order={reordering} addresses={data.addresses} onClose={()=>setReordering(null)} onSaved={m=>{reloadHome();navigate('/customer/cart',{state:{toast:m}});}}/>}
    {feedback&&<FeedbackForm part={feedback} onClose={()=>setFeedback(null)} onSaved={done}/>}
    <Toast message={toast} onClose={()=>setToast('')}/></div>;
}
