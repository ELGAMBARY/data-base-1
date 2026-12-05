// Student 5: cart, checkout, orders and feedback (3.5d, 3.5e, 3.6c, 3.6d, 3.6e).
// Mounted by customer.js, which already checked that the signed-in user is an Active customer.
// The customer id ALWAYS comes from the session (req.actorId), never from the browser.
// Every change goes through the Milestone 2 procedure; the queries here only read the customer's own rows.
const express=require('express');
const {sql}=require('./db');
const {problem}=require('./shared/errors');
const {procedure}=require('./shared/role-auth');
const {text,isId}=require('./shared/validation');
const router=express.Router();

const id=(value,message)=>{if(!isId(value))throw problem(400,message||'Choose a record from the list and try again.');return Number(value);};
const run=(req,query,inputs={})=>{
  const request=req.pool.request().input('me',sql.Int,req.actorId);
  for(const [name,[type,value]] of Object.entries(inputs))request.input(name,type,value);
  return request.query(query);
};
const money=v=>Math.round(Number(v||0)*100)/100;
const BLACKLISTED='Your account is blacklisted, so you cannot order. Contact support.';

async function activeAddress(req){
  const r=await run(req,`SELECT TOP 1 a.address_id,a.description,a.zone_id,z.zone_name,z.delivery_fee
    FROM dbo.Address a JOIN dbo.Zone z ON z.zone_id=a.zone_id WHERE a.customer_id=@me AND a.is_active=1`);
  return r.recordset[0]||null;
}
// The Active cart of my active address (the same rule Create_Cart uses).
async function activeCart(req,address){
  if(!address)return null;
  const r=await run(req,`SELECT TOP 1 cart_id,created_at FROM dbo.Cart
    WHERE customer_id=@me AND address_id=@a AND status='Active' ORDER BY cart_id DESC`,{a:[sql.Int,address.address_id]});
  return r.recordset[0]||null;
}
const OPEN_NOW=`CAST(CASE WHEN b.opening_hour<=b.closing_hour
    THEN CASE WHEN CAST(GETDATE() AS time)>=b.opening_hour AND CAST(GETDATE() AS time)<b.closing_hour THEN 1 ELSE 0 END
    ELSE CASE WHEN CAST(GETDATE() AS time)>=b.opening_hour OR CAST(GETDATE() AS time)<b.closing_hour THEN 1 ELSE 0 END END AS bit)`;
async function cartItems(req,cartId){
  const r=await run(req,`SELECT ci.product_id,p.name AS product_name,ci.quantity,ci.notes,p.price,p.discount_amount,
      CAST(p.price-p.discount_amount AS DECIMAL(10,2)) AS unit_price,
      CAST(ci.quantity*(p.price-p.discount_amount) AS DECIMAL(10,2)) AS line_total,
      b.business_id,b.name AS business_name,b.zone_id,
      CAST(CASE WHEN p.is_available=1 AND b.status='Active' THEN 1 ELSE 0 END AS bit) AS is_orderable,${OPEN_NOW} AS is_open
    FROM dbo.CartItem ci JOIN dbo.Cart c ON c.cart_id=ci.cart_id
    JOIN dbo.Product p ON p.product_id=ci.product_id JOIN dbo.Business b ON b.business_id=p.business_id
    WHERE ci.cart_id=@cart AND c.customer_id=@me ORDER BY b.name,p.name`,{cart:[sql.Int,cartId]});
  return r.recordset;
}
// How the total is built: one part per business, each with its own delivery fee (as Checkout_Cart charges it).
async function breakdown(req,items,address,voucherId){
  const groups=new Map();
  for(const item of items){
    if(!groups.has(item.business_id))groups.set(item.business_id,{business_id:item.business_id,business_name:item.business_name,is_open:item.is_open,subtotal:0,items:0});
    const g=groups.get(item.business_id);g.subtotal=money(g.subtotal+Number(item.line_total));g.items+=item.quantity;
  }
  const fee=money(address?.delivery_fee);
  const businesses=[...groups.values()].map(g=>({...g,delivery_fee:fee,total:money(g.subtotal+fee)}));
  const subtotal=money(businesses.reduce((s,b)=>s+b.subtotal,0)),fees=money(fee*businesses.length);
  let discount=0,voucher=null;
  if(voucherId){
    const v=await run(req,`SELECT voucher_id,promo_code,is_percentage,amount,expiry_date FROM dbo.Voucher
      WHERE voucher_id=@v AND customer_id=@me AND status='Unused' AND expiry_date>=CAST(GETDATE() AS date)`,{v:[sql.Int,voucherId]});
    voucher=v.recordset[0];
    if(!voucher)throw problem(422,'This voucher cannot be used. It may be used already or expired. Choose another voucher.');
    const d=await run(req,'SELECT dbo.Calculate_Voucher_Discount(@v,@s) AS discount',{v:[sql.Int,voucherId],s:[sql.Decimal(10,2),subtotal]});
    discount=money(d.recordset[0].discount);
    if(discount<0)discount=0;
  }
  return {businesses,subtotal,delivery_fee_each:fee,delivery_fees:fees,voucher,discount,total:money(subtotal-discount+fees)};
}

