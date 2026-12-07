//
//  RecurringExpense.swift
//  SmartExpenseAI
//
//  Created by Ankush Gupta on 06/12/26.
//



import Foundation
import SwiftData

@Model
final class RecurringExpense {

    var id: UUID
    var title: String
    var amount: Double
    var category: String
    var frequency: String
    var nextDueDate: Date
    var isActive: Bool
    var lastProcessedDueDate: Date?
    var notificationID: String
    init(
        title: String,
        amount: Double,
        category: String,
        frequency: String,
        nextDueDate: Date,
        isActive: Bool = true
    ) {
        self.id = UUID()
        self.title = title
        self.amount = amount
        self.category = category
        self.frequency = frequency
        self.nextDueDate = nextDueDate
        self.isActive = isActive
        self.lastProcessedDueDate = nil
        self.notificationID = UUID().uuidString
    }
}
