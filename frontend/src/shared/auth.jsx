/* eslint-disable react-refresh/only-export-components */
import {createContext, useContext, useEffect, useState} from 'react';
import {Navigate} from 'react-router-dom';
import {api} from './api';
import {ErrorState, Loading} from './ui';
const Context = createContext(null);
export const useAuth = () => useContext(Context);
export function AuthProvider({children}) {
  const [actor, setActor] = useState(null), [ready, setReady] = useState(false), [error, setError] = useState(''), [attempt, setAttempt] = useState(0);
  useEffect(() => {
    let live = true;
    const expire = () => setActor(null);
    window.addEventListener('droply:expired', expire);
    api('/session').then(value => {if(live){setActor(value);setReady(true);setError('');}}).catch(e=>{if(live){setError(e.message);setReady(true);}});
    return ()=>{live=false;window.removeEventListener('droply:expired',expire);};
  },[attempt]);
  async function login(values,role='admin') {const path=role==='admin'?'/login':`/auth/${role}/login`;setActor(await api(path,values));}
  async function logout(){await api('/logout',{});setActor(null);}
  if(error)return <ErrorState message={error} retry={()=>{setReady(false);setError('');setAttempt(n=>n+1);}}/>;
  if(!ready)return <Loading/>;
  return <Context.Provider value={{actor,login,logout}}>{children}</Context.Provider>;
}
export function ProtectedRoute({role,children}){
  const {actor}=useAuth();
  if(!actor)return <Navigate to={role==='Admin'?'/login':`/${role.toLowerCase()}/access`} replace/>;
  if(actor.role!==role)return <Navigate to={actor.role==='Admin'?'/admin':`/${actor.role.toLowerCase()}`} replace/>;
  return children;
}
