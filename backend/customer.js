const express=require('express');
const {requireRole}=require('./shared/role-auth');
const router=express.Router();
router.use(requireRole('Customer'));
// Student 4: account, addresses, cards, browsing, favorites (3.5a-c, 3.6a-b).
router.use(require('./student4'));
// Student 5: cart, checkout, orders, feedback (3.5d-e, 3.6c-e) -> router.use(require('./student5'));
module.exports=router;
