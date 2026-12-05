import {useEffect,useState} from 'react';
import {Link,Navigate,useNavigate,useParams} from 'react-router-dom';
import {ArrowLeft,ArrowRight,Eye,EyeOff,Store,Bike,ShoppingBag} from 'lucide-react';
import {Brand} from './shared/Layout';
import {Button,Input,Select} from './shared/ui';
import {api} from './shared/api';
import {useAuth} from './shared/auth';
import './login.css';

const configs={customer:{title:'Customer',icon:ShoppingBag,description:'Browse nearby businesses, save your favorites, and manage your addresses and cards.'},partner:{title:'Business partner',icon:Store,description:'Manage your business, products, promotions, and performance.'},rider:{title:'Delivery rider',icon:Bike,description:'Manage your availability, active deliveries, and earnings.'}};
export default function RoleAccess(){
  const {role='partner'}=useParams(),config=configs[role],navigate=useNavigate(),{actor,login}=useAuth();
  const [mode,setMode]=useState('login'),[zones,setZones]=useState([]),[error,setError]=useState(''),[notice,setNotice]=useState(''),[busy,setBusy]=useState(false),[visible,setVisible]=useState(false);
  useEffect(()=>{if(role==='rider')api('/meta/zones').then(setZones).catch(e=>setError(e.message));},[role]);
  if(!config)return <Navigate to="/" replace/>;
  if(actor)return <Navigate to={actor.role==='Admin'?'/admin':`/${actor.role.toLowerCase()}`} replace/>;
  async function submit(e){e.preventDefault();setError('');setNotice('');setBusy(true);const data=Object.fromEntries(new FormData(e.currentTarget));
    try{if(mode==='register'){const result=await api(`/auth/${role}/register`,data);setNotice(result.message);setMode('login');}
      else{await login(data,role);navigate(`/${role}`,{replace:true});}}
    catch(err){setError(err.message);}finally{setBusy(false);}}
  const Icon=config.icon;
  return <div className="login-page role-access"><div className="login-main"><Brand/><main><Link className="text-link" to="/"> <ArrowLeft size={15}/> All workspaces</Link><p className="eyebrow">{config.title}</p><h1>{mode==='login'?'Welcome back':'Join Quick Bite'}<span>.</span></h1><p>{config.description}</p>
    <div className="mode-switch"><button className={mode==='login'?'selected':''} onClick={()=>{setMode('login');setError('');}}>Sign in</button><button className={mode==='register'?'selected':''} onClick={()=>{setMode('register');setError('');}}>Register</button></div>
    <form onSubmit={submit}>
      {mode==='register'&&<>
        <div className="form-grid"><Input label="First name" name="first_name" maxLength={30} required/><Input label="Middle name (optional)" name="middle_name" maxLength={30}/><Input label="Last name" name="last_name" maxLength={30} required/><Input label="Email" name="email" type="email" maxLength={100} required/><Input label="Phone (11 digits)" name="phone" inputMode="numeric" pattern="[0-9]{11}" maxLength={11} required/><Input label="Date of birth" name="dob" type="date" max={new Date().toISOString().slice(0,10)}/></div>
        {role==='rider'&&<div className="form-grid"><Input label="Vehicle type" name="vehicle_type" maxLength={30} required/><Input label="Plate number" name="plate_no" maxLength={15} required/><Input label="License number" name="license_no" maxLength={20} required/><Select label="Delivery zone" name="zone_id" required><option value="">Choose a zone</option>{zones.map(z=><option key={z.zone_id} value={z.zone_id}>{z.zone_name}</option>)}</Select></div>}
      </>}
      <Input label="Username" name="username" autoComplete="username" maxLength={30} required/>
      <div className="password-wrap"><Input label="Password" name="password" type={visible?'text':'password'} autoComplete={mode==='login'?'current-password':'new-password'} maxLength={30} required/><button type="button" className="visibility" aria-label={visible?'Hide password':'Show password'} onClick={()=>setVisible(v=>!v)}>{visible?<EyeOff/>:<Eye/>}</button></div>
      {error&&<p role="alert" className="error">{error}</p>}{notice&&<p role="status" className="success-note">{notice}</p>}
      <Button type="submit" disabled={busy}>{busy?'Please wait…':mode==='login'?'Sign in':'Create account'} <ArrowRight size={17}/></Button>
    </form><p className="field-note">{mode==='register'?'Your account details are validated by the platform database.':'Your account must be active to sign in.'}</p></main></div><div className="login-photo"><img src="/images/delivery.webp" alt="Delivery courier in the city"/><strong><Icon size={38}/><br/>{config.title}<br/><em>Quick Bite.</em></strong></div></div>;
}
