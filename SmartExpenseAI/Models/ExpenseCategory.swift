//
//  ExpenseCategory.swift
//  SmartExpenseAI
//
//  Created by Ankush Gupta on 05/12/26.
//



import Foundation

enum ExpenseCategory: String, CaseIterable, Identifiable {
    case food = "Food"
    case shopping = "Shopping"
    case travel = "Travel"
    case bills = "Bills"
    case health = "Health"
    case entertainment = "Entertainment"
    case other = "Other"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .food: return "fork.knife"
        case .shopping: return "bag"
        case .travel: return "car"
        case .bills: return "doc.text"
        case .health: return "heart"
        case .entertainment: return "film"
        case .other: return "ellipsis"
        }
    }
}
