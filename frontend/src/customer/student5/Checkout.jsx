import {useState} from 'react';
import {Link,useNavigate} from 'react-router-dom';
import {Banknote,CreditCard,Wallet,Tag} from 'lucide-react';
import {api} from '../../shared/api';
import {Button,Confirmation,EmptyState,ErrorState,Loading,Select,Toast} from '../../shared/ui';
import {money,useData} from '../student4/common';
import './student5.css';

const METHODS=[
  {value:'Cash',icon:Banknote,title:'Cash on delivery',note:'Pay the rider when it arrives.'},
  {value:'Card',icon:CreditCard,title:'Saved card',note:'Pay now with a saved card.'},
  {value:'Wallet',icon:Wallet,title:'Wallet balance',note:'Pay from your account balance.'}
];

export default function Checkout(){
  const page=useData('/customer/checkout'),navigate=useNavigate();
  const [method,setMethod]=useState('Cash'),[cardId,setCardId]=useState(''),[voucherId,setVoucherId]=useState('');
  const [discount,setDiscount]=useState(0),[toast,setToast]=useState(''),[error,setError]=useState('');
  const [busy,setBusy]=useState(false),[confirming,setConfirming]=useState(false),[confirmError,setConfirmError]=useState('');

  async function applyVoucher(){
    setError('');
    if(!voucherId){setDiscount(0);setToast('No voucher used.');return;}
    setBusy(true);
    try{const r=await api('/customer/checkout/voucher',{voucher_id:voucherId});setDiscount(r.discount);setToast(r.message);}
    catch(x){setDiscount(0);setError(x.message);}finally{setBusy(false);}
  }
  async function confirm(){
    setBusy(true);setConfirmError('');
    try{
      const r=await api('/customer/checkout',{payment_method:method,voucher_id:voucherId||null,card_id:method==='Card'?cardId:null});
      setConfirming(false);navigate('/customer/orders',{state:{placed:r.message}});
    }catch(x){setConfirmError(x.message);}finally{setBusy(false);}
  }

  if(page.loading)return <Loading/>;
  if(page.error)return <div className="workspace"><ErrorState message={page.error} retry={page.reload}/></div>;
  const c=page.data;

  if(!c.cart_id||!c.items.length)return <div className="workspace">
    <div className="page-heading"><div><p className="eyebrow">Ordering</p><h1>Checkout</h1></div></div>
    <section className="panel"><EmptyState text="There is nothing to check out. Add products to your cart first."/>
      <div className="s5-inset"><Link className="button primary" to="/customer/cart">Go to my cart</Link></div></section></div>;

  const total=Number((c.subtotal+c.delivery_fees-discount).toFixed(2));
  const walletShort=method==='Wallet'&&Number(c.wallet_balance)<total;
  const noCard=method==='Card'&&!c.cards.length;

  return <div className="workspace">
    <div className="page-heading"><div><p className="eyebrow">Ordering</p><h1>Checkout</h1></div>
      <Link className="button secondary" to="/customer/cart">Back to cart</Link></div>
    {error&&<p className="error" role="alert">{error}</p>}

    <section className="panel"><div className="panel-title"><h2>What you are ordering</h2><span>{c.address?.zone_name}</span></div>
      {c.businesses.map(b=><div key={b.business_id} className="s5-line">
        <div><strong>{b.business_name}</strong><small>Delivery fee {money(b.delivery_fee)}</small></div>
        <div className="s5-right">{money(b.items_total)}</div></div>)}
      <div className="s5-totals">
        <div><span>Products</span><span>{money(c.subtotal)}</span></div>
        <div><span>Delivery fees ({c.businesses.length} {c.businesses.length===1?'business':'businesses'})</span><span>{money(c.delivery_fees)}</span></div>
        <div><span>Voucher discount</span><span>{discount>0?'− '+money(discount):money(0)}</span></div>
        <div className="s5-sum"><span>Total to pay</span><span>{money(total)}</span></div>
      </div>
    </section>

    <section className="panel s5-gap"><div className="panel-title"><h2>Voucher</h2><span>optional</span></div>
      <div className="s5-inset">
        {!c.vouchers.length?<p className="s5-muted">You have no vouchers that can be used right now.</p>:
          <div className="s5-add">
            <Select label="My vouchers" value={voucherId} onChange={e=>{setVoucherId(e.target.value);setDiscount(0);}}>
              <option value="">No voucher</option>
              {c.vouchers.map(v=><option key={v.voucher_id} value={v.voucher_id}>
                {v.promo_code} — {v.is_percentage?`${Number(v.amount)}% off`:`${money(v.amount)} off`} (expires {String(v.expiry_date).slice(0,10)})</option>)}
            </Select>
            <Button variant="secondary" disabled={busy} onClick={applyVoucher}><Tag size={15}/> Apply voucher</Button>
          </div>}
      </div></section>

    <section className="panel s5-gap"><div className="panel-title"><h2>How you want to pay</h2></div>
      <div className="s5-pay">
        {METHODS.map(({value,icon:Icon,title,note})=><label key={value} className={method===value?'on':''}>
          <input type="radio" name="payment" value={value} checked={method===value} onChange={()=>setMethod(value)}/>
          <span style={{flex:1}}><strong><Icon size={15}/> {title}</strong><span>{note}</span></span></label>)}
      </div>
      {method==='Card'&&<div className="s5-inset">
        {!c.cards.length?<p className="s5-warn">You have no valid saved card. <Link to="/customer/cards">Add a card</Link> or choose Cash or Wallet.</p>:
          <Select label="Pay with" value={cardId} onChange={e=>setCardId(e.target.value)}>
            <option value="" disabled>Choose a card</option>
            {c.cards.map(card=><option key={card.card_id} value={card.card_id}>{card.card_holder_name} — **** {card.last_four_digits}</option>)}
          </Select>}
      </div>}
      {method==='Wallet'&&<div className="s5-inset">
        <p className={walletShort?'s5-warn':'s5-muted'}>Your wallet balance is {money(c.wallet_balance)}.
          {walletShort?' That is less than the total, so choose Cash or a card instead.':''}</p></div>}
    </section>

    <div className="s5-inset s5-gap">
      <Button disabled={busy||walletShort||noCard||(method==='Card'&&!cardId)} onClick={()=>{setConfirmError('');setConfirming(true);}}>
        Place the order — {money(total)}</Button>
    </div>

    {confirming&&<Confirmation title="Place this order?" confirmLabel={'Pay '+money(total)} busy={busy} error={confirmError}
      onConfirm={confirm} onClose={()=>setConfirming(false)}
      description={`${money(total)} will be charged by ${method==='Cash'?'cash on delivery':method==='Wallet'?'your wallet':'your saved card'}.`}/>}
    <Toast message={toast} onClose={()=>setToast('')}/>
  </div>;
}