// ---- 3.5d My cart ---------------------------------------------------------------------
router.get('/cart',async(req,res)=>{
  const address=await activeAddress(req);
  if(!address)return res.json({address:null,cart:null,items:[],summary:null,vouchers:[],cards:[]});
  const cart=await activeCart(req,address);
  const items=cart?await cartItems(req,cart.cart_id):[];
  const extra=await run(req,`SELECT voucher_id,promo_code,is_percentage,amount,expiry_date FROM dbo.Voucher
      WHERE customer_id=@me AND status='Unused' AND expiry_date>=CAST(GETDATE() AS date) ORDER BY expiry_date;
    SELECT card_id,RIGHT(RTRIM(card_no),4) AS last4,card_holder_name,expiration_date FROM dbo.Card
      WHERE customer_id=@me AND expiration_date>=CAST(GETDATE() AS date) ORDER BY card_id DESC;
    SELECT wallet_balance FROM dbo.Customer WHERE customer_id=@me`);
  res.json({address,cart,items,summary:await breakdown(req,items,address,null),
    vouchers:extra.recordsets[0],cards:extra.recordsets[1],wallet_balance:extra.recordsets[2][0]?.wallet_balance??0});
});
const CREATE_CART_MESSAGES={'-1':'Your customer account could not be found. Sign in again.','-3':BLACKLISTED,
  '-4':'Choose an active address first. Your cart is delivered to your active address.','-2':'You already have a cart for your active address.'};
router.post('/cart',async(req,res)=>{
  await procedure(req.pool,'Create_Cart',[{name:'customer_id',type:sql.Int,value:req.actorId}],CREATE_CART_MESSAGES);
  res.status(201).json({message:'Cart created for your active address.'});
});
router.post('/cart/items',async(req,res)=>{
  const b=req.body||{},productId=id(b.product_id,'Choose a product from the business page.'),quantity=Number(b.quantity);
  if(!Number.isInteger(quantity)||quantity<1||quantity>10)throw problem(400,'Choose a quantity from 1 to 10.');
  if(!text(b.notes,255))throw problem(400,'Shorten the note to 255 characters.');
  const notes=typeof b.notes==='string'&&b.notes.trim()?b.notes.trim():null;
  const address=await activeAddress(req);
  if(!address)throw problem(422,CREATE_CART_MESSAGES['-4']);
  let cart=await activeCart(req,address);
  if(!cart){
    await procedure(req.pool,'Create_Cart',[{name:'customer_id',type:sql.Int,value:req.actorId}],CREATE_CART_MESSAGES);
    cart=await activeCart(req,address);
  }
  await procedure(req.pool,'Add_To_Cart',[
    {name:'cart_id',type:sql.Int,value:cart.cart_id},{name:'product_id',type:sql.Int,value:productId},
    {name:'quantity',type:sql.Int,value:quantity},{name:'notes',type:sql.VarChar(255),value:notes}
  ],{'-1':'This product no longer exists. Refresh the business page.','-3':BLACKLISTED,
     '-4':'This product or business is not available right now. Choose another product.',
     '-5':'This business does not deliver to your active address. Change your active address or choose another business.',
     '-6':'You can order at most 10 of one product. Lower the quantity.'});
  res.status(201).json({message:`Added ${quantity} to your cart.`});
});
router.post('/cart/items/:productId/remove',async(req,res)=>{
  const productId=id(req.params.productId),cart=await activeCart(req,await activeAddress(req));
  if(!cart)throw problem(404,'You have no cart for your active address. Refresh the page.');
  await procedure(req.pool,'Remove_From_Cart',[{name:'cart_id',type:sql.Int,value:cart.cart_id},{name:'product_id',type:sql.Int,value:productId}],
    {'-1':'This product is not in your cart anymore. Refresh the page.','-3':BLACKLISTED,'-4':'This cart was already checked out. Refresh the page.'});
  res.json({message:'Product removed from your cart.'});
});

