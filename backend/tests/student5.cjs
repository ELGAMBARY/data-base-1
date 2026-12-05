// Student 5 HTTP + SQL Server workflow test: cart, checkout, orders, cancel, reorder, feedback, rider rating.
// Builds a disposable database from Team_147.sql (or SCHEMA_SQL), creates its own fixture data, and drops the database at the end.
// Windows: run from backend with `node --test tests/student5.cjs`. Docker/Mac: set DB_USER and DB_PASSWORD first.
const test=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const path=require('node:path');
const {randomUUID}=require('node:crypto');
const db='QuickBiteS5_'+randomUUID().replaceAll('-','');
process.env.DB_NAME=db;
const {sql,connectDB}=require('../db');
const app=require('../server');

function masterConfig(){
  if(process.env.DB_USER)return {server:process.env.DB_SERVER||'localhost',port:Number(process.env.DB_PORT)||1433,database:'master',user:process.env.DB_USER,password:process.env.DB_PASSWORD,requestTimeout:120000,options:{encrypt:false,trustServerCertificate:true}};
  return {server:process.env.DB_SERVER||'localhost\\SQLEXPRESS',database:'master',requestTimeout:120000,driver:'ODBC Driver 18 for SQL Server',options:{trustedConnection:true,trustServerCertificate:true}};
}

