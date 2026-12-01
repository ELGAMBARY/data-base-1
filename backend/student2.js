// Student 2 — vouchers, blacklist, platform dashboard, zones and insights.
// MS3 requirements 3.2e, 3.2f, 3.3a–3.3f.
// Mounted inside the admin router (admin.js), so req.admin is already the
// signed-in, active admin from h_AdminProfile (admin_id, admin_name, role, zone_id, zone_name).
// Every action calls the Milestone 2 object named under "Uses" in the spec.
const express=require('express');
const {sql,connectDB}=require('./db');
const {problem,sqlMessage}=require('./shared/errors');
const {isId,isDate}=require('../shared/validation.mjs');
const router=express.Router();

const money=v=>Number(v).toLocaleString('en-US',{maximumFractionDigits:2})+' EGP';
const today=()=>new Date().toLocaleDateString('en-CA');
const superOnly=req=>{if(req.admin.role!=='Super Admin')throw problem(403,'Only a Super Admin can do this.');};
async function rows(query,inputs={}){
  const request=(await connectDB()).request();
  for(const [k,[type,val]] of Object.entries(inputs))request.input(k,type,val);
  return (await request.query(query)).recordset;
}
function dateRange(q){
  if(!isDate(q.from)||!isDate(q.to))throw problem(400,'Choose a start date and an end date.');
  if(q.from>q.to)throw problem(400,'The start date must be on or before the end date.');
  return q;
}
// Runs one procedure inside a transaction (same pattern as admin.js) and returns its code.
async function run(proc,params){
  const tx=new sql.Transaction(await connectDB());await tx.begin();
  try{
    const request=new sql.Request(tx);
    for(const [k,[type,val]] of Object.entries(params))request.input(k,type,val);
    const list=Object.keys(params).map(k=>'@'+k+'=@'+k).join(', ');
    const result=await request.query('DECLARE @code INT; EXEC @code=dbo.'+proc+' '+list+'; SELECT @code AS code;');
    const code=result.recordsets.at(-1)[0].code;
    if(code===0)await tx.commit();else await tx.rollback();
    return code;
  }catch(e){try{await tx.rollback();}catch{/* SQL may already have rolled back. */}throw e;}
}
// Turns a return code into the user's message (Table 3.1); 0 answers with the success text.
function reply(res,code,messages,success){
  if(code===0)return res.json({message:success});
  throw problem(code===-3?403:422,messages[code]||sqlMessage(code));
}
const customerName=async id=>(await rows('SELECT customer_name FROM dbo.h_CustomerList WHERE customer_id=@id',{id:[sql.Int,Number(id)]}))[0]?.customer_name||'the customer';

// ---------- 3.2e Vouchers: Issue_Voucher, ActiveVouchers ----------
router.get('/vouchers',async(req,res)=>{
  const [customers,vouchers]=await Promise.all([
    rows('SELECT * FROM dbo.h_CustomerList ORDER BY customer_name'),
    rows('SELECT v.*,c.customer_name FROM dbo.ActiveVouchers v LEFT JOIN dbo.h_CustomerList c ON c.customer_id=v.customer_id ORDER BY v.expiry_date')
  ]);
  res.json({customers,vouchers});
});
router.post('/vouchers',async(req,res)=>{
  const b=req.body||{};
  const code=String(b.promo_code||'').trim().toUpperCase(), percent=b.is_percentage===true||b.is_percentage==='true'||b.is_percentage==='1', amount=Number(b.amount);
  if(!isId(b.customer_id))throw problem(400,'Select the customer who gets the voucher.');
  if(!/^[A-Z0-9]{3,30}$/.test(code))throw problem(400,'Use 3 to 30 letters or digits for the promo code, without spaces.');
  if(!(amount>0)||amount>99999999)throw problem(400,'Enter a discount greater than 0.');
  if(percent&&(amount<1||amount>100))throw problem(400,'A percentage discount must be between 1 and 100.');
  if(!isDate(b.expiry_date)||b.expiry_date<today())throw problem(400,'Choose an expiry date from today onwards.');
  const name=await customerName(b.customer_id);
  const result=await run('Issue_Voucher',{customer_id:[sql.Int,Number(b.customer_id)],promo_code:[sql.VarChar(30),code],is_percentage:[sql.Bit,percent],
    amount:[sql.Decimal(10,2),amount],expiry_date:[sql.Date,b.expiry_date],admin_id:[sql.Int,req.admin.admin_id]});
  reply(res,result,{
    [-1]:'Check the voucher: a percentage is 1–100, an amount is above 0, and the expiry date cannot be in the past.',
    [-2]:'The promo code '+code+' already exists. Choose another code.',
    [-3]:name+' is blacklisted, so they cannot receive a voucher. Lift the blacklist first.'
  },'Voucher '+code+' ('+(percent?amount+'% off':money(amount)+' off')+') was issued to '+name+'.');
});

