import {createContext,useContext} from 'react';
// Gives every customer page the home data (name, wallet, active address) and a way to refresh it.
export const CustomerContext=createContext(null);
export const useCustomer=()=>useContext(CustomerContext);
