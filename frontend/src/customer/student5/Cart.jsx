import {Fragment,useState} from 'react';
import {Link} from 'react-router-dom';
import {ShoppingCart,Trash2,Plus,CreditCard} from 'lucide-react';
import {api} from '../../shared/api';
import {Button,Confirmation,EmptyState,ErrorState,Loading,Toast} from '../../shared/ui';
import {money,useData} from '../student4/common';
import {useCustomer} from '../CustomerContext';
import './student5.css';

export default function Cart(){
  const cart=useData('/customer/cart'),{home}=useCustomer();
  const [toast,setToast]=useState(''),[error,setError]=useState(''),[busy,setBusy]=useState(false);
  const [removing,setRemoving]=useState(null),[confirmError,setConfirmError]=useState('');

  async function createCart(){
    setBusy(true);setError('');
    try{setToast((await api('/customer/cart',{})).message);cart.reload();}
    catch(x){setError(x.message);}finally{setBusy(false);}
  }
  async function remove(){
    setBusy(true);setConfirmError('');
    try{setToast((await api(`/customer/cart/items/${removing.product_id}/remove`,{})).message);setRemoving(null);cart.reload();}
    catch(x){setConfirmError(x.message);}finally{setBusy(false);}
  }

  if(cart.loading)return <Loading/>;
  if(cart.error)return <div className="workspace"><ErrorState message={cart.error} retry={cart.reload}/></div>;
  const c=cart.data;

  if(!home.active_address)return <div className="workspace"><div className="page-heading"><div><p className="eyebrow">Ordering</p><h1>My cart</h1></div></div>
    <div className="s5-banner"><p><b>You have no active address yet.</b> Add one before you start a cart.</p>
      <Link className="button primary" to="/customer/addresses">Add an address</Link></div></div>;

  if(!c.cart_id)return <div className="workspace"><div className="page-heading"><div><p className="eyebrow">Ordering</p><h1>My cart</h1></div></div>
    {error&&<p className="error" role="alert">{error}</p>}
    <section className="panel"><div className="panel-title"><h2>No open cart</h2></div>
      <div className="s5-inset"><p className="s5-muted">Create a cart for <b>{home.active_address.description}</b> ({home.active_address.zone_name}), then add products from any business that delivers there.</p>
        <Button disabled={busy} onClick={createCart}><Plus size={17}/> {busy?'Creating…':'Create cart'}</Button></div>
    </section><Toast message={toast} onClose={()=>setToast('')}/></div>;

  return <div className="workspace">
    <div className="page-heading"><div><p className="eyebrow">Ordering</p><h1>My cart</h1></div>
      {!!c.items.length&&<Link className="button primary" to="/customer/checkout"><CreditCard size={17}/> Go to checkout</Link>}</div>
    {error&&<p className="error" role="alert">{error}</p>}

    <section className="panel"><div className="panel-title"><h2>Delivering to</h2><span>{c.address?.zone_name}</span></div>
      <div className="s5-inset"><dl className="detail-list"><dt>Address</dt><dd>{c.address?.description}</dd>
        <dt>Delivery fee</dt><dd>{money(c.address?.delivery_fee)} for each business in the order</dd></dl></div></section>

    <section className="panel s5-gap"><div className="panel-title"><h2>Products</h2><span>{c.items.length} in the cart</span></div>
      {!c.items.length?<EmptyState text="Your cart is empty. Browse a business and add products to it."/>:
        c.items.map((item,i)=>{const head=i===0||item.business_name!==c.items[i-1].business_name;
          return <Fragment key={item.product_id}>
            {head&&<div className="s5-cat">{item.business_name}</div>}
            <div className="s5-line">
              <div><strong>{item.product_name}</strong>
                <small>{item.quantity} × {money(item.unit_price)}</small>
                {item.notes&&<small className="s5-note">Note: {item.notes}</small>}
                {!item.is_available&&<small className="s5-warn">This product is no longer available. Remove it before checking out.</small>}</div>
              <div className="s5-right">{money(item.line_total)}
                <Button variant="secondary" onClick={()=>{setConfirmError('');setRemoving(item);}}><Trash2 size={15}/> Remove</Button></div>
            </div></Fragment>;})}

      {!!c.items.length&&<div className="s5-totals">
        <div><span>Products</span><span>{money(c.subtotal)}</span></div>
        <div><span>Delivery fees ({c.businesses.length} {c.businesses.length===1?'business':'businesses'})</span><span>{money(c.delivery_fees)}</span></div>
        <div className="s5-sum"><span>Total</span><span>{money(c.total)}</span></div>
      </div>}
    </section>

    {!c.items.length&&<section className="panel s5-gap"><div className="panel-title"><h2>Add products</h2></div>
      <div className="s5-inset"><p className="s5-muted">Open a business and use the <b>Add to cart</b> button next to a product.</p>
        <Link className="button primary" to="/customer/browse"><ShoppingCart size={16}/> Browse businesses</Link></div></section>}

    {removing&&<Confirmation title="Remove this product?" confirmLabel="Remove product" busy={busy} error={confirmError}
      onConfirm={remove} onClose={()=>setRemoving(null)}
      description={`"${removing.product_name}" will be taken out of your cart.`}/>}
    <Toast message={toast} onClose={()=>setToast('')}/>
  </div>;
}
