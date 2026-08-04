//
//  CarbonReportGenerator.swift
//  Carbonuxis
//
//  Generates a professional one-page "Executive PDF" from a CarbonFootprintResult
//  using UIGraphicsPDFRenderer (native iOS PDF drawing — no third-party library).
//
//  Layout is hand-drawn with Core Graphics / Core Text via NSAttributedString,
//  matching the CarbonTokens visual language (dark data, but the PDF itself
//  renders on white/light paper since that's what prints and photocopies well —
//  reports are a different medium than the on-screen dashboard).
//

import UIKit

enum CarbonReportType: String, CaseIterable {
    case executive = "Executive PDF"
    case technical = "Technical Report"
    case audit     = "Audit Report"
    case esg       = "ESG Report"
}

enum CarbonReportGenerator {

    /// Currently implements the Executive summary. Technical / Audit / ESG
    /// share the same data model and can reuse these drawing primitives —
    /// they need longer, multi-page layouts (methodology appendix, evidence
    /// photos, ISO clause mapping) that go beyond a single page.
    static func generate(type: CarbonReportType, result: CarbonFootprintResult, personName: String? = nil) -> Data {
        switch type {
        case .executive:
            return generateExecutivePDF(result: result, personName: personName)
        case .technical, .audit, .esg:
            // Placeholder until built: same cover page, with a note.
            // Swap this for a dedicated multi-page generator per type.
            return generateExecutivePDF(result: result, personName: personName)
        }
    }

    // MARK: - Page geometry (A4)

    private static let pageWidth: CGFloat = 595.28
    private static let pageHeight: CGFloat = 841.89
    private static let margin: CGFloat = 44

    // MARK: - Palette (print-safe, not the dark app theme)

    private enum Ink {
        static let primary   = UIColor(red: 0.09, green: 0.12, blue: 0.11, alpha: 1)
        static let secondary = UIColor(red: 0.36, green: 0.42, blue: 0.40, alpha: 1)
        static let tertiary  = UIColor(red: 0.58, green: 0.63, blue: 0.61, alpha: 1)
        static let carbon    = UIColor(red: 0.24, green: 0.86, blue: 0.59, alpha: 1)
        static let carbonDim = UIColor(red: 0.16, green: 0.62, blue: 0.43, alpha: 1)
        static let hairline  = UIColor(red: 0.85, green: 0.87, blue: 0.86, alpha: 1)
        static let panelFill = UIColor(red: 0.97, green: 0.98, blue: 0.97, alpha: 1)
    }

    // MARK: - Executive PDF

    private static func generateExecutivePDF(result: CarbonFootprintResult, personName: String?) -> Data {
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)

