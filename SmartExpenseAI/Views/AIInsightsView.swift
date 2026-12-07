//
//  AIInsightsView.swift
//  SmartExpenseAI
//
//  Created by Ankush Gupta on 05/12/26.
//



import SwiftUI
import SwiftData

struct AIInsightsView: View {

    @StateObject private var viewModel = AIInsightsViewModel()
    
    @Query(sort: \Expense.date, order: .reverse)
    private var expenses: [Expense]

    var body: some View {

        NavigationStack {

            ScrollView {

                VStack(spacing: 20) {

                    // MARK: Header

                    VStack(spacing: 8) {

                        Image(systemName: "sparkles")
                            .font(.system(size: 40))
                            .foregroundStyle(.purple)

                        Text("Your AI Finance Assistant")
                            .font(.title2.bold())

                        Text("Understand your spending with Gemini AI")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 10)

                    // MARK: Expense Summary

                    HStack {

                        VStack(alignment: .leading, spacing: 5) {

                            Text("Total Transactions")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            Text("\(expenses.count)")
                                .font(.title2.bold())
                        }

                        Spacer()

                        Image(systemName: "chart.bar.fill")
                            .font(.title)
                            .foregroundStyle(.blue)
                    }
                    .padding()
                    .background(.blue.opacity(0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 15))

                    // MARK: Generate Insights Button

                    Button {

                        Task {
                            await viewModel.generateInsights(
                                expenses: expenses
                            )
                        }

                    } label: {

                        HStack {

                            Image(systemName: "sparkles")

                            Text("Generate Spending Insights")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .foregroundStyle(.white)
                        .background(.purple.gradient)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .disabled(viewModel.isLoading || expenses.isEmpty)

                    // MARK: Custom Question

                    VStack(alignment: .leading, spacing: 12) {

                        Text("Ask Your Own Question")
                            .font(.headline)

                        TextField(
                            "Example: How can I save money?",
                            text: $viewModel.question,
                            axis: .vertical
                        )
                        .lineLimit(2...4)
                        .textFieldStyle(.roundedBorder)

                        Button {

                            Task {
                                await viewModel.askAI(expenses: expenses)
                            }

                        } label: {

                            HStack {

                                Image(systemName: "message.fill")

                                Text("Ask Gemini")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .foregroundStyle(.white)
                            .background(.blue)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .disabled(
                            viewModel.isLoading ||
                            viewModel.question.trimmingCharacters(
                                in: .whitespacesAndNewlines
                            ).isEmpty
                        )
                    }
                    .padding()
                    .background(.gray.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 15))

                    // MARK: Loading

                    if viewModel.isLoading {

                        ProgressView("Analyzing your expenses...")
                            .padding()
                    }

                    // MARK: AI Response

                    if !viewModel.response.isEmpty {

                        VStack(alignment: .leading, spacing: 12) {

                            Label(
                                "Gemini AI Insights",
                                systemImage: "sparkles"
                            )
                            .font(.headline)
                            .foregroundStyle(.purple)

                            Text(viewModel.response)
                                .frame(
                                    maxWidth: .infinity,
                                    alignment: .leading
                                )
                                .textSelection(.enabled)
                        }
                        .padding()
                        .background(.purple.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 15))
                    }

                    // MARK: Error Message

                    if let error = viewModel.errorMessage {

                        Text(error)
                            .font(.footnote)
                            .foregroundStyle(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    // MARK: Empty State

                    if expenses.isEmpty {

                        ContentUnavailableView(
                            "No Expenses Yet",
                            systemImage: "chart.pie",
                            description: Text(
                                "Add expenses to generate AI insights."
                            )
                        )
                    }
                }
                .padding()
            }
            .navigationTitle("AI Insights")
        }
    }
}
