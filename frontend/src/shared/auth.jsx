/* eslint-disable react-refresh/only-export-components */
import {createContext, useContext, useEffect, useState} from 'react';
import {Navigate} from 'react-router-dom';
import {api} from './api';
import {ErrorState, Loading} from './ui';
const Context = createContext(null);
export const useAuth = () => useContext(Context);
export function AuthProvider({children}) {
  const [actor, setActor] = useState(null);
  const [ready, setReady] = useState(false);
  const [error, setError] = useState('');
  const [attempt, setAttempt] = useState(0);
  useEffect(() => {
    let live = true;
    function expire() {setActor(null);}
    window.addEventListener('droply:expired', expire);
    api('/session').then(value => {if (live) {setActor(value); setReady(true); setError('');}})
      .catch(e => {if (live) setError(e.message);});
    return () => {live = false; window.removeEventListener('droply:expired', expire);};
  }, [attempt]);
  async function login(values) {setActor(await api('/login', values));}
  async function logout() {await api('/logout', {}); setActor(null);}
  if (error) return <ErrorState message={error} retry={() => setAttempt(n => n + 1)} />;
  if (!ready) return <Loading />;
  return <Context.Provider value={{actor, login, logout}}>{children}</Context.Provider>;
}
export function ProtectedRoute({role, children}) {
  const {actor} = useAuth();
  if (!actor) return <Navigate to="/login" replace />;
  if (actor.role !== role) return <ErrorState message="Your account cannot open this workspace." />;
  return children;
}