// ---- 3.5e Checkout --------------------------------------------------------------------
router.get('/checkout/preview',async(req,res)=>{
  const voucherId=req.query.voucher_id?id(req.query.voucher_id,'Choose a voucher from the list.'):null;
  const address=await activeAddress(req),cart=await activeCart(req,address);
  if(!cart)throw problem(422,'Your cart is empty. Add products before checking out.');
  res.json(await breakdown(req,await cartItems(req,cart.cart_id),address,voucherId));
});
router.post('/checkout',async(req,res)=>{
  const b=req.body||{},method=b.payment_method;
  if(!['Cash','Card','Wallet'].includes(method))throw problem(400,'Choose how you want to pay: Cash, Card or Wallet.');
  const cardId=method==='Card'?id(b.card_id,'Choose one of your saved cards.'):null;
  const voucherId=b.voucher_id?id(b.voucher_id,'Choose a voucher from the list.'):null;
  const address=await activeAddress(req),cart=await activeCart(req,address);
  if(!cart)throw problem(422,'Your cart is empty. Add products before checking out.');
  await procedure(req.pool,'Checkout_Cart',[
    {name:'cart_id',type:sql.Int,value:cart.cart_id},{name:'voucher_id',type:sql.Int,value:voucherId},
    {name:'payment_method',type:sql.VarChar(20),value:method},{name:'card_id',type:sql.Int,value:cardId}
  ],{'-1':'Some checkout details are invalid. Choose a payment method and a valid voucher.',
     '-3':'This voucher or account cannot be used for this order. Choose another voucher or contact support.',
     '-4':'A product in your cart is unavailable or its business is closed now. Remove it or try again during opening hours.',
     '-5':'Your cart has products from a business that does not deliver to your active address. Remove them first.',
     '-7':method==='Wallet'?'Your wallet balance is not enough. Choose Cash or Card.':'This card cannot be used. It may be expired. Choose another card or pay with Cash.',
     '-8':'No rider is available in your zone right now. Try again in a few minutes.',
     '-9':'Your cart is empty. Add products before checking out.'});
  const o=await run(req,'SELECT o.order_id,o.total_amount FROM dbo.Orders o JOIN dbo.Cart c ON c.cart_id=o.cart_id WHERE o.cart_id=@cart AND c.customer_id=@me',{cart:[sql.Int,cart.cart_id]});
  const order=o.recordset[0];
  res.status(201).json({order_id:order?.order_id,message:`Order #${order?.order_id} placed. You pay ${money(order?.total_amount).toFixed(2)} EGP by ${method.toLowerCase()}.`});
});

