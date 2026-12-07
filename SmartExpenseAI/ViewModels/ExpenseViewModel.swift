//
//  ExpenseViewModel.swift
//  SmartExpenseAI
//
//  Created by Ankush Gupta on 05/12/26.
//



import Foundation
import SwiftData
import SwiftUI

@MainActor
@Observable
final class ExpenseViewModel {

    func addExpense(
        title: String,
        amount: Double,
        category: String,
        notes: String,
        context: ModelContext
    ) {
        let expense = Expense(
            title: title,
            amount: amount,
            category: category,
            notes: notes
        )

        context.insert(expense)
        save(context)
    }

    func updateExpense(
        expense: Expense,
        title: String,
        amount: Double,
        category: String,
        notes: String,
        context: ModelContext
    ) {
        expense.title = title
        expense.amount = amount
        expense.category = category
        expense.notes = notes

        save(context)
    }

    func deleteExpense(
        expense: Expense,
        context: ModelContext
    ) {
        context.delete(expense)
        save(context)
    }

    private func save(_ context: ModelContext) {
        do {
            try context.save()
        } catch {
            print("Database error: \(error.localizedDescription)")
        }
    }
}
