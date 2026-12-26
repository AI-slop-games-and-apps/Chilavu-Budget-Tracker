import { useCallback, useEffect, useState } from 'react';
import {
  createSeedExpenses,
  loadAppState,
  saveAppState,
  type PersistedAppState,
} from '../services/storageService';
import {
  hasDemoExpenses,
  removeDemoExpenses,
  roundMoney,
  toDateKey,
  type CurrencyCode,
  type Expense,
  type ExpenseCategory,
  type SpendingLimits,
} from '../utils/expenses';
import type { AccentId, ThemeMode } from '../utils/theme';

export interface NewExpenseInput {
  name: string;
  category: ExpenseCategory;
  amount: number;
  date: string;
}

export function useExpenses() {
  const [state, setState] = useState<PersistedAppState>(() => {
    const loaded = loadAppState();
    // Allow automated tests / quick links via ?autostart=1 to bypass the first-run setup modal
    if (typeof window !== 'undefined') {
      const params = new URLSearchParams(window.location.search);
      if (params.get('autostart') === '1' && !loaded.setupCompleted) {
        return { ...loaded, setupCompleted: true };
      }
    }
    return loaded;
  });

  useEffect(() => {
    saveAppState(state);
  }, [state]);

  const completeInitialSetup = useCallback((limits: SpendingLimits, currency: CurrencyCode) => {
    setState((prev) => ({
      ...prev,
      setupCompleted: true,
      currency,
      limits: {
        daily: roundMoney(limits.daily),
        weekly: roundMoney(limits.weekly),
        monthly: roundMoney(limits.monthly),
      },
    }));
  }, []);

  const updateLimits = useCallback((limits: SpendingLimits) => {
    setState((prev) => ({
      ...prev,
      limits: {
        daily: roundMoney(limits.daily),
        weekly: roundMoney(limits.weekly),
        monthly: roundMoney(limits.monthly),
      },
    }));
  }, []);

  const setCurrency = useCallback((currency: CurrencyCode) => {
    setState((prev) => ({ ...prev, currency }));
  }, []);

  const setThemeMode = useCallback((themeMode: ThemeMode) => {
    setState((prev) => ({ ...prev, themeMode }));
  }, []);

  const setAccentId = useCallback((accentId: AccentId) => {
    setState((prev) => ({ ...prev, accentId }));
  }, []);

  const addExpense = useCallback((input: NewExpenseInput) => {
    const cleanName = input.name.trim();
    const cleanAmount = roundMoney(input.amount);
    if (!cleanName || cleanAmount <= 0) return;

    const entry: Expense = {
      id: `exp-${Date.now()}-${Math.random().toString(36).slice(2, 7)}`,
      name: cleanName,
      category: input.category,
      amount: cleanAmount,
      date: input.date,
      createdAt: Date.now(),
    };

    setState((prev) => ({
      ...prev,
      expenses: [entry, ...prev.expenses],
    }));
  }, []);

  const deleteExpense = useCallback((id: string) => {
    setState((prev) => ({
      ...prev,
      expenses: prev.expenses.filter((e) => e.id !== id),
    }));
  }, []);

  const clearDemoData = useCallback(() => {
    setState((prev) => ({
      ...prev,
      expenses: removeDemoExpenses(prev.expenses),
    }));
  }, []);

  const clearAllExpenses = useCallback(() => {
    setState((prev) => ({
      ...prev,
      expenses: [],
    }));
  }, []);

  const restoreSampleData = useCallback(() => {
    const today = toDateKey(new Date());
    setState((prev) => ({
      ...prev,
      expenses: createSeedExpenses(today),
    }));
  }, []);

  const hasDemoData = hasDemoExpenses(state.expenses);

  return {
    state,
    hasDemoData,
    completeInitialSetup,
    updateLimits,
    setCurrency,
    setThemeMode,
    setAccentId,
    addExpense,
    deleteExpense,
    clearDemoData,
    clearAllExpenses,
    restoreSampleData,
  };
}
