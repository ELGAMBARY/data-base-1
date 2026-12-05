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

async function myCart(req){
  const r=await run(req,'SELECT dbo.h_MyActiveCart(@me) AS cart_id');
  return r.recordset[0]?.cart_id??null;
}
async function checkOrder(req,orderId){
  const r=await run(req,`SELECT o.order_id FROM dbo.Orders o JOIN dbo.Cart c ON c.cart_id=o.cart_id
    WHERE o.order_id=@o AND c.customer_id=@me`,{o:[sql.Int,orderId]});
  if(!r.recordset.length)throw problem(404,'This order is not in your account. Refresh the page.');
}
async function checkSubOrder(req,subOrderId){
  const r=await run(req,`SELECT s.suborder_id FROM dbo.SubOrder s JOIN dbo.Orders o ON o.order_id=s.order_id
    JOIN dbo.Cart c ON c.cart_id=o.cart_id WHERE s.suborder_id=@s AND c.customer_id=@me`,{s:[sql.Int,subOrderId]});
  if(!r.recordset.length)throw problem(404,'This order is not in your account. Refresh the page.');
}

async function cartPayload(req){
  const cartId=await myCart(req);
  if(!cartId)return {cart_id:null,address:null,items:[],businesses:[],subtotal:0,delivery_fees:0,total:0};
  const r=await run(req,`SELECT TOP 1 a.address_id,a.description,z.zone_id,z.zone_name,z.delivery_fee
      FROM dbo.Cart c JOIN dbo.Address a ON a.address_id=c.address_id JOIN dbo.Zone z ON z.zone_id=a.zone_id
      WHERE c.cart_id=@cart;
    SELECT * FROM dbo.h_CartItems(@cart) ORDER BY business_name,product_name`,{cart:[sql.Int,cartId]});
  const address=r.recordsets[0][0]||null,items=r.recordsets[1],fee=Number(address?.delivery_fee||0);
  const businesses=[];
  for(const item of items){
    let group=businesses.find(b=>b.business_id===item.business_id);
    if(!group){group={business_id:item.business_id,business_name:item.business_name,items_total:0,delivery_fee:fee};businesses.push(group);}
    group.items_total=Number((group.items_total+Number(item.line_total)).toFixed(2));
  }
  const subtotal=Number(businesses.reduce((sum,b)=>sum+b.items_total,0).toFixed(2));
  const delivery_fees=Number((fee*businesses.length).toFixed(2));
  return {cart_id:cartId,address,items,businesses,subtotal,delivery_fees,total:Number((subtotal+delivery_fees).toFixed(2))};
}
router.get('/cart',async(req,res)=>res.json(await cartPayload(req)));

router.post('/cart',async(req,res)=>{
  await procedure(req.pool,'Create_Cart',[{name:'customer_id',type:sql.Int,value:req.actorId}],
    {'-1':'Add an active address first, then create your cart.',
     '-2':'You already have an open cart for this address. Refresh the page.',
     '-3':'Your account cannot create a cart. Contact support.'});
  res.status(201).json({message:'Cart created.'});
});

router.post('/cart/items',async(req,res)=>{
  const b=req.body||{},productId=id(b.product_id,'Choose a product from the list.'),quantity=Number(b.quantity);
  if(!Number.isInteger(quantity)||quantity<1||quantity>10)throw problem(400,'Choose a quantity between 1 and 10.');
  if(!text(b.notes,255))throw problem(400,'Shorten your note to 255 characters.');
  const cartId=await myCart(req);
  if(!cartId)throw problem(409,'You have no open cart. Create a cart first.');
  await procedure(req.pool,'Add_To_Cart',[
    {name:'cart_id',type:sql.Int,value:cartId},{name:'product_id',type:sql.Int,value:productId},
    {name:'quantity',type:sql.Int,value:quantity},{name:'notes',type:sql.VarChar(255),value:b.notes?String(b.notes).trim():null}
  ],{'-1':'This product is not available. Refresh the page.',
     '-3':'Your account is blacklisted, so you cannot add to a cart. Contact support.',
     '-4':'This product or its business is not available right now. Choose another product, or refresh if your cart was already checked out.',
     '-5':'This business does not deliver to your active address.',
     '-6':'You can have at most 10 of one product. Lower the quantity.'});
  res.status(201).json({message:'Added to your cart.'});
});

router.post('/cart/items/:id/remove',async(req,res)=>{
  const productId=id(req.params.id),cartId=await myCart(req);
  if(!cartId)throw problem(409,'You have no open cart. Refresh the page.');
  await procedure(req.pool,'Remove_From_Cart',[
    {name:'cart_id',type:sql.Int,value:cartId},{name:'product_id',type:sql.Int,value:productId}
  ],{'-1':'This product is no longer in your cart. Refresh the page.',
     '-3':'Your account is blacklisted, so you cannot change your cart. Contact support.',
     '-4':'Your cart is already checked out.'});
  res.json({message:'Removed from your cart.'});
});

