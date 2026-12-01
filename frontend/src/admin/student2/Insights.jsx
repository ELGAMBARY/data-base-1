// 3.3c–3.3f Platform insights, reached from the admin home page.
import {useState} from 'react';
import {NavLink,Navigate,Route,Routes} from 'react-router-dom';
import {Button,DataTable,ErrorState,Loading,StatusBadge} from '../../shared/ui';
import {Bars,Donut,RangeForm,Stars,Stat,date as fmtDate,daysAgo,minutes,money,num,today,useData} from './common';

const tabs=[['/admin/insights','Zones'],['/admin/insights/revenue','Revenue'],['/admin/insights/riders','Riders'],['/admin/insights/market','Market']];

// 3.3c Which zone is strongest and which needs help?
// Uses: BusinessesPerZone (4.2.b), ZoneDeliveryPerformance (4.2.h), ZoneOrderReport (4.4.l).
function ZoneComparison(){
  const [range,setRange]=useState({from:daysAgo(30),to:today()}), [local,setLocal]=useState('');
  const {data,error,reload}=useData('/admin/insights/zones?from='+range.from+'&to='+range.to);
  const pick=v=>{if(v.from>v.to){setLocal('The start date must be on or before the end date.');return;}setLocal('');setRange(v);};
  // Strongest = most orders in the period, then most commission, then most businesses.
  const rows=data?[...data.zones].sort((a,b)=>b.orders-a.orders||b.platform_commission-a.platform_commission||b.active_businesses-a.active_businesses):[];
  const best=rows.length>1?rows[0]:null, worst=rows.length>1?rows.at(-1):null;
  const color=z=>z===best?'#3f7d20':z===worst?'#9a3918':'#18231c';
  return <><h2 className="s2-question">Which zone is strongest, and which needs help?</h2>
    <RangeForm range={range} onSubmit={pick}/>{local&&<p className="error" role="alert">{local}</p>}
    {error?<ErrorState message={error} retry={reload}/>:!data?<Loading/>:<>
      {best&&<div className="s2-stats s2-two"><Stat label="Strongest zone" value={best.zone_name} tone="good"/><Stat label="Needs help" value={worst.zone_name} tone="bad"/></div>}
      {best&&<p className="field-note">{best.zone_name} had {num(best.orders)} orders and earned the platform {money(best.platform_commission)}. {worst.zone_name} had {num(worst.orders)} orders and {num(worst.active_businesses)} active businesses{Number(worst.active_businesses)===0?', so it needs businesses first':''}.</p>}
      <div className="s2-grid3">
        <div className="panel"><div className="panel-title"><h2>Orders</h2></div><div className="s2-inset"><Bars format={num} data={rows.map(z=>({label:z.zone_name,value:z.orders,color:color(z)}))}/></div></div>
        <div className="panel"><div className="panel-title"><h2>Commission</h2></div><div className="s2-inset"><Bars format={money} data={rows.map(z=>({label:z.zone_name,value:z.platform_commission,color:color(z)}))}/></div></div>
        <div className="panel"><div className="panel-title"><h2>Delivery speed</h2><small>lower is better</small></div><div className="s2-inset"><Bars format={minutes} color="#ff7448" empty="No delivered orders yet." data={rows.filter(z=>z.avg_delivery_minutes!=null).map(z=>({label:z.zone_name,value:z.avg_delivery_minutes}))}/></div></div>
      </div>
      <div className="panel s2-gap"><DataTable label="Zone comparison" rowKey="zone_id" rows={rows} empty="There are no zones." columns={[
        {key:'zone_name',label:'Zone',render:z=><><strong>{z.zone_name}</strong>{z===best&&<StatusBadge value="Strongest"/>}{z===worst&&<StatusBadge value="Needs help"/>}</>},
        {key:'active_businesses',label:'Businesses',render:z=>num(z.active_businesses)},
        {key:'orders',label:'Orders',render:z=>num(z.orders)},
        {key:'avg_order_total',label:'Avg order',render:z=>money(z.avg_order_total)},
        {key:'platform_commission',label:'Commission',render:z=>money(z.platform_commission)},
        {key:'avg_delivery_minutes',label:'Avg delivery (all time)',render:z=>minutes(z.avg_delivery_minutes)}
      ]}/></div>
      <p className="field-note">Orders, average order and commission (10% of sales) cover the chosen period and skip cancelled orders. Delivery speed is for all time.</p></>}</>;
}

