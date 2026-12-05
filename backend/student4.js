// Student 4: customer account and browsing (3.5a, 3.5b, 3.5c, 3.6a, 3.6b).
// Mounted by customer.js, which already checked that the signed-in user is an Active customer.
// The customer id ALWAYS comes from the session (req.actorId), never from the browser.
const express=require('express');
const {sql}=require('./db');
const {problem}=require('./shared/errors');
const {procedure}=require('./shared/role-auth');
const {text,isId}=require('./shared/validation');
const {isCard}=require('../shared/validation.mjs');
const router=express.Router();

const id=(value,message)=>{if(!isId(value))throw problem(400,message||'Choose a record from the list and try again.');return Number(value);};
const run=(req,query,inputs={})=>{
  const request=req.pool.request().input('me',sql.Int,req.actorId);
  for(const [name,[type,value]] of Object.entries(inputs))request.input(name,type,value);
  return request.query(query);
};
async function activeAddress(req){
  const r=await run(req,'SELECT TOP 1 address_id,zone_id FROM dbo.Address WHERE customer_id=@me AND is_active=1');
  return r.recordset[0]||null;
}

// ---- 3.5a Home page: name, wallet, active address ---------------------------------
router.get('/home',async(req,res)=>{
  const r=await run(req,`SELECT TOP 1 u.first_name,u.middle_name,u.last_name,c.wallet_balance,
      a.address_id,a.description AS address_description,z.zone_id,z.zone_name,z.delivery_fee
    FROM dbo.Customer c JOIN dbo.Users u ON u.user_id=c.customer_id
    LEFT JOIN dbo.Address a ON a.customer_id=c.customer_id AND a.is_active=1
    LEFT JOIN dbo.Zone z ON z.zone_id=a.zone_id
    WHERE c.customer_id=@me`);
  const row=r.recordset[0];
  if(!row)throw problem(403,'This account is unavailable. Contact support.');
  res.json({name:[row.first_name,row.middle_name,row.last_name].filter(Boolean).join(' '),first_name:row.first_name,
    wallet_balance:row.wallet_balance,
    active_address:row.address_id?{address_id:row.address_id,description:row.address_description,zone_id:row.zone_id,zone_name:row.zone_name,delivery_fee:row.delivery_fee}:null});
});

// ---- 3.5b Addresses -----------------------------------------------------------------
router.get('/addresses',async(req,res)=>{
  const r=await run(req,`SELECT a.address_id,a.description,a.is_active,a.zone_id,z.zone_name,z.delivery_fee
    FROM dbo.Address a JOIN dbo.Zone z ON z.zone_id=a.zone_id WHERE a.customer_id=@me
    ORDER BY a.is_active DESC,a.address_id DESC`);
  res.json(r.recordset);
});
function addressBody(b){
  if(!text(b?.description,150,{required:true})||!b.description.trim())throw problem(400,'Enter the address (street, building, apartment) in 150 characters or fewer.');
  return {description:b.description.trim(),zone_id:id(b.zone_id,'Choose the zone of this address from the list.')};
}
router.post('/addresses',async(req,res)=>{
  const a=addressBody(req.body);
  await procedure(req.pool,'Add_Customer_Address',[
    {name:'customer_id',type:sql.Int,value:req.actorId},{name:'description',type:sql.VarChar(150),value:a.description},{name:'zone_id',type:sql.Int,value:a.zone_id}
  ],{'-1':'The address or zone is not valid. Enter the address and choose a zone from the list.'});
  res.status(201).json({message:'Address added. It is now your active address.'});
});
router.post('/addresses/:id/update',async(req,res)=>{
  const a=addressBody(req.body),addressId=id(req.params.id);
  await procedure(req.pool,'Update_Delete_Customer_Address',[
    {name:'customer_id',type:sql.Int,value:req.actorId},{name:'address_id',type:sql.Int,value:addressId},
    {name:'description',type:sql.VarChar(150),value:a.description},{name:'zone_id',type:sql.Int,value:a.zone_id},{name:'action',type:sql.VarChar(20),value:'Update'}
  ],{'-1':'The address or zone is not valid. Enter the address and choose a zone from the list.',
     '-3':'This address does not belong to your account.',
     '-4':'This address has an order that is still being prepared or delivered, so it cannot be edited now. Try again after the order is delivered.'});
  res.json({message:'Address updated.'});
});
router.post('/addresses/:id/delete',async(req,res)=>{
  const addressId=id(req.params.id);
  await procedure(req.pool,'Update_Delete_Customer_Address',[
    {name:'customer_id',type:sql.Int,value:req.actorId},{name:'address_id',type:sql.Int,value:addressId},
    {name:'description',type:sql.VarChar(150),value:null},{name:'zone_id',type:sql.Int,value:null},{name:'action',type:sql.VarChar(20),value:'Delete'}
  ],{'-1':'This address no longer exists. Refresh the page.',
     '-3':'This address does not belong to your account.',
     '-4':'This address is used by one of your carts or orders, so it cannot be deleted. Add a new address and make it active instead.'});
  res.json({message:'Address deleted.'});
});
router.post('/addresses/:id/activate',async(req,res)=>{
  await procedure(req.pool,'Change_Active_Address',[
    {name:'customer_id',type:sql.Int,value:req.actorId},{name:'new_address_id',type:sql.Int,value:id(req.params.id)}
  ],{'-1':'This address no longer exists. Refresh the page.','-3':'This address does not belong to your account.'});
  res.json({message:'Active address changed.'});
});

