// @vitest-environment jsdom
import {afterEach,expect,test,vi} from 'vitest';
import {cleanup,fireEvent,render,screen} from '@testing-library/react';
import {MemoryRouter} from 'react-router-dom';
import {Store} from 'lucide-react';
import {Login,Start} from './Public';
import {Sidebar} from './shared/Layout';
import {SearchSelect} from './shared/ui';
import BusinessList from './admin/BusinessList';
vi.mock('./shared/auth',()=>({useAuth:()=>({actor:null})}));
afterEach(cleanup);
test('start page exposes the live workspace and identifies all pending roles',()=>{
  render(<MemoryRouter><Start/></MemoryRouter>);
  expect(screen.getAllByText('Pending integration')).toHaveLength(2);
  expect(screen.getByRole('link',{name:/^Admin Sign in$/i}).getAttribute('href')).toBe('/login');
});
test('pending workspaces explain access on demand without offering a sign-in link',()=>{
  render(<MemoryRouter><Start/></MemoryRouter>);
  for(const name of ['Partner','Rider']){
    const details=screen.getByText(name,{selector:'strong'}).closest('details');
    const summary=details.querySelector('summary');
    expect(details.open).toBe(false);fireEvent.click(summary);expect(details.open).toBe(true);
    expect(details.querySelector('p').textContent.length).toBeGreaterThan(0);
    expect(details.querySelector('a')).toBeNull();fireEvent.click(summary);expect(details.open).toBe(false);
  }
});
test('customer card opens customer login and registration',()=>{
  render(<MemoryRouter><Start/></MemoryRouter>);
  expect(screen.getByRole('link',{name:/Customer/i}).getAttribute('href')).toBe('/customer/access');
});
test('zone search clears a stale selection and explains empty results',()=>{
  render(<SearchSelect label="Zone" name="zone_id" placeholder="Choose a zone" options={[{id:1,label:'Maadi'},{id:2,label:'Zamalek'}]}/>);
  fireEvent.change(screen.getByLabelText('Zone'),{target:{value:'1'}});
  fireEvent.change(screen.getByLabelText('Find zone'),{target:{value:'missing'}});
  expect(screen.getByLabelText('Zone').value).toBe('');expect(screen.getByRole('status').textContent).toMatch(/No matches/);
  fireEvent.change(screen.getByLabelText('Find zone'),{target:{value:'zam'}});
  expect(screen.getByRole('option',{name:'Zamalek'})).toBeTruthy();
});
test('password visibility preserves the value',()=>{
  render(<MemoryRouter><Login/></MemoryRouter>);
  const field=screen.getByLabelText('Password');fireEvent.change(field,{target:{value:'sample'}});
  fireEvent.click(screen.getByLabelText('Show password'));expect(field.type).toBe('text');expect(field.value).toBe('sample');
  fireEvent.click(screen.getByLabelText('Hide password'));expect(field.type).toBe('password');
});
test('collapsed navigation keeps accessible link names',()=>{
  render(<MemoryRouter><Sidebar items={[{to:'/admin',label:'Directory',icon:Store}]}/></MemoryRouter>);
  fireEvent.click(screen.getByLabelText('Collapse sidebar'));expect(screen.getByLabelText('Expand sidebar').getAttribute('aria-expanded')).toBe('false');
  expect(screen.getByRole('link',{name:'Directory'})).toBeTruthy();
});
test('business search matches partner names and combines with status',()=>{
  render(<BusinessList data={{profile:{role:'Zone Admin'},businesses:[{business_id:1,business_name:'Kitchen',partner_name:'Sam',status:'Active'}]}}/>);
  fireEvent.change(screen.getByLabelText('Search businesses'),{target:{value:' SAM '}});expect(screen.getByText('Kitchen')).toBeTruthy();
  fireEvent.change(screen.getByLabelText('Status'),{target:{value:'Suspended'}});expect(screen.queryByText('Kitchen')).toBeNull();
  fireEvent.click(screen.getByText('Clear filters'));expect(screen.getByText('Kitchen')).toBeTruthy();
});


