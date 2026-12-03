require('dotenv').config();
const express=require('express'),session=require('express-session'),helmet=require('helmet');
const {rateLimit}=require('express-rate-limit');
const {randomBytes}=require('node:crypto');
const {sql,connectDB}=require('./db');
const {problem}=require('./shared/errors');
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
app.post('/api/login',rateLimit({windowMs:60000,limit:25,message:{message:'Wait one minute before trying again.'}}),async(req,res)=>{
  const {username,password}=req.body||{};
  if([username,password].some(v=>typeof v!=='string'||!v.length||v.length>30))throw problem(401,'Wrong username or password.');
  const query=await(await connectDB()).request().input('u',sql.VarChar(30),username).input('p',sql.VarChar(30),password)
    .query('SELECT dbo.AdminLoginValidation(@u,@p) AS ok, dbo.h_GetUserId(@u) AS id');
  const row=query.recordset[0];if(!row.ok)throw problem(401,'Wrong username or password.');
  await new Promise((resolve,reject)=>req.session.regenerate(err=>err?reject(err):resolve()));
  req.session.actor={role:'Admin',id:row.id};res.json(req.session.actor);
});
app.post('/api/logout',(req,res,next)=>req.session.destroy(err=>err?next(err):res.clearCookie('droply.sid').json({ok:true})));
app.use('/api/admin',require('./admin'));
app.use('/api/partner', require('./partner'));
app.use('/api/rider', require('./rider'));
app.use('/api',(req,res)=>res.status(404).json({message:'This feature has not been integrated.'}));
app.use((err,req,res,next)=>{if(res.headersSent)return next(err);res.status(err.status||503).json({message:err.publicMessage||'Quick Bite could not complete the request. Check the connection and try again.'});});
if(require.main===module)app.listen(Number(process.env.PORT)||5000,'127.0.0.1',()=>console.log('Quick Bite API ready.'));
module.exports=app;

