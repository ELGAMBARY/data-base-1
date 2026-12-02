import {useEffect,useState} from 'react';
import {Link,Navigate,Routes,Route} from 'react-router-dom';
import {ArrowUpRight,LayoutDashboard,ListChecks,Store,Users,MapPin,Ticket,Ban,Map as MapIcon,TrendingUp} from 'lucide-react';
import {Sidebar,Navbar} from '../shared/Layout';
import {Loading,ErrorState,Toast,EmptyState} from '../shared/ui';
import {api} from '../shared/api';
import BusinessList from './BusinessList';
import Team from './Team';
import PlatformToday from './student2/PlatformToday';
import Vouchers from './student2/Vouchers';
import Blacklist from './student2/Blacklist';
import Zones from './student2/Zones';
import Insights from './student2/Insights';
const items=[{to:'/admin',label:'Overview',icon:LayoutDashboard},{to:'/admin/approvals',label:'Approval queue',icon:ListChecks},{to:'/admin/businesses',label:'Business directory',icon:Store},
  {to:'/admin/vouchers',label:'Vouchers',icon:Ticket},{to:'/admin/blacklist',label:'Blacklist',icon:Ban},{to:'/admin/zones',label:'Zones',icon:MapIcon},{to:'/admin/insights',label:'Insights',icon:TrendingUp}];
function Overview({data}){
  const {profile,pending,businesses}=data;
  return <><p className="eyebrow">Workspace overview</p><h1>Hello, {profile.admin_name.split(' ')[0]}.</h1>
    <div className="identity"><span>{profile.role}</span><MapPin size={15}/>{profile.zone_name||'All zones'}</div>
    <div className="metrics">{[['Awaiting approval',pending.length,'/admin/approvals'],['Active businesses',businesses.filter(b=>b.status==='Active').length,'/admin/businesses'],['Suspended businesses',businesses.filter(b=>b.status==='Suspended').length,'/admin/businesses']].map(([label,n,to])=><Link className="metric" key={label} to={to}><span>{label}<ArrowUpRight size={17}/></span><strong>{n}</strong></Link>)}</div>
    <PlatformToday/>
    <div className="home-grid"><section className="panel"><div className="panel-title"><h2>Awaiting review</h2><Link to="/admin/approvals">Review all <ArrowUpRight size={15}/></Link></div>
    {pending.length?<ul className="preview-list">{pending.slice(0,4).map(b=><li key={b.business_id}><span className="store-icon"><Store size={19}/></span><div><strong>{b.business_name}</strong><small>{b.zone_name} · {b.business_type}</small></div></li>)}</ul>:<EmptyState text="Your approval queue is clear."/>}</section>
    <Link to="/admin/businesses" className="directory-map"><Store size={36} aria-hidden="true"/><strong>Business directory <ArrowUpRight/></strong></Link></div></>;
}
export default function Workspace() {
  const [data,setData]=useState(null), [error,setError]=useState(''), [version,setVersion]=useState(0), [toast,setToast]=useState('');
  useEffect(()=>{let live=true;
    api('/admin/workspace').then(value=>{if(live){setData(value);setError('');}}).catch(e=>{if(live)setError(e.message);});
    return ()=>{live=false;};
  },[version]);
  useEffect(()=>{if(!toast)return;const t=setTimeout(()=>setToast(''),6000);return ()=>clearTimeout(t);},[toast]);
  async function save(action,values,message){
    await api('/admin/actions/'+action,values);
    setToast(message);
    try{setData(await api('/admin/workspace'));setError('');}catch(e){setError('The change was saved. Reload the workspace to see current records. '+e.message);}
  }
  const elevated=data?.profile.role==='Super Admin', links=elevated?[...items,{to:'/admin/team',label:'Admin team',icon:Users}]:items;
  return <div className="shell"><a className="skip" href="#admin-main">Skip navigation</a><Sidebar items={links} profile={data?.profile}/><div className="shell-body"><Navbar profile={data?.profile}/><main id="admin-main" tabIndex={-1} className="workspace">
    {error?<ErrorState message={error} retry={()=>setVersion(n=>n+1)}/>:!data?<Loading/>:<Routes>
      <Route index element={<Overview data={data}/>}/><Route path="approvals" element={<BusinessList key="queue" data={data} save={save} pending/>}/>
      <Route path="businesses" element={<BusinessList key="directory" data={data} save={save}/>}/><Route path="team" element={elevated?<Team data={data} save={save}/>:<Navigate to="/admin" replace/>}/>
      <Route path="vouchers" element={<Vouchers notify={setToast}/>}/><Route path="blacklist" element={<Blacklist notify={setToast} profile={data.profile}/>}/>
      <Route path="zones" element={<Zones notify={setToast}/>}/><Route path="insights/*" element={<Insights/>}/>
      <Route path="*" element={<Navigate to="/admin" replace/>}/></Routes>}{data&&!error&&<details className="workflow-help"><summary>Workspace help</summary><dl>
      <dt>Review an application</dt><dd>Open Approval queue, choose a business, then confirm Approve or Reject.</dd>
      <dt>Reward or block a customer</dt><dd>Use Vouchers to issue a promo code, or Blacklist to stop a customer from ordering. Only the admin who set a blacklist can lift it.</dd>
      <dt>Check the platform</dt><dd>The overview shows today's health and warns about orders whose totals do not match. Insights compares zones, revenue, riders and the market.</dd>
      <dt>Manage a business</dt><dd>Search Business directory by business, partner or zone. Choose Suspend on an active business and enter a reason.</dd>
      {elevated?<><dt>Reinstate a business</dt><dd>Filter the directory to Suspended, then select Reinstate. Its products keep their current availability.</dd><dt>Manage administrators</dt><dd>Under Admin team, create an account or use Assign zone to move a Zone Admin.</dd></>:<><dt>Your zone</dt><dd>You can review businesses in your assigned zone. Contact a Super Admin to reinstate a suspended business.</dd></>}</dl></details>}</main></div><Toast message={toast} onClose={()=>setToast('')}/></div>;
}