// 3.3d Where did the money of this day come from, and how much did the platform earn?  Uses: Daily_Revenue_Report (4.4.n).
function Revenue(){
  const [day,setDay]=useState(today());
  const {data,error,reload}=useData('/admin/insights/revenue?date='+day);
  const rows=data?.rows||[], sum=k=>rows.reduce((s,r)=>s+Number(r[k]||0),0);
  return <><h2 className="s2-question">Where did this day's money come from, and what did the platform earn?</h2>
    <form className="s2-range" onSubmit={e=>{e.preventDefault();setDay(new FormData(e.currentTarget).get('day'));}}>
      <label className="field"><span>Day</span><input type="date" name="day" defaultValue={day} max={today()} required/></label><Button type="submit">Show</Button></form>
    {error?<ErrorState message={error} retry={reload}/>:!data?<Loading/>:!rows.length?<p className="field-note">There were no orders on {fmtDate(day)}. Choose another day.</p>:<>
      <div className="s2-stats"><Stat label="Platform earned (10%)" value={money(sum('platform_commission'))} tone="good"/><Stat label="Gross sales" value={money(sum('gross_sales'))}/><Stat label="Delivery fees" value={money(sum('delivery_fees'))}/><Stat label="Order parts" value={num(sum('number_of_suborders'))}/></div>
      <p className="field-note">Most of the money came from {rows[0].business_type.toLowerCase()}s in {rows[0].zone_name} ({money(rows[0].gross_sales)} of sales).</p>
      <div className="panel s2-gap"><div className="panel-title"><h2>Where the money came from</h2></div><div className="s2-inset">
        <Donut format={money} centerValue={money(sum('gross_sales'))} centerLabel="gross sales" data={rows.map(r=>({label:r.zone_name+' · '+r.business_type,value:r.gross_sales}))}/></div></div>
      <div className="panel s2-gap"><DataTable label="Revenue breakdown" rowKey="key" rows={rows.map(r=>({...r,key:r.zone_name+r.business_type}))} columns={[
        {key:'zone_name',label:'Zone'},{key:'business_type',label:'Type',render:r=><StatusBadge value={r.business_type}/>},
        {key:'number_of_suborders',label:'Order parts',render:r=>num(r.number_of_suborders)},{key:'gross_sales',label:'Gross sales',render:r=>money(r.gross_sales)},
        {key:'delivery_fees',label:'Delivery fees',render:r=>money(r.delivery_fees)},{key:'platform_commission',label:'Commission',render:r=>money(r.platform_commission)}
      ]}/></div></>}</>;
}

// 3.3e Who are the best riders of a period, and who is falling behind?  Uses: TopRiders (4.4.m), RiderPerformanceSummary (4.2.f).
function Riders(){
  const [range,setRange]=useState({from:daysAgo(30),to:today()}), [local,setLocal]=useState('');
  const {data,error,reload}=useData('/admin/insights/riders?from='+range.from+'&to='+range.to);
  const pick=v=>{if(v.from>v.to){setLocal('The start date must be on or before the end date.');return;}setLocal('');setRange(v);};
  const summary=data?.summary||[];
  const low=summary.filter(r=>r.avg_rating!=null&&Number(r.avg_rating)<3.5).sort((a,b)=>a.avg_rating-b.avg_rating);
  const behind=[...low,...summary.filter(r=>Number(r.completed_deliveries)===0&&!low.includes(r))].slice(0,5);
  const cols=[{key:'rider_name',label:'Rider',render:r=><><strong>{r.rider_name}</strong><small>{r.zone_name}</small></>},
    {key:'completed_deliveries',label:'Deliveries',render:r=>num(r.completed_deliveries)},{key:'avg_rating',label:'Rating',render:r=><Stars value={r.avg_rating}/>}];
  return <><h2 className="s2-question">Who are the best riders of this period, and who is falling behind?</h2>
    <RangeForm range={range} onSubmit={pick}/>{local&&<p className="error" role="alert">{local}</p>}
    {error?<ErrorState message={error} retry={reload}/>:!data?<Loading/>:<>
      <div className="s2-grid2">
        <div className="panel"><div className="panel-title"><h2>Best riders of the period</h2></div><div className="s2-inset">
          <Bars format={v=>num(v)+' delivered'} empty="No rider completed a delivery in this period." data={data.top.map(r=>({label:['🥇','🥈','🥉'][r.rider_rank-1]?['🥇','🥈','🥉'][r.rider_rank-1]+' '+r.rider_name:r.rider_rank+'. '+r.rider_name,value:r.completed_delivery_count,color:r.rider_rank===1?'#3f7d20':'#18231c'}))}/></div></div>
        <div className="panel"><div className="panel-title"><h2>Falling behind</h2><small>under 3.5★, or no deliveries</small></div>
          <DataTable label="Riders falling behind" rowKey="rider_id" rows={behind} columns={cols} empty="Nobody is falling behind."/></div>
      </div>
      <div className="panel s2-gap"><div className="panel-title"><h2>All riders</h2><small>all time</small></div><DataTable label="All riders" rowKey="rider_id" rows={summary} columns={cols} empty="There are no riders yet."/></div></>}</>;
}

