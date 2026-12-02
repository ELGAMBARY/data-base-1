// 3.2f Blacklist a customer with a reason, and lift a blacklist that I set.
// Uses: Blacklist_Customer (4.4.j), Lift_Customer_Blacklist (4.4.k), helpers h_CustomerList, h_BlacklistedCustomers.
import {useState} from 'react';
import {api} from '../../shared/api';
import {Button,Confirmation,DataTable,ErrorState,Input,Loading,SearchSelect,StatusBadge} from '../../shared/ui';
import {useData} from './common';

export default function Blacklist({notify,profile}){
  const {data,error,reload}=useData('/admin/blacklist');
  const [pending,setPending]=useState(null); // {action:'add'|'lift', customer_id, name, reason?}
  const [formError,setFormError]=useState(''), [confirmError,setConfirmError]=useState(''), [busy,setBusy]=useState(false), [formKey,setFormKey]=useState(0);
  if(error)return <ErrorState message={error} retry={reload}/>;
  if(!data)return <Loading/>;
  function ask(e){
    e.preventDefault();
    const v=Object.fromEntries(new FormData(e.currentTarget)), reason=(v.reason||'').trim();
    if(!v.customer_id){setFormError('Select the customer to blacklist.');return;}
    if(reason.length<5){setFormError('Give a reason of at least 5 characters.');return;}
    const c=data.customers.find(x=>x.customer_id===Number(v.customer_id));
    setFormError('');setConfirmError('');setPending({action:'add',customer_id:v.customer_id,name:c?.customer_name,reason});
  }
  async function confirm(){
    setBusy(true);setConfirmError('');
    try{
      const r=pending.action==='add'
        ?await api('/admin/blacklist',{customer_id:pending.customer_id,reason:pending.reason})
        :await api('/admin/blacklist/lift',{customer_id:pending.customer_id});
      notify(r.message);setPending(null);setFormKey(k=>k+1);reload();
    }catch(e){setConfirmError(e.message);}finally{setBusy(false);}
  }
  const columns=[
    {key:'customer_name',label:'Customer',render:b=><><strong>{b.customer_name}</strong><small>{b.reason}</small></>},
    {key:'status',label:'Status',render:()=> <StatusBadge value="Blacklisted"/>},
    {key:'blacklisted_by',label:'Set by',render:b=>b.can_lift?'You':b.blacklisted_by},
    {key:'actions',label:'Actions',render:b=>b.can_lift
      ?<Button variant="secondary" onClick={()=>{setConfirmError('');setPending({action:'lift',customer_id:b.customer_id,name:b.customer_name});}}>Lift</Button>
      :<small>Only {b.blacklisted_by} can lift it</small>}
  ];
  const zoneNote=profile?.role!=='Super Admin'&&profile?.zone_name?'Customers whose active address is in '+profile.zone_name+'.':'';
  return <><p className="eyebrow">Customer safety</p><h1>Blacklist</h1>
    <div className="panel s2-form-panel"><div className="panel-title"><h2>Blacklist a customer</h2>{zoneNote&&<small>{zoneNote}</small>}</div>
      <form key={formKey} onSubmit={ask} noValidate><div className="form-grid">
        <SearchSelect label="Customer" name="customer_id" placeholder="Choose a customer" options={data.customers.map(c=>({id:c.customer_id,label:c.customer_name+' · '+c.username+(c.active_zone?' · '+c.active_zone:'')}))}/>
        <Input label="Reason (other admins will see it)" name="reason" maxLength={255} required/>
      </div>{formError&&<p className="error" role="alert">{formError}</p>}
      <div className="actions"><Button type="submit">Blacklist…</Button></div></form>
    </div>
    <div className="panel s2-gap"><div className="panel-title"><h2>Blacklisted customers</h2></div>
      <DataTable label="Blacklisted customers" columns={columns} rows={data.blacklisted} rowKey="customer_id" empty="No customer is blacklisted."/></div>
    {pending&&<Confirmation busy={busy} error={confirmError} onClose={()=>setPending(null)} onConfirm={confirm}
      title={pending.action==='add'?'Blacklist '+pending.name+'?':'Lift the blacklist on '+pending.name+'?'}
      confirmLabel={pending.action==='add'?'Blacklist':'Lift blacklist'}
      description={pending.action==='add'
        ?'They will not be able to create a cart, check out or reorder. Orders not yet picked up are cancelled and refunded to their wallet, and their unused vouchers are deleted. Only you can lift it.'
        :'They can order again straight away. Deleted vouchers do not come back.'}/>}</>;
}
