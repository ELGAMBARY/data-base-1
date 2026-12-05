
import {BrowserRouter, Navigate, Route, Routes} from 'react-router-dom';
import {AuthProvider, ProtectedRoute} from './shared/auth';
import {Start,Login} from './Public';
import Workspace from './admin/Workspace';
import RoleAccess from './RoleAccess';
import PartnerWorkspace from './PartnerWorkspace';
import RiderWorkspace from './RiderWorkspace';
import CustomerWorkspace from './customer/CustomerWorkspace';

export default function App(){
  return <BrowserRouter><AuthProvider><Routes>
    <Route path="/" element={<Start/>}/>
    <Route path="/login" element={<Login/>}/>
    <Route path="/:role/access" element={<RoleAccess/>}/>
    <Route path="/admin/*" element={<ProtectedRoute role="Admin"><Workspace/></ProtectedRoute>}/>
    <Route path="/partner/*" element={<ProtectedRoute role="Partner"><PartnerWorkspace/></ProtectedRoute>}/>
    <Route path="/rider/*" element={<ProtectedRoute role="Rider"><RiderWorkspace/></ProtectedRoute>}/>
    <Route path="/customer/*" element={<ProtectedRoute role="Customer"><CustomerWorkspace/></ProtectedRoute>}/>
    <Route path="*" element={<Navigate to="/" replace/>}/>
  </Routes></AuthProvider></BrowserRouter>;
}
