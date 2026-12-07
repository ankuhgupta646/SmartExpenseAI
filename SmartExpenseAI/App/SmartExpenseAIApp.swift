//
//  SmartExpenseAIApp.swift
//  SmartExpenseAI
//
//  Created by Ankush Gupta on 05/12/26.
//

import SwiftUI
import SwiftData

@main
struct SmartExpenseAIApp: App {
   
    var body: some Scene {
        WindowGroup {

            TabView {

                DashboardView()
                    .tabItem {
                        Label("Home", systemImage: "house")
                    }

                BudgetView()
                    .tabItem {
                        Label("Budget", systemImage: "chart.pie")
                    }
                MonthlyReportView()
                    .tabItem {
                        Label("Reports", systemImage: "doc.text")
                    }
                RecurringExpenseView()
                    .tabItem {
                        Label("Recurring", systemImage: "repeat")
                    }
                ExpenseHistoryView()
                    .tabItem {
                        Label("History", systemImage: "clock")
                    }
                AIInsightsView()
                    .tabItem {
                        Label("AI Assistant", systemImage: "sparkles")
                    }
                
            }        }
        .modelContainer(for: [
            Expense.self,
            Budget.self,
            RecurringExpense.self
        ])
    }
}
 