// ---- 3.6c My orders with progress and an estimated arrival ------------------------------
// Estimate per part, from data the database already has:
//  - waiting for pickup: assigned time + the business's expected delivery time; if that has passed,
//    now + the zone's real average delivery time (pickup to door, ZoneDeliveryPerformance).
//  - picked up: pickup time + the zone's real average delivery time (or half the business estimate when the zone has no history).
function estimate(part,now=new Date()){
  if(!['Placed','Assigned','Picked Up'].includes(part.status))return null;
  const minutes=m=>m*60000,zoneAvg=part.zone_avg_minutes!=null?Number(part.zone_avg_minutes):null;
  const travel=zoneAvg??Math.max(5,Math.round(Number(part.expected_delivery_time||30)/2));
  let eta,basis;
  if(part.status==='Picked Up'&&part.picked_up_at){
    eta=new Date(new Date(part.picked_up_at).getTime()+minutes(travel));
    basis=zoneAvg!=null?`picked up, plus the ${Math.round(zoneAvg)}-minute average delivery time in ${part.zone_name}`:'picked up, plus half of the business\'s expected delivery time';
  }else{
    const start=new Date(part.assigned_at||part.order_date);
    eta=new Date(start.getTime()+minutes(Number(part.expected_delivery_time||30)));
    basis=`the business's ${part.expected_delivery_time}-minute expected delivery time`;
  }
  if(eta<now){eta=new Date(now.getTime()+minutes(Math.max(5,Math.round(travel))));basis+=', running late, so re-estimated from now';}
  return {eta:eta.toISOString(),minutes_left:Math.max(0,Math.round((eta-now)/60000)),basis};
}
router.get('/orders',async(req,res)=>{
  const r=await run(req,`SELECT h.*,o.cart_id,a.description AS address_description,p.amount AS paid_amount
      FROM dbo.My_Order_History(@me) h JOIN dbo.Orders o ON o.order_id=h.order_id JOIN dbo.Cart c ON c.cart_id=o.cart_id
      JOIN dbo.Address a ON a.address_id=c.address_id LEFT JOIN dbo.Payment p ON p.order_id=h.order_id
      ORDER BY h.order_date DESC,h.order_id DESC;
    SELECT s.suborder_id,s.order_id,s.status,s.total_price,s.delivery_fee,b.business_id,b.name AS business_name,b.expected_delivery_time,
        o.order_date,o.zone_id,z.zone_name,zp.avg_tracking_time AS zone_avg_minutes,
        d.delivery_id,d.assigned_at,d.picked_up_at,d.delivered_at,d.tracking_time,d.rider_rating,
        LTRIM(RTRIM(ru.first_name+' '+ru.last_name)) AS rider_name,
        f.feedback_id,f.rating AS feedback_rating,f.headline AS feedback_headline
      FROM dbo.SubOrder s JOIN dbo.Orders o ON o.order_id=s.order_id JOIN dbo.Cart c ON c.cart_id=o.cart_id
      JOIN dbo.Business b ON b.business_id=s.business_id JOIN dbo.Zone z ON z.zone_id=o.zone_id
      LEFT JOIN dbo.ZoneDeliveryPerformance zp ON zp.zone_id=o.zone_id
      LEFT JOIN dbo.Delivery d ON d.suborder_id=s.suborder_id LEFT JOIN dbo.Users ru ON ru.user_id=d.rider_id
      LEFT JOIN dbo.Feedback f ON f.suborder_id=s.suborder_id
      WHERE c.customer_id=@me ORDER BY s.order_id,b.name;
    SELECT ci.cart_id,ci.product_id,p.name AS product_name,ci.quantity,ci.unit_price,p.business_id
      FROM dbo.CartItem ci JOIN dbo.Cart c ON c.cart_id=ci.cart_id JOIN dbo.Product p ON p.product_id=ci.product_id
      WHERE c.customer_id=@me AND c.status='Checked Out';
    SELECT a.address_id,a.description,a.is_active,a.zone_id,z.zone_name FROM dbo.Address a JOIN dbo.Zone z ON z.zone_id=a.zone_id
      WHERE a.customer_id=@me ORDER BY a.is_active DESC,a.address_id DESC`);
  const [orders,parts,items,addresses]=r.recordsets,now=new Date();
  res.json({addresses,orders:orders.map(o=>{
    const own=parts.filter(p=>p.order_id===o.order_id).map(p=>({...p,estimate:estimate(p,now),
      items:items.filter(i=>i.cart_id===o.cart_id&&i.business_id===p.business_id),
      can_review:p.status==='Delivered'&&!p.feedback_id,can_rate_rider:p.status==='Delivered'&&!!p.delivery_id&&p.rider_rating==null}));
    const etas=own.map(p=>p.estimate?.eta).filter(Boolean).sort();
    const can_cancel=!['Cancelled','Delivered'].includes(o.status)&&!own.some(p=>['Picked Up','Delivered'].includes(p.status));
    const refund=money(Number(o.paid_amount||0)-Number(o.refunded_amount||0));
    return {...o,parts:own,eta:etas.at(-1)||null,can_cancel,refund_amount:refund,
      refund_to_wallet:o.payment_method!=='Cash'};
  })});
});
async function ownOrder(req,orderId){
  const r=await run(req,'SELECT o.order_id FROM dbo.Orders o JOIN dbo.Cart c ON c.cart_id=o.cart_id WHERE o.order_id=@o AND c.customer_id=@me',{o:[sql.Int,orderId]});
  if(!r.recordset.length)throw problem(404,'This order is not in your account. Refresh your orders.');
}
async function ownDeliveredPart(req,suborderId){
  const r=await run(req,`SELECT s.suborder_id FROM dbo.SubOrder s JOIN dbo.Orders o ON o.order_id=s.order_id JOIN dbo.Cart c ON c.cart_id=o.cart_id
    WHERE s.suborder_id=@s AND c.customer_id=@me`,{s:[sql.Int,suborderId]});
  if(!r.recordset.length)throw problem(404,'This part of the order is not in your account. Refresh your orders.');
}

