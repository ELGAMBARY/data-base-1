// 3.3b View all zones with their delivery fees; create a zone and change a zone's fee (Super Admin only).
// Uses: Create_Zone (4.4.f), Update_Zone_Fee (4.4.g), helper h_ZoneList.
import {useState} from 'react';
import {api} from '../../shared/api';
import {Button,DataTable,ErrorState,Input,Loading,Modal} from '../../shared/ui';
import {money,useData} from './common';

export default function Zones({notify}){
  const {data,error,reload}=useData('/admin/zones');
  const [mode,setMode]=useState(null); // {kind:'create'} | {kind:'fee', zone}
  const [formError,setFormError]=useState(''), [busy,setBusy]=useState(false);
  if(error)return <ErrorState message={error} retry={reload}/>;
  if(!data)return <Loading/>;
  function open(next){setMode(next);setFormError('');}
  async function submit(e){
    e.preventDefault();
    const v=Object.fromEntries(new FormData(e.currentTarget));
    const fee=mode.kind==='create'?v.delivery_fee:v.new_fee;
    if(mode.kind==='create'&&!(v.zone_name||'').trim()){setFormError('Enter the name of the zone.');return;}
    if(fee===''||!(Number(fee)>=0)){setFormError('Enter a delivery fee of 0 or more.');return;}
    setBusy(true);setFormError('');
    try{
      const r=mode.kind==='create'?await api('/admin/zones',v):await api('/admin/zones/fee',{zone_id:mode.zone.zone_id,new_fee:v.new_fee});
      notify(r.message);setMode(null);reload();
    }catch(err){setFormError(err.message);}finally{setBusy(false);}
  }
  const columns=[
    {key:'zone_name',label:'Zone',render:z=><strong>{z.zone_name}</strong>},
    {key:'delivery_fee',label:'Delivery fee',render:z=>money(z.delivery_fee)},
    ...(data.canEdit?[{key:'actions',label:'Actions',render:z=><Button variant="secondary" onClick={()=>open({kind:'fee',zone:z})}>Change fee</Button>}]:[])
  ];
  return <><p className="eyebrow">Delivery network</p><h1>Zones</h1>
    {data.canEdit&&<div className="toolbar"><Button onClick={()=>open({kind:'create'})}>Create zone</Button></div>}
    {!data.canEdit&&<p className="field-note">Only a Super Admin can create zones or change their fees.</p>}
    <div className="panel"><DataTable label="Zones" columns={columns} rows={data.zones} rowKey="zone_id" empty="There are no zones yet."/></div>
    {mode&&<Modal title={mode.kind==='create'?'Create a zone':'Change the fee for '+mode.zone.zone_name} busy={busy} onClose={()=>setMode(null)}>
      <form onSubmit={submit} noValidate><div className="form-grid">
        {mode.kind==='create'
          ?<><Input label="Zone name" name="zone_name" maxLength={50} required/><Input label="Delivery fee (EGP)" name="delivery_fee" type="number" min="0" step="0.01" required/></>
          :<Input label={'New fee (now '+money(mode.zone.delivery_fee)+')'} name="new_fee" type="number" min="0" step="0.01" defaultValue={mode.zone.delivery_fee} required/>}
      </div>{formError&&<p className="error" role="alert">{formError}</p>}
      <div className="actions"><Button variant="secondary" disabled={busy} onClick={()=>setMode(null)}>Cancel</Button>
        <Button type="submit" disabled={busy}>{busy?'Saving…':mode.kind==='create'?'Create zone':'Save fee'}</Button></div></form>
    </Modal>}</>;
}
