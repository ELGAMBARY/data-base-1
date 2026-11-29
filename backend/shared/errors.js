const messages = {
  0:'Changes saved.',
  '-1':'Some details are invalid. Review your entries and select an existing record.',
  '-2':'This record already exists. Choose a different username or email and try again.',
  '-3':'Your account cannot perform this action. Check your assigned zone or contact a Super Admin.',
  '-4':'The status has changed. Refresh the list and choose an action available for its current status.',
  '-5':'The business is outside your delivery zone. Change your active address or choose another business.',
  '-6':'The quantity limit was exceeded. Reduce the quantity and try again.',
  '-7':'Payment could not be completed. Check your balance or select another payment method.',
  '-8':'No rider is available in this zone. Try again in a few minutes.',
  '-9':'There is nothing to process. Review your selection and try again.'
};
function sqlMessage(code) {return messages[code] || 'The change could not be saved. Refresh and retry.';}
function problem(status, message) {return Object.assign(new Error(message), {status,publicMessage:message});}
module.exports={sqlMessage,problem};
