//
//  AIInsightsViewModel.swift
//  SmartExpenseAI
//
//  Created by Ankush Gupta on 05/12/26.
//



import Foundation
import SwiftUI

@MainActor
final class AIInsightsViewModel: ObservableObject {

    @Published var question = ""
    @Published var response = ""
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let geminiService = GeminiService()

    // MARK: - Automatic Expense Insights

    func generateInsights(expenses: [Expense]) async {

        let prompt = createExpensePrompt(
            expenses: expenses,
            question: """
            Analyze my overall spending habits.

            1. Give me a spending summary.
            2. Identify my highest spending category.
            3. Highlight unusual or frequent spending patterns.
            4. Give me three practical money-saving suggestions.
            """
        )

        await generate(prompt: prompt)
    }

    // MARK: - Custom AI Questions

    func askAI(expenses: [Expense]) async {

        let userQuestion = question.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !userQuestion.isEmpty else {
            return
        }

        let prompt = createExpensePrompt(
            expenses: expenses,
            question: userQuestion
        )

        await generate(prompt: prompt)
    }

    // MARK: - Create Expense Prompt

    private func createExpensePrompt(
        expenses: [Expense],
        question: String
    ) -> String {

        let total = expenses.reduce(0) {
            $0 + $1.amount
        }

        let categoryGroups = Dictionary(
            grouping: expenses,
            by: { $0.category }
        )

        let categorySummary = categoryGroups.map { category, items in

            let amount = items.reduce(0) {
                $0 + $1.amount
            }

            return """
            \(category): ₹\(String(format: "%.2f", amount))
            """
        }
        .sorted()
        .joined(separator: "\n")

        let transactionDetails = expenses
            .sorted { $0.date > $1.date }
            .prefix(100)
            .map { expense in

                """
                Title: \(expense.title)
                Amount: ₹\(String(format: "%.2f", expense.amount))
                Category: \(expense.category)
                Date: \(expense.date.formatted(date: .abbreviated, time: .omitted))
                """
            }
            .joined(separator: "\n\n")

        return """
        You are a personal finance assistant.

        Answer the user's question using the expense data below.

        TOTAL EXPENSES: ₹\(String(format: "%.2f", total))

        CATEGORY-WISE EXPENSES:
        \(categorySummary)

        TRANSACTION DETAILS:
        \(transactionDetails)

        USER QUESTION:
        \(question)

        INSTRUCTIONS:
        - Use Indian Rupees.
        - Base answers on the provided data.
        - Never invent transactions or amounts.
        - If the data is insufficient, clearly explain that.
        - For date-based questions, use the transaction dates.
        - Give practical and easy-to-understand answers.
        - Keep the response concise.
        """
    }

    // MARK: - Common Gemini Request

    private func generate(prompt: String) async {

        isLoading = true
        errorMessage = nil
        response = ""

        defer {
            isLoading = false
        }

        do {

            response = try await geminiService.generateResponse(
                prompt: prompt
            )

        } catch {

            errorMessage = error.localizedDescription
        }
    }
}
