import {useState} from 'react';
import {Button,DataTable,Input,Select,Modal,SearchSelect} from '../shared/ui';
import {accountError} from '../../../shared/validation.mjs';
export default function Team({data,save}) {
  const [mode,setMode]=useState(''), [role,setRole]=useState('Zone Admin'), [error,setError]=useState(''), [busy,setBusy]=useState(false);
  function open(value){setMode(value);setRole('Zone Admin');setError('');}
  const zoneAdmins=data.admins.filter(a=>a.role==='Zone Admin');
  async function submit(e){
    e.preventDefault();
    const values=Object.fromEntries(new FormData(e.currentTarget));
    if(mode==='create'){const msg=accountError(values);if(msg){setError(msg);return;}}
    setBusy(true);setError('');
    try{
      const adminName=mode==='create'?values.first_name+' '+values.last_name:zoneAdmins.find(a=>a.admin_id===Number(values.admin_id)).admin_name;
      const zone=data.zones.find(z=>z.zone_id===Number(values.zone_id));
      await save(mode,values,mode==='create'?adminName+' was added to the team.':adminName+' was assigned to '+zone.zone_name+'.');
      setMode('');
    }catch(e){setError(e.message);}finally{setBusy(false);}
  }
  const cols=[{key:'admin_name',label:'Administrator',render:a=><><strong>{a.admin_name}</strong><small>{a.username}</small></>},{key:'role',label:'Role'},{key:'zone_name',label:'Zone',render:a=>a.zone_name||'All zones'}];
  return <><p className="eyebrow">Administration</p><h1>Admin team</h1><div className="toolbar"><Button onClick={()=>open('create')}>Create admin</Button>
    <Button variant="secondary" disabled={!zoneAdmins.length||!data.zones.length} onClick={()=>open('assign')}>Assign zone</Button></div>{(!zoneAdmins.length||!data.zones.length)&&<p className="field-note">Zone assignment requires a Zone Admin and an available zone.</p>}
    <div className="panel"><DataTable label="Administrators" columns={cols} rows={data.admins} rowKey="admin_id"/></div>
    {mode && <Modal title={mode==='create'?'Create an admin':'Assign a zone'} busy={busy} onClose={()=>setMode('')}>
      <form onSubmit={submit}><div className="form-grid">{mode==='create'?<>
        {[['first_name','First name'],['middle_name','Middle name (optional)'],['last_name','Last name'],['username','Username'],['password','Password','password'],['email','Email','email'],['phone','Phone (11 digits, optional)','tel'],['dob','Birth date (optional)','date']].map(([key,label,type='text'])=><Input key={key} name={key} label={label} type={type}
          maxLength={key==='email'?100:key==='phone'?11:30} required={!['middle_name','dob','phone'].includes(key)} autoComplete={key==='password'?'new-password':undefined}/>)}
        <Select label="Role" name="role" value={role} onChange={e=>setRole(e.target.value)}><option>Zone Admin</option><option>Super Admin</option></Select></>:
        <SearchSelect label="Zone Admin" name="admin_id" placeholder="Choose an admin" options={zoneAdmins.map(a=>({id:a.admin_id,label:a.admin_name+' · '+a.username}))}/>}
        {(mode==='assign'||role==='Zone Admin') && <SearchSelect label="Zone" name="zone_id" placeholder="Choose a zone" options={data.zones.map(z=>({id:z.zone_id,label:z.zone_name}))}/>}
      </div>{error && <p className="error" role="alert">{error}</p>}<div className="actions"><Button variant="secondary" disabled={busy} onClick={()=>setMode('')}>Cancel</Button>
        <Button type="submit" disabled={busy}>{busy?'Saving…':mode==='create'?'Create account':'Save assignment'}</Button></div></form>
    </Modal>}</>;
}

