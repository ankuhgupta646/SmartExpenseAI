//
//  BudgetView.swift
//  SmartExpenseAI
//
//  Created by Ankush Gupta on 06/12/26.
//



import SwiftUI
import SwiftData

struct BudgetView: View {

    @Query private var budgets: [Budget]

    @Query private var expenses: [Expense]

    @Environment(\.modelContext) private var context

    @State private var viewModel = BudgetViewModel()

    @State private var selectedCategory = "Food"
    @State private var budgetAmount = ""

    private let categories = [
        "Food",
        "Shopping",
        "Travel",
        "Bills",
        "Health",
        "Entertainment",
        "Other"
    ]

    private var currentMonthBudgets: [Budget] {

        budgets.filter {
            Calendar.current.isDate(
                $0.month,
                equalTo: .now,
                toGranularity: .month
            )
        }
    }

    var body: some View {

        NavigationStack {

            List {

                // MARK: Add Budget

                Section("Create Monthly Budget") {

                    Picker("Category", selection: $selectedCategory) {
                        ForEach(categories, id: \.self) { category in
                            Text(category).tag(category)
                        }
                    }

                    TextField(
                        "Enter budget amount",
                        text: $budgetAmount
                    )
                    .keyboardType(.decimalPad)

                    Button("Save Budget") {

                        guard let amount = Double(budgetAmount) else {
                            viewModel.errorMessage = "Enter a valid amount."
                            return
                        }

                        viewModel.saveBudget(
                            category: selectedCategory,
                            monthlyLimit: amount,
                            budgets: budgets,
                            context: context
                        )

                        if viewModel.errorMessage == nil {
                            budgetAmount = ""
                        }
                    }
                }

                // MARK: Budget Overview

                Section("Your Monthly Budgets") {

                    if currentMonthBudgets.isEmpty {

                        ContentUnavailableView(
                            "No Budgets Yet",
                            systemImage: "indianrupeesign.circle",
                            description: Text(
                                "Create your first category budget."
                            )
                        )

                    } else {

                        ForEach(currentMonthBudgets) {budget in
                            
                            let spent = viewModel.spentAmount(
                                category: budget.category,
                                expenses: expenses
                            )

                            let remaining = budget.monthlyLimit - spent
                            let usage = spent / budget.monthlyLimit

                            VStack(alignment: .leading, spacing: 12) {

                                // Category and Budget

                                HStack {

                                    Text(budget.category)
                                        .font(.headline)

                                    Spacer()

                                    Text(
                                        budget.monthlyLimit,
                                        format: .currency(code: "INR")
                                    )
                                    .fontWeight(.semibold)
                                }

                                // Progress Bar

                                ProgressView(value: min(usage, 1.0))
                                    .tint(
                                        usage >= 1.0 ? .red :
                                        usage >= 0.8 ? .orange : .green
                                    )

                                // Spending Details

                                HStack {

                                    Text(
                                        "Spent: \(spent.formatted(.currency(code: "INR")))"
                                    )

                                    Spacer()

                                    Text(
                                        remaining >= 0
                                        ? "Left: \(remaining.formatted(.currency(code: "INR")))"
                                        : "Over: \((-remaining).formatted(.currency(code: "INR")))"
                                    )
                                    .foregroundStyle(
                                        remaining >= 0 ? .green : .red
                                    )
                                }
                                .font(.caption)

                                // Budget Alert

                                if usage >= 1.0 {

                                    Label(
                                        "Budget exceeded! Try to control spending.",
                                        systemImage: "exclamationmark.octagon.fill"
                                    )
                                    .foregroundStyle(.red)
                                    .font(.caption.weight(.semibold))

                                } else if usage >= 0.8 {

                                    Label(
                                        "Warning! You have used 80% of your budget.",
                                        systemImage: "exclamationmark.triangle.fill"
                                    )
                                    .foregroundStyle(.orange)
                                    .font(.caption.weight(.semibold))

                                } else {

                                    Label(
                                        "You're within your budget.",
                                        systemImage: "checkmark.circle.fill"
                                    )
                                    .foregroundStyle(.green)
                                    .font(.caption)
                                }
                            }
                            .padding(.vertical, 5)

                            
                        }
                    }
                }

                // MARK: Error Message

                if let error = viewModel.errorMessage {

                    Section {
                        Text(error)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Monthly Budget")
        }
    }
}
