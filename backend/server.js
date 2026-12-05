require('dotenv').config();
const express=require('express'),session=require('express-session'),helmet=require('helmet');
const {rateLimit}=require('express-rate-limit');
const {randomBytes}=require('node:crypto');
const {sql,connectDB}=require('./db');
const {problem}=require('./shared/errors');
const {accountError,text,isId}=require('./shared/validation');
const {procedure}=require('./shared/role-auth');
const app=express();
const prod=process.env.NODE_ENV==='production';
if(prod&&!process.env.SESSION_SECRET)throw new Error('Set SESSION_SECRET before starting.');
const origins=new Set((process.env.APP_ORIGINS||'http://localhost:5173,http://127.0.0.1:5173').split(','));
app.disable('x-powered-by');app.use(helmet(),express.json({limit:'12kb'}));
app.use('/api',(req,res,next)=>{
  res.set('Cache-Control','no-store');
  if(req.method!=='GET' && (!req.is('application/json')||req.headers.origin&&!origins.has(req.headers.origin)))throw problem(403,'Open Quick Bite again and retry.');
  next();
});
app.use(session({name:'droply.sid',secret:process.env.SESSION_SECRET||randomBytes(48).toString('hex'),resave:false,saveUninitialized:false,cookie:{httpOnly:true,sameSite:'strict',secure:prod,maxAge:4*3600000}}));
app.get('/api/health',(req,res)=>res.json({status:'ok',message:'Team 147 Backend is running!'}));
app.get('/api/database-status',async(req,res)=>res.json({status:'connected',tableCount:(await (await connectDB()).request().query('SELECT COUNT(*) AS n FROM sys.tables')).recordset[0].n}));
app.get('/api/session',(req,res)=>res.json(req.session.actor||null));
app.get('/api/meta/zones',async(req,res)=>{const result=await(await connectDB()).request().query('SELECT zone_id,zone_name FROM dbo.h_ZoneList ORDER BY zone_name');res.json(result.recordset);});
app.post('/api/login',rateLimit({windowMs:60000,limit:25,message:{message:'Wait one minute before trying again.'}}),async(req,res)=>{
  const {username,password}=req.body||{};
  if([username,password].some(v=>typeof v!=='string'||!v.length||v.length>30))throw problem(401,'Wrong username or password.');
  const query=await(await connectDB()).request().input('u',sql.VarChar(30),username).input('p',sql.VarChar(30),password)
    .query('SELECT dbo.AdminLoginValidation(@u,@p) AS ok, dbo.h_GetUserId(@u) AS id');
  const row=query.recordset[0];if(!row.ok)throw problem(401,'Wrong username or password.');
  await new Promise((resolve,reject)=>req.session.regenerate(err=>err?reject(err):resolve()));
  req.session.actor={role:'Admin',id:row.id};res.json(req.session.actor);
});
app.post('/api/auth/:role/login',rateLimit({windowMs:60000,limit:25,message:{message:'Wait one minute before trying again.'}}),async(req,res)=>{
  const role=req.params.role;
  const fn=role==='partner'?'PartnerLoginValidation':role==='rider'?'RiderLoginValidation':role==='customer'?'CustomerLoginValidation':null;
  const actorRole=role==='partner'?'Partner':role==='rider'?'Rider':role==='customer'?'Customer':null;
  const {username,password}=req.body||{};
  if(!fn||[username,password].some(v=>typeof v!=='string'||!v.length||v.length>30))throw problem(401,'Wrong username or password.');
  const result=await(await connectDB()).request().input('u',sql.VarChar(30),username).input('p',sql.VarChar(30),password)
    .query(`SELECT dbo.${fn}(@u,@p) AS ok, dbo.h_GetUserId(@u) AS user_id`);
  const row=result.recordset[0];if(!row?.ok||!row.user_id)throw problem(401,'Wrong username or password.');
  await new Promise((resolve,reject)=>req.session.regenerate(err=>err?reject(err):resolve()));
  req.session.actor={role:actorRole,id:row.user_id};res.json(req.session.actor);
});
app.post('/api/auth/:role/register',rateLimit({windowMs:60000,limit:10,message:{message:'Please wait before trying another registration.'}}),async(req,res)=>{
  const role=req.params.role, body=req.body||{};
  if(!['partner','rider','customer'].includes(role))throw problem(404,'This registration type is unavailable.');
  const issue=accountError(body);if(issue)throw problem(400,issue);
  const pool=await connectDB();
  if(role==='customer'||role==='partner'){
    await procedure(pool,role==='customer'?'Customer_Register':'Partner_Register',[
      {name:'first_name',type:sql.VarChar(30),value:body.first_name.trim()},{name:'middle_name',type:sql.VarChar(30),value:body.middle_name||null},
      {name:'last_name',type:sql.VarChar(30),value:body.last_name.trim()},{name:'username',type:sql.VarChar(30),value:body.username.trim()},
      {name:'password',type:sql.VarChar(30),value:body.password},{name:'email',type:sql.VarChar(100),value:body.email.trim()},
      {name:'phone',type:sql.Char(11),value:body.phone},{name:'dob',type:sql.Date,value:body.dob?new Date(body.dob+'T00:00:00.000Z'):null}
    ],{'-1':'Some account details are invalid. Review the required fields and phone number.','-2':'That username or email is already registered. Choose different details.'});
  } else {
    if(!text(body.vehicle_type,30,{required:true})||!text(body.plate_no,15,{required:true})||!text(body.license_no,20,{required:true})||!isId(body.zone_id))throw problem(400,'Enter your vehicle type, plate number, license number, and delivery zone.');
    await procedure(pool,'Rider_Register',[
      {name:'first_name',type:sql.VarChar(30),value:body.first_name.trim()},{name:'middle_name',type:sql.VarChar(30),value:body.middle_name||null},
      {name:'last_name',type:sql.VarChar(30),value:body.last_name.trim()},{name:'username',type:sql.VarChar(30),value:body.username.trim()},
      {name:'password',type:sql.VarChar(30),value:body.password},{name:'email',type:sql.VarChar(100),value:body.email.trim()},
      {name:'phone',type:sql.Char(11),value:body.phone},{name:'dob',type:sql.Date,value:body.dob?new Date(body.dob+'T00:00:00.000Z'):null},
      {name:'vehicle_type',type:sql.VarChar(30),value:body.vehicle_type.trim()},{name:'plate_no',type:sql.VarChar(15),value:body.plate_no.trim()},
      {name:'license_no',type:sql.VarChar(20),value:body.license_no.trim()},{name:'zone_id',type:sql.Int,value:Number(body.zone_id)}
    ],{'-1':'Some rider or account details are invalid. Check the required fields and selected zone.','-2':'That username, email, vehicle plate, or license number is already registered.'});
  }
  res.status(201).json({message:'Registration successful. You can now sign in.'});
});
app.post('/api/logout',(req,res,next)=>req.session.destroy(err=>err?next(err):res.clearCookie('droply.sid').json({ok:true})));
app.use('/api/admin',require('./admin'));
app.use('/api/partner',require('./partner'));
app.use('/api/rider',require('./rider'));
app.use('/api/customer',require('./customer'));
app.use('/api',(req,res)=>res.status(404).json({message:'This feature has not been integrated.'}));
app.use((err,req,res,next)=>{if(res.headersSent)return next(err);res.status(err.status||503).json({message:err.publicMessage||'Quick Bite could not complete the request. Check the connection and try again.'});});
if(require.main===module)app.listen(Number(process.env.PORT)||5000,'127.0.0.1',()=>console.log('Quick Bite API ready.'));
module.exports=app;