// ---- 3.6d Cancel and reorder ----------------------------------------------------------
router.post('/orders/:id/cancel',async(req,res)=>{
  const orderId=id(req.params.id,'Choose an order from your list.');
  await ownOrder(req,orderId);
  await procedure(req.pool,'Cancel_Order',[{name:'order_id',type:sql.Int,value:orderId}],
    {'-1':'This order could not be found. Refresh your orders.',
     '-4':'This order cannot be cancelled because a part of it was already picked up, delivered or cancelled.'});
  const p=await run(req,'SELECT refunded_amount,method FROM dbo.Payment WHERE order_id=@o',{o:[sql.Int,orderId]});
  const pay=p.recordset[0];
  const refund=pay&&pay.method!=='Cash'?` ${money(pay.refunded_amount).toFixed(2)} EGP was refunded to your wallet.`:'';
  res.json({message:`Order #${orderId} cancelled.${refund}`});
});
router.post('/orders/:id/reorder',async(req,res)=>{
  const orderId=id(req.params.id,'Choose an order from your list.'),addressId=id(req.body?.address_id,'Choose one of your addresses for the new order.');
  await ownOrder(req,orderId);
  await procedure(req.pool,'Reorder',[{name:'order_id',type:sql.Int,value:orderId},{name:'address_id',type:sql.Int,value:addressId}],
    {'-1':'This order or address could not be found. Refresh the page.','-3':'This address is not yours, or your account is blacklisted. Choose one of your addresses or contact support.',
     '-5':'This address is in a different zone from the original order. Choose an address in the same zone.',
     '-2':'You already have an open cart for that address. Check it out or empty it first.',
     '-4':'None of the products of this order are available anymore. Browse the business for new items.'});
  res.json({message:'The available products were added to a new cart for that address. It is now your active address. Review the cart and check out.'});
});

// ---- 3.6e Feedback and rider rating ---------------------------------------------------
router.post('/suborders/:id/feedback',async(req,res)=>{
  const suborderId=id(req.params.id,'Choose a delivered part of an order.'),b=req.body||{},rating=Number(b.rating);
  if(!Number.isInteger(rating)||rating<1||rating>5)throw problem(400,'Choose a rating from 1 to 5 stars.');
  if(!text(b.headline,100,{required:true}))throw problem(400,'Write a short headline (up to 100 characters).');
  if(!text(b.description,500))throw problem(400,'Shorten your comment to 500 characters.');
  await ownDeliveredPart(req,suborderId);
  await procedure(req.pool,'Submit_Feedback',[
    {name:'suborder_id',type:sql.Int,value:suborderId},{name:'headline',type:sql.VarChar(100),value:b.headline.trim()},
    {name:'description',type:sql.VarChar(500),value:typeof b.description==='string'&&b.description.trim()?b.description.trim():null},{name:'rating',type:sql.Int,value:rating}
  ],{'-1':'Write a headline and choose a rating from 1 to 5.','-4':'You can leave feedback only after this part is delivered.','-2':'You already left feedback for this part of the order.'});
  res.status(201).json({message:'Thank you. Your feedback was sent to the business.'});
});
router.post('/suborders/:id/rate-rider',async(req,res)=>{
  const suborderId=id(req.params.id,'Choose a delivered part of an order.'),rating=Number(req.body?.rider_rating);
  if(!Number.isInteger(rating)||rating<1||rating>5)throw problem(400,'Choose a rider rating from 1 to 5 stars.');
  await ownDeliveredPart(req,suborderId);
  await procedure(req.pool,'Rate_Rider',[{name:'suborder_id',type:sql.Int,value:suborderId},{name:'rider_rating',type:sql.Int,value:rating}],
    {'-1':'Choose a rider rating from 1 to 5.','-4':'You can rate the rider only after this part is delivered.','-9':'This part had no rider to rate.','-2':'You already rated the rider for this part.'});
  res.status(201).json({message:'Thank you. Your rider rating was saved.'});
});
module.exports=router;
module.exports.estimate=estimate;
