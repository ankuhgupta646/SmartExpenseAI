//
//  BudgetViewModel.swift
//  SmartExpenseAI
//
//  Created by Ankush Gupta on 06/12/26.
//



import Foundation
import SwiftData

@MainActor
@Observable
final class BudgetViewModel {

    var errorMessage: String?

    // MARK: - Add or Update Budget

    func saveBudget(
        category: String,
        monthlyLimit: Double,
        budgets: [Budget],
        context: ModelContext
    ) {

        guard monthlyLimit > 0 else {
            errorMessage = "Budget must be greater than zero."
            return
        }

        let calendar = Calendar.current

        let currentMonth = calendar.date(
            from: calendar.dateComponents(
                [.year, .month],
                from: .now
            )
        ) ?? .now

        if let existingBudget = budgets.first(where: {
            $0.category == category &&
            calendar.isDate($0.month, equalTo: currentMonth, toGranularity: .month)
        }) {

            existingBudget.monthlyLimit = monthlyLimit

        } else {

            let newBudget = Budget(
                category: category,
                monthlyLimit: monthlyLimit,
                month: currentMonth
            )

            context.insert(newBudget)
        }

        save(context)
    }

    // MARK: - Delete Budget

    func deleteBudget(
        budget: Budget,
        context: ModelContext
    ) {

        context.delete(budget)
        save(context)
    }

    // MARK: - Calculate Spending

    func spentAmount(
        category: String,
        expenses: [Expense]
    ) -> Double {

        let calendar = Calendar.current

        return expenses
            .filter {
                $0.category == category &&
                calendar.isDate($0.date, equalTo: .now, toGranularity: .month)
            }
            .reduce(0) {
                $0 + $1.amount
            }
    }

    // MARK: - Remaining Budget

    func remainingBudget(
        budget: Budget,
        expenses: [Expense]
    ) -> Double {

        let spent = spentAmount(
            category: budget.category,
            expenses: expenses
        )

        return budget.monthlyLimit - spent
    }

    // MARK: - Save Context

    private func save(_ context: ModelContext) {

        do {
            try context.save()
            errorMessage = nil
            print("Budget saved successfully")

        } catch {
            errorMessage = error.localizedDescription
            print("Budget save error: \(error)")
        }
    }
}
