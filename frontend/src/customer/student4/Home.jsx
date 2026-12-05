// 3.5a Customer home page: name, active address and wallet balance.
import {Link} from 'react-router-dom';
import {Compass,Heart,MapPin,CreditCard,ShoppingCart,ReceiptText} from 'lucide-react';
import {money} from './common';
import {useCustomer} from '../CustomerContext';

export default function Home(){
  const {home}=useCustomer(),a=home.active_address;
  return <div className="workspace"><p className="eyebrow">Customer workspace</p><h1>Hello, {home.first_name}<span>.</span></h1>
    {!a&&<div className="s4-banner" role="status"><p><b>You have no active address yet.</b> Add one so we can show businesses that deliver to you.</p><Link className="button primary" to="/customer/addresses">Add an address</Link></div>}
    <div className="metrics">
      <div className="metric"><span>Wallet balance</span><strong style={{fontSize:'clamp(1.8rem,3.4vw,3.4rem)'}}>{money(home.wallet_balance)}</strong></div>
      <div className="metric"><span>Delivery fee to your address</span><strong style={{fontSize:'clamp(1.8rem,3.4vw,3.4rem)'}}>{a?money(a.delivery_fee):'—'}</strong></div>
    </div>
    <section className="panel"><div className="panel-title"><h2>Active address</h2><Link to="/customer/addresses">Manage addresses ↗</Link></div>
      <div className="s4-inset">{a?<dl className="detail-list"><dt>Address</dt><dd>{a.description}</dd><dt>Zone</dt><dd>{a.zone_name}</dd></dl>:<p className="s4-muted">No active address. Orders are delivered to your active address.</p>}</div></section>
    <section className="panel s4-gap"><div className="panel-title"><h2>Where to next?</h2></div>
      <div className="s4-quick">
        <Link to="/customer/browse"><strong><Compass size={18}/> Browse businesses</strong><span>Search by name or pick a product category.</span></Link>
        <Link to="/customer/cart"><strong><ShoppingCart size={18}/> My cart</strong><span>Review your items and check out.</span></Link>
        <Link to="/customer/orders"><strong><ReceiptText size={18}/> My orders</strong><span>Track, cancel, reorder and leave feedback.</span></Link>
        <Link to="/customer/favorites"><strong><Heart size={18}/> Favorites</strong><span>Your saved products, businesses and picks for you.</span></Link>
        <Link to="/customer/addresses"><strong><MapPin size={18}/> Addresses</strong><span>Add, edit, delete or switch your active address.</span></Link>
        <Link to="/customer/cards"><strong><CreditCard size={18}/> Saved cards</strong><span>Save a card. Only the last 4 digits are shown.</span></Link>
      </div></section>
  </div>;
}
