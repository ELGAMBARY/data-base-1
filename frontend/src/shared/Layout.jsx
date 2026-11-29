import {useState} from 'react';
import {Link, NavLink} from 'react-router-dom';
import {PanelLeftClose, PanelLeftOpen, LogOut, MapPin} from 'lucide-react';
import {useAuth} from './auth';
import {Button} from './ui';
export function Brand({to='/'}) {return <Link className="brand" to={to} aria-label="Quick Bite home"><img src="/quick-bite.svg" alt=""/><b>Quick Bite</b></Link>;}
export function Sidebar({items,profile}) {
  const [collapsed,setCollapsed]=useState(false);
  return <aside className={'sidebar'+(collapsed?' compact':'')}><div className="side-top"><Brand to="/admin"/><button className="rail-toggle" aria-label={collapsed?'Expand sidebar':'Collapse sidebar'} aria-expanded={!collapsed} onClick={()=>setCollapsed(v=>!v)}>{collapsed?<PanelLeftOpen/>:<PanelLeftClose/>}</button></div><nav aria-label="Workspace navigation">{items.map(({to,label,icon:Icon})=><NavLink aria-label={label} title={label} end key={to} to={to}><Icon size={18}/><span>{label}</span></NavLink>)}</nav>
    <div className="side-foot"><MapPin size={17}/>{profile?.zone_name || (profile?'All zones':'Workspace')}</div></aside>;
}
export function Navbar({profile}) {
  const {logout}=useAuth(), [error,setError]=useState('');
  return <header className="navbar"><strong>Admin workspace</strong><div><span>{profile?.admin_name}</span><Button variant="secondary" onClick={()=>logout().catch(e=>setError(e.message))}><LogOut size={15}/>Log out</Button></div>
    {error && <p className="error" role="alert">{error}</p>}</header>;
}

