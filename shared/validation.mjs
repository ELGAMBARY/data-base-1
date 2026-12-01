export const isPhone = value => typeof value === 'string' && /^\d{11}$/.test(value);
export const isCard = value => typeof value === 'string' && /^\d{16}$/.test(value);
export function isDate(value) {
  if (typeof value !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(value)) return false;
  const time = Date.parse(value);
  return Number.isFinite(time) && new Date(time).toISOString().slice(0,10) === value;
}
export function accountError(form) {
  for (const key of ['first_name','last_name','username','password','email']) {
    if (typeof form[key] !== 'string' || !form[key].trim() || form[key].length > (key === 'email' ? 100 : 30))
      return 'Enter a valid '+key.replace('_',' ')+'.';
  }
  if (form.middle_name != null && (typeof form.middle_name !== 'string' || form.middle_name.length > 30)) return 'Shorten the middle name to 30 characters.';
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(form.email)) return 'Enter a valid email address.';
  if (form.phone && !isPhone(form.phone)) return 'Enter exactly 11 digits for the phone number.';
  if (form.dob && (!isDate(form.dob) || Date.parse(form.dob)>Date.now())) return 'Choose a valid birth date in the past or today.';
  if (!['Super Admin','Zone Admin'].includes(form.role)) return 'Choose an admin role.';
  if (form.role === 'Zone Admin' && !isId(form.zone_id)) return 'Choose a zone for this admin.';
  if (form.role === 'Super Admin' && form.zone_id) return 'A Super Admin covers all zones. Clear the zone.';
  return '';
}
export function isId(value) {return ['string','number'].includes(typeof value) && /^\d+$/.test(String(value)) && Number(value)>0 && Number(value)<=2147483647;}

