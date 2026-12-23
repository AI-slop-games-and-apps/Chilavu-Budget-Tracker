# Chilavu Budget Tracker Features & Porting Checklist

This document tracks every screen and behavior implemented in the Web app so a native Qt 6 QML port maintains strict functional and visual parity.

## Screens & Flows

1. **Initial Setup Dialog**
   - Shown on first launch until spending limits are saved.
   - Configures Daily, Weekly, and Monthly spending limits (default currency: AED).
   - Validates positive numeric values before saving.
2. **Top Bar & Responsive Navigation**
   - Brand title (`Chilavu Budget Tracker`), primary tabs (`Overview`, `Month View`, `Analysis`), dark mode toggle, Settings trigger, and `+` Add Expense button.
   - Narrow mobile viewports move tab navigation to a 3-tab Material 3 bottom bar.
3. **Overview Tab**
   - Category filter segmented control (`All`, `Food`, `Travel`, `Others`).
   - Monthly spending overview card with progress toward monthly limit, weekly total vs weekly limit, daily average, and category breakdown bar.
   - Per-day weekly bar chart with dashed daily spending limit reference line, dynamic container-width spacing so all 7 days fit on every screen size without horizontal scroll, week stepper (`Previous`, `This Week`, `Next`), and over-limit highlighting.
   - Today's expenses card displaying total spent today at the top and a table of expense name and amount below (with delete affordance).
4. **Month View Tab**
   - Month stepper, category filter, and `Daily` / `Weeks only` toggle.
   - Top stats strip (month total vs limit, daily average, over-limit count, highest day/week).
   - Expandable daily table with each day's total on the right side, or weekly grouped table when `Weeks only` is active.
5. **Analysis Tab**
   - Top `Week` / `Month` period switch with Previous / Current / Next period navigation.
   - Unified multi-line chart plotting Total spending at the top with Food, Travel, and Others category lines below it in one responsive graph, with interactive series toggles and day inspection readout.
   - Category comparison table showing share, daily average, peak day, and period total.
6. **Add Expense Dialog**
   - Top: Date selector auto-filled with today's date, opening a clean custom calendar picker on click.
   - Middle: Category selector (`Food`, `Travel`, `Others`) and expense name field showing live suggestions (including `Food`, `Travel`, `Others`, presets, and recent entries) as you type.
   - Bottom: Tabular amount readout with built-in tactile numeric keypad (`0–9`, `.`, `Backspace`, `Clear`).
7. **Settings Dialog**
   - **Spending Limits**: Modify daily, weekly, and monthly limits, switch currency (default AED), export CSV, or reset/restore local sample data.
   - **Appearance**: Independent Theme (`System` / `Light` / `Dark`) and Accent Color (`System accent` + Cobalt Blue, Deep Teal, Pine Sage, Slate Indigo) matching `THEMING.md`.
   - **About**: Dedicated sub-view with a `Back` action showing version, local-only privacy statement, and license.