router.get('/checkout',async(req,res)=>{
  const cart=await cartPayload(req);
  if(!cart.cart_id)return res.json({...cart,vouchers:[],cards:[],wallet_balance:0});
  const r=await run(req,`SELECT * FROM dbo.h_MyVouchers(@me) ORDER BY expiry_date;
    SELECT card_id,card_holder_name,last_four_digits FROM dbo.h_MyCards(@me)
      WHERE expiration_date>=CAST(GETDATE() AS date) ORDER BY card_id DESC;
    SELECT wallet_balance FROM dbo.Customer WHERE customer_id=@me`);
  res.json({...cart,vouchers:r.recordsets[0],cards:r.recordsets[1],wallet_balance:r.recordsets[2][0]?.wallet_balance??0});
});

router.post('/checkout/voucher',async(req,res)=>{
  const voucherId=id(req.body?.voucher_id,'Choose a voucher from the list.');
  const cart=await cartPayload(req);
  if(!cart.items.length)throw problem(409,'Your cart is empty.');
  const mine=await run(req,'SELECT 1 AS ok FROM dbo.h_MyVouchers(@me) WHERE voucher_id=@v',{v:[sql.Int,voucherId]});
  if(!mine.recordset.length)throw problem(404,'This voucher is not on your account. Refresh the page.');
  const r=await run(req,'SELECT dbo.Calculate_Voucher_Discount(@v,@s) AS discount',
    {v:[sql.Int,voucherId],s:[sql.Decimal(10,2),cart.subtotal]});
  const discount=Number(r.recordset[0].discount);
  if(discount<0)throw problem(422,'This voucher cannot be used. It may be expired or already used.');
  res.json({discount,total:Number((cart.subtotal+cart.delivery_fees-discount).toFixed(2)),message:'Voucher applied.'});
});

router.post('/checkout',async(req,res)=>{
  const b=req.body||{},method=b.payment_method;
  if(!['Cash','Card','Wallet'].includes(method))throw problem(400,'Choose Cash, Card or Wallet.');
  const cartId=await myCart(req);
  if(!cartId)throw problem(409,'You have no open cart. Add products first.');
  let voucherId=null,cardId=null;
  if(b.voucher_id){
    voucherId=id(b.voucher_id,'Choose a voucher from the list.');
    const mine=await run(req,'SELECT 1 AS ok FROM dbo.h_MyVouchers(@me) WHERE voucher_id=@v',{v:[sql.Int,voucherId]});
    if(!mine.recordset.length)throw problem(404,'This voucher is not on your account. Refresh the page.');
  }
  if(method==='Card'){
    cardId=id(b.card_id,'Choose the card you want to pay with.');
    const mine=await run(req,'SELECT 1 AS ok FROM dbo.h_MyCards(@me) WHERE card_id=@c',{c:[sql.Int,cardId]});
    if(!mine.recordset.length)throw problem(404,'This card is not on your account. Refresh the page.');
  }
  await procedure(req.pool,'Checkout_Cart',[
    {name:'cart_id',type:sql.Int,value:cartId},{name:'voucher_id',type:sql.Int,value:voucherId},
    {name:'payment_method',type:sql.VarChar(20),value:method},{name:'card_id',type:sql.Int,value:cardId}
  ],{'-1':'Some checkout details are not valid. Check your payment method and that the voucher has not expired.',
     '-3':'This voucher is not yours or your account is blacklisted, so the order cannot be placed. Remove the voucher or contact support.',
     '-4':'A product in your cart is unavailable or its business is closed right now. Remove that product or try again during opening hours. If you already placed this order, refresh the page.',
     '-5':'A business in your cart no longer delivers to your address.',
     '-7':'Payment failed. Check your wallet balance or choose another method.',
     '-8':'No rider is available in your zone right now. Try again in a few minutes.',
     '-9':'Your cart is empty.'});
  res.status(201).json({message:'Order placed.'});
});

router.get('/orders',async(req,res)=>{
  const r=await run(req,'SELECT * FROM dbo.My_Order_History(@me) ORDER BY order_id DESC');
  res.json(r.recordset);
});

router.get('/orders/:id',async(req,res)=>{
  const orderId=id(req.params.id,'Open an order from the list.');
  await checkOrder(req,orderId);
  const r=await run(req,`SELECT * FROM dbo.h_OrderSubOrders(@o) ORDER BY business_name;
    SELECT zp.avg_tracking_time FROM dbo.ZoneDeliveryPerformance zp
      JOIN dbo.Orders o ON o.zone_id=zp.zone_id WHERE o.order_id=@o`,{o:[sql.Int,orderId]});
  const zoneMinutes=r.recordsets[1][0]?.avg_tracking_time;
  const parts=r.recordsets[0].map(part=>{
    let arrival=null;
    if(part.assigned_at&&part.status!=='Delivered'&&part.status!=='Cancelled'){
      const minutes=Number(zoneMinutes??part.expected_delivery_time);
      arrival=new Date(new Date(part.assigned_at).getTime()+minutes*60000).toISOString();
    }
    return {...part,estimated_arrival:arrival};
  });
  res.json({parts});
});