// ---- 3.5c Cards: the full number is written once and NEVER sent back ------------------
router.get('/cards',async(req,res)=>{
  const r=await run(req,`SELECT card_id,RIGHT(RTRIM(card_no),4) AS last4,card_holder_name,expiration_date,
      CAST(CASE WHEN expiration_date<CAST(GETDATE() AS date) THEN 1 ELSE 0 END AS bit) AS is_expired
    FROM dbo.Card WHERE customer_id=@me ORDER BY card_id DESC`);
  res.json(r.recordset);
});
router.post('/cards',async(req,res)=>{
  const b=req.body||{},number=typeof b.card_no==='string'?b.card_no.replace(/[\s-]/g,''):'';
  if(!isCard(number))throw problem(400,'Enter the 16 digits of your card number (digits only).');
  if(!text(b.card_holder_name,100,{required:true}))throw problem(400,'Enter the card holder name exactly as printed on the card.');
  const m=/^(\d{4})-(0[1-9]|1[0-2])$/.exec(b.expiry||'');
  if(!m)throw problem(400,'Choose the expiry month and year of the card.');
  const expiry=new Date(Date.UTC(Number(m[1]),Number(m[2]),0)); // last day of the expiry month
  if(expiry<new Date(new Date().toISOString().slice(0,10)+'T00:00:00.000Z'))throw problem(400,'This card has expired. Use a card that is still valid.');
  await procedure(req.pool,'Add_Card',[
    {name:'customer_id',type:sql.Int,value:req.actorId},{name:'card_no',type:sql.Char(16),value:number},
    {name:'card_holder_name',type:sql.VarChar(100),value:b.card_holder_name.trim()},{name:'expiration_date',type:sql.Date,value:expiry}
  ],{'-1':'The card details are not valid. Check the 16-digit number, the holder name and that the card has not expired.','-2':'This card is already saved in your account.'});
  res.status(201).json({message:`Card ending in ${number.slice(-4)} saved.`});
});

// ---- 3.6a Browse and search businesses ------------------------------------------------
const OPEN_NOW=`CAST(CASE WHEN b.opening_hour<=b.closing_hour
    THEN CASE WHEN CAST(GETDATE() AS time)>=b.opening_hour AND CAST(GETDATE() AS time)<b.closing_hour THEN 1 ELSE 0 END
    ELSE CASE WHEN CAST(GETDATE() AS time)>=b.opening_hour OR CAST(GETDATE() AS time)<b.closing_hour THEN 1 ELSE 0 END END AS bit)`;
