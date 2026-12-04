const {isPhone,isDate,isId} = require('../../shared/validation.mjs');

function text(value, max, {required=false}={}) {
  if (value == null) return !required;
  return typeof value === 'string' && value.length <= max && (!required || value.trim().length > 0);
}
function accountError(form) {
  for (const key of ['first_name','last_name','username','password','email']) {
    if (!text(form[key], key === 'email' ? 100 : 30, {required:true})) return 'Enter a valid '+key.replace('_',' ')+'.';
  }
  if (!text(form.middle_name,30)) return 'Shorten the middle name to 30 characters.';
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(form.email)) return 'Enter a valid email address.';
  if (!isPhone(form.phone)) return 'Enter exactly 11 digits for the phone number.';
  if (form.dob && (!isDate(form.dob) || Date.parse(form.dob)>Date.now())) return 'Choose a valid birth date in the past.';
  return '';
}
function validDateRange(from,to) {
  return isDate(from) && isDate(to) && from <= to;
}
module.exports={text,accountError,validDateRange,isPhone,isDate,isId};
