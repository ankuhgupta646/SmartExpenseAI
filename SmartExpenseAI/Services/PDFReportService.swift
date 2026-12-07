//
//  PDFReportService.swift
//  SmartExpenseAI
//
//  Created by Ankush Gupta on 06/12/26.
//



import Foundation
import UIKit

final class PDFReportService {

    func generateMonthlyReport(
        currentTotal: Double,
        previousTotal: Double,
        categoryReports: [MonthlyCategoryReport],
        highestCategory: String
    ) throws -> URL {

        let pageRect = CGRect(
            x: 0,
            y: 0,
            width: 595,
            height: 842
        )

        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)

        let data = renderer.pdfData { context in

            context.beginPage()

            let titleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 26)
            ]

            let headingAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 17)
            ]

            let normalAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 13)
            ]

            var y: CGFloat = 50

            func drawText(
                _ text: String,
                attributes: [NSAttributedString.Key: Any]
            ) {
                text.draw(
                    at: CGPoint(x: 40, y: y),
                    withAttributes: attributes
                )
                y += 30
            }

            drawText("SmartExpenseAI Report", attributes: titleAttributes)

            drawText(
                "Generated: \(Date.now.formatted(date: .long, time: .omitted))",
                attributes: normalAttributes
            )

            y += 20

            drawText("Monthly Summary", attributes: headingAttributes)

            drawText(
                "Current Month: \(currentTotal.formatted(.currency(code: "INR")))",
                attributes: normalAttributes
            )

            drawText(
                "Previous Month: \(previousTotal.formatted(.currency(code: "INR")))",
                attributes: normalAttributes
            )

            y += 20

            drawText("Category Breakdown", attributes: headingAttributes)

            for item in categoryReports {
                drawText(
                    "\(item.category): \(item.amount.formatted(.currency(code: "INR")))",
                    attributes: normalAttributes
                )
            }

            y += 20

            drawText("Highest Spending Category", attributes: headingAttributes)

            drawText(highestCategory, attributes: normalAttributes)
        }

        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("MonthlyExpenseReport.pdf")

        try data.write(to: fileURL, options: .atomic)

        return fileURL
    }
}
