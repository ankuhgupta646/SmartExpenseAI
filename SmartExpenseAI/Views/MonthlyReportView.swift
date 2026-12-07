//
//  MonthlyReportView.swift
//  SmartExpenseAI
//
//  Created by Ankush Gupta on 06/12/26.
//



import SwiftUI
import SwiftData
import Charts

struct MonthlyReportView: View {

    @Query(sort: \Expense.date, order: .reverse)
    private var expenses: [Expense]

    @State private var viewModel = MonthlyReportViewModel()

    private var currentTotal: Double {
        viewModel.currentMonthTotal(expenses: expenses)
    }

    private var previousTotal: Double {
        viewModel.previousMonthTotal(expenses: expenses)
    }

    private var categoryReports: [MonthlyCategoryReport] {
        viewModel.categoryBreakdown(expenses: expenses)
    }

    private var spendingChange: Double? {
        viewModel.spendingChangePercentage(expenses: expenses)
    }

    @State private var pdfURL: URL?
    @State private var pdfError: String?
    private let pdfService = PDFReportService()
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {

                    // Monthly Summary
                    VStack(alignment: .leading, spacing: 12) {
                        Text("This Month")
                            .font(.headline)

                        Text(currentTotal, format: .currency(code: "INR"))
                            .font(.largeTitle.bold())
                            .foregroundStyle(.blue)

                        Text("Total expenses")
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(.blue.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    // Previous Month Comparison
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Monthly Comparison")
                            .font(.headline)

                        HStack {
                            VStack(alignment: .leading) {
                                Text("Previous Month")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)

                                Text(previousTotal, format: .currency(code: "INR"))
                                    .font(.title3.bold())
                            }

                            Spacer()

                            VStack(alignment: .trailing) {
                                Text("Change")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)

                                if let change = spendingChange {
                                    Text("\(change >= 0 ? "+" : "")\(change, specifier: "%.1f")%")
                                        .font(.title3.bold())
                                        .foregroundStyle(change > 0 ? .red : change < 0 ? .green : .primary)
                                } else {
                                    Text("No previous data")
                                        .font(.caption)
                                }
                            }
                        }

                        if let change = spendingChange {
                            Text(change > 0
                                 ? "Your spending increased compared to last month."
                                 : change < 0
                                 ? "Your spending decreased compared to last month."
                                 : "Your spending is unchanged.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding()
                    .background(.background)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .shadow(color: .black.opacity(0.05), radius: 5)

                    // Category Breakdown
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Category Breakdown")
                            .font(.headline)

                        if categoryReports.isEmpty {
                            ContentUnavailableView(
                                "No Expenses",
                                systemImage: "chart.bar",
                                description: Text("Add expenses to see your monthly report.")
                            )
                            .frame(height: 180)
                        } else {
                            Chart(categoryReports) { item in
                                BarMark(
                                    x: .value("Amount", item.amount),
                                    y: .value("Category", item.category)
                                )
                                .foregroundStyle(.blue.gradient)
                                .annotation(position: .trailing) {
                                    Text(item.amount, format: .currency(code: "INR"))
                                        .font(.caption2)
                                }
                            }
                            .frame(height: CGFloat(categoryReports.count * 55 + 30))

                            Divider()

                            ForEach(categoryReports) { item in
                                HStack {
                                    Text(item.category)
                                    Spacer()
                                    Text(item.amount, format: .currency(code: "INR"))
                                        .fontWeight(.semibold)
                                }
                                .font(.subheadline)
                            }
                        }
                    }
                    .padding()
                    .background(.background)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .shadow(color: .black.opacity(0.05), radius: 5)

                    // Highest Spending Category
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Highest Spending Category")
                            .font(.headline)

                        Label(
                            viewModel.highestSpendingCategory(expenses: expenses),
                            systemImage: "trophy.fill"
                        )
                        .font(.title3.bold())
                        .foregroundStyle(.orange)
                        
                        Button {
                            do {
                                pdfURL = try pdfService.generateMonthlyReport(
                                    currentTotal: currentTotal,
                                    previousTotal: previousTotal,
                                    categoryReports: categoryReports,
                                    highestCategory: viewModel.highestSpendingCategory(
                                        expenses: expenses
                                    )
                                )
                                pdfError = nil
                            } catch {
                                pdfError = error.localizedDescription
                            }
                        } label: {
                            Label("Export Monthly Report PDF", systemImage: "square.and.arrow.up")
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(.blue)
                                .foregroundStyle(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(.orange.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .padding()
                .sheet(isPresented: Binding(
                    get: { pdfURL != nil },
                    set: { if !$0 { pdfURL = nil } }
                )) {
                    if let pdfURL {
                        ShareLink(item: pdfURL) {
                            Label("Share PDF Report", systemImage: "square.and.arrow.up")
                                .font(.headline)
                                .padding()
                        }
                        .presentationDetents([.medium])
                    }
                }
                .alert(
                    "PDF Export Error",
                    isPresented: Binding(
                        get: { pdfError != nil },
                        set: { if !$0 { pdfError = nil } }
                    )
                ) {
                    Button("OK", role: .cancel) { }
                } message: {
                    Text(pdfError ?? "")
                }
            }
            .navigationTitle("Monthly Reports")
        }
    }
}
