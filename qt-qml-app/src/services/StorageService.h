#pragma once

#include "BudgetLogic.h"

#include <QString>
#include <QVector>

namespace chilavu {

struct PersistedAppState {
    int version = 1;
    bool setupCompleted = false;
    QString currency = QStringLiteral("AED");
    SpendingLimits limits;
    QVector<Expense> expenses;
};

class StorageService {
public:
    StorageService() = default;

    PersistedAppState loadState(const QString &todayDateKey) const;
    bool saveState(const PersistedAppState &state) const;
    QString exportCsvToDevice(const QVector<Expense> &expenses, const QString &currency, const QString &todayDateKey) const;
    QString exportXlsxToDevice(
        const QVector<Expense> &expenses,
        const QString &currency,
        const SpendingLimits &limits,
        const QString &todayDateKey) const;

    static QVector<Expense> createSeedExpenses(const QString &todayDateKey);
    static PersistedAppState createDefaultState(const QString &todayDateKey);

private:
    QString stateFilePath() const;
};

} // namespace chilavu
