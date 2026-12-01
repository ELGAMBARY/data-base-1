// @vitest-environment jsdom
import {test,expect,vi,afterEach,beforeAll} from 'vitest';
import {render,screen,fireEvent,cleanup,within} from '@testing-library/react';
import BusinessList from './BusinessList';
import Team from './Team';
import {isCard,isPhone,isDate} from '../../../shared/validation.mjs';
afterEach(cleanup);
beforeAll(()=>{HTMLDialogElement.prototype.showModal=function(){this.setAttribute('open','');};HTMLDialogElement.prototype.close=function(){this.removeAttribute('open');};});
const shop={business_id:1,business_name:'Orchard',business_type:'Restaurant',status:'Active',zone_name:'Maadi',partner_name:'Partner'};
const data={profile:{role:'Zone Admin'},businesses:[shop,{...shop,business_id:2,business_name:'Medicare',business_type:'Pharmacy',status:'Suspended'}],pending:[shop]};
test('shared phone, card and calendar validation',()=>{
  expect(isPhone('01234567890')).toBe(true);expect(isPhone('01234 67890')).toBe(false);
  expect(isCard('0123456789012345')).toBe(true);expect(isCard('012345678901234')).toBe(false);
  expect(isDate('2024-02-29')).toBe(true);expect(isDate('2025-02-29')).toBe(false);
});
test('directory filters combine and Zone Admin cannot reinstate',()=>{
  render(<BusinessList data={data}/>);expect(screen.queryByText('Reinstate')).toBeNull();
  fireEvent.change(screen.getByLabelText('Status'),{target:{value:'Active'}});
  fireEvent.change(screen.getByLabelText('Business type'),{target:{value:'Pharmacy'}});
  expect(screen.getByText('No businesses match these filters.')).toBeTruthy();
});
test('approval requires confirmation and cancellation leaves records alone',async()=>{
  const save=vi.fn();render(<BusinessList data={data} pending save={save}/>);
  fireEvent.click(screen.getByText('Reject'));fireEvent.click(screen.getByText('Cancel'));expect(save).not.toHaveBeenCalled();
  fireEvent.click(screen.getByText('Approve'));fireEvent.click(within(screen.getByRole('dialog')).getByText('Approve'));
  await vi.waitFor(()=>expect(save).toHaveBeenCalledWith('approve',{business_id:1},'Orchard was approved.'));
});
test('creation uses named zone and hides it for a Super Admin',()=>{
  render(<Team data={{admins:[],zones:[{zone_id:1,zone_name:'Maadi'}]}}/>);fireEvent.click(screen.getByText('Create admin'));
  expect(screen.getByText('Maadi')).toBeTruthy();expect(screen.getByLabelText('Password').type).toBe('password');
  fireEvent.change(screen.getByLabelText('Role'),{target:{value:'Super Admin'}});expect(screen.queryByLabelText('Zone')).toBeNull();
});
