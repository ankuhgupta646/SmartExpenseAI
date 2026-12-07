//
//  DashboardView.swift
//  SmartExpenseAI
//
//  Created by Ankush Gupta on 05/12/26.
//


import SwiftUI
import SwiftData
import Charts

struct DashboardView: View {

    // MARK: - Properties

    @Query(sort: \Expense.date, order: .reverse)
    private var expenses: [Expense]

    @State private var showAddExpense = false
    @State private var selectedExpense: Expense?

    @Environment(\.modelContext) private var context

    @State private var viewModel = ExpenseViewModel()
    @State private var analyticsViewModel = ExpenseAnalyticsViewModel()

    // MARK: - Total Expenses

    private var totalExpense: Double {
        expenses.reduce(0) { $0 + $1.amount }
    }

    // MARK: - Monthly Expenses

    private var monthlyExpense: Double {
        analyticsViewModel.currentMonthTotal(
            expenses: expenses
        )
    }

    // MARK: - Category Chart

    private var categoryChart: some View {

        let data = analyticsViewModel.categoryBreakdown(
            expenses: expenses
        )

        return VStack(alignment: .leading, spacing: 15) {

            Text("Spending by Category")
                .font(.headline)

            if data.isEmpty {

                ContentUnavailableView(
                    "No Expenses Yet",
                    systemImage: "chart.pie"
                )

            } else {

                Chart(data) { item in

                    SectorMark(
                        angle: .value("Amount", item.amount),
                        innerRadius: .ratio(0.55),
                        angularInset: 2
                    )
                    .foregroundStyle(
                        by: .value("Category", item.category)
                    )
                }
                .frame(height: 220)

                ForEach(data) { item in

                    HStack {

                        Text(item.category)

                        Spacer()

                        Text(
                            item.amount,
                            format: .currency(code: "INR")
                        )
                        .fontWeight(.semibold)
                    }
                    .font(.subheadline)
                }
            }
        }
        .padding()
    }
    // MARK: - Weekly Spending Chart

    private var weeklyChart: some View {

        let data = analyticsViewModel.weeklyBreakdown(
            expenses: expenses
        )

        return VStack(alignment: .leading, spacing: 15) {

            Text("Weekly Spending")
                .font(.headline)

            Chart(data) { item in

                BarMark(
                    x: .value("Day", item.date, unit: .day),
                    y: .value("Amount", item.amount)
                )
                .foregroundStyle(.blue.gradient)
                .cornerRadius(6)
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) {
                    AxisValueLabel(format: .dateTime.weekday(.abbreviated))
                }
            }
            .frame(height: 200)
        }
        .padding()
    }
    // MARK: - Body

    var body: some View {

        NavigationStack {

            List {

                // MARK: This Month Card

                Section {

                    VStack(alignment: .leading, spacing: 8) {

                        Text("This Month")
                            .font(.headline)

                        Text(
                            monthlyExpense,
                            format: .currency(code: "INR")
                        )
                        .font(.title.bold())
                    }
                    .frame(
                        maxWidth: .infinity,
                        alignment: .leading
                    )
                    .padding()
                    .background(.green.opacity(0.12))
                    .clipShape(
                        RoundedRectangle(cornerRadius: 15)
                    )
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)

                }

                // MARK: Total Expenses Card

                Section {

                    VStack(alignment: .leading, spacing: 8) {

                        Text("Total Expenses")
                            .foregroundStyle(.white.opacity(0.8))

                        Text(
                            totalExpense,
                            format: .currency(code: "INR")
                        )
                        .font(.largeTitle.bold())
                        .foregroundStyle(.white)
                    }
                    .frame(
                        maxWidth: .infinity,
                        alignment: .leading
                    )
                    .padding()
                    .background(.blue.gradient)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 20)
                    )
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)

                }

                // MARK: Category Analytics

                Section {

                    categoryChart
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)

                }

                // MARK: Category Analytics

              
                // MARK: Weekly Analytics

                Section {
                    weeklyChart
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }
                // MARK: Recent Transactions

                Section("Recent Transactions") {

                    ForEach(expenses) { expense in

                        HStack {

                            VStack(
                                alignment: .leading,
                                spacing: 5
                            ) {

                                Text(expense.title)
                                    .font(.headline)

                                Text(expense.category)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Text(
                                expense.amount,
                                format: .currency(code: "INR")
                            )
                            .fontWeight(.semibold)
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedExpense = expense
                        }
                        .swipeActions(edge: .trailing) {

                            Button(role: .destructive) {

                                viewModel.deleteExpense(
                                    expense: expense,
                                    context: context
                                )

                            } label: {

                                Label(
                                    "Delete",
                                    systemImage: "trash"
                                )
                            }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)

            // MARK: Navigation Title

            .navigationTitle("Smart Expense AI")

            // MARK: Add Expense Button

            .toolbar {

                ToolbarItem(placement: .topBarTrailing) {

                    Button {
                        showAddExpense = true
                    } label: {

                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                }
            }

            // MARK: Add Expense Sheet

            .sheet(isPresented: $showAddExpense) {

                AddExpenseView()
            }

            // MARK: Edit Expense Sheet

            .sheet(item: $selectedExpense) { expense in

                EditExpenseView(expense: expense)
            }
        }
    }
}

