const express=require('express');
const {sql,connectDB}=require('./db');
const {problem,sqlMessage}=require('./shared/errors');
const {accountError,isId}=require('../shared/validation.mjs');
const router=express.Router();
router.use(async(req,res,next)=>{
  if(!req.session.actor) throw problem(401,'Sign in to continue.');
  if(req.session.actor.role!=='Admin') throw problem(403,sqlMessage(-3));
  const pool=await connectDB();
  const {recordset}=await pool.request().input('id',sql.Int,req.session.actor.id).query(
    "SELECT a.* FROM dbo.h_AdminProfile(@id) a JOIN dbo.Users u ON u.user_id=a.admin_id WHERE u.account_status='Active'");
  if(!recordset.length) throw problem(403,'This admin account is unavailable. Contact the team administrator.');
  req.admin=recordset[0]; next();
});
// Student 2: vouchers, blacklist, dashboard, zones and insights (3.2e, 3.2f, 3.3).
router.use(require('./student2'));
router.get('/workspace',async(req,res)=>{
  const elevated=req.admin.role==='Super Admin';
  const pool=await connectDB();
  const queries={
    pending:'SELECT * FROM dbo.PendingBusinessApprovals WHERE dbo.h_AdminCanManageBusiness(@me,business_id)=1 ORDER BY business_name',
    businesses:`SELECT b.*,s.suspension_reason FROM dbo.allBusinessProfiles b LEFT JOIN dbo.h_SuspendedBusinesses s ON s.business_id=b.business_id
      WHERE dbo.h_AdminCanManageBusiness(@me,b.business_id)=1 ORDER BY b.business_name`,
    ...(elevated?{zones:'SELECT * FROM dbo.h_ZoneList ORDER BY zone_name',admins:'SELECT * FROM dbo.h_AdminList ORDER BY admin_name'}:{})
  };
  const result=await pool.request().input('me',sql.Int,req.admin.admin_id).query(Object.values(queries).join(';\n'));
  res.json({profile:req.admin,...Object.fromEntries(Object.keys(queries).map((k,i)=>[k,result.recordsets[i]]))});
});
const operations={
  approve:['Approve_Business','admin_id',['business_id']],
  reject:['Reject_Business','admin_id',['business_id']],
  suspend:['Suspend_Business','admin_id',['business_id','reason']],
  reinstate:['Reinstate_Business','super_admin_id',['business_id']],
  create:['Create_Admin','super_admin_id',['first_name','middle_name','last_name','username','password','email','phone','dob','role','zone_id']],
  assign:['Assign_Admin_Zone','super_admin_id',['admin_id','zone_id']]
};
router.post('/actions/:action',async(req,res)=>{
  const action=req.params.action;
  if(!Object.hasOwn(operations,action)) throw problem(404,'This action is unavailable.');
  const [proc,actor,fields]=operations[action], body=req.body;
  if(actor==='super_admin_id' && req.admin.role!=='Super Admin') throw problem(403,sqlMessage(-3));
  if(!body || typeof body!=='object' || Object.keys(body).some(k=>!fields.includes(k)))throw problem(400,'Unexpected fields. Refresh the form.');
  if(action==='create'){const message=accountError(body);if(message)throw problem(400,message);}
  for(const k of fields.filter(k=>k.endsWith('_id'))) {
    if(action==='create' && body.role==='Super Admin' && !body[k])continue;
    if(!isId(body[k])) throw problem(400,'Select a valid '+k.replace('_id','')+'.');
  }
  if(action==='suspend' && (typeof body.reason!=='string'||!body.reason.trim()||body.reason.length>255))throw problem(400,'Give a suspension reason of 1 to 255 characters.');
  const tx=new sql.Transaction(await connectDB());await tx.begin(sql.ISOLATION_LEVEL.SERIALIZABLE);
  try {
    const request=new sql.Request(tx);request.input('actor',sql.Int,req.admin.admin_id);
    const sizes={email:100,reason:255,phone:11,role:20,dob:10};
    for(const k of fields) {
      const id=k.endsWith('_id');const raw=body[k];const val=raw==null||raw===''?null:id?Number(raw):raw;
      request.input(k,id?sql.Int:sql.VarChar(sizes[k]||30),val);
    }
    const params=fields.map(k=>'@'+k+'=@'+k).concat('@'+actor+'=@actor').join(', ');
    const result=await request.query('DECLARE @code INT; EXEC @code=dbo.'+proc+' '+params+'; SELECT @code AS code;');
    const code=result.recordsets.at(-1)[0].code;
    if(code!==0)throw problem(code===-3?403:422,sqlMessage(code));
    await tx.commit();res.json({message:sqlMessage(0)});
  } catch(e){try{await tx.rollback();}catch{/* SQL may already have rolled back. */}throw e;}
});
module.exports=router;
