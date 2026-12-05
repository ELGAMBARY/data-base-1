// 3.5d My cart (create, add, remove) and 3.5e checkout with a full breakdown of the total.
import {Fragment,useEffect,useState} from 'react';
import {Link,useLocation,useNavigate} from 'react-router-dom';
import {MapPin,ShoppingCart,Trash2,Receipt,Plus} from 'lucide-react';
import {api} from '../../shared/api';
import {Button,Confirmation,EmptyState,ErrorState,Loading,Select,StatusBadge,Toast} from '../../shared/ui';
import {money,useData} from '../student4/common';
import {useCustomer} from '../CustomerContext';
import './student5.css';

const voucherLabel=v=>`${v.promo_code} · ${v.is_percentage?`${Number(v.amount)}% off`:`${money(v.amount)} off`} · until ${String(v.expiry_date).slice(0,10)}`;

function Bill({summary}){
  if(!summary)return null;
  return <div className="s5-bill" aria-live="polite">
    {summary.businesses.map(b=><Fragment key={b.business_id}>
      <div className="row"><strong>{b.business_name}</strong><span>{money(b.total)}</span></div>
      <div className="row sub"><span>{b.items} item{b.items===1?'':'s'}</span><span>{money(b.subtotal)}</span></div>
      <div className="row sub"><span>Delivery fee</span><span>{money(b.delivery_fee)}</span></div>
    </Fragment>)}
    <div className="row" style={{marginTop:6}}><span>Products subtotal</span><span>{money(summary.subtotal)}</span></div>
    <div className="row"><span>Delivery fees ({summary.businesses.length} × {money(summary.delivery_fee_each)})</span><span>{money(summary.delivery_fees)}</span></div>
    {summary.voucher&&<div className="row discount"><span>Voucher {summary.voucher.promo_code}</span><span>− {money(summary.discount)}</span></div>}
    <div className="row total"><span>You pay</span><span>{money(summary.total)}</span></div>
    <p className="field-note" style={{margin:0}}>Each business delivers its part separately, so each one adds the delivery fee of your zone. The voucher applies to the products subtotal only.</p>
  </div>;
}

function Checkout({data,onPlaced}){
  const [method,setMethod]=useState('Cash'),[cardId,setCardId]=useState(''),[voucherId,setVoucherId]=useState('');
  const [preview,setPreview]=useState(null),[error,setError]=useState(''),[confirming,setConfirming]=useState(false),[busy,setBusy]=useState(false);
  useEffect(()=>{
    let live=true;
    if(!voucherId)return;
    api(`/customer/checkout/preview?voucher_id=${voucherId}`).then(s=>{if(live){setPreview(s);setError('');}}).catch(x=>{if(live){setError(x.message);setVoucherId('');}});
    return ()=>{live=false;};
  },[voucherId,data.summary]);
  const summary=voucherId&&String(preview?.voucher?.voucher_id)===voucherId?preview:data.summary,pending=!!voucherId&&summary===data.summary;
  function review(e){
    e.preventDefault();setError('');
    if(pending)return;
    if(method==='Card'&&!cardId){setError('Choose one of your saved cards, or pay with Cash or Wallet.');return;}
    if(method==='Wallet'&&Number(data.wallet_balance)<Number(summary.total)){setError('Your wallet balance is not enough. Choose Cash or Card.');return;}
    setConfirming(true);
  }
  async function place(){
    setBusy(true);setError('');
    try{const r=await api('/customer/checkout',{payment_method:method,card_id:method==='Card'?Number(cardId):null,voucher_id:voucherId?Number(voucherId):null});onPlaced(r.message);}
    catch(x){setError(x.message);setConfirming(false);}finally{setBusy(false);}
  }
  const card=data.cards.find(c=>String(c.card_id)===cardId);
  return <section className="panel"><div className="panel-title"><h2><Receipt size={18}/> Checkout</h2></div>
    <form className="s4-form" onSubmit={review}>
      <p className="field-note">How do you want to pay?</p>
      <div className="s5-pay" role="radiogroup" aria-label="Payment method">
        {['Cash','Card','Wallet'].map(m=><label key={m}><input type="radio" name="payment_method" value={m} checked={method===m} onChange={()=>setMethod(m)}/>{m}{m==='Wallet'&&<span className="s4-muted"> ({money(data.wallet_balance)})</span>}</label>)}
      </div>
      {method==='Card'&&(data.cards.length?<Select label="Card" value={cardId} onChange={e=>setCardId(e.target.value)} required><option value="" disabled>Choose a saved card</option>{data.cards.map(c=><option key={c.card_id} value={c.card_id}>•••• {c.last4} · {c.card_holder_name}</option>)}</Select>
        :<p className="s4-warn">You have no valid saved card. <Link to="/customer/cards">Save a card</Link> or choose another method.</p>)}
      <Select label="Voucher (optional)" value={voucherId} onChange={e=>setVoucherId(e.target.value)}><option value="">No voucher</option>{data.vouchers.map(v=><option key={v.voucher_id} value={v.voucher_id}>{voucherLabel(v)}</option>)}</Select>
      {!data.vouchers.length&&<p className="field-note">You have no vouchers you can use right now.</p>}
      <h3 style={{margin:'18px 0 8px'}}>What you will pay, and why</h3>
    </form>
    <Bill summary={summary}/>
    <div className="s4-form">{error&&<p className="error" role="alert">{error}</p>}
      <div className="actions"><Button onClick={review} disabled={busy||pending}>{pending?'Applying voucher…':`Review and place order · ${money(summary.total)}`}</Button></div></div>
    {confirming&&<Confirmation title="Place this order?" confirmLabel={`Pay ${money(summary.total)}`} busy={busy} error={error} onConfirm={place} onClose={()=>setConfirming(false)}
      description={`You will pay ${money(summary.total)} by ${method==='Card'&&card?`card ending ${card.last4}`:method.toLowerCase()} for ${summary.businesses.length} part${summary.businesses.length===1?'':'s'} delivered to ${data.address.description}.${summary.voucher?` Voucher ${summary.voucher.promo_code} will be used.`:''}`}/>}
  </section>;
}

