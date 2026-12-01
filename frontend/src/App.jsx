import {BrowserRouter, Navigate, Route, Routes} from 'react-router-dom';
import {AuthProvider, ProtectedRoute} from './shared/auth';
import {Start,Login} from './Public';
import Workspace from './admin/Workspace';
export default function App(){
  return <BrowserRouter><AuthProvider><Routes><Route path="/" element={<Start/>}/><Route path="/login" element={<Login/>}/>
    <Route path="/admin/*" element={<ProtectedRoute role="Admin"><Workspace/></ProtectedRoute>}/><Route path="*" element={<Navigate to="/" replace/>}/>
  </Routes></AuthProvider></BrowserRouter>;
}
