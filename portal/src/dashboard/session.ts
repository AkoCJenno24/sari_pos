import { applyAccounts, type Account } from "../customers/accounts";
import { applyExpenses, type Expense } from "../expenses/records";
import { applyMovements, type Ledger } from "../inventory/ledger";
import { dashboardStock } from "../products/catalog";
import { sampleData } from "./data";
export type SessionData = {
  snapshot: number;
  accounts: Account[];
  expenses: Expense[];
  ledger: Ledger;
};
export function sessionData({
  snapshot,
  accounts,
  expenses,
  ledger,
}: SessionData) {
  const sample = sampleData(new Date(snapshot), dashboardStock(ledger.items));
  applyMovements(sample.days, ledger.moves);
  applyAccounts(sample, accounts);
  applyExpenses(sample.days, expenses);
  return sample;
}