// 3.3f What sells most, and which businesses do customers love or avoid?  Uses: TopSellingProducts (4.2.g), BusinessRatingsSummary (4.2.c).
function Market(){
  const {data,error,reload}=useData('/admin/insights/market');
  if(error)return <ErrorState message={error} retry={reload}/>;
  if(!data)return <Loading/>;
  const rated=data.ratings.filter(r=>Number(r.ratings_count)>0);
  const loved=[...rated].filter(r=>r.avg_rating>=4).sort((a,b)=>b.avg_rating-a.avg_rating||b.ratings_count-a.ratings_count).slice(0,5);
  const avoided=[...rated].filter(r=>r.avg_rating<3).sort((a,b)=>a.avg_rating-b.avg_rating||b.ratings_count-a.ratings_count).slice(0,5);
  const cols=[{key:'business_name',label:'Business',render:r=><strong>{r.business_name}</strong>},{key:'avg_rating',label:'Rating',render:r=><Stars value={r.avg_rating}/>},{key:'ratings_count',label:'Ratings',render:r=>num(r.ratings_count)}];
  return <><h2 className="s2-question">What sells most, and which businesses do customers love or avoid?</h2>
    <div className="panel"><div className="panel-title"><h2>Top-selling products</h2><span className="s2-legend"><i className="r"/>Restaurant<i className="p"/>Pharmacy</span></div><div className="s2-inset">
      <Bars format={v=>num(v)+' sold'} empty="Nothing has been sold yet." data={data.products.map(p=>({label:p.product_name+' · '+p.business_name,value:p.units_sold,color:p.business_type==='Pharmacy'?'#8fb339':'#ff7448'}))}/></div>
      <DataTable label="Top-selling products" rowKey="product_id" rows={data.products} empty="Nothing has been sold yet." columns={[
        {key:'product_name',label:'Product',render:p=><><strong>{p.product_name}</strong><small>{p.business_name}</small></>},{key:'business_type',label:'Type',render:p=><StatusBadge value={p.business_type}/>},
        {key:'units_sold',label:'Units sold',render:p=>num(p.units_sold)},{key:'total_revenue',label:'Revenue',render:p=>money(p.total_revenue)}]}/></div>
    <div className="s2-grid2 s2-gap">
      <div className="panel"><div className="panel-title"><h2>Customers love</h2><small>4★ and up</small></div><DataTable label="Loved businesses" rowKey="business_id" rows={loved} columns={cols} empty="No business averages 4★ or more yet."/></div>
      <div className="panel"><div className="panel-title"><h2>Customers avoid</h2><small>under 3★</small></div><DataTable label="Avoided businesses" rowKey="business_id" rows={avoided} columns={cols} empty="No business averages under 3★."/></div>
    </div>
    {data.ratings.length>rated.length&&<p className="field-note">{data.ratings.length-rated.length} business(es) have no ratings yet and are not ranked.</p>}</>;
}

export default function Insights(){
  return <><p className="eyebrow">Platform insights</p><h1>Insights</h1>
    <nav className="s2-tabs" aria-label="Insights">{tabs.map(([to,label])=><NavLink key={to} to={to} end>{label}</NavLink>)}</nav>
    <Routes><Route index element={<ZoneComparison/>}/><Route path="revenue" element={<Revenue/>}/><Route path="riders" element={<Riders/>}/><Route path="market" element={<Market/>}/>
      <Route path="*" element={<Navigate to="/admin/insights" replace/>}/></Routes></>;
}
