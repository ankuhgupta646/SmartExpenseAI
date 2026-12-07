//
//  MonthlyReportViewModel.swift
//  SmartExpenseAI
//
//  Created by Ankush Gupta on 06/12/26.
//

import Foundation


// MARK: - Category Report Model

struct MonthlyCategoryReport: Identifiable {

    let category: String
    let amount: Double

    var id: String { category }
}

// MARK: - Monthly Report ViewModel

@Observable
final class MonthlyReportViewModel {

    // MARK: Current Month Expenses

    func currentMonthExpenses(
        expenses: [Expense]
    ) -> [Expense] {

        let calendar = Calendar.current

        return expenses.filter {
            calendar.isDate(
                $0.date,
                equalTo: .now,
                toGranularity: .month
            )
        }
    }

    // MARK: Previous Month Expenses

    func previousMonthExpenses(
        expenses: [Expense]
    ) -> [Expense] {

        let calendar = Calendar.current

        guard let previousMonth = calendar.date(
            byAdding: .month,
            value: -1,
            to: .now
        ) else {
            return []
        }

        return expenses.filter {
            calendar.isDate(
                $0.date,
                equalTo: previousMonth,
                toGranularity: .month
            )
        }
    }

    // MARK: Current Month Total

    func currentMonthTotal(
        expenses: [Expense]
    ) -> Double {

        currentMonthExpenses(expenses: expenses)
            .reduce(0) { $0 + $1.amount }
    }

    // MARK: Previous Month Total

    func previousMonthTotal(
        expenses: [Expense]
    ) -> Double {

        previousMonthExpenses(expenses: expenses)
            .reduce(0) { $0 + $1.amount }
    }

    // MARK: Spending Change Percentage

    func spendingChangePercentage(
        expenses: [Expense]
    ) -> Double? {

        let current = currentMonthTotal(expenses: expenses)
        let previous = previousMonthTotal(expenses: expenses)

        guard previous > 0 else {
            return nil
        }

        return ((current - previous) / previous) * 100
    }

    // MARK: Category Breakdown

    func categoryBreakdown(
        expenses: [Expense]
    ) -> [MonthlyCategoryReport] {

        let monthlyExpenses = currentMonthExpenses(
            expenses: expenses
        )

        let grouped = Dictionary(
            grouping: monthlyExpenses,
            by: { $0.category }
        )

        return grouped.map { category, items in

            MonthlyCategoryReport(
                category: category,
                amount: items.reduce(0) {
                    $0 + $1.amount
                }
            )

        }
        .sorted {
            $0.amount > $1.amount
        }
    }

    // MARK: Highest Spending Category

    func highestSpendingCategory(
        expenses: [Expense]
    ) -> String {

        categoryBreakdown(expenses: expenses)
            .first?.category ?? "No expenses"
    }
}
