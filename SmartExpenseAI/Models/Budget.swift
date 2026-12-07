//
//  Budget.swift
//  SmartExpenseAI
//
//  Created by Ankush Gupta on 06/12/26.
//



import Foundation
import SwiftData

@Model
final class Budget {

    var id: UUID
    var category: String
    var monthlyLimit: Double
    var month: Date

    init(
        category: String,
        monthlyLimit: Double,
        month: Date = .now
    ) {
        self.id = UUID()
        self.category = category
        self.monthlyLimit = monthlyLimit
        self.month = Calendar.current.date(
            from: Calendar.current.dateComponents(
                [.year, .month],
                from: month
            )
        ) ?? month
    }
}
