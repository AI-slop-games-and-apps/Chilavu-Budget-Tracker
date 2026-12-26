/**
 * @license
 * SPDX-License-Identifier: Apache-2.0
 */

import { useMemo, useState } from 'react';
import { AddExpenseModal } from './components/AddExpenseModal';
import { AnalysisView } from './components/AnalysisView';
import { InitialSetupModal } from './components/InitialSetupModal';
import { MobileBottomNav } from './components/MobileBottomNav';
import { MonthView } from './components/MonthView';
import { OverviewView } from './components/OverviewView';
import { SettingsDialog } from './components/SettingsDialog';
import { TopBar, type ActiveTab } from './components/TopBar';
import { useExpenses } from './hooks/useExpenses';
import { useTheme } from './hooks/useTheme';
import { toDateKey, type CategoryFilter } from './utils/expenses';

export default function App() {
  const {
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
  } = useExpenses();

  const theme = useTheme(state.themeMode, state.accentId, setThemeMode, setAccentId);

  const [activeTab, setActiveTab] = useState<ActiveTab>('overview');
  const [categoryFilter, setCategoryFilter] = useState<CategoryFilter>('all');
  const [addModalOpen, setAddModalOpen] = useState(false);
  const [settingsOpen, setSettingsOpen] = useState(false);

  const todayDateKey = useMemo(() => toDateKey(new Date()), []);

  return (
    <div className="min-h-screen pb-20 md:pb-12">
      <TopBar
        activeTab={activeTab}
        onChangeTab={setActiveTab}
        effectiveDark={theme.effectiveDark}
        onToggleDarkMode={theme.toggleDarkMode}
        onOpenSettings={() => setSettingsOpen(true)}
        onOpenAddExpense={() => setAddModalOpen(true)}
        hasDemoData={hasDemoData}
        onClearDemoData={clearDemoData}
      />

      <main className="mx-auto max-w-6xl px-4 pt-6 sm:px-6 sm:pt-8">
        {activeTab === 'overview' ? (
          <OverviewView
            expenses={state.expenses}
            limits={state.limits}
            currency={state.currency}
            todayDateKey={todayDateKey}
            effectiveDark={theme.effectiveDark}
            categoryFilter={categoryFilter}
            onChangeCategoryFilter={setCategoryFilter}
            onOpenAddExpense={() => setAddModalOpen(true)}
            onDeleteExpense={deleteExpense}
          />
        ) : activeTab === 'month' ? (
          <MonthView
            expenses={state.expenses}
            limits={state.limits}
            currency={state.currency}
            todayDateKey={todayDateKey}
            categoryFilter={categoryFilter}
            onChangeCategoryFilter={setCategoryFilter}
            onDeleteExpense={deleteExpense}
          />
        ) : (
          <AnalysisView
            expenses={state.expenses}
            limits={state.limits}
            currency={state.currency}
            todayDateKey={todayDateKey}
            effectiveDark={theme.effectiveDark}
          />
        )}
      </main>

      <MobileBottomNav activeTab={activeTab} onChangeTab={setActiveTab} />

      <InitialSetupModal
        isOpen={!state.setupCompleted}
        initialLimits={state.limits}
        initialCurrency={state.currency}
        onComplete={completeInitialSetup}
      />

      <AddExpenseModal
        isOpen={addModalOpen}
        todayDateKey={todayDateKey}
        currency={state.currency}
        recentExpenses={state.expenses}
        onClose={() => setAddModalOpen(false)}
        onSave={addExpense}
      />

      <SettingsDialog
        isOpen={settingsOpen}
        limits={state.limits}
        currency={state.currency}
        expenses={state.expenses}
        themeMode={theme.themeMode}
        accentId={theme.accentId}
        onClose={() => setSettingsOpen(false)}
        onUpdateLimits={updateLimits}
        onChangeCurrency={setCurrency}
        onChangeThemeMode={theme.setThemeMode}
        onChangeAccentId={theme.setAccentId}
        onClearAllExpenses={clearAllExpenses}
        onRestoreSampleData={restoreSampleData}
      />
    </div>
  );
}
