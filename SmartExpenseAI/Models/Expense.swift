//
//  Expense.swift
//  SmartExpenseAI
//
//  Created by Ankush Gupta on 05/12/26.
//



import Foundation
import SwiftData

@Model
final class Expense {

    var id: UUID
    var title: String
    var amount: Double
    var category: String
    var date: Date
    var notes: String
    var recurringTransactionID: String?
    init(
        title: String,
        amount: Double,
        category: String,
        date: Date = .now,
        notes: String = "",
        recurringTransactionID: String? = nil
    ) {
        self.id = UUID()
        self.title = title
        self.amount = amount
        self.category = category
        self.date = date
        self.notes = notes
        self.recurringTransactionID = recurringTransactionID
    }
}
