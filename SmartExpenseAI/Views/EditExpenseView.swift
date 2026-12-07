//
//  EditExpenseView.swift
//  SmartExpenseAI
//
//  Created by Ankush Gupta on 06/12/26.
//



import SwiftUI
import SwiftData

struct EditExpenseView: View {

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var viewModel = ExpenseViewModel()

    let expense: Expense

    @State private var title: String
    @State private var amount: String
    @State private var category: String
    @State private var notes: String

    init(expense: Expense) {
        self.expense = expense

        _title = State(initialValue: expense.title)
        _amount = State(initialValue: String(expense.amount))
        _category = State(initialValue: expense.category)
        _notes = State(initialValue: expense.notes)
    }

    var body: some View {

        NavigationStack {

            Form {

                Section("Edit Expense") {

                    TextField("Expense Name", text: $title)

                    TextField("Amount", text: $amount)
                        .keyboardType(.decimalPad)

                    Picker("Category", selection: $category) {
                        ForEach(ExpenseCategory.allCases) { item in
                            Text(item.rawValue)
                                .tag(item.rawValue)
                        }
                    }

                    TextField("Notes", text: $notes)
                }

                Button("Update Expense") {

                    guard let value = Double(amount),
                          value > 0,
                          !title.trimmingCharacters(
                            in: .whitespacesAndNewlines
                          ).isEmpty else {
                        return
                    }

                    viewModel.updateExpense(
                        expense: expense,
                        title: title,
                        amount: value,
                        category: category,
                        notes: notes,
                        context: context
                    )

                    dismiss()
                }
                .disabled(
                    title.trimmingCharacters(
                        in: .whitespacesAndNewlines
                    ).isEmpty ||
                    !(Double(amount).map { $0 > 0 } ?? false)
                )
            }
            .navigationTitle("Edit Expense")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
