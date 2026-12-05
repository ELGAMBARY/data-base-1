// 3.5b Addresses: add, edit, delete (with confirmation) and choose the active address.
import {useState} from 'react';
import {Edit3,MapPin,Plus,Trash2,CheckCircle2} from 'lucide-react';
import {api} from '../../shared/api';
import {Button,Confirmation,ErrorState,Input,Loading,Modal,Select,StatusBadge,Toast,EmptyState} from '../../shared/ui';
import {money,useData} from './common';
import {useCustomer} from '../CustomerContext';

function AddressForm({zones,initial,onClose,onSaved}){
  const [busy,setBusy]=useState(false),[error,setError]=useState('');
  async function submit(e){
    e.preventDefault();setBusy(true);setError('');
    const v=Object.fromEntries(new FormData(e.currentTarget));
    try{const r=await api(initial?`/customer/addresses/${initial.address_id}/update`:'/customer/addresses',{description:v.description,zone_id:v.zone_id});onSaved(r.message);}
    catch(x){setError(x.message);}finally{setBusy(false);}
  }
  return <Modal title={initial?'Edit address':'Add address'} onClose={onClose} busy={busy}><form className="form-panel" onSubmit={submit}>
    <Input label="Address (street, building, apartment)" name="description" maxLength={150} defaultValue={initial?.description||''} required/>
    <Select label="Zone" name="zone_id" defaultValue={initial?.zone_id||''} required><option value="" disabled>Choose a zone</option>{zones.map(z=><option key={z.zone_id} value={z.zone_id}>{z.zone_name}</option>)}</Select>
    {!initial&&<p className="field-note">A new address becomes your active address.</p>}
    {error&&<p className="error" role="alert">{error}</p>}
    <div className="actions"><Button variant="secondary" onClick={onClose} disabled={busy}>Cancel</Button><Button type="submit" disabled={busy}>{busy?'Saving…':initial?'Save changes':'Add address'}</Button></div>
  </form></Modal>;
}
export default function Addresses(){
  const list=useData('/customer/addresses'),zones=useData('/meta/zones'),{reloadHome}=useCustomer();
  const [form,setForm]=useState(null),[removing,setRemoving]=useState(null),[toast,setToast]=useState(''),[error,setError]=useState(''),[busy,setBusy]=useState(false),[confirmError,setConfirmError]=useState('');
  const done=message=>{setForm(null);setRemoving(null);setConfirmError('');setError('');setToast(message);list.reload();reloadHome();};
  async function activate(a){setError('');setBusy(true);try{done((await api(`/customer/addresses/${a.address_id}/activate`,{})).message);}catch(x){setError(x.message);}finally{setBusy(false);}}
  async function remove(){setBusy(true);setConfirmError('');try{done((await api(`/customer/addresses/${removing.address_id}/delete`,{})).message);}catch(x){setConfirmError(x.message);}finally{setBusy(false);}}
  if(list.loading||zones.loading)return <Loading/>;
  if(list.error||zones.error)return <div className="workspace"><ErrorState message={list.error||zones.error} retry={()=>{list.reload();zones.reload();}}/></div>;
  const addresses=list.data;
  return <div className="workspace"><div className="page-heading"><div><p className="eyebrow">Delivery</p><h1>Addresses</h1></div><Button onClick={()=>setForm({})}><Plus size={17}/> Add address</Button></div>
    {error&&<p className="error" role="alert">{error}</p>}
    <section className="panel"><div className="panel-title"><h2>My addresses</h2><span>{addresses.length} saved</span></div>
      {!addresses.length?<EmptyState text="You have no addresses yet. Add one to start ordering."/>:
      <div className="s4-grid">{addresses.map(a=><article key={a.address_id} className={'s4-card'+(a.is_active?' is-active':'')}>
        <h3><MapPin size={16}/> {a.zone_name}</h3><p style={{margin:0}}>{a.description}</p>
        <div className="s4-row">{a.is_active?<StatusBadge value="Active"/>:<span className="s4-muted">Not active</span>}<span className="s4-muted">Delivery fee {money(a.delivery_fee)}</span></div>
        <div className="s4-actions">
          {!a.is_active&&<Button variant="secondary" disabled={busy} onClick={()=>activate(a)}><CheckCircle2 size={15}/> Make active</Button>}
          <Button variant="secondary" onClick={()=>setForm(a)}><Edit3 size={15}/> Edit</Button>
          <Button variant="secondary" onClick={()=>{setConfirmError('');setRemoving(a);}}><Trash2 size={15}/> Delete</Button>
        </div></article>)}</div>}
    </section>
    {form&&<AddressForm zones={zones.data} initial={form.address_id?form:null} onClose={()=>setForm(null)} onSaved={done}/>}
    {removing&&<Confirmation title="Delete this address?" confirmLabel="Delete address" busy={busy} error={confirmError} onConfirm={remove} onClose={()=>setRemoving(null)}
      description={`"${removing.description}" (${removing.zone_name}) will be deleted permanently and cannot be recovered.${removing.is_active?' It is your active address, so your oldest remaining address will become active.':''} An address used by a cart or an order cannot be deleted.`}/>}
    <Toast message={toast} onClose={()=>setToast('')}/></div>;
}
