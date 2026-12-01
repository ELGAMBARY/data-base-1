import {useState} from 'react';
import {Button, Confirmation, DataTable, Input, Select, StatusBadge} from '../shared/ui';
const decisions = {
  approve:['Approve','The business will become active.','approved'],
  reject:['Reject','The application will be closed as rejected.','rejected'],
  suspend:['Suspend','Products will become unavailable. Eligible suborders will be cancelled and applicable payments refunded.','suspended'],
  reinstate:['Reinstate','The business will become active again. Its products keep their current availability.','reinstated']
};
export default function BusinessList({pending=false,data,save}) {
  const [status,setStatus]=useState(''), [type,setType]=useState('');
  const [decision,setDecision]=useState(null), [reason,setReason]=useState(''), [error,setError]=useState(''), [busy,setBusy]=useState(false);
  const [query,setQuery]=useState('');
  const search=query.trim().toLowerCase();
  const rows=pending?data.pending:data.businesses.filter(b=>[b.business_name,b.partner_name,b.zone_name].some(v=>v?.toLowerCase().includes(search))&&(!status||b.status===status)&&(!type||b.business_type===type));
  function open(action,row){setDecision({action,row});setReason('');setError('');}
  async function confirm(){
    const {action,row}=decision;
    if(action==='suspend'&&!reason.trim()){setError('Enter a reason for this suspension.');return;}
    setBusy(true);
    try {
      await save(action,{business_id:row.business_id,...(action==='suspend'?{reason:reason.trim()}:{})},row.business_name+' was '+decisions[action][2]+'.');
      setDecision(null);
    }catch(e){setError(e.message);}finally{setBusy(false);}
  }
  const columns=[
    {key:'business_name',label:'Business',render:b=><><strong>{b.business_name}</strong><small>{b.partner_name}</small></>},
    {key:'business_type',label:'Type'}, {key:'zone_name',label:'Zone'},
    ...(!pending?[{key:'status',label:'Status',render:b=><><StatusBadge value={b.status}/>{b.suspension_reason && <small>{b.suspension_reason}</small>}</>}]:[]),
    {key:'actions',label:'Actions',render:b=>{
      const actions=pending?['approve','reject']:b.status==='Active'?['suspend']:b.status==='Suspended'&&data.profile.role==='Super Admin'?['reinstate']:[];
      return actions.length?<div className="row-actions">{actions.map(a=><Button variant={a==='approve'?'soft':'secondary'} key={a} onClick={()=>open(a,b)}>{decisions[a][0]}</Button>)}</div>:<small>{b.status==='Pending'?'Review in approval queue':b.status==='Suspended'?'Super Admin required':'Review closed'}</small>;
    }}
  ];
  return <><p className="eyebrow">Business operations</p><h1>{pending?'Approval queue':'Business directory'}</h1>
    <div className="panel">{!pending && <div className="filters">
      <Input label="Search businesses" type="search" placeholder="Business, partner or zone" value={query} onChange={e=>setQuery(e.target.value)}/>
      <Select label="Status" value={status} onChange={e=>setStatus(e.target.value)}><option value="">All statuses</option>{['Pending','Active','Suspended','Rejected'].map(s=><option key={s}>{s}</option>)}</Select>
      <Select label="Business type" value={type} onChange={e=>setType(e.target.value)}><option value="">All types</option><option>Restaurant</option><option>Pharmacy</option></Select>{(query||status||type)&&<Button variant="secondary" onClick={()=>{setQuery('');setStatus('');setType('');}}>Clear filters</Button>}</div>}
      <DataTable label={pending?'Pending applications':'Business profiles'} columns={columns} rows={rows} rowKey="business_id" empty={pending?'No applications are awaiting review.':'No businesses match these filters.'}/></div>
    {decision && <Confirmation title={decisions[decision.action][0]+' '+decision.row.business_name+'?'} description={decisions[decision.action][1]} confirmLabel={decisions[decision.action][0]} onClose={()=>setDecision(null)} onConfirm={confirm} busy={busy} error={error}>
      {decision.action==='suspend' && <Input label="Suspension reason" maxLength={255} required value={reason} onChange={e=>setReason(e.target.value)}/>}</Confirmation>}</>;
}


