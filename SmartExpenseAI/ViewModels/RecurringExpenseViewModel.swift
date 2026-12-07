//
//  RecurringExpenseViewModel.swift
//  SmartExpenseAI
//
//  Created by Ankush Gupta on 06/12/26.
//




import Foundation
import SwiftData
import Observation

@MainActor
@Observable
final class RecurringExpenseViewModel {

    var errorMessage: String?

   
    func addRecurringExpense(
        title: String,
        amount: Double,
        category: String,
        frequency: String,
        nextDueDate: Date,
        context: ModelContext
    ) -> RecurringExpense? {

        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "Please enter a title."
            return nil
        }

        guard amount > 0 else {
            errorMessage = "Amount must be greater than zero."
            return nil
        }

        let recurring = RecurringExpense(
            title: title,
            amount: amount,
            category: category,
            frequency: frequency,
            nextDueDate: nextDueDate
        )

        context.insert(recurring)
        save(context)

        return errorMessage == nil ? recurring : nil
    }



    func deleteRecurringExpense(
        _ expense: RecurringExpense,
        context: ModelContext
    ) {
        context.delete(expense)
        save(context)
    }

    func updateRecurringExpense(
        _ expense: RecurringExpense,
        isActive: Bool,
        context: ModelContext
    ) {
        expense.isActive = isActive
        save(context)
    }

    func processDueExpenses(
        recurringExpenses: [RecurringExpense],
        context: ModelContext
    ) {

        let today = Calendar.current.startOfDay(for: .now)

        do {
            for recurring in recurringExpenses {

                guard recurring.isActive else { continue }

                while Calendar.current.startOfDay(
                    for: recurring.nextDueDate
                ) <= today {

                    let dueDate = recurring.nextDueDate

                    let transactionID =
                        "\(recurring.id.uuidString)_\(dueDate.timeIntervalSince1970)"

                    let descriptor = FetchDescriptor<Expense>(
                        predicate: #Predicate {
                            $0.recurringTransactionID == transactionID
                        }
                    )

                    let existing = try context.fetch(descriptor)

                    if existing.isEmpty {
                        let expense = Expense(
                            title: recurring.title,
                            amount: recurring.amount,
                            category: recurring.category,
                            date: dueDate,
                            notes: "Automatically created from recurring expense",
                            recurringTransactionID: transactionID
                        )

                        context.insert(expense)
                    }

                    recurring.lastProcessedDueDate = dueDate

                    let next = nextDueDate(
                        from: dueDate,
                        frequency: recurring.frequency
                    )

                    guard next > dueDate else {
                        recurring.isActive = false
                        break
                    }

                    recurring.nextDueDate = next
                }
            }

            try context.save()
            errorMessage = nil

        } catch {
            errorMessage = error.localizedDescription
            print("Recurring expense error: \(error)")
        }
    }



    func nextDueDate(
        from date: Date,
        frequency: String
    ) -> Date {
        let calendar = Calendar.current

        switch frequency {
        case "Daily":
            return calendar.date(byAdding: .day, value: 1, to: date) ?? date

        case "Weekly":
            return calendar.date(byAdding: .weekOfYear, value: 1, to: date) ?? date

        case "Monthly":
            return calendar.date(byAdding: .month, value: 1, to: date) ?? date

        case "Yearly":
            return calendar.date(byAdding: .year, value: 1, to: date) ?? date

        default:
            return date
        }
    }

    private func save(_ context: ModelContext) {
        do {
            try context.save()
            errorMessage = nil
            print("Recurring expense saved successfully")
        } catch {
            errorMessage = error.localizedDescription
            print("Recurring expense error: \(error)")
        }
    }
}