router.post('/orders/:id/cancel',async(req,res)=>{
  const orderId=id(req.params.id);
  await checkOrder(req,orderId);
  const before=await run(req,'SELECT CAST(amount-refunded_amount AS DECIMAL(10,2)) AS refundable FROM dbo.Payment WHERE order_id=@o',{o:[sql.Int,orderId]});
  const refund=Number(before.recordset[0]?.refundable||0);
  await procedure(req.pool,'Cancel_Order',[{name:'order_id',type:sql.Int,value:orderId}],
    {'-1':'This order no longer exists. Refresh the page.',
     '-4':'This order cannot be cancelled because a part of it was already picked up.'});
  res.json({refunded:refund,message:refund>0?`Order cancelled. ${refund.toFixed(2)} EGP refunded.`:'Order cancelled.'});
});

router.post('/orders/:id/reorder',async(req,res)=>{
  const orderId=id(req.params.id),addressId=id(req.body?.address_id,'Choose one of your addresses.');
  await checkOrder(req,orderId);
  const mine=await run(req,'SELECT 1 AS ok FROM dbo.h_MyAddresses(@me) WHERE address_id=@a',{a:[sql.Int,addressId]});
  if(!mine.recordset.length)throw problem(404,'This address is not on your account. Refresh the page.');
  await procedure(req.pool,'Reorder',[
    {name:'order_id',type:sql.Int,value:orderId},{name:'address_id',type:sql.Int,value:addressId}
  ],{'-1':'This order cannot be repeated. Refresh the page.',
     '-3':'This address is not yours or your account is blacklisted. Choose one of your addresses or contact support.',
     '-4':'None of the products of this order are available now.',
     '-2':'You already have an open cart for that address.',
     '-5':'That address is in a different zone from this order.',
     '-9':'None of the products of this order are available now.'});
  res.status(201).json({message:'New cart created. Open My cart to review it.'});
});

router.get('/addresses-list',async(req,res)=>{
  const r=await run(req,'SELECT * FROM dbo.h_MyAddresses(@me) ORDER BY is_active DESC,address_id DESC');
  res.json(r.recordset);
});

router.get('/deliveries',async(req,res)=>{
  const r=await run(req,`SELECT s.suborder_id,o.order_id,b.name AS business_name,s.total_price,
      ru.first_name+' '+ru.last_name AS rider_name,d.delivered_at,d.rider_rating,
      f.feedback_id,f.headline,f.rating AS business_rating
    FROM dbo.SubOrder s
    JOIN dbo.Orders o ON o.order_id=s.order_id
    JOIN dbo.Cart c ON c.cart_id=o.cart_id
    JOIN dbo.Business b ON b.business_id=s.business_id
    LEFT JOIN dbo.Delivery d ON d.suborder_id=s.suborder_id
    LEFT JOIN dbo.Users ru ON ru.user_id=d.rider_id
    LEFT JOIN dbo.Feedback f ON f.suborder_id=s.suborder_id
    WHERE c.customer_id=@me AND s.status='Delivered'
    ORDER BY d.delivered_at DESC,s.suborder_id DESC`);
  res.json(r.recordset);
});

router.post('/deliveries/:id/feedback',async(req,res)=>{
  const subOrderId=id(req.params.id),b=req.body||{},rating=Number(b.rating);
  if(!text(b.headline,100,{required:true}))throw problem(400,'Write a headline of 100 characters or fewer.');
  if(!text(b.description,500))throw problem(400,'Shorten your description to 500 characters.');
  if(!Number.isInteger(rating)||rating<1||rating>5)throw problem(400,'Choose a rating from 1 to 5 stars.');
  await checkSubOrder(req,subOrderId);
  await procedure(req.pool,'Submit_Feedback',[
    {name:'suborder_id',type:sql.Int,value:subOrderId},{name:'headline',type:sql.VarChar(100),value:b.headline.trim()},
    {name:'description',type:sql.VarChar(500),value:b.description?String(b.description).trim():null},
    {name:'rating',type:sql.Int,value:rating}
  ],{'-1':'Write a headline and choose a rating from 1 to 5.',
     '-2':'You already left feedback for this delivery.',
     '-4':'You can only leave feedback after the delivery arrives.'});
  res.status(201).json({message:'Thank you, your feedback was sent.'});
});

router.post('/deliveries/:id/rate-rider',async(req,res)=>{
  const subOrderId=id(req.params.id),rating=Number(req.body?.rider_rating);
  if(!Number.isInteger(rating)||rating<1||rating>5)throw problem(400,'Choose a rating from 1 to 5 stars.');
  await checkSubOrder(req,subOrderId);
  await procedure(req.pool,'Rate_Rider',[
    {name:'suborder_id',type:sql.Int,value:subOrderId},{name:'rider_rating',type:sql.Int,value:rating}
  ],{'-1':'Choose a rating from 1 to 5 stars.',
     '-2':'You already rated the rider of this delivery.',
     '-4':'You can only rate the rider after the delivery arrives.'});
  res.status(201).json({message:'Thank you, the rider was rated.'});
});

module.exports=router;