// ---------- 3.2f Blacklist: Blacklist_Customer, Lift_Customer_Blacklist ----------
router.get('/blacklist',async(req,res)=>{
  const [customers,blacklisted]=await Promise.all([
    rows("SELECT * FROM dbo.h_CustomerList WHERE account_status<>'Blacklisted' ORDER BY customer_name"),
    rows('SELECT * FROM dbo.h_BlacklistedCustomers ORDER BY customer_name')
  ]);
  // A Zone Admin can only blacklist customers whose active address is in their zone.
  const scoped=req.admin.role==='Super Admin'?customers:customers.filter(c=>c.active_zone===req.admin.zone_name);
  res.json({customers:scoped,blacklisted:blacklisted.map(b=>({...b,can_lift:b.admin_id===req.admin.admin_id}))});
});
router.post('/blacklist',async(req,res)=>{
  const b=req.body||{}, reason=typeof b.reason==='string'?b.reason.trim():'';
  if(!isId(b.customer_id))throw problem(400,'Select the customer to blacklist.');
  if(reason.length<5||reason.length>255)throw problem(400,'Give a reason of 5 to 255 characters.');
  const name=await customerName(b.customer_id);
  const result=await run('Blacklist_Customer',{customer_id:[sql.Int,Number(b.customer_id)],admin_id:[sql.Int,req.admin.admin_id],reason:[sql.VarChar(255),reason]});
  reply(res,result,{
    [-1]:'Select a customer and give the reason for the blacklist.',
    [-3]:'You can only blacklist customers whose active address is in your zone.',
    [-4]:name+' is already blacklisted.'
  },name+' is blacklisted. Orders not yet picked up were cancelled and refunded, and unused vouchers were removed.');
});
router.post('/blacklist/lift',async(req,res)=>{
  const b=req.body||{};
  if(!isId(b.customer_id))throw problem(400,'Select a blacklisted customer.');
  const name=await customerName(b.customer_id);
  const result=await run('Lift_Customer_Blacklist',{customer_id:[sql.Int,Number(b.customer_id)],admin_id:[sql.Int,req.admin.admin_id]});
  reply(res,result,{[-3]:'Only the admin who set this blacklist can lift it.',[-4]:name+' is no longer blacklisted. Refresh the list.'},
    'The blacklist on '+name+' was lifted. They can order again.');
});

// ---------- 3.3a Dashboard: Platform_Health_Snapshot, Reconcile_Order_Totals ----------
router.get('/dashboard',async(req,res)=>{
  const [health,mismatches]=await Promise.all([rows('SELECT * FROM dbo.Platform_Health_Snapshot()'),rows('SELECT * FROM dbo.Reconcile_Order_Totals() ORDER BY order_id')]);
  res.json({health:health[0]||{},mismatches});
});

