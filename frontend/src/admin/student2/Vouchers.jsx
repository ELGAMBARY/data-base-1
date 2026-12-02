// 3.2e Issue a voucher to a customer and view all active vouchers.
// Uses: Issue_Voucher (4.4.i), ActiveVouchers (4.2.d), helper h_CustomerList.
import {useState} from 'react';
import {api} from '../../shared/api';
import {Button,DataTable,ErrorState,Input,Loading,SearchSelect,Select,StatusBadge} from '../../shared/ui';
import {date,discountText,money,today,useData} from './common';

function check(v){
  if(!v.customer_id)return 'Select the customer who gets the voucher.';
  if(!/^[A-Za-z0-9]{3,30}$/.test(v.promo_code||''))return 'Use 3 to 30 letters or digits for the promo code, without spaces.';
  const a=Number(v.amount);
  if(!(a>0))return 'Enter a discount greater than 0.';
  if(v.is_percentage==='1'&&(a<1||a>100))return 'A percentage discount must be between 1 and 100.';
  if(!v.expiry_date||v.expiry_date<today())return 'Choose an expiry date from today onwards.';
  return '';
}

export default function Vouchers({notify}){
  const {data,error,reload}=useData('/admin/vouchers');
  const [percent,setPercent]=useState('1'), [amount,setAmount]=useState('');
  const [formError,setFormError]=useState(''), [busy,setBusy]=useState(false), [formKey,setFormKey]=useState(0);
  async function submit(e){
    e.preventDefault();
    const values=Object.fromEntries(new FormData(e.currentTarget));
    const problem=check(values);if(problem){setFormError(problem);return;}
    setBusy(true);setFormError('');
    try{const r=await api('/admin/vouchers',values);notify(r.message);setFormKey(k=>k+1);setPercent('1');setAmount('');reload();}
    catch(err){setFormError(err.message);}finally{setBusy(false);}
  }
  if(error)return <ErrorState message={error} retry={reload}/>;
  if(!data)return <Loading/>;
  // Blacklisted customers cannot receive vouchers (Issue_Voucher returns -3), so they are not offered.
  const customers=data.customers.filter(c=>c.account_status!=='Blacklisted');
  const columns=[
    {key:'promo_code',label:'Code',render:v=><strong className="s2-code">{v.promo_code}</strong>},
    {key:'customer_name',label:'Customer',render:v=>v.customer_name||'Customer #'+v.customer_id},
    {key:'discount',label:'Discount',render:discountText},
    {key:'type',label:'Type',render:v=><StatusBadge value={v.is_percentage?'Percentage':'Fixed'}/>},
    {key:'expiry_date',label:'Expires',render:v=>date(v.expiry_date)}
  ];
  return <><p className="eyebrow">Customer rewards</p><h1>Vouchers</h1>
    <div className="panel s2-form-panel"><div className="panel-title"><h2>Issue a voucher</h2></div>
      <form key={formKey} onSubmit={submit} noValidate><div className="form-grid">
        <SearchSelect label="Customer" name="customer_id" placeholder="Choose a customer" options={customers.map(c=>({id:c.customer_id,label:c.customer_name+' · '+c.username+(c.active_zone?' · '+c.active_zone:'')}))}/>
        <div className="choice-list">
          <Input label="Promo code" name="promo_code" maxLength={30} placeholder="SUMMER10" required autoCapitalize="characters"/>
          <Select label="Discount type" name="is_percentage" value={percent} onChange={e=>setPercent(e.target.value)}><option value="1">Percentage of the order</option><option value="0">Fixed amount (EGP)</option></Select>
        </div>
        <Input label={percent==='1'?'Discount (%)':'Discount (EGP)'} name="amount" type="number" min={percent==='1'?1:0.01} max={percent==='1'?100:undefined} step="0.01" required value={amount} onChange={e=>setAmount(e.target.value)}/>
        <Input label="Expires on" name="expiry_date" type="date" min={today()} required/>
      </div>
      {amount&&<p className="field-note">The customer gets {percent==='1'?amount+'%':money(amount)} off their order subtotal.</p>}
      {formError&&<p className="error" role="alert">{formError}</p>}
      <div className="actions"><Button type="submit" disabled={busy}>{busy?'Issuing…':'Issue voucher'}</Button></div></form>
    </div>
    <div className="panel s2-gap"><div className="panel-title"><h2>Active vouchers</h2><small>{data.vouchers.length} unused and not expired</small></div>
      <DataTable label="Active vouchers" columns={columns} rows={data.vouchers} rowKey="voucher_id" empty="There are no active vouchers."/></div></>;
}
