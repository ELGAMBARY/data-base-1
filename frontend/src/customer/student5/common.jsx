// Student 5 shared pieces: the add-to-cart control and the star picker.
import {useState} from 'react';
import {ShoppingCart,Star} from 'lucide-react';
import {api} from '../../shared/api';
import {Button} from '../../shared/ui';
import './student5.css';

// 3.5d Add a product with a quantity (1 to 10) and an optional note. Creates the cart through Create_Cart when needed.
export function AddToCart({product,disabled,onDone}){
  const [quantity,setQuantity]=useState(1),[notes,setNotes]=useState(''),[busy,setBusy]=useState(false);
  async function add(e){
    e.preventDefault();
    const q=Number(quantity);
    if(!Number.isInteger(q)||q<1||q>10){onDone('', 'Choose a quantity from 1 to 10.');return;}
    setBusy(true);
    try{const r=await api('/customer/cart/items',{product_id:product.product_id,quantity:q,notes:notes.trim()||null});setQuantity(1);setNotes('');onDone(`${product.product_name}: ${r.message}`,'');}
    catch(x){onDone('',x.message);}finally{setBusy(false);}
  }
  return <form className="s5-add" onSubmit={add} aria-label={`Add ${product.product_name} to cart`}>
    <label className="field"><span>Qty</span><input type="number" min="1" max="10" step="1" required value={quantity} onChange={e=>setQuantity(e.target.value)}/></label>
    <label className="field"><span>Note (optional)</span><input type="text" maxLength={255} placeholder="e.g. no onions" value={notes} onChange={e=>setNotes(e.target.value)}/></label>
    <Button type="submit" disabled={busy||disabled}><ShoppingCart size={15}/> {busy?'Adding…':'Add to cart'}</Button>
  </form>;
}

export function StarPicker({label,value,onChange}){
  return <fieldset style={{border:0,padding:0,margin:0}}><legend className="field-note" style={{marginBottom:4}}>{label}</legend>
    <div className="s5-stars" role="radiogroup" aria-label={label}>{[1,2,3,4,5].map(n=><button key={n} type="button" role="radio" aria-checked={value===n} aria-label={`${n} star${n>1?'s':''}`} className={n<=value?'on':''} onClick={()=>onChange(n)}><Star size={26} fill={n<=value?'currentColor':'none'}/></button>)}</div></fieldset>;
}
