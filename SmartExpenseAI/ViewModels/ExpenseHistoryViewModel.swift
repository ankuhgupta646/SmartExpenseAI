//
//  ExpenseHistoryViewModel.swift
//  SmartExpenseAI
//
//  Created by Ankush Gupta on 07/12/26.
//



import Foundation
import Observation



@Observable
final class ExpenseHistoryViewModel {

    var searchText = ""
    var selectedCategory = "All"
    var sortNewestFirst = true

    var selectedDateFilter = "All Time"
    var startDate = Calendar.current.date(
        byAdding: .day, value: -30, to: .now
    ) ?? .now
    var endDate = Date.now

    let categories = [
        "All", "Food", "Shopping", "Travel",
        "Bills", "Health", "Entertainment", "Other"
    ]

    let dateFilters = [
        "All Time", "Today", "This Week",
        "This Month", "Custom"
    ]

    func filteredExpenses(expenses: [Expense]) -> [Expense] {

        var result = expenses
        let calendar = Calendar.current

        // Search
        if !searchText.isEmpty {
            result = result.filter {
                $0.title.localizedCaseInsensitiveContains(searchText)
            }
        }

        // Category
        if selectedCategory != "All" {
            result = result.filter {
                $0.category == selectedCategory
            }
        }

        // Date filter
        switch selectedDateFilter {

        case "Today":
            result = result.filter {
                calendar.isDateInToday($0.date)
            }

        case "This Week":
            if let interval = calendar.dateInterval(
                of: .weekOfYear, for: .now
            ) {
                result = result.filter {
                    interval.contains($0.date)
                }
            }

        case "This Month":
            result = result.filter {
                calendar.isDate(
                    $0.date, equalTo: .now, toGranularity: .month
                )
            }

        case "Custom":
            let start = calendar.startOfDay(for: startDate)
            let end = calendar.date(
                byAdding: .day,
                value: 1,
                to: calendar.startOfDay(for: endDate)
            ) ?? endDate

            result = result.filter {
                $0.date >= start && $0.date < end
            }

        default:
            break
        }

        // Sorting
        result.sort {
            sortNewestFirst
                ? $0.date > $1.date
                : $0.date < $1.date
        }

        return result
    }
}
