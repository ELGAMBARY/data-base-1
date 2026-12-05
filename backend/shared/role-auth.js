const {sql,connectDB}=require('../db');
const {problem,sqlMessage}=require('./errors');
function requireRole(role) {
  return async (req,res,next)=>{
    if(!req.session.actor) throw problem(401,'Sign in to continue.');
    if(req.session.actor.role!==role) throw problem(403,'This workspace is only available to '+role.toLowerCase()+' accounts.');
    const pool=await connectDB();
    const request=pool.request().input('id',sql.Int,req.session.actor.id);
    const query=role==='Customer'?"SELECT c.customer_id FROM dbo.Customer c JOIN dbo.Users u ON u.user_id=c.customer_id WHERE c.customer_id=@id AND u.account_status='Active'":
      role==='Partner'?"SELECT p.partner_id FROM dbo.Partner p JOIN dbo.Users u ON u.user_id=p.partner_id WHERE p.partner_id=@id AND u.account_status='Active'":
      role==='Rider'?"SELECT rider_id FROM dbo.h_RiderProfile(@id) WHERE account_status='Active'":
      "SELECT admin_id FROM dbo.h_AdminProfile(@id) WHERE account_status='Active'";
    const result=await request.query(query);
    if(!result.recordset.length) throw problem(403,'This account is unavailable. Contact the platform administrator.');
    req.actorId=Number(req.session.actor.id); req.pool=pool; next();
  };
}
async function procedure(pool, name, params, messages={}) {
  const request=pool.request();
  for(const p of params) request.input(p.name,p.type,p.value==null||p.value===''?null:p.value);
  const assignments=params.map(p=>`@${p.name}=@${p.name}`).join(', ');
  const result=await request.query(`DECLARE @code INT; EXEC @code=dbo.${name} ${assignments}; SELECT @code AS code;`);
  const code=result.recordsets.at(-1)?.[0]?.code;
  if(code!==0) throw problem(code===-3?403:422,messages[code]||sqlMessage(code));
  return code;
}
module.exports={requireRole,procedure};
