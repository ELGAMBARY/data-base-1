import {useCallback,useEffect,useMemo,useState} from 'react';
import {Navigate,NavLink,Route,Routes} from 'react-router-dom';
import {LayoutDashboard,Compass,Heart,MapPin,CreditCard,LogOut,ShoppingCart,Package,MessageSquare} from 'lucide-react';
import {useAuth} from '../shared/auth';
import {api} from '../shared/api';
import {Button,ErrorState,Loading} from '../shared/ui';
import {Brand} from '../shared/Layout';
import {CustomerContext} from './CustomerContext';
import Home from './student4/Home';
import Addresses from './student4/Addresses';
import Cards from './student4/Cards';
import Browse from './student4/Browse';
import BusinessPage from './student4/BusinessPage';
import Favorites from './student4/Favorites';
import Cart from './student5/Cart';
import Checkout from './student5/Checkout';
import Orders from './student5/Orders';
import Feedback from './student5/Feedback';

const nav=[{to:'/customer',label:'Home',icon:LayoutDashboard},{to:'/customer/browse',label:'Browse',icon:Compass},{to:'/customer/cart',label:'My cart',icon:ShoppingCart},{to:'/customer/orders',label:'My orders',icon:Package},{to:'/customer/feedback',label:'Feedback',icon:MessageSquare},{to:'/customer/favorites',label:'Favorites',icon:Heart},{to:'/customer/addresses',label:'Addresses',icon:MapPin},{to:'/customer/cards',label:'Cards',icon:CreditCard}];

function Shell({home,children}){
  const {logout}=useAuth(),[error,setError]=useState('');
  return <div className="shell"><aside className="sidebar"><div className="side-top"><Brand to="/customer"/></div>
    <nav aria-label="Customer navigation">{nav.map(({to,label,icon:Icon})=><NavLink key={to} to={to} end={to==='/customer'}><Icon size={18}/><span>{label}</span></NavLink>)}</nav>
    <div className="side-foot"><MapPin size={17}/>{home.active_address?.zone_name||'No active address'}</div></aside>
    <div className="shell-body"><header className="navbar"><strong>Customer workspace</strong><div><span>{home.name}</span><Button variant="secondary" onClick={()=>logout().catch(e=>setError(e.message))}><LogOut size={15}/> Log out</Button></div>{error&&<p className="error" role="alert">{error}</p>}</header>{children}</div></div>;
}
export default function CustomerWorkspace(){
  const [home,setHome]=useState(null),[error,setError]=useState('');
  const reloadHome=useCallback(()=>api('/customer/home').then(h=>{setHome(h);setError('');}).catch(e=>setError(e.message)),[]);
  useEffect(()=>{reloadHome();},[reloadHome]);
  const value=useMemo(()=>({home,reloadHome}),[home,reloadHome]);
  if(error&&!home)return <div className="workspace"><ErrorState message={error} retry={reloadHome}/></div>;
  if(!home)return <Loading/>;
  return <CustomerContext.Provider value={value}><Shell home={home}><Routes>
    <Route index element={<Home/>}/><Route path="browse" element={<Browse/>}/><Route path="business/:id" element={<BusinessPage/>}/>
    <Route path="favorites" element={<Favorites/>}/><Route path="addresses" element={<Addresses/>}/><Route path="cards" element={<Cards/>}/>
    <Route path="cart" element={<Cart/>}/><Route path="checkout" element={<Checkout/>}/>
    <Route path="orders" element={<Orders/>}/><Route path="feedback" element={<Feedback/>}/>
    <Route path="*" element={<Navigate to="/customer" replace/>}/></Routes></Shell></CustomerContext.Provider>;
}