const BUSINESS_COLS=`b.business_id,b.name AS business_name,b.description,b.status,b.zone_id,z.zone_name,z.delivery_fee,
  b.expected_delivery_time,b.opening_hour,b.closing_hour,${OPEN_NOW} AS is_open,
  r.avg_rating,ISNULL(r.ratings_count,0) AS ratings_count,
  CAST(CASE WHEN fb.business_id IS NULL THEN 0 ELSE 1 END AS bit) AS is_favorite,
  CAST(CASE WHEN b.zone_id=@zone THEN 1 ELSE 0 END AS bit) AS same_zone,
  CASE WHEN EXISTS(SELECT 1 FROM dbo.Pharmacy ph_c WHERE ph_c.business_id=b.business_id) THEN 'Pharmacy'
    ELSE (SELECT rs_c.food_category FROM dbo.Restaurant rs_c WHERE rs_c.business_id=b.business_id) END AS photo_category`;
const BUSINESS_JOINS=`JOIN dbo.Zone z ON z.zone_id=b.zone_id
  LEFT JOIN dbo.BusinessRatingsSummary r ON r.business_id=b.business_id
  LEFT JOIN dbo.Favorite_Business fb ON fb.business_id=b.business_id AND fb.customer_id=@me`;
const zoneInput=address=>({zone:[sql.Int,address?.zone_id??null]});

router.get('/categories',async(req,res)=>{
  const r=await run(req,`SELECT DISTINCT p.category FROM dbo.Product p JOIN dbo.Business b ON b.business_id=p.business_id
    WHERE b.status='Active' AND p.is_available=1 ORDER BY p.category`);
  res.json(r.recordset.map(x=>x.category));
});
router.get('/businesses',async(req,res)=>{
  const q=typeof req.query.q==='string'?req.query.q.trim():'',category=typeof req.query.category==='string'?req.query.category.trim():'';
  if(q.length>100||category.length>50)throw problem(400,'Shorten your search and try again.');
  const address=await activeAddress(req);
  if(!address)return res.json({needs_address:true,businesses:[]});
  let result;
  if(q)result=await run(req,`SELECT ${BUSINESS_COLS} FROM dbo.Search_Platform(@me,@q) sp JOIN dbo.Business b ON b.business_id=sp.business_id ${BUSINESS_JOINS}
      WHERE b.status='Active' ORDER BY sp.priority,b.name`,{...zoneInput(address),q:[sql.VarChar(100),q]});
  else if(category)result=await run(req,`SELECT ${BUSINESS_COLS} FROM dbo.Nearby_Businesses_By_Category(@address,@cat) nb JOIN dbo.Business b ON b.business_id=nb.business_id ${BUSINESS_JOINS}
      ORDER BY nb.same_zone DESC,b.name`,{...zoneInput(address),address:[sql.Int,address.address_id],cat:[sql.VarChar(50),category]});
  else result=await run(req,`SELECT ${BUSINESS_COLS} FROM dbo.Business b ${BUSINESS_JOINS}
      WHERE b.status='Active' AND b.zone_id=@zone ORDER BY b.name`,zoneInput(address));
  res.json({needs_address:false,businesses:result.recordset});
});

// ---- 3.6a Business page ---------------------------------------------------------------
router.get('/businesses/:id',async(req,res)=>{
  const businessId=id(req.params.id,'Open a business from the list.'),address=await activeAddress(req);
  const inputs={...zoneInput(address),b:[sql.Int,businessId]};
  const r=await run(req,`SELECT ${BUSINESS_COLS},b.link_website,
        CASE WHEN rest.business_id IS NOT NULL THEN 'Restaurant' WHEN ph.business_id IS NOT NULL THEN 'Pharmacy' ELSE 'Business' END AS business_type,
        rest.cuisine_type,rest.food_category,ph.pharmacy_type
      FROM dbo.Business b ${BUSINESS_JOINS}
      LEFT JOIN dbo.Restaurant rest ON rest.business_id=b.business_id LEFT JOIN dbo.Pharmacy ph ON ph.business_id=b.business_id
      WHERE b.business_id=@b AND b.status='Active';
    SELECT phone FROM dbo.Business_Phone WHERE business_id=@b ORDER BY phone;
    SELECT p.product_id,p.name AS product_name,p.description,p.category,p.price,p.discount_amount,
        CAST(p.price-p.discount_amount AS DECIMAL(10,2)) AS final_price,
        CAST(CASE WHEN fp.product_id IS NULL THEN 0 ELSE 1 END AS bit) AS is_favorite
      FROM dbo.Product p LEFT JOIN dbo.Favorite_Product fp ON fp.product_id=p.product_id AND fp.customer_id=@me
      WHERE p.business_id=@b AND p.is_available=1 ORDER BY p.category,p.name`,inputs);
  const business=r.recordsets[0][0];
  if(!business)throw problem(404,'This business is not available right now. Go back and choose another one.');
  res.json({business:{...business,has_address:!!address},phones:r.recordsets[1].map(x=>x.phone),products:r.recordsets[2]});
});

