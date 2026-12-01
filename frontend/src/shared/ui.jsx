import {useEffect, useId, useRef, useState} from 'react';
import {CheckCircle2, Inbox, X} from 'lucide-react';
export function Button({variant='primary', type='button', className='', ...props}) {
  return <button type={type} className={'button '+variant+' '+className} {...props}/>;
}
export function Input({label, ...props}) {
  return <label className="field"><span>{label}</span><input {...props}/></label>;
}
export function Select({label, children, ...props}) {
  return <label className="field"><span>{label}</span><select {...props}>{children}</select></label>;
}
export function SearchSelect({label,name,options,placeholder}){
  const [query,setQuery]=useState(''), [value,setValue]=useState('');
  const visible=options.filter(o=>o.label.toLowerCase().includes(query.trim().toLowerCase()));
  return <div className="choice-list"><Input type="search" label={'Find '+label.toLowerCase()} placeholder="Filter by name" value={query} onChange={e=>{setQuery(e.target.value);setValue('');}}/>
    <Select label={label} name={name} required value={value} onChange={e=>setValue(e.target.value)}><option value="" disabled>{placeholder}</option>{visible.map(o=><option key={o.id} value={o.id}>{o.label}</option>)}</Select>
    {!visible.length&&<small role="status">No matches. Clear or shorten your search.</small>}</div>;
}
export function Modal({title, onClose, busy=false, children}) {
  const ref=useRef(null), id=useId();
  useEffect(()=>{const d=ref.current,trigger=document.activeElement; d.showModal(); return ()=>{d.close();if(trigger?.isConnected)trigger.focus();else document.getElementById('admin-main')?.focus();};},[]);
  return <dialog aria-busy={busy} ref={ref} aria-labelledby={id} onCancel={e=>{e.preventDefault(); if(!busy)onClose();}}>
    <div className="modal-head"><h2 id={id}>{title}</h2><Button variant="icon" aria-label="Close dialog" disabled={busy} onClick={onClose}><X size={18}/></Button></div>
    {children}
  </dialog>;
}
export function Confirmation({title, description, confirmLabel, onConfirm, onClose, busy, error, children}) {
  return <Modal {...{title,onClose,busy}}><p>{description}</p><form onSubmit={e=>{e.preventDefault(); if(!busy)onConfirm();}}>
    {children}{error && <p role="alert" className="error">{error}</p>}
    <div className="actions"><Button variant="secondary" onClick={onClose} disabled={busy}>Cancel</Button>
    <Button type="submit" disabled={busy}>{busy?'Saving…':confirmLabel}</Button></div>
  </form></Modal>;
}
export function StatusBadge({value}) {return <span className={'badge '+value.toLowerCase().replaceAll(' ','-')}>{value}</span>;}
export function EmptyState({text='No records to show.'}) {return <div className="empty"><Inbox size={22}/><p>{text}</p></div>;}
export function ErrorState({message,retry}) {return <div className="error-panel" role="alert"><p>{message}</p>{retry && <Button variant="secondary" onClick={retry}>Try again</Button>}</div>;}
export function Loading() {return <div className="skeleton" role="status" aria-label="Loading"><i/><i/><i/></div>;}
export function Toast({message,onClose}) {
  return message && <div className="toast" role="status"><CheckCircle2 size={19}/>{message}<button aria-label="Dismiss notification" onClick={onClose}><X size={16}/></button></div>;
}
export function DataTable({label, columns, rows, rowKey, empty}) {
  if(!rows.length)return <EmptyState text={empty}/>;
  return <div className="table-scroll"><table aria-label={label}><thead><tr>{columns.map(c=><th key={c.key} scope="col">{c.label}</th>)}</tr></thead>
    <tbody>{rows.map(row=><tr key={row[rowKey]}>{columns.map(c=><td key={c.key}>{c.render?c.render(row):row[c.key]}</td>)}</tr>)}</tbody>
  </table></div>;
}


