import {useState} from 'react';
import {Link,Navigate} from 'react-router-dom';
import Landing from './Landing';
import {ArrowRight,Eye,EyeOff} from 'lucide-react';
import {Brand} from './shared/Layout';
import {Button,Input} from './shared/ui';
import {useAuth} from './shared/auth';
import './login.css';

export function Start(){const {actor}=useAuth();return actor?.role==='Admin'?<Navigate to='/admin' replace/>:<Landing/>;}
export function Login(){
  const {login,actor}=useAuth(),[visible,setVisible]=useState(false),[error,setError]=useState(''),[busy,setBusy]=useState(false);
  if(actor?.role==='Admin')return <Navigate to="/admin" replace/>;
  async function submit(e){e.preventDefault();const values=Object.fromEntries(new FormData(e.currentTarget));setError('');setBusy(true);
    try{await login(values);}catch(e){setError(e.message);}finally{setBusy(false);}}
  return <div className="login-page"><div className="login-main"><Brand/><main><p className="eyebrow">Admin workspace</p><h1>Welcome<br/>back<span>.</span></h1><p>Sign in with your administrator account.</p><form onSubmit={submit}>
    <Input label="Username" name="username" autoComplete="username" maxLength={30} required/><div className="password-wrap"><Input label="Password" name="password" type={visible?'text':'password'} autoComplete="current-password" maxLength={30} required/><button type="button" className="visibility" aria-label={visible?'Hide password':'Show password'} onClick={()=>setVisible(v=>!v)}>{visible?<EyeOff/>:<Eye/>}</button></div>
    {error&&<p role="alert" className="error">{error}</p>}<Button type="submit" disabled={busy}>{busy?'Signing in…':'Sign in'} <ArrowRight size={18}/></Button></form><Link className="text-link" to="/">← Back to workspaces</Link></main></div>
    <div className="login-photo"><img src="/images/delivery.webp" alt="Bicycle courier making a city delivery"/><strong>Good food.<br/><em>Zero wait.</em></strong></div></div>;
}
