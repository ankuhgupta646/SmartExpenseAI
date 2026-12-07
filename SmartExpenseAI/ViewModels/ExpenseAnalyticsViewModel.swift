//
//  ExpenseAnalyticsViewModel.swift
//  SmartExpenseAI
//
//  Created by Ankush Gupta on 07/12/26.
//

import Foundation
import SwiftUI

struct CategoryExpense: Identifiable {
    var id: String { category }
    let category: String
    let amount: Double
}
struct DailyExpense: Identifiable {
    var id: Date { date }
    let date: Date
    let amount: Double
}



@Observable
final class ExpenseAnalyticsViewModel {
    
    func categoryBreakdown(
        expenses: [Expense]
    ) -> [CategoryExpense] {
        
        let grouped = Dictionary(
            grouping: expenses,
            by: { $0.category }
        )
        
        return grouped.map { category, items in
            CategoryExpense(
                category: category,
                amount: items.reduce(0) {
                    $0 + $1.amount
                }
            )
        }
        .sorted { $0.amount > $1.amount }
    }
    
    func currentMonthTotal(
        expenses: [Expense]
    ) -> Double {
        
        let calendar = Calendar.current
        
        return expenses
            .filter {
                calendar.isDate(
                    $0.date,
                    equalTo: .now,
                    toGranularity: .month
                )
            }
            .reduce(0) { $0 + $1.amount }
    }
    
    func highestSpendingCategory(
        expenses: [Expense]
    ) -> String {
        
        categoryBreakdown(expenses: expenses)
            .first?.category ?? "No expenses"
    }
    func weeklyBreakdown(expenses: [Expense]) -> [DailyExpense] {
        
        let calendar = Calendar.current
        
        guard let weekInterval = calendar.dateInterval(
            of: .weekOfYear,
            for: .now
        ) else {
            return []
        }
        
        return (0..<7).compactMap { day in
            
            guard let date = calendar.date(
                byAdding: .day,
                value: day,
                to: weekInterval.start
            ) else {
                return nil
            }
            
            let total = expenses
                .filter {
                    calendar.isDate($0.date, inSameDayAs: date)
                }
                .reduce(0) {
                    $0 + $1.amount
                }
            
            return DailyExpense(
                date: date,
                amount: total
            )
        }
    }
    
    func dailySpendingLast7Days(expenses: [Expense]) -> [DailyExpense] {

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)

        return (-6...0).compactMap { offset in

            guard let date = calendar.date(
                byAdding: .day,
                value: offset,
                to: today
            ) else {
                return nil
            }

            let amount = expenses
                .filter {
                    calendar.isDate($0.date, inSameDayAs: date)
                }
                .reduce(0) {
                    $0 + $1.amount
                }

            return DailyExpense(
                date: date,
                amount: amount
            )
        }
    }

}