// ---------- 3.3b Zones: h_ZoneList, Create_Zone, Update_Zone_Fee ----------
router.get('/zones',async(req,res)=>res.json({zones:await rows('SELECT * FROM dbo.h_ZoneList ORDER BY zone_name'),canEdit:req.admin.role==='Super Admin'}));
router.post('/zones',async(req,res)=>{
  superOnly(req);
  const b=req.body||{}, name=typeof b.zone_name==='string'?b.zone_name.trim():'', fee=Number(b.delivery_fee);
  if(!name||name.length>50)throw problem(400,'Enter a zone name of up to 50 characters.');
  if(b.delivery_fee===''||!(fee>=0)||fee>99999999)throw problem(400,'Enter a delivery fee of 0 or more.');
  const result=await run('Create_Zone',{zone_name:[sql.VarChar(50),name],delivery_fee:[sql.Decimal(10,2),fee],super_admin_id:[sql.Int,req.admin.admin_id]});
  reply(res,result,{[-1]:'Enter a zone name and a delivery fee of 0 or more.',[-2]:'A zone called '+name+' already exists. Choose another name.'},
    name+' was created with a '+money(fee)+' delivery fee.');
});
router.post('/zones/fee',async(req,res)=>{
  superOnly(req);
  const b=req.body||{}, fee=Number(b.new_fee);
  if(!isId(b.zone_id))throw problem(400,'Select a zone.');
  if(b.new_fee===''||!(fee>=0)||fee>99999999)throw problem(400,'Enter a delivery fee of 0 or more.');
  const zone=(await rows('SELECT zone_name FROM dbo.h_ZoneList WHERE zone_id=@id',{id:[sql.Int,Number(b.zone_id)]}))[0];
  const result=await run('Update_Zone_Fee',{zone_id:[sql.Int,Number(b.zone_id)],new_fee:[sql.Decimal(10,2),fee],super_admin_id:[sql.Int,req.admin.admin_id]});
  reply(res,result,{[-1]:'Enter a delivery fee of 0 or more for an existing zone.'},(zone?.zone_name||'The zone')+' now charges '+money(fee)+' per delivery.');
});

// ---------- 3.3c Zone comparison: BusinessesPerZone, ZoneDeliveryPerformance, ZoneOrderReport ----------
router.get('/insights/zones',async(req,res)=>{
  const {from,to}=dateRange(req.query);
  const [zones,businesses,delivery]=await Promise.all([rows('SELECT * FROM dbo.h_ZoneList'),rows('SELECT * FROM dbo.BusinessesPerZone'),rows('SELECT * FROM dbo.ZoneDeliveryPerformance')]);
  // ZoneOrderReport takes one zone at a time.
  const orders=(await Promise.all(zones.map(z=>rows('SELECT * FROM dbo.ZoneOrderReport(@z,@f,@t)',{z:[sql.Int,z.zone_id],f:[sql.Date,from],t:[sql.Date,to]})))).flat();
  const by=list=>new Map(list.map(r=>[r.zone_id,r]));
  const b=by(businesses),d=by(delivery),o=by(orders);
  res.json({zones:zones.map(z=>({zone_id:z.zone_id,zone_name:z.zone_name,
    active_businesses:b.get(z.zone_id)?.business_count??0,orders:o.get(z.zone_id)?.number_of_orders??0,
    avg_order_total:o.get(z.zone_id)?.avg_order_total??null,platform_commission:o.get(z.zone_id)?.platform_commission??0,
    deliveries:d.get(z.zone_id)?.delivery_count??0,avg_delivery_minutes:d.get(z.zone_id)?.avg_tracking_time??null}))});
});

// ---------- 3.3d Revenue of a day: Daily_Revenue_Report ----------
router.get('/insights/revenue',async(req,res)=>{
  if(!isDate(req.query.date))throw problem(400,'Choose a day.');
  res.json({rows:await rows('SELECT * FROM dbo.Daily_Revenue_Report(@d) ORDER BY gross_sales DESC',{d:[sql.Date,req.query.date]})});
});

// ---------- 3.3e Riders: TopRiders, RiderPerformanceSummary ----------
router.get('/insights/riders',async(req,res)=>{
  const {from,to}=dateRange(req.query);
  const [top,summary]=await Promise.all([
    rows('SELECT * FROM dbo.TopRiders(@f,@t) ORDER BY rider_rank',{f:[sql.Date,from],t:[sql.Date,to]}),
    rows('SELECT * FROM dbo.RiderPerformanceSummary ORDER BY completed_deliveries DESC, rider_name')
  ]);
  res.json({top,summary});
});

// ---------- 3.3f Market: TopSellingProducts, BusinessRatingsSummary ----------
router.get('/insights/market',async(req,res)=>{
  const [products,ratings]=await Promise.all([rows('SELECT * FROM dbo.TopSellingProducts ORDER BY units_sold DESC, product_id'),rows('SELECT * FROM dbo.BusinessRatingsSummary')]);
  res.json({products,ratings});
});

module.exports=router;
