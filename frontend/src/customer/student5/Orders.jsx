import {useEffect,useState} from 'react';
import {useLocation} from 'react-router-dom';
import {Clock,RotateCcw,XCircle,Eye} from 'lucide-react';
import {api} from '../../shared/api';
import {Button,Confirmation,EmptyState,ErrorState,Loading,Select,StatusBadge,Toast} from '../../shared/ui';
import {money,useData} from '../student4/common';
import {useCustomer} from '../CustomerContext';
import {Steps,clock,dateTime} from './common';
import './student5.css';

function OrderParts({orderId}){
  const detail=useData(`/customer/orders/${orderId}`);
  if(detail.loading)return <div className="s5-inset"><Loading/></div>;
  if(detail.error)return <div className="s5-inset"><ErrorState message={detail.error} retry={detail.reload}/></div>;
  return detail.data.parts.map(p=><div key={p.suborder_id} className="s5-part">
    <div className="s5-part-head"><strong>{p.business_name}</strong><StatusBadge value={p.status}/></div>
    <Steps status={p.status}/>
    <div className="s5-times">
      <span>Products {money(p.total_price)}</span><span>Delivery {money(p.delivery_fee)}</span>
      <span>Rider: {p.rider_name||'not assigned yet'}</span>
      {p.assigned_at&&<span>Assigned {clock(p.assigned_at)}</span>}
      {p.picked_up_at&&<span>Picked up {clock(p.picked_up_at)}</span>}
      {p.delivered_at&&<span>Delivered {dateTime(p.delivered_at)}</span>}
    </div>
    {p.estimated_arrival&&<span className="s5-eta"><Clock size={14}/> Arriving about {clock(p.estimated_arrival)}</span>}
  </div>);
}

export default function Orders(){
  const list=useData('/customer/orders'),addresses=useData('/customer/addresses-list'),{reloadHome}=useCustomer();
  const location=useLocation();
  const [open,setOpen]=useState(null),[cancelling,setCancelling]=useState(null),[repeating,setRepeating]=useState(null);
  const [addressId,setAddressId]=useState(''),[toast,setToast]=useState('');
  const [busy,setBusy]=useState(false),[confirmError,setConfirmError]=useState('');

  useEffect(()=>{if(location.state?.placed)setToast(location.state.placed);},[location.state]);

  async function cancel(){
    setBusy(true);setConfirmError('');
    try{const r=await api(`/customer/orders/${cancelling.order_id}/cancel`,{});
      setCancelling(null);setToast(r.message);setOpen(null);list.reload();reloadHome();}
    catch(x){setConfirmError(x.message);}finally{setBusy(false);}
  }
  async function reorder(){
    setBusy(true);setConfirmError('');
    try{const r=await api(`/customer/orders/${repeating.order_id}/reorder`,{address_id:addressId});
      setRepeating(null);setToast(r.message);}
    catch(x){setConfirmError(x.message);}finally{setBusy(false);}
  }

  if(list.loading)return <Loading/>;
  if(list.error)return <div className="workspace"><ErrorState message={list.error} retry={list.reload}/></div>;
  const orders=list.data;

  return <div className="workspace">
    <div className="page-heading"><div><p className="eyebrow">Ordering</p><h1>My orders</h1></div></div>

    <section className="panel"><div className="panel-title"><h2>All my orders</h2><span>{orders.length} total</span></div>
      {!orders.length?<EmptyState text="You have not placed an order yet."/>:
        orders.map(o=><div key={o.order_id}>
          <div className="s5-line">
            <div><strong>Order #{o.order_id} <StatusBadge value={o.status}/></strong>
              <small>{dateTime(o.order_date)} · {o.zone_name} · {o.number_of_suborders} {o.number_of_suborders===1?'business':'businesses'} · paid by {o.payment_method}</small>
              {Number(o.discount_amount)>0&&<small>Voucher discount {money(o.discount_amount)}</small>}
              {Number(o.refunded_amount)>0&&<small>Refunded {money(o.refunded_amount)}</small>}</div>
            <div className="s5-right">{money(o.total_amount)}
              <Button variant="secondary" onClick={()=>setOpen(open===o.order_id?null:o.order_id)}><Eye size={15}/> {open===o.order_id?'Hide':'Track'}</Button>
              {(o.status==='Placed'||o.status==='In Progress')&&
                <Button variant="secondary" onClick={()=>{setConfirmError('');setCancelling(o);}}><XCircle size={15}/> Cancel</Button>}
              <Button variant="secondary" onClick={()=>{setConfirmError('');setAddressId('');setRepeating(o);}}><RotateCcw size={15}/> Reorder</Button>
            </div></div>
          {open===o.order_id&&<OrderParts orderId={o.order_id}/>}
        </div>)}
    </section>

    {cancelling&&<Confirmation title={`Cancel order #${cancelling.order_id}?`} confirmLabel="Yes, cancel the order"
      busy={busy} error={confirmError} onConfirm={cancel} onClose={()=>setCancelling(null)}
      description={`This cannot be undone. About ${money(Number(cancelling.total_amount)-Number(cancelling.refunded_amount||0))} will be refunded. Card and wallet payments go back to your wallet.`}/>}

    {repeating&&<Confirmation title={`Order #${repeating.order_id} again?`} confirmLabel="Create the new cart"
      busy={busy||!addressId} error={confirmError} onConfirm={reorder} onClose={()=>setRepeating(null)}
      description="A new cart is created with the products of this order that are still available.">
      <Select label="Deliver to" value={addressId} onChange={e=>setAddressId(e.target.value)} required>
        <option value="" disabled>Choose one of your addresses</option>
        {(addresses.data||[]).map(a=><option key={a.address_id} value={a.address_id}>{a.description} ({a.zone_name}){a.is_active?' — active':''}</option>)}
      </Select>
    </Confirmation>}

    <Toast message={toast} onClose={()=>setToast('')}/>
  </div>;
}
