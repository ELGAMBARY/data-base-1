// 3.3a Platform dashboard on the admin home page.
// Question: is the platform healthy today, and is anything wrong?
// Uses: Platform_Health_Snapshot (4.8.d), Reconcile_Order_Totals (4.8.b).
import {Link} from 'react-router-dom';
import {TriangleAlert,ArrowUpRight,CircleCheck} from 'lucide-react';
import {DataTable,ErrorState,Loading} from '../../shared/ui';
import {Stat,minutes,money,num,useData} from './common';

export default function PlatformToday(){
  const {data,error,reload}=useData('/admin/dashboard');
  if(error)return <ErrorState message={error} retry={reload}/>;
  if(!data)return <Loading/>;
  const h=data.health, wrong=data.mismatches, noRiders=!(h.available_riders>0);
  const healthy=!wrong.length&&!(h.low_ratings_today>0)&&!noRiders;
  return <section className="s2-today">
    {wrong.length>0&&<div className="s2-alert" role="alert"><TriangleAlert size={22}/><div>
      <strong>{wrong.length} order{wrong.length>1?'s do':' does'} not add up.</strong>
      <p>The order total, the sum of its parts or its payment disagree. Check the orders listed below today.</p></div></div>}
    <div className="panel"><div className="panel-title"><h2>{healthy?<><CircleCheck size={20} className="s2-ok"/> The platform is healthy today</>:'Platform today'}</h2>
      <Link to="/admin/insights">Open insights <ArrowUpRight size={15}/></Link></div>
      <div className="s2-stats">
        <Stat label="Active businesses" value={num(h.active_businesses)}/>
        <Stat label="Available riders" value={num(h.available_riders)} tone={noRiders?'bad':''}/>
        <Stat label="Orders today" value={num(h.orders_today)}/>
        <Stat label="Avg delivery today" value={minutes(h.avg_delivery_time_today)}/>
        <Stat label="Low ratings today (≤ 2★)" value={num(h.low_ratings_today)} tone={h.low_ratings_today>0?'bad':''}/>
      </div>
      {noRiders&&<p className="error s2-inset">No rider is available right now, so customers cannot check out.</p>}
      {wrong.length>0&&<DataTable label="Orders whose totals do not match" rowKey="order_id" rows={wrong} columns={[
        {key:'order_id',label:'Order',render:r=><strong>#{r.order_id}</strong>},
        {key:'expected_total',label:'Parts minus discount',render:r=>money(r.expected_total)},
        {key:'order_total',label:'Order total',render:r=>money(r.order_total)},
        {key:'payment_amount',label:'Paid',render:r=>r.payment_amount==null?<span className="error-text">No payment</span>:money(r.payment_amount)}
      ]}/>}
    </div></section>;
}