// ---- 3.6b Favorites and recommendations -----------------------------------------------
router.post('/favorites/toggle',async(req,res)=>{
  const b=req.body||{},type=b.item_type,itemId=id(b.item_id,'Choose a business or product from the list.');
  if(!['Business','Product'].includes(type))throw problem(400,'Choose a business or a product to favorite.');
  const allowed=await run(req,type==='Business'
    ?`SELECT 1 AS ok FROM dbo.Business b WHERE b.business_id=@i AND (b.status='Active' OR EXISTS(SELECT 1 FROM dbo.Favorite_Business f WHERE f.customer_id=@me AND f.business_id=b.business_id))`
    :`SELECT 1 AS ok FROM dbo.Product p JOIN dbo.Business b ON b.business_id=p.business_id WHERE p.product_id=@i
        AND ((b.status='Active' AND p.is_available=1) OR EXISTS(SELECT 1 FROM dbo.Favorite_Product f WHERE f.customer_id=@me AND f.product_id=p.product_id))`,{i:[sql.Int,itemId]});
  if(!allowed.recordset.length)throw problem(404,'This item is no longer available. Refresh the page.');
  await procedure(req.pool,'Toggle_Favorite',[
    {name:'customer_id',type:sql.Int,value:req.actorId},{name:'item_id',type:sql.Int,value:itemId},{name:'item_type',type:sql.VarChar(20),value:type}
  ],{'-1':'This business or product no longer exists. Refresh the page.','-3':'Your account cannot save favorites. Contact support.'});
  const now=await run(req,type==='Business'
    ?'SELECT COUNT(*) AS n FROM dbo.Favorite_Business WHERE customer_id=@me AND business_id=@i'
    :'SELECT COUNT(*) AS n FROM dbo.Favorite_Product WHERE customer_id=@me AND product_id=@i',{i:[sql.Int,itemId]});
  const is_favorite=now.recordset[0].n>0;
  res.json({is_favorite,message:`${type==='Business'?'Business':'Product'} ${is_favorite?'added to':'removed from'} your favorites.`});
});
router.get('/favorites',async(req,res)=>{
  const address=await activeAddress(req);
  const r=await run(req,`SELECT f.product_id,f.product_name,f.business_name,f.is_orderable,p.business_id,p.category,
        CAST(p.price-p.discount_amount AS DECIMAL(10,2)) AS final_price
      FROM dbo.My_Favorites(@me) f JOIN dbo.Product p ON p.product_id=f.product_id ORDER BY f.product_name;
    SELECT ${BUSINESS_COLS} FROM dbo.Favorite_Business x JOIN dbo.Business b ON b.business_id=x.business_id ${BUSINESS_JOINS}
      WHERE x.customer_id=@me ORDER BY b.name`,zoneInput(address));
  res.json({products:r.recordsets[0],businesses:r.recordsets[1]});
});
router.get('/recommended',async(req,res)=>{
  const address=await activeAddress(req);
  const r=await run(req,`SELECT rp.product_id,rp.product_name,rp.business_name,rp.category,rp.final_price,p.business_id,
        CAST(CASE WHEN fp.product_id IS NULL THEN 0 ELSE 1 END AS bit) AS is_favorite
      FROM dbo.Recommended_Products(@me) rp JOIN dbo.Product p ON p.product_id=rp.product_id
      LEFT JOIN dbo.Favorite_Product fp ON fp.product_id=rp.product_id AND fp.customer_id=@me`);
  res.json({needs_address:!address,products:r.recordset});
});
module.exports=router;
