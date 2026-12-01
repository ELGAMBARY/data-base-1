// Turns Milestone 2 return codes into messages the user understands (3.1a, Table 3.1).
// Never shows a raw SQL error or a bare code. Each message names the problem
// and says how to fix it. The cases follow the given database script exactly.
// Teammates: add your actions to BY_ACTION and call messageFor() the same way.

const GENERIC = {
  0: 'Done.',
  [-1]: 'Some of the information is missing or not valid. Check the form and try again.',
  [-2]: 'This already exists. Use a different value.',
  [-3]: 'You are not allowed to do this.',
  [-4]: 'This cannot be done in its current status. Refresh the page and try again.',
  [-5]: 'The zones do not match. Choose an option in the same zone.',
  [-6]: 'You can order at most 10 of one product. Lower the quantity.',
  [-7]: 'The payment cannot be made. Choose another payment method.',
  [-8]: 'No rider is available in your zone right now. Try again in a few minutes.',
  [-9]: 'There is nothing to process.',
};

const money = (v) => `${Number(v).toLocaleString('en-US', { maximumFractionDigits: 2 })} EGP`;

const BY_ACTION = {
  // Issue_Voucher (4.4.i)
  issueVoucher: (c, x) => ({
    0: `The voucher ${x.promo_code} (${x.discount}) was issued to ${x.customer_name || 'the customer'}.`,
    [-1]: 'Check the voucher: a percentage must be between 1 and 100, a fixed amount must be more than 0, and the expiry date cannot be in the past.',
    [-2]: `The promo code ${x.promo_code} already exists. Choose another code.`,
    [-3]: `${x.customer_name || 'This customer'} is blacklisted, so they cannot get a voucher. Lift the blacklist first.`,
  }[c]),

  // Blacklist_Customer (4.4.j)
  blacklist: (c, x) => ({
    0: `${x.customer_name || 'The customer'} is now blacklisted. Their orders that were not picked up yet were cancelled (card and wallet payments went back to their wallet), and their unused vouchers were removed.`,
    [-1]: 'Choose a customer and write the reason for the blacklist.',
    [-3]: `You can only blacklist customers whose active address is in your zone. ${x.customer_name || 'This customer'} is outside it.`,
    [-4]: `${x.customer_name || 'This customer'} is already blacklisted.`,
  }[c]),

  // Lift_Customer_Blacklist (4.4.k)
  liftBlacklist: (c, x) => ({
    0: `The blacklist on ${x.customer_name || 'the customer'} was lifted. They can order again.`,
    [-3]: 'Only the admin who set this blacklist can lift it.',
    [-4]: `${x.customer_name || 'This customer'} is not blacklisted any more. Refresh the page.`,
  }[c]),

  // Create_Zone (4.4.f)
  createZone: (c, x) => ({
    0: `The zone ${x.zone_name} was created with a delivery fee of ${money(x.delivery_fee)}.`,
    [-1]: 'Enter a zone name and a delivery fee of 0 or more.',
    [-2]: `A zone called ${x.zone_name} already exists. Choose another name.`,
    [-3]: 'Only a Super Admin can create zones.',
  }[c]),

  // Update_Zone_Fee (4.4.g)
  updateZoneFee: (c, x) => ({
    0: `The delivery fee of ${x.zone_name || 'the zone'} is now ${money(x.delivery_fee)}.`,
    [-1]: 'Enter a delivery fee of 0 or more for a zone in the list.',
    [-3]: 'Only a Super Admin can change zone fees.',
  }[c]),
};

function messageFor(action, code, context = {}) {
  const specific = BY_ACTION[action] && BY_ACTION[action](code, context);
  return specific || GENERIC[code] || 'Something went wrong. Try again, and contact support if it keeps happening.';
}

module.exports = { messageFor, money };
