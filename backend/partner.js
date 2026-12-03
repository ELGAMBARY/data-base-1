const express=require('express');
const {sql}=require('./db');
const {problem,sqlMessage}=require('./shared/errors');
const {requireRole,procedure}=require('./shared/role-auth');
const {text,isPhone,isId,validDateRange}=require('./shared/validation');
const router=express.Router();
const isTime = value => typeof value === 'string' && /^(?:[01]\d|2[0-3]):[0-5]\d(?::[0-5]\d)?$/.test(value);
router.use(requireRole('Partner'));

async function businessForPartner(pool,partnerId) {
  const result=await pool.request().input('id',sql.Int,partnerId).query('SELECT * FROM dbo.h_MyBusiness(@id)');
  return result.recordset[0]||null;
}
router.get('/workspace',async(req,res)=>{
  const business=await businessForPartner(req.pool,req.actorId);
  if(!business) return res.json({business:null,phones:[],products:[],feedback:null});
  const request=req.pool.request().input('partner',sql.Int,req.actorId).input('business',sql.Int,business.business_id);
  const result=await request.query(`SELECT * FROM dbo.h_BusinessPhones(@business);
    SELECT * FROM dbo.h_MyProducts(@partner);
    SELECT * FROM dbo.BusinessFeedbackOverview(@business);`);
  res.json({business,phones:result.recordsets[0].map(x=>x.phone),products:result.recordsets[1],feedback:result.recordsets[2][0]||null});
});
router.post('/business',async(req,res)=>{
  const b=req.body||{};
  if(!text(b.name,100,{required:true})||!text(b.description,255)||!text(b.link_website,255)||!isId(b.zone_id)||
    !isTime(b.opening_hour)||!isTime(b.closing_hour)||!Number.isInteger(Number(b.expected_delivery_time))||Number(b.expected_delivery_time)<=0||
    !isPhone(b.phone)||!['Restaurant','Pharmacy'].includes(b.business_type)) throw problem(400,'Review the business details and try again.');
  if(b.business_type==='Restaurant'&&(!text(b.cuisine_type,50,{required:true})||!text(b.food_category,50,{required:true}))) throw problem(400,'Enter the cuisine and food category.');
  if(b.business_type==='Pharmacy'&&!text(b.pharmacy_type,50,{required:true})) throw problem(400,'Enter the pharmacy type.');
  await procedure(req.pool,'Register_Business',[
    {name:'partner_id',type:sql.Int,value:req.actorId},{name:'name',type:sql.VarChar(100),value:b.name.trim()},
    {name:'description',type:sql.VarChar(255),value:b.description||null},{name:'link_website',type:sql.VarChar(255),value:b.link_website||null},
    {name:'zone_id',type:sql.Int,value:Number(b.zone_id)},{name:'opening_hour',type:sql.Time,value:b.opening_hour},
    {name:'closing_hour',type:sql.Time,value:b.closing_hour},{name:'expected_delivery_time',type:sql.Int,value:Number(b.expected_delivery_time)},
    {name:'phone',type:sql.Char(11),value:b.phone||null},{name:'business_type',type:sql.VarChar(20),value:b.business_type},
    {name:'cuisine_type',type:sql.VarChar(50),value:b.cuisine_type||null},{name:'food_category',type:sql.VarChar(50),value:b.food_category||null},
    {name:'pharmacy_type',type:sql.VarChar(50),value:b.pharmacy_type||null}
  ],{'-1':'Review the business details, opening hours, zone, and business type.','-2':'You already have a business application that is not Rejected. You can update it after its status changes.'});
  res.json({message:'Business application submitted. Its status is Pending until reviewed.'});
});
router.post('/business/info',async(req,res)=>{
  const b=req.body||{},business=await businessForPartner(req.pool,req.actorId);
  if(!business) throw problem(404,'Register your business before updating its information.');
  if(!isPhone(b.phone)||!text(b.link_website,255)||!isTime(b.opening_hour)||!isTime(b.closing_hour)) throw problem(400,'Review the opening hours, website, and phone number.');
  await procedure(req.pool,'Update_Business_Info',[
    {name:'business_id',type:sql.Int,value:business.business_id},{name:'opening_hour',type:sql.Time,value:b.opening_hour||null},
    {name:'closing_hour',type:sql.Time,value:b.closing_hour||null},{name:'phone',type:sql.Char(11),value:b.phone||null},
    {name:'link_website',type:sql.VarChar(255),value:b.link_website||null}
  ],{'-1':'The opening hours, website, or phone number are invalid.','-2':'That phone number is already registered for this business.'});
  res.json({message:'Business information updated.'});
});
router.post('/products',async(req,res)=>{
  const b=req.body||{},business=await businessForPartner(req.pool,req.actorId);
  if(!business) throw problem(404,'Register your business before managing products.');
  if(!text(b.name,100,{required:true})||!text(b.description,255)||!text(b.category,50,{required:true})||!Number.isFinite(Number(b.price))||Number(b.price)<=0||typeof b.is_available!=='boolean'||(b.product_id!=null&&!isId(b.product_id))) throw problem(400,'Review the product name, category, price, and availability.');
  await procedure(req.pool,'Upsert_Product',[
    {name:'business_id',type:sql.Int,value:business.business_id},{name:'product_id',type:sql.Int,value:b.product_id||null},
    {name:'name',type:sql.VarChar(100),value:b.name.trim()},{name:'description',type:sql.VarChar(255),value:b.description||null},
    {name:'category',type:sql.VarChar(50),value:b.category.trim()},{name:'price',type:sql.Decimal(10,2),value:Number(b.price)},
    {name:'is_available',type:sql.Bit,value:b.is_available}
  ],{'-1':'Check the product name, category, and positive price.','-3':'You can only edit products belonging to your own business.','-4':'This business is suspended, so products cannot be updated.'});
  res.json({message:b.product_id?'Product updated.':'Product added.'});
});
async function assertProductOwner(pool,partnerId,productId){
  const result=await pool.request().input('partner',sql.Int,partnerId).query('SELECT product_id FROM dbo.h_MyProducts(@partner)');
  if(!result.recordset.some(row=>Number(row.product_id)===Number(productId))) throw problem(404,'This product is not part of your business.');
}
router.post('/products/:id/status',async(req,res)=>{
  const id=Number(req.params.id);if(!isId(id)||typeof req.body?.is_available!=='boolean')throw problem(400,'Choose a valid product status.');
  await assertProductOwner(req.pool,req.actorId,id);
  await procedure(req.pool,'Toggle_Product_Status',[{name:'product_id',type:sql.Int,value:id},{name:'is_available',type:sql.Bit,value:req.body.is_available}],{'-1':'The product could not be found.','-4':'A suspended business cannot reactivate its products.'});
  res.json({message:req.body.is_available?'Product reactivated.':'Product deactivated.'});
});
router.post('/products/:id/promotion',async(req,res)=>{
  const id=Number(req.params.id),discount=Number(req.body?.discount_amount);
  if(!isId(id)||!Number.isFinite(discount)||discount<0)throw problem(400,'Enter a valid discount amount. Use 0 to remove a discount.');
  await assertProductOwner(req.pool,req.actorId,id);
  await procedure(req.pool,'Set_Product_Promotion',[{name:'product_id',type:sql.Int,value:id},{name:'discount_amount',type:sql.Decimal(10,2),value:discount}],{'-1':'The discount must be between 0 and 50% of the product price. Enter a smaller amount.'});
  res.json({message:discount===0?'Discount removed.':'Discount updated.'});
});
router.get('/reports/sales',async(req,res)=>{
  const business=await businessForPartner(req.pool,req.actorId);if(!business)throw problem(404,'Register your business first.');
  const {from,to}=req.query;if(!validDateRange(from,to))throw problem(400,'Choose a valid date range.');
  const result=await req.pool.request().input('business',sql.Int,business.business_id).input('from',sql.Date,new Date(from+'T00:00:00.000Z')).input('to',sql.Date,new Date(to+'T00:00:00.000Z')).query('SELECT * FROM dbo.BusinessSalesReport(@business,@from,@to) ORDER BY revenue_per_product DESC');
  res.json(result.recordset);
});
module.exports=router;