        return renderer.pdfData { ctx in
            ctx.beginPage()
            var y = margin

            y = drawHeader(y: y, personName: personName)
            y = drawScoreAndGoalRow(y: y, result: result)
            y = drawSourcesTable(y: y, result: result)
            y = drawInsightBox(y: y, result: result)
            y = drawRoadmap(y: y, result: result)
            drawFooter()
        }
    }

    // MARK: - Sections

    private static func drawHeader(y startY: CGFloat, personName: String?) -> CGFloat {
        var y = startY

        draw("CARBONUXIS", x: margin, y: y, font: .systemFont(ofSize: 22, weight: .bold), color: Ink.primary)
        draw(dateFormatter.string(from: Date()), x: pageWidth - margin - 140, y: y + 4, width: 140,
             font: .monospacedSystemFont(ofSize: 10, weight: .medium), color: Ink.tertiary, alignment: .right)
        y += 28

        draw("Carbon Footprint Report", x: margin, y: y, font: .systemFont(ofSize: 13, weight: .medium), color: Ink.secondary)
        y += 18

        if let personName, !personName.isEmpty {
            draw("Prepared for \(personName)", x: margin, y: y, font: .systemFont(ofSize: 11), color: Ink.tertiary)
            y += 16
        }

        y += 6
        drawLine(y: y)
        y += 24
        return y
    }

    private static func drawScoreAndGoalRow(y startY: CGFloat, result: CarbonFootprintResult) -> CGFloat {
        var y = startY
        let contentWidth = pageWidth - margin * 2
        let colWidth = contentWidth / 4

        // Big score
        draw("\(result.score.value)", x: margin, y: y, width: colWidth,
             font: .monospacedSystemFont(ofSize: 34, weight: .bold), color: Ink.primary)
        draw("CARBON SCORE / 1000", x: margin, y: y + 42, width: colWidth,
             font: .systemFont(ofSize: 9, weight: .semibold), color: Ink.tertiary, tracking: 0.6)

        // Total footprint
        let col2X = margin + colWidth
        draw(String(format: "%.1f t", result.totalTons), x: col2X, y: y, width: colWidth,
             font: .monospacedSystemFont(ofSize: 34, weight: .bold), color: Ink.primary)
        draw("CO₂ / YEAR", x: col2X, y: y + 42, width: colWidth,
             font: .systemFont(ofSize: 9, weight: .semibold), color: Ink.tertiary, tracking: 0.6)

        // Target
        let col3X = margin + colWidth * 2
        draw(String(format: "%.1f t", result.goal.targetTons), x: col3X, y: y, width: colWidth,
             font: .monospacedSystemFont(ofSize: 34, weight: .bold), color: Ink.carbonDim)
        draw("\(result.goal.targetYear) TARGET", x: col3X, y: y + 42, width: colWidth,
             font: .systemFont(ofSize: 9, weight: .semibold), color: Ink.tertiary, tracking: 0.6)

        // Reduction %
        let col4X = margin + colWidth * 3
        draw("\(Int(result.goal.reductionPercent))%", x: col4X, y: y, width: colWidth,
             font: .monospacedSystemFont(ofSize: 34, weight: .bold), color: Ink.carbonDim)
        draw("REDUCTION GOAL", x: col4X, y: y + 42, width: colWidth,
             font: .systemFont(ofSize: 9, weight: .semibold), color: Ink.tertiary, tracking: 0.6)

        y += 70

        // Status pill + progress bar
        draw(result.score.status.rawValue, x: margin, y: y, font: .systemFont(ofSize: 10, weight: .bold), color: Ink.carbonDim)
        y += 16

        drawProgressBar(x: margin, y: y, width: contentWidth, progress: result.goal.progress)
        y += 28

        drawLine(y: y)
        y += 24
        return y
    }

    private static func drawSourcesTable(y startY: CGFloat, result: CarbonFootprintResult) -> CGFloat {
        var y = startY
        draw("EMISSION SOURCES", x: margin, y: y, font: .systemFont(ofSize: 11, weight: .bold), color: Ink.primary, tracking: 0.5)
        y += 20

        let contentWidth = pageWidth - margin * 2
        for source in result.sources {
            // bar background
            let barY = y + 4
            let barHeight: CGFloat = 8
            let ctx = UIGraphicsGetCurrentContext()
            ctx?.setFillColor(Ink.panelFill.cgColor)
            ctx?.fill(CGRect(x: margin + 130, y: barY, width: contentWidth - 130 - 50, height: barHeight))

            let fillWidth = (contentWidth - 130 - 50) * CGFloat(source.percent)
            ctx?.setFillColor(Ink.carbon.cgColor)
            ctx?.fill(CGRect(x: margin + 130, y: barY, width: fillWidth, height: barHeight))

            draw(source.name, x: margin, y: y, width: 126, font: .systemFont(ofSize: 11), color: Ink.secondary)
            draw("\(Int(source.percent * 100))%", x: pageWidth - margin - 44, y: y, width: 44,
                 font: .monospacedSystemFont(ofSize: 11, weight: .semibold), color: Ink.primary, alignment: .right)

            y += 22
        }

        y += 8
        drawLine(y: y)
        y += 24
        return y
    }

    private static func drawInsightBox(y startY: CGFloat, result: CarbonFootprintResult) -> CGFloat {
        var y = startY
        let contentWidth = pageWidth - margin * 2
        let boxHeight: CGFloat = 92

        let ctx = UIGraphicsGetCurrentContext()
        ctx?.setFillColor(Ink.panelFill.cgColor)
        let path = UIBezierPath(roundedRect: CGRect(x: margin, y: y, width: contentWidth, height: boxHeight), cornerRadius: 8)
        ctx?.addPath(path.cgPath)
        ctx?.fillPath()

        let pad: CGFloat = 16
        var innerY = y + pad
        draw("RECOMMENDED ACTION", x: margin + pad, y: innerY, font: .systemFont(ofSize: 9, weight: .bold), color: Ink.carbonDim, tracking: 0.5)
        innerY += 16

        draw(result.insight.headline, x: margin + pad, y: innerY, width: contentWidth - pad * 2,
             font: .systemFont(ofSize: 12, weight: .medium), color: Ink.primary)
        innerY += 18

        draw(result.insight.recommendation, x: margin + pad, y: innerY, width: contentWidth - pad * 2,
             font: .systemFont(ofSize: 11), color: Ink.secondary)
        innerY += 20

        let statColWidth = (contentWidth - pad * 2) / 3
        draw("Impact: -\(result.insight.impactKgCO2) kg/yr", x: margin + pad, y: innerY, width: statColWidth,
             font: .monospacedSystemFont(ofSize: 10, weight: .semibold), color: Ink.primary)
        draw("Saving: €\(result.insight.savingEUR)/yr", x: margin + pad + statColWidth, y: innerY, width: statColWidth,
             font: .monospacedSystemFont(ofSize: 10, weight: .semibold), color: Ink.primary)
        draw("ROI: \(result.insight.roiMonths) mo", x: margin + pad + statColWidth * 2, y: innerY, width: statColWidth,
             font: .monospacedSystemFont(ofSize: 10, weight: .semibold), color: Ink.primary)

        y += boxHeight + 24
        return y
    }

    private static func drawRoadmap(y startY: CGFloat, result: CarbonFootprintResult) -> CGFloat {
        var y = startY
        draw("REDUCTION ROADMAP", x: margin, y: y, font: .systemFont(ofSize: 11, weight: .bold), color: Ink.primary, tracking: 0.5)
        y += 20

        for yearBlock in result.roadmap {
            draw(String(yearBlock.year), x: margin, y: y, font: .monospacedSystemFont(ofSize: 11, weight: .bold), color: Ink.primary)
            y += 16
            for item in yearBlock.items {
                let mark = item.isComplete ? "✓" : "○"
                let color = item.isComplete ? Ink.carbonDim : Ink.secondary
                draw("\(mark)  \(item.title)", x: margin + 12, y: y, width: pageWidth - margin * 2 - 12,
                     font: .systemFont(ofSize: 10.5), color: color)
                y += 15
            }
            y += 6
        }
        return y
    }

    private static func drawFooter() {
        let footerY = pageHeight - margin - 26
        drawLine(y: footerY)
        draw(
            "Estimates based on typical regional emission factors, not a certified carbon-accounting audit. Generated by Carbonuxis.",
            x: margin, y: footerY + 8, width: pageWidth - margin * 2,
            font: .systemFont(ofSize: 7.5), color: Ink.tertiary
        )
    }

    // MARK: - Draw primitives

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMM d, yyyy"
        return f
    }()

    private static func draw(
        _ text: String, x: CGFloat, y: CGFloat, width: CGFloat = 500,
        font: UIFont, color: UIColor, alignment: NSTextAlignment = .left, tracking: CGFloat = 0
    ) {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = alignment
        var attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: color,
            .paragraphStyle: paragraph,
        ]
        if tracking != 0 { attributes[.kern] = tracking }
        let attributed = NSAttributedString(string: text, attributes: attributes)
        attributed.draw(in: CGRect(x: x, y: y, width: width, height: 200))
    }

    private static func drawLine(y: CGFloat) {
        let ctx = UIGraphicsGetCurrentContext()
        ctx?.setStrokeColor(Ink.hairline.cgColor)
        ctx?.setLineWidth(0.75)
        ctx?.move(to: CGPoint(x: margin, y: y))
        ctx?.addLine(to: CGPoint(x: pageWidth - margin, y: y))
        ctx?.strokePath()
    }

    private static func drawProgressBar(x: CGFloat, y: CGFloat, width: CGFloat, progress: Double) {
        let ctx = UIGraphicsGetCurrentContext()
        let height: CGFloat = 6
        ctx?.setFillColor(Ink.panelFill.cgColor)
        ctx?.fill(CGRect(x: x, y: y, width: width, height: height))
        ctx?.setFillColor(Ink.carbon.cgColor)
        ctx?.fill(CGRect(x: x, y: y, width: width * CGFloat(progress), height: height))
    }
}
