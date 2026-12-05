import {useState} from 'react';
import {ShoppingCart} from 'lucide-react';
import {api} from '../../shared/api';
import {Button,Input} from '../../shared/ui';
import './student5.css';

export default function AddToCart({product,disabled,onDone}){
  const [open,setOpen]=useState(false),[quantity,setQuantity]=useState(1),[notes,setNotes]=useState(''),[busy,setBusy]=useState(false);

  async function add(e){
    e.preventDefault();
    const q=Number(quantity);
    if(!Number.isInteger(q)||q<1||q>10){onDone('','Choose a quantity between 1 and 10.');return;}
    setBusy(true);
    try{
      const cart=await api('/customer/cart');
      if(!cart.cart_id)await api('/customer/cart',{});
      const r=await api('/customer/cart/items',{product_id:product.product_id,quantity:q,notes:notes.trim()||null});
      setOpen(false);setQuantity(1);setNotes('');
      onDone(r.message,'');
    }catch(x){onDone('',x.message);}
    finally{setBusy(false);}
  }

  if(disabled)return null;
  if(!open)return <Button variant="secondary" onClick={()=>setOpen(true)}><ShoppingCart size={15}/> Add to cart</Button>;

  return <form className="s5-add" onSubmit={add}>
    <Input className="s5-qty" label="Quantity" type="number" min={1} max={10} value={quantity} onChange={e=>setQuantity(e.target.value)} required/>
    <Input label="Note (optional)" maxLength={255} value={notes} onChange={e=>setNotes(e.target.value)} placeholder="No onions, extra sauce…"/>
    <Button type="submit" disabled={busy}>{busy?'Adding…':'Add'}</Button>
    <Button variant="secondary" disabled={busy} onClick={()=>setOpen(false)}>Cancel</Button>
  </form>;
}
