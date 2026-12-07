//
//  ExpenseHistoryView.swift
//  SmartExpenseAI
//
//  Created by Ankush Gupta on 07/12/26.
//



import SwiftUI
import SwiftData

struct ExpenseHistoryView: View {

    @Query(sort: \Expense.date, order: .reverse)
    private var expenses: [Expense]

    @State private var viewModel = ExpenseHistoryViewModel()

    var body: some View {
        NavigationStack {
            List {

                // Search
                Section {
                    TextField(
                        "Search expenses...",
                        text: $viewModel.searchText
                    )
                }

                // Category Filter
                Section("Filters") {
                    Picker(
                        "Category",
                        selection: $viewModel.selectedCategory
                    ) {
                        ForEach(viewModel.categories, id: \.self) { category in
                            Text(category).tag(category)
                        }
                    }
                    
                    Picker(
                        "Date Range",
                        selection: $viewModel.selectedDateFilter
                    ) {
                        ForEach(viewModel.dateFilters, id: \.self) {
                            Text($0).tag($0)
                        }
                    }

                    if viewModel.selectedDateFilter == "Custom" {
                        DatePicker(
                            "Start Date",
                            selection: $viewModel.startDate,
                            displayedComponents: .date
                        )

                        DatePicker(
                            "End Date",
                            selection: $viewModel.endDate,
                            in: viewModel.startDate...,
                            displayedComponents: .date
                        )
                    }
                    
                    
                    // Sorting
                    Picker(
                        "Sort By",
                        selection: $viewModel.sortNewestFirst
                    ) {
                        Text("Newest First").tag(true)
                        Text("Oldest First").tag(false)
                    }
                }

                // Expense List
                Section("Transactions") {

                    let filteredExpenses =
                        viewModel.filteredExpenses(expenses: expenses)

                    if filteredExpenses.isEmpty {
                        ContentUnavailableView(
                            "No Expenses Found",
                            systemImage: "magnifyingglass",
                            description: Text("Try changing your search or filters.")
                        )
                    } else {
                        ForEach(filteredExpenses) { expense in
                            HStack(spacing: 12) {

                                Image(systemName: "creditcard")
                                    .font(.title2)
                                    .foregroundStyle(.blue)
                                    .frame(width: 40, height: 40)
                                    .background(.blue.opacity(0.1))
                                    .clipShape(RoundedRectangle(cornerRadius: 10))

                                VStack(alignment: .leading, spacing: 5) {
                                    Text(expense.title)
                                        .font(.headline)

                                    Text(expense.category)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)

                                    Text(expense.date.formatted(
                                        date: .abbreviated,
                                        time: .omitted
                                    ))
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                                }

                                Spacer()

                                Text(
                                    expense.amount,
                                    format: .currency(code: "INR")
                                )
                                .fontWeight(.semibold)
                            }
                            .padding(.vertical, 5)
                        }
                    }
                }
            }
            .navigationTitle("Expense History")
        }
    }
}