test('Student 5 customer cart, checkout, orders and feedback workflows',async()=>{
  const master=await new sql.ConnectionPool(masterConfig()).connect();
  let created=false,server,pool;
  try{
    await master.request().query('CREATE DATABASE ['+db+']');created=true;
    pool=await connectDB();
    const query=async(s,inputs={})=>{const r=pool.request();for(const [k,[t,v]] of Object.entries(inputs))r.input(k,t,v);return (await r.query(s)).recordset;};
    const exec=async s=>(await query(`DECLARE @c INT; ${s}; SELECT @c AS code`))[0].code;
    const schema=fs.readFileSync(process.env.SCHEMA_SQL||path.join(__dirname,'..','..','Team_147.sql'),'utf8')
      .replace(/^\s*CREATE DATABASE \w+;\s*$/gim,'').replace(/^\s*USE \w+;\s*$/gim,'');
    for(const batch of schema.split(/^\s*GO\s*$/im))if(batch.trim())await pool.request().batch(batch.trim());
    if(process.env.SEED_SQL)for(const batch of fs.readFileSync(process.env.SEED_SQL,'utf8').replace(/^\s*USE \w+;\s*$/gim,'').split(/^\s*GO\s*$/im))if(batch.trim())await pool.request().batch(batch.trim());
    // The CMS script ships h_GetUserId; define it only when this run uses the team script alone.
    await pool.request().batch(`IF OBJECT_ID('dbo.h_GetUserId') IS NULL EXEC('CREATE FUNCTION dbo.h_GetUserId(@username VARCHAR(30)) RETURNS INT AS BEGIN RETURN (SELECT user_id FROM dbo.Users WHERE username=@username) END')`);

    // ---- fixture -------------------------------------------------------------------------
    const tag=randomUUID().slice(0,6);
    await query(`INSERT INTO dbo.Zone(zone_name,delivery_fee) VALUES ('S5 North ${tag}',20),('S5 South ${tag}',35)`);
    const [north,south]=(await query(`SELECT zone_id FROM dbo.Zone WHERE zone_name LIKE 'S5 % ${tag}' ORDER BY zone_name`)).map(z=>z.zone_id);
    const user=(role,n,extra='')=>exec(`EXEC @c=dbo.${role}_Register @first_name='${role}',@middle_name=NULL,@last_name='${n}',@username='s5${role.toLowerCase()}${n}${tag}',@password='Pass@123',@email='s5${role}${n}${tag}@example.com',@phone='0100000${String(n).padStart(4,'0')}',@dob='1999-01-01'${extra}`);
    assert.equal(await user('Customer',1),0);assert.equal(await user('Customer',2),0);assert.equal(await user('Partner',1),0);assert.equal(await user('Partner',2),0);
    assert.equal(await user('Rider',1,`,@vehicle_type='Bike',@plate_no='S5P${tag}',@license_no='S5L${tag}',@zone_id=${north}`),0);
    const uid=async u=>(await query('SELECT user_id FROM dbo.Users WHERE username=@u',{u:[sql.VarChar(30),u+tag]}))[0].user_id;
    const [c1,c2,p1,p2,r1]=await Promise.all(['s5customer1','s5customer2','s5partner1','s5partner2','s5rider1'].map(uid));
    for(const [p,name,phone] of [[p1,'S5 Grill','01200000001'],[p2,'S5 Bakery','01200000002']])
      assert.equal(await exec(`EXEC @c=dbo.Register_Business @partner_id=${p},@name='${name} ${tag}',@description=NULL,@link_website=NULL,@zone_id=${north},@opening_hour='00:00',@closing_hour='23:59:59',@expected_delivery_time=40,@phone='${phone}',@business_type='Restaurant',@cuisine_type='Mixed',@food_category='Meals',@pharmacy_type=NULL`),0);
    await query(`UPDATE dbo.Business SET status='Active' WHERE partner_id IN (${p1},${p2})`);
    const [b1,b2]=(await query(`SELECT business_id FROM dbo.Business WHERE partner_id IN (${p1},${p2}) ORDER BY partner_id`)).map(b=>b.business_id);
    for(const [b,name,price] of [[b1,'Burger',100],[b1,'Fries',30],[b2,'Croissant',25]])
      assert.equal(await exec(`EXEC @c=dbo.Upsert_Product @business_id=${b},@product_id=NULL,@name='${name}',@description=NULL,@category='Food',@price=${price},@is_available=1`),0);
    const products=Object.fromEntries((await query(`SELECT product_id,name FROM dbo.Product WHERE business_id IN (${b1},${b2})`)).map(p=>[p.name,p.product_id]));
    await query(`INSERT INTO dbo.Voucher(promo_code,is_percentage,amount,expiry_date,status,customer_id) VALUES ('S5TEN${tag}',1,10,DATEADD(day,30,GETDATE()),'Unused',${c1}),('S5OTHER${tag}',0,50,DATEADD(day,30,GETDATE()),'Unused',${c2})`);
    const [v1,v2]=(await query(`SELECT voucher_id FROM dbo.Voucher WHERE promo_code LIKE 'S5%${tag}' ORDER BY customer_id`)).map(v=>v.voucher_id);

    server=app.listen(0,'127.0.0.1');await new Promise(r=>server.once('listening',r));
    const base='http://127.0.0.1:'+server.address().port+'/api';
    function client(){let cookie='';return async(p,body,status=200)=>{
      const res=await fetch(base+p,{headers:{cookie,'Content-Type':'application/json'},method:body===undefined?'GET':'POST',body:JSON.stringify(body)});
      if(res.headers.has('set-cookie'))cookie=res.headers.get('set-cookie').split(';')[0];
      const data=await res.json();assert.equal(res.status,status,p+' '+JSON.stringify(data));return data;};}
    const me=client(),other=client();
    await me('/auth/customer/login',{username:'s5customer1'+tag,password:'Pass@123'});
    await other('/auth/customer/login',{username:'s5customer2'+tag,password:'Pass@123'});

    // 3.5d cart: no address -> clear message; then address, auto-created cart, add/remove, limits.
    assert.equal((await me('/customer/cart')).address,null);
    assert.match((await me('/customer/cart/items',{product_id:products.Burger,quantity:1},422)).message,/active address/);
    await me('/customer/addresses',{description:'1 Nile St',zone_id:north},201);
    assert.equal((await me('/customer/cart')).cart,null);
    await me('/customer/cart',{},201);
    assert.match((await me('/customer/cart',{},422)).message,/already have a cart/);
    await me('/customer/cart/items',{product_id:products.Burger,quantity:2,notes:'no onions'},201);
    await me('/customer/cart/items',{product_id:products.Fries,quantity:1},201);
    await me('/customer/cart/items',{product_id:products.Croissant,quantity:4},201);
    assert.match((await me('/customer/cart/items',{product_id:products.Burger,quantity:9},422)).message,/at most 10/);
    await me('/customer/cart/items',{product_id:products.Burger,quantity:11},400);
    await me('/customer/cart/items/'+products.Fries+'/remove',{});
    let cart=await me('/customer/cart');
    assert.equal(cart.items.length,2);assert.equal(cart.items.find(i=>i.product_id===products.Burger).notes,'no onions');
    // 3.5e breakdown: two businesses -> two delivery fees; 10% voucher on the 300 products subtotal.
    assert.deepEqual([cart.summary.subtotal,cart.summary.delivery_fees,cart.summary.total],[300,40,340]);
    assert.deepEqual(cart.vouchers.map(v=>v.voucher_id),[v1]);
    const preview=await me('/customer/checkout/preview?voucher_id='+v1);
    assert.deepEqual([preview.discount,preview.total,preview.businesses.length],[30,310,2]);
    assert.match((await me('/customer/checkout/preview?voucher_id='+v2,undefined,422)).message,/voucher cannot be used/);
    assert.match((await me('/customer/checkout',{payment_method:'Wallet'},422)).message,/wallet balance is not enough/);
    assert.match((await me('/customer/checkout',{payment_method:'Card'},400)).message,/saved cards/);
    const placed=await me('/customer/checkout',{payment_method:'Cash',voucher_id:v1},201);
    assert.ok(placed.order_id);
    assert.equal((await query('SELECT total_amount FROM dbo.Orders WHERE order_id=@o',{o:[sql.Int,placed.order_id]}))[0].total_amount,310);
    assert.equal((await me('/customer/cart')).cart,null);

    // 3.6c orders: two parts with a rider and an estimate; another customer cannot see or touch it.
    let orders=(await me('/customer/orders')).orders;
    assert.equal(orders.length,1);const order=orders[0];
    assert.equal(order.parts.length,2);assert.ok(order.can_cancel);assert.ok(order.eta);
    assert.ok(order.parts.every(p=>p.status==='Assigned'&&p.rider_name&&p.estimate&&p.items.length));
    assert.equal((await other('/customer/orders')).orders.length,0);
    await other(`/customer/orders/${order.order_id}/cancel`,{},404);

    // 3.6d cancel (cash: nothing to wallet), voucher returned, then reorder into a new cart.
    assert.match((await me(`/customer/orders/${order.order_id}/cancel`,{})).message,/cancelled/);
    assert.equal((await query('SELECT status FROM dbo.Voucher WHERE voucher_id=@v',{v:[sql.Int,v1]}))[0].status,'Unused');
    assert.match((await me(`/customer/orders/${order.order_id}/cancel`,{},422)).message,/cannot be cancelled/);
    const addresses=await me('/customer/addresses');
    assert.match((await me(`/customer/orders/${order.order_id}/reorder`,{address_id:addresses[0].address_id})).message,/new cart/);
    cart=await me('/customer/cart');assert.equal(cart.items.length,2);
    await me('/customer/addresses',{description:'9 South Rd',zone_id:south},201);
    const southAddress=(await me('/customer/addresses')).find(a=>a.zone_id===south).address_id;
    assert.match((await me(`/customer/orders/${order.order_id}/reorder`,{address_id:southAddress},422)).message,/different zone/);
    await me(`/customer/addresses/${addresses[0].address_id}/activate`,{});

    // Wallet checkout with a refund on cancel.
    await query(`UPDATE dbo.Customer SET wallet_balance=1000 WHERE customer_id=${c1}`);
    const second=await me('/customer/checkout',{payment_method:'Wallet'},201);
    orders=(await me('/customer/orders')).orders;
    assert.equal(orders.find(o=>o.order_id===second.order_id).refund_amount,340);
    assert.match((await me(`/customer/orders/${second.order_id}/cancel`,{})).message,/340\.00 EGP was refunded to your wallet/);
    assert.equal((await query(`SELECT wallet_balance FROM dbo.Customer WHERE customer_id=${c1}`))[0].wallet_balance,1000);

    // 3.6e deliver a new order, then feedback and rider rating (once each).
    await me(`/customer/orders/${order.order_id}/reorder`,{address_id:addresses[0].address_id});
    const third=await me('/customer/checkout',{payment_method:'Cash'},201);
    const parts=await query('SELECT d.delivery_id,s.suborder_id FROM dbo.SubOrder s JOIN dbo.Delivery d ON d.suborder_id=s.suborder_id WHERE s.order_id=@o',{o:[sql.Int,third.order_id]});
    assert.match((await me(`/customer/suborders/${parts[0].suborder_id}/feedback`,{headline:'Too soon',rating:5},422)).message,/after this part is delivered/);
    await exec(`EXEC @c=dbo.Mark_Picked_Up @delivery_id=${parts[0].delivery_id}`);
    orders=(await me('/customer/orders')).orders;
    const picked=orders.find(o=>o.order_id===third.order_id);
    assert.equal(picked.can_cancel,false);assert.ok(picked.parts.find(p=>p.status==='Picked Up').estimate);
    assert.equal(await exec(`EXEC @c=dbo.Mark_Delivered @delivery_id=${parts[0].delivery_id}`),0);
    const s=parts[0].suborder_id;
    await other(`/customer/suborders/${s}/feedback`,{headline:'Not mine',rating:1},404);
    await me(`/customer/suborders/${s}/feedback`,{headline:'Great',rating:0},400);
    await me(`/customer/suborders/${s}/feedback`,{headline:'Hot and on time',description:'Loved it',rating:5},201);
    assert.match((await me(`/customer/suborders/${s}/feedback`,{headline:'Again',rating:4},422)).message,/already left feedback/);
    await me(`/customer/suborders/${s}/rate-rider`,{rider_rating:4},201);
    assert.match((await me(`/customer/suborders/${s}/rate-rider`,{rider_rating:5},422)).message,/already rated/);
    const done=(await me('/customer/orders')).orders.find(o=>o.order_id===third.order_id).parts.find(p=>p.suborder_id===s);
    assert.deepEqual([done.feedback_rating,done.rider_rating,done.can_review,done.can_rate_rider],[5,4,false,false]);
    assert.equal((await query(`SELECT COUNT(*) AS n FROM dbo.Delivery WHERE rider_id=${r1} AND rider_rating=4`))[0].n,1);
  }finally{
    if(server)await new Promise(r=>server.close(r));
    if(pool)await pool.close();
    if(created)await master.request().query(`ALTER DATABASE [${db}] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [${db}]`);
    await master.close();
  }
});
