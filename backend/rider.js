const express=require('express');
const {sql}=require('./db');
const {problem}=require('./shared/errors');
const {requireRole,procedure}=require('./shared/role-auth');
const {isId,validDateRange}=require('./shared/validation');
const router=express.Router();router.use(requireRole('Rider'));
router.get('/workspace',async(req,res)=>{
  const request=req.pool.request().input('id',sql.Int,req.actorId);
  const result=await request.query(`SELECT * FROM dbo.h_RiderProfile(@id);
    SELECT * FROM dbo.My_Active_Deliveries(@id);
    SELECT * FROM dbo.My_Rating_Summary(@id);`);
  res.json({profile:result.recordsets[0][0]||null,deliveries:result.recordsets[1],rating:result.recordsets[2][0]||null});
});
router.post('/availability',async(req,res)=>{
  if(typeof req.body?.is_available!=='boolean')throw problem(400,'Choose whether you are available for deliveries.');
  await procedure(req.pool,'Set_Rider_Availability',[{name:'rider_id',type:sql.Int,value:req.actorId},{name:'is_available',type:sql.Bit,value:req.body.is_available}],{'-1':'Choose a valid availability setting.','-3':'Your rider account is not available. Contact support.'});
  res.json({message:req.body.is_available?'You are now available for deliveries.':'You are now unavailable for deliveries.'});
});
async function assertDeliveryOwner(pool,riderId,deliveryId){
  const result=await pool.request().input('rider',sql.Int,riderId).query('SELECT delivery_id FROM dbo.My_Active_Deliveries(@rider)');
  if(!result.recordset.some(row=>Number(row.delivery_id)===Number(deliveryId)))throw problem(404,'This delivery is not assigned to your account or is no longer active.');
}
router.post('/deliveries/:id/picked-up',async(req,res)=>{
  const id=Number(req.params.id);if(!isId(id))throw problem(400,'Choose a valid delivery.');
  await assertDeliveryOwner(req.pool,req.actorId,id);
  await procedure(req.pool,'Mark_Picked_Up',[{name:'delivery_id',type:sql.Int,value:id}],{'-1':'This delivery could not be found.','-4':'This delivery is not waiting to be picked up. Refresh your active deliveries.'});
  res.json({message:'Delivery marked as picked up.'});
});
router.post('/deliveries/:id/delivered',async(req,res)=>{
  const id=Number(req.params.id);if(!isId(id))throw problem(400,'Choose a valid delivery.');
  await assertDeliveryOwner(req.pool,req.actorId,id);
  await procedure(req.pool,'Mark_Delivered',[{name:'delivery_id',type:sql.Int,value:id}],{'-1':'This delivery could not be found.','-4':'Pick up this delivery before marking it as delivered. Refresh your active deliveries.'});
  res.json({message:'Delivery marked as delivered.'});
});
router.get('/earnings',async(req,res)=>{
  const {from,to}=req.query;if(!validDateRange(from,to))throw problem(400,'Choose a valid date range.');
  const result=await req.pool.request().input('id',sql.Int,req.actorId).input('from',sql.Date,new Date(from+'T00:00:00.000Z')).input('to',sql.Date,new Date(to+'T00:00:00.000Z')).query('SELECT * FROM dbo.My_Earnings(@id,@from,@to)');
  res.json(result.recordset[0]||{completed_deliveries:0,total_delivery_fees:0,total_earnings:0});
});
router.get('/history',async(req,res)=>{
  const {from,to}=req.query;if(!validDateRange(from,to))throw problem(400,'Choose a valid date range.');
  const result=await req.pool.request().input('id',sql.Int,req.actorId).input('from',sql.Date,new Date(from+'T00:00:00.000Z')).input('to',sql.Date,new Date(to+'T00:00:00.000Z')).query('SELECT * FROM dbo.My_Delivery_History(@id,@from,@to) ORDER BY assigned_at DESC');
  res.json(result.recordset);
});
module.exports=router;
