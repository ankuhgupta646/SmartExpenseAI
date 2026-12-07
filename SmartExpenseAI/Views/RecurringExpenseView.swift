//
//  RecurringExpenseView.swift
//  SmartExpenseAI
//
//  Created by Ankush Gupta on 06/12/26.
//



import SwiftUI
import SwiftData

struct RecurringExpenseView: View {

    @Environment(\.modelContext) private var context

    @Query(sort: \RecurringExpense.nextDueDate, order: .forward)
    private var recurringExpenses: [RecurringExpense]

    @State private var viewModel = RecurringExpenseViewModel()

    @State private var title = ""
    @State private var amount = ""
    @State private var category = "Food"
    @State private var frequency = "Monthly"
    @State private var nextDueDate = Date.now

    private let categories = [
        "Food", "Shopping", "Travel", "Bills",
        "Health", "Entertainment", "Other"
    ]

    private let frequencies = [
        "Daily", "Weekly", "Monthly", "Yearly"
    ]

    var body: some View {
        NavigationStack {
            List {

                Section("Add Recurring Expense") {

                    TextField("Expense title", text: $title)

                    TextField("Amount", text: $amount)
                        .keyboardType(.decimalPad)

                    Picker("Category", selection: $category) {
                        ForEach(categories, id: \.self) { item in
                            Text(item).tag(item)
                        }
                    }

                    Picker("Frequency", selection: $frequency) {
                        ForEach(frequencies, id: \.self) { item in
                            Text(item).tag(item)
                        }
                    }

                    DatePicker(
                        "Next Due Date",
                        selection: $nextDueDate,
                        displayedComponents: .date
                    )

                   
                   
                    Button("Add Recurring Expense") {

                        guard let expenseAmount = Double(amount) else {
                            viewModel.errorMessage = "Enter a valid amount."
                            return
                        }
                        if let newExpense = viewModel.addRecurringExpense(
                            title: title,
                            amount: expenseAmount,
                            category: category,
                            frequency: frequency,
                            nextDueDate: nextDueDate,
                            context: context
                        ) {
                            Task {
                                let granted = await NotificationService.shared.requestPermission()

                                if granted {
                                    NotificationService.shared.scheduleReminder(
                                        identifier: newExpense.id.uuidString,
                                        title: newExpense.title,
                                        amount: newExpense.amount,
                                        dueDate: newExpense.nextDueDate
                                    )
                                }
                            }

                            title = ""
                            amount = ""
                        }
                    }

                   
                }

                Section("Your Recurring Expenses") {

                    if recurringExpenses.isEmpty {
                        ContentUnavailableView(
                            "No Recurring Expenses",
                            systemImage: "repeat",
                            description: Text("Add rent, bills or subscriptions.")
                        )
                    } else {
                        ForEach(recurringExpenses) { expense in

                            VStack(alignment: .leading, spacing: 8) {

                                HStack {
                                    Text(expense.title)
                                        .font(.headline)

                                    Spacer()

                                    Text(expense.amount, format: .currency(code: "INR"))
                                        .fontWeight(.semibold)
                                }

                                HStack {
                                    Label(expense.category, systemImage: "tag")

                                    Spacer()

                                    Text(expense.frequency)
                                }
                                .font(.caption)
                                .foregroundStyle(.secondary)

                                HStack {
                                    Text("Next due: \(expense.nextDueDate.formatted(date: .abbreviated, time: .omitted))")

                                    Spacer()

                                    Toggle(
                                        "Active",
                                        isOn: Binding(
                                            get: { expense.isActive },
                                            set: { newValue in

                                                // Save ON/OFF status in SwiftData
                                                viewModel.updateRecurringExpense(
                                                    expense,
                                                    isActive: newValue,
                                                    context: context
                                                )

                                                // If Toggle is ON
                                                if newValue {

                                                    Task {
                                                        let granted = await NotificationService.shared.requestPermission()

                                                        if granted {
                                                            NotificationService.shared.scheduleReminder(
                                                                identifier: expense.id.uuidString,
                                                                title: expense.title,
                                                                amount: expense.amount,
                                                                dueDate: expense.nextDueDate
                                                            )
                                                        }
                                                    }

                                                } else {

                                                    // If Toggle is OFF, cancel notification
                                                    NotificationService.shared.cancelReminder(
                                                        identifier: expense.id.uuidString
                                                    )
                                                }
                                            }

                                        )
                                    )
                                    .labelsHidden()
                                }
                                .font(.caption)
                            }
                            .padding(.vertical, 5)
                            .swipeActions {
                                Button(role: .destructive) {
                                    viewModel.deleteRecurringExpense(
                                        expense,
                                        context: context
                                    )
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                }

                if let error = viewModel.errorMessage {
                    Section {
                        Text(error)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Recurring Expenses")
            .onAppear {
                viewModel.processDueExpenses(
                    recurringExpenses: recurringExpenses,
                    context: context
                )
            }
            .task {
                let granted = await NotificationService.shared.requestPermission()

                viewModel.processDueExpenses(
                    recurringExpenses: recurringExpenses,
                    context: context
                )

                if granted {
                    for expense in recurringExpenses where expense.isActive {
                        NotificationService.shared.scheduleReminder(
                            identifier: expense.id.uuidString,
                            title: expense.title,
                            amount: expense.amount,
                            dueDate: expense.nextDueDate
                        )
                    }
                }
            }
        }
    }
}