export default function Cart(){
  const {data,error,loading,reload}=useData('/customer/cart'),{reloadHome}=useCustomer(),navigate=useNavigate(),location=useLocation();
  const [toast,setToast]=useState(location.state?.toast||''),[problem,setProblem]=useState(''),[busy,setBusy]=useState(false);
  async function act(path,body){setBusy(true);setProblem('');try{setToast((await api(path,body)).message);reload();}catch(x){setProblem(x.message);}finally{setBusy(false);}}
  if(loading)return <Loading/>;
  if(error)return <div className="workspace"><ErrorState message={error} retry={reload}/></div>;
  const {address,cart,items}=data,closed=items.some(i=>!i.is_open),blocked=items.filter(i=>!i.is_orderable||i.zone_id!==address?.zone_id);
  return <div className="workspace"><div className="page-heading"><div><p className="eyebrow">Shopping</p><h1>My cart</h1></div><Link className="button secondary" to="/customer/browse"><Plus size={16}/> Add more products</Link></div>
    {problem&&<p className="error" role="alert">{problem}</p>}
    {!address?<div className="s4-banner"><p><b>You have no active address.</b> Your cart belongs to your active address.</p><Link className="button primary" to="/customer/addresses">Add an address</Link></div>
    :<>
      <div className="identity"><MapPin size={16}/><span>Delivering to {address.description} · {address.zone_name}</span><Link className="text-link" to="/customer/addresses">Change</Link></div>
      {!cart?<section className="panel"><EmptyState text="You have no cart for your active address yet."/><div className="s4-form actions" style={{justifyContent:'center'}}><Button disabled={busy} onClick={()=>act('/customer/cart',{})}><ShoppingCart size={16}/> Create my cart</Button></div></section>
      :<div className="s5-layout">
        <section className="panel"><div className="panel-title"><h2>Items</h2><span>{items.reduce((s,i)=>s+i.quantity,0)} items</span></div>
          {!items.length&&<EmptyState text="Your cart is empty. Open a business and add products."/>}
          {items.map((it,i)=><Fragment key={it.product_id}>
            {(i===0||items[i-1].business_id!==it.business_id)&&<div className="s4-cat">{it.business_name}{!it.is_open&&' · closed now'}</div>}
            <div className="s5-line"><div><strong>{it.product_name}</strong><small>{it.quantity} × {money(it.unit_price)}{it.notes?` · Note: ${it.notes}`:''}</small>
              {!it.is_orderable&&<StatusBadge value="Unavailable"/>}</div>
              <strong>{money(it.line_total)}</strong>
              <Button variant="secondary" disabled={busy} aria-label={`Remove ${it.product_name} from cart`} onClick={()=>act(`/customer/cart/items/${it.product_id}/remove`,{})}><Trash2 size={15}/> Remove</Button></div>
          </Fragment>)}
          {blocked.length>0&&<p className="s4-warn" style={{margin:'12px 24px 20px'}}>Remove the unavailable items before checking out.</p>}
          {closed&&!blocked.length&&<p className="s4-warn" style={{margin:'12px 24px 20px'}}>A business in your cart is closed now. You can check out during its opening hours.</p>}
        </section>
        {items.length>0&&<Checkout data={data} onPlaced={message=>{reloadHome();navigate('/customer/orders',{state:{toast:message}});}}/>}
      </div>}
    </>}
    <Toast message={toast} onClose={()=>setToast('')}/></div>;
}
