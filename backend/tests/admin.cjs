const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const {randomUUID} = require('node:crypto');
const db = 'DroplyS1_' + randomUUID().replaceAll('-', '');
process.env.DB_NAME = db;
const {sql,connectDB} = require('../db');
const app = require('../server');
test('Student 1 SQL Server workflows', async t => {
  const scripts = [process.env.SCHEMA_SQL, process.env.SEED_SQL].map(p=>fs.readFileSync(p,'utf8'));
  const master = await new sql.ConnectionPool({server:process.env.DB_SERVER||'localhost\\SQLEXPRESS',database:'master',requestTimeout:90000,driver:'ODBC Driver 18 for SQL Server',options:{trustedConnection:true,trustServerCertificate:true}}).connect();
  let owned=false,server;
  try {
    await master.request().query('CREATE DATABASE ['+db+']');owned=true; console.log('Created isolated database');
    const pool=await connectDB();
    const query=async s=>(await pool.request().query(s)).recordset;
    assert.equal((await query('SELECT DB_NAME() AS name'))[0].name,db);
    for(const script of scripts){
      const local=script.replace(/^\s*CREATE DATABASE LocalDeliveryMarketplace_Team_147;\s*$/gim,'').replace(/^\s*USE LocalDeliveryMarketplace_Team_(147|XX);\s*$/gim,'');
      assert.doesNotMatch(local,/^\s*(USE\s|(?:CREATE|ALTER|DROP)\s+DATABASE\s)/im);
      for(const batch of local.split(/^\s*GO\s*$/im))if(batch.trim()){try{await pool.request().batch(batch.trim());}catch(e){throw new Error('Setup batch failed near '+batch.trim().slice(0,65),{cause:e});}}
    }
    await query("UPDATE dbo.Business SET status='Pending' WHERE business_id IN (1,3)");
    server=app.listen(0,'127.0.0.1');await new Promise(r=>server.once('listening',r));
    const base='http://127.0.0.1:'+server.address().port+'/api';
    function client(){let cookie='';return async(path,body,status=200)=>{
      const response=await fetch(base+path,{headers:{cookie,'Content-Type':'application/json'},method:body===undefined?'GET':'POST',body:JSON.stringify(body)});
      if(response.headers.has('set-cookie'))cookie=response.headers.get('set-cookie').split(';')[0];
      const data=await response.json();assert.equal(response.status,status,JSON.stringify(data));return data;
    };}
    const zone=client(),superuser=client(),workspace='/admin/workspace',act='/admin/actions/';
    async function login(call,id){const [credentials]=await query('SELECT username,password FROM dbo.Users WHERE user_id='+id);await call('/login',credentials);}
    await t.test('3.1 session guard and invalid login',async()=>{await zone(workspace,undefined,401);await zone('/login',{username:'missing',password:'invalid'},401);});
    await t.test('3.2a identity and scoped workspace',async()=>{await login(zone,2);await login(superuser,1);const d=await zone(workspace);assert.equal(d.profile.zone_name,'Maadi');assert.ok(d.businesses.every(b=>b.zone_name==='Maadi'));assert.equal(d.admins,undefined);assert.equal((await superuser(workspace)).profile.role,'Super Admin');});
    await t.test('3.2b approve, reject and deny cross-zone changes',async()=>{await zone(act+'approve',{business_id:5},403);await zone(act+'approve',{business_id:1});await zone(act+'reject',{business_id:3});await zone(act+'reject',{business_id:1},422);const rows=await query('SELECT status FROM Business WHERE business_id IN(1,3,5) ORDER BY business_id');assert.deepEqual(rows.map(r=>r.status),['Active','Rejected','Pending']);});
    await t.test('3.2c suspend with reason and reinstate',async()=>{await zone(act+'suspend',{business_id:1,reason:' '},400);await zone(act+'suspend',{business_id:1,reason:'Inspection'});await zone(act+'reinstate',{business_id:1},403);assert.equal((await zone(workspace)).businesses.find(b=>b.business_id===1).suspension_reason,'Inspection');await superuser(act+'reinstate',{business_id:1});assert.equal((await query('SELECT status FROM Business WHERE business_id=1'))[0].status,'Active');});
    await t.test('3.2d create, duplicate, move, deny Zone Admin',async()=>{const form={first_name:'Test',last_name:'Admin',username:'integration.admin',password:randomUUID().slice(0,20),email:'integration@example.test',role:'Zone Admin',zone_id:1};
      await zone(act+'create',form,403);await superuser(act+'create',{...form,phone:'abc'},400);await superuser(act+'create',form);await superuser(act+'create',form,422);
      const admin=(await superuser(workspace)).admins.find(a=>a.username===form.username);assert.equal(admin.zone_name,'Maadi');const move={admin_id:admin.admin_id,zone_id:2};await zone(act+'assign',move,403);await superuser(act+'assign',move);assert.equal((await superuser(workspace)).admins.find(a=>a.username===form.username).zone_name,'Zamalek');});
    await t.test('3.1 logout invalidates the session',async()=>{await zone('/logout',{});assert.equal(await zone('/session'),null);await zone(workspace,undefined,401);});
  }finally{
    if(server)await new Promise(r=>server.close(r));await sql.close();
    try{if(owned)await master.request().query('ALTER DATABASE ['+db+'] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE ['+db+']');}finally{await master.close();}
  }
});
