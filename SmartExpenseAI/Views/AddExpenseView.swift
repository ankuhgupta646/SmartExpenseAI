//
//  AddExpenseView.swift
//  SmartExpenseAI
//
//  Created by Ankush Gupta on 05/12/26.
//
import SwiftUI
import SwiftData
import Combine
struct AddExpenseView: View {

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var viewModel = ExpenseViewModel()

    @State private var title = ""
    @State private var amount = ""
    @State private var category = ExpenseCategory.food.rawValue
    @State private var notes = ""

    var body: some View {

        NavigationStack {

            Form {

                Section("Expense Details") {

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

                Section {
                    Button("Save Expense") {
                        guard let value = Double(amount),
                              value > 0,
                              !title.trimmingCharacters(
                                in: .whitespacesAndNewlines
                              ).isEmpty else {
                            return
                        }

                        viewModel.addExpense(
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
            }
            .navigationTitle("Add Expense")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
