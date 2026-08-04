//
//  CarbonReportGenerator.swift
//  Carbonuxis
//
//  Generates a professional one-page PDF report per pillar, using
//  UIGraphicsPDFRenderer (native iOS PDF drawing - no third-party library).
//  Every report carries a unique verification code and a QR code pointing
//  to the ENODEUS Verify portal, matching the ENODEUS Reports pattern.
//

import UIKit
import CoreImage.CIFilterBuiltins

enum CarbonReportGenerator {

    // MARK: - Public entry points (one per pillar)

    static func generateCarbonReport(result: CarbonFootprintResult, personName: String? = nil, photoData: Data? = nil) -> (data: Data, verification: ReportVerification) {
        let verification = CarbonReportVerificationGenerator.generate(module: .carbon)
        let data = renderCarbonPDF(result: result, personName: personName, photoData: photoData, verification: verification)
        return (data, verification)
    }

    static func generateWaterReport(result: WaterFootprintResult, personName: String? = nil, photoData: Data? = nil) -> (data: Data, verification: ReportVerification) {
        let verification = CarbonReportVerificationGenerator.generate(module: .water)
        let data = renderWaterPDF(result: result, personName: personName, photoData: photoData, verification: verification)
        return (data, verification)
    }

    static func generateWasteReport(result: WasteFootprintResult, personName: String? = nil, photoData: Data? = nil) -> (data: Data, verification: ReportVerification) {
        let verification = CarbonReportVerificationGenerator.generate(module: .waste)
        let data = renderWastePDF(result: result, personName: personName, photoData: photoData, verification: verification)
        return (data, verification)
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

    // MARK: - Carbon report

    private static func renderCarbonPDF(result: CarbonFootprintResult, personName: String?, photoData: Data?, verification: ReportVerification) -> Data {
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)

        return renderer.pdfData { ctx in
            ctx.beginPage()
            var y = margin

            y = drawHeader(y: y, title: "Carbon Footprint Report", personName: personName, photoData: photoData)

            let contentWidth = pageWidth - margin * 2
            let colWidth = contentWidth / 4
            draw("\(result.score.value)", x: margin, y: y, width: colWidth, font: .monospacedSystemFont(ofSize: 34, weight: .bold), color: Ink.primary)
            draw("CARBON SCORE / 1000", x: margin, y: y + 42, width: colWidth, font: .systemFont(ofSize: 9, weight: .semibold), color: Ink.tertiary, tracking: 0.6)

            let col2X = margin + colWidth
            draw(String(format: "%.1f t", result.totalTons), x: col2X, y: y, width: colWidth, font: .monospacedSystemFont(ofSize: 34, weight: .bold), color: Ink.primary)
            draw("CO2 / YEAR", x: col2X, y: y + 42, width: colWidth, font: .systemFont(ofSize: 9, weight: .semibold), color: Ink.tertiary, tracking: 0.6)

            let col3X = margin + colWidth * 2
            draw(String(format: "%.1f t", result.goal.targetTons), x: col3X, y: y, width: colWidth, font: .monospacedSystemFont(ofSize: 34, weight: .bold), color: Ink.carbonDim)
            draw("\(result.goal.targetYear) TARGET", x: col3X, y: y + 42, width: colWidth, font: .systemFont(ofSize: 9, weight: .semibold), color: Ink.tertiary, tracking: 0.6)

            let col4X = margin + colWidth * 3
            draw("\(Int(result.goal.reductionPercent))%", x: col4X, y: y, width: colWidth, font: .monospacedSystemFont(ofSize: 34, weight: .bold), color: Ink.carbonDim)
            draw("REDUCTION GOAL", x: col4X, y: y + 42, width: colWidth, font: .systemFont(ofSize: 9, weight: .semibold), color: Ink.tertiary, tracking: 0.6)

            y += 70
            draw(result.score.status.rawValue, x: margin, y: y, font: .systemFont(ofSize: 10, weight: .bold), color: Ink.carbonDim)
            y += 16
            drawProgressBar(x: margin, y: y, width: contentWidth, progress: result.goal.progress, color: Ink.carbon)
            y += 28
            drawLine(y: y)
            y += 24

            y = drawSourcesSection(y: y, title: "EMISSION SOURCES", sources: result.sources)
            y = drawInsightBox(y: y, insight: result.insight, showStats: true)
            y = drawRoadmap(y: y, roadmap: result.roadmap)

            drawVerificationFooter(verification: verification, pdfContext: ctx)
        }
    }

    // MARK: - Water report

    private static func renderWaterPDF(result: WaterFootprintResult, personName: String?, photoData: Data?, verification: ReportVerification) -> Data {
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)

        return renderer.pdfData { ctx in
            ctx.beginPage()
            var y = margin

            y = drawHeader(y: y, title: "Water Footprint Report", personName: personName, photoData: photoData)

            let contentWidth = pageWidth - margin * 2
            let colWidth = contentWidth / 3
            draw("\(result.score.value)", x: margin, y: y, width: colWidth, font: .monospacedSystemFont(ofSize: 34, weight: .bold), color: Ink.primary)
            draw("WATER SCORE / 1000", x: margin, y: y + 42, width: colWidth, font: .systemFont(ofSize: 9, weight: .semibold), color: Ink.tertiary, tracking: 0.6)

            let col2X = margin + colWidth
            draw("\(Int(result.totalLitersPerDay))", x: col2X, y: y, width: colWidth, font: .monospacedSystemFont(ofSize: 34, weight: .bold), color: Ink.primary)
            draw("LITERS / DAY", x: col2X, y: y + 42, width: colWidth, font: .systemFont(ofSize: 9, weight: .semibold), color: Ink.tertiary, tracking: 0.6)

            let col3X = margin + colWidth * 2
            draw(String(format: "%.1f L", result.hydrationTargetLiters), x: col3X, y: y, width: colWidth, font: .monospacedSystemFont(ofSize: 34, weight: .bold), color: Ink.carbonDim)
            draw("HYDRATION TARGET", x: col3X, y: y + 42, width: colWidth, font: .systemFont(ofSize: 9, weight: .semibold), color: Ink.tertiary, tracking: 0.6)

            y += 70
            draw(result.score.status.rawValue, x: margin, y: y, font: .systemFont(ofSize: 10, weight: .bold), color: Ink.carbonDim)
            y += 16
            draw("Average reference: \(Int(result.averageLitersPerDay)) liters/day", x: margin, y: y, font: .systemFont(ofSize: 10), color: Ink.secondary)
            y += 20
            drawLine(y: y)
            y += 24

            y = drawSourcesSection(y: y, title: "WATER SOURCES", sources: result.sources)
            y = drawInsightBox(y: y, insight: result.insight, showStats: false)
            y = drawRoadmap(y: y, roadmap: result.roadmap)

            drawVerificationFooter(verification: verification, pdfContext: ctx)
        }
    }

    // MARK: - Waste report

    private static func renderWastePDF(result: WasteFootprintResult, personName: String?, photoData: Data?, verification: ReportVerification) -> Data {
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)

        return renderer.pdfData { ctx in
            ctx.beginPage()
            var y = margin

            y = drawHeader(y: y, title: "Waste Footprint Report", personName: personName, photoData: photoData)

            let contentWidth = pageWidth - margin * 2
            let colWidth = contentWidth / 3
            draw("\(result.score.value)", x: margin, y: y, width: colWidth, font: .monospacedSystemFont(ofSize: 34, weight: .bold), color: Ink.primary)
            draw("WASTE SCORE / 1000", x: margin, y: y + 42, width: colWidth, font: .systemFont(ofSize: 9, weight: .semibold), color: Ink.tertiary, tracking: 0.6)

            let col2X = margin + colWidth
            draw(String(format: "%.1f kg", result.landfillKgPerMonth), x: col2X, y: y, width: colWidth, font: .monospacedSystemFont(ofSize: 34, weight: .bold), color: Ink.primary)
            draw("LANDFILL / MONTH", x: col2X, y: y + 42, width: colWidth, font: .systemFont(ofSize: 9, weight: .semibold), color: Ink.tertiary, tracking: 0.6)

            let col3X = margin + colWidth * 2
            draw("\(Int(result.diversionRatePercent))%", x: col3X, y: y, width: colWidth, font: .monospacedSystemFont(ofSize: 34, weight: .bold), color: Ink.carbonDim)
            draw("DIVERSION RATE", x: col3X, y: y + 42, width: colWidth, font: .systemFont(ofSize: 9, weight: .semibold), color: Ink.tertiary, tracking: 0.6)

            y += 70
            draw(result.score.status.rawValue, x: margin, y: y, font: .systemFont(ofSize: 10, weight: .bold), color: Ink.carbonDim)
            y += 20
            drawProgressBar(x: margin, y: y, width: contentWidth, progress: result.diversionRatePercent / 100, color: Ink.carbon)
            y += 28
            drawLine(y: y)
            y += 24

            y = drawSourcesSection(y: y, title: "WASTE SOURCES", sources: result.sources)
            y = drawInsightBox(y: y, insight: result.insight, showStats: false)
            y = drawRoadmap(y: y, roadmap: result.roadmap)

            drawVerificationFooter(verification: verification, pdfContext: ctx)
        }
    }

    // MARK: - Shared sections

    private static func drawHeader(y startY: CGFloat, title: String, personName: String?, photoData: Data?) -> CGFloat {
        var y = startY
        draw("CARBONUXIS", x: margin, y: y, font: .systemFont(ofSize: 22, weight: .bold), color: Ink.primary)
        draw(dateFormatter.string(from: Date()), x: pageWidth - margin - 140, y: y + 4, width: 140,
             font: .monospacedSystemFont(ofSize: 10, weight: .medium), color: Ink.tertiary, alignment: .right)
        y += 28
        draw(title, x: margin, y: y, font: .systemFont(ofSize: 13, weight: .medium), color: Ink.secondary)
        y += 18
        if let personName, !personName.isEmpty {
            let avatarSize: CGFloat = 22
            var textX = margin
            if let photoData, let avatarImage = UIImage(data: photoData) {
                drawCircularAvatar(avatarImage, x: margin, y: y - 3, size: avatarSize)
                textX = margin + avatarSize + 8
            }
            draw("Prepared for \(personName)", x: textX, y: y, font: .systemFont(ofSize: 11), color: Ink.tertiary)
            y += avatarSize > 16 ? avatarSize - 2 : 16
        }
        y += 6
        drawLine(y: y)
        y += 24
        return y
    }

    private static func drawCircularAvatar(_ image: UIImage, x: CGFloat, y: CGFloat, size: CGFloat) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        ctx.saveGState()
        let rect = CGRect(x: x, y: y, width: size, height: size)
        UIBezierPath(ovalIn: rect).addClip()
        image.draw(in: rect)
        ctx.restoreGState()
    }

    private static func drawSourcesSection(y startY: CGFloat, title: String, sources: [CarbonSource]) -> CGFloat {
        var y = startY
        draw(title, x: margin, y: y, font: .systemFont(ofSize: 11, weight: .bold), color: Ink.primary, tracking: 0.5)
        y += 20

        let contentWidth = pageWidth - margin * 2
        for source in sources {
            let barY = y + 4
            let barHeight: CGFloat = 8
            let ctx = UIGraphicsGetCurrentContext()
            ctx?.setFillColor(Ink.panelFill.cgColor)
            ctx?.fill(CGRect(x: margin + 150, y: barY, width: contentWidth - 150 - 50, height: barHeight))
            let fillWidth = (contentWidth - 150 - 50) * CGFloat(source.percent)
            ctx?.setFillColor(Ink.carbon.cgColor)
            ctx?.fill(CGRect(x: margin + 150, y: barY, width: fillWidth, height: barHeight))

            draw(source.name, x: margin, y: y, width: 146, font: .systemFont(ofSize: 11), color: Ink.secondary)
            draw("\(Int(source.percent * 100))%", x: pageWidth - margin - 44, y: y, width: 44,
                 font: .monospacedSystemFont(ofSize: 11, weight: .semibold), color: Ink.primary, alignment: .right)
            y += 20
        }
        y += 8
        drawLine(y: y)
        y += 24
        return y
    }

    private static func drawInsightBox(y startY: CGFloat, insight: AIInsight, showStats: Bool) -> CGFloat {
        var y = startY
        let contentWidth = pageWidth - margin * 2
        let pad: CGFloat = 16
        let textWidth = contentWidth - pad * 2

        let headlineFont = UIFont.systemFont(ofSize: 12, weight: .medium)
        let recFont = UIFont.systemFont(ofSize: 11)
        let headlineHeight = textHeight(insight.headline, font: headlineFont, width: textWidth)
        let recHeight = textHeight(insight.recommendation, font: recFont, width: textWidth)

        let labelHeight: CGFloat = 12
        let statsHeight: CGFloat = showStats ? 20 : 0
        let spacing: CGFloat = 8
        let boxHeight = pad + labelHeight + spacing + headlineHeight + spacing + recHeight
            + (showStats ? spacing + statsHeight : 0) + pad

        let ctx = UIGraphicsGetCurrentContext()
        ctx?.setFillColor(Ink.panelFill.cgColor)
        let path = UIBezierPath(roundedRect: CGRect(x: margin, y: y, width: contentWidth, height: boxHeight), cornerRadius: 8)
        ctx?.addPath(path.cgPath)
        ctx?.fillPath()

        var innerY = y + pad
        draw("RECOMMENDED ACTION", x: margin + pad, y: innerY, font: .systemFont(ofSize: 9, weight: .bold), color: Ink.carbonDim, tracking: 0.5)
        innerY += labelHeight + spacing
        draw(insight.headline, x: margin + pad, y: innerY, width: textWidth, font: headlineFont, color: Ink.primary)
        innerY += headlineHeight + spacing
        draw(insight.recommendation, x: margin + pad, y: innerY, width: textWidth, font: recFont, color: Ink.secondary)
        innerY += recHeight

        if showStats {
            innerY += spacing
            let statColWidth = textWidth / 3
            draw("Impact: -\(insight.impactKgCO2) kg/yr", x: margin + pad, y: innerY, width: statColWidth, font: .monospacedSystemFont(ofSize: 10, weight: .semibold), color: Ink.primary)
            draw("Saving: EUR \(insight.savingEUR)/yr", x: margin + pad + statColWidth, y: innerY, width: statColWidth, font: .monospacedSystemFont(ofSize: 10, weight: .semibold), color: Ink.primary)
            draw("ROI: \(insight.roiMonths) mo", x: margin + pad + statColWidth * 2, y: innerY, width: statColWidth, font: .monospacedSystemFont(ofSize: 10, weight: .semibold), color: Ink.primary)
        }

        y += boxHeight + 24
        return y
    }

    private static func textHeight(_ text: String, font: UIFont, width: CGFloat) -> CGFloat {
        let attributed = NSAttributedString(string: text, attributes: [.font: font])
        let bounds = attributed.boundingRect(
            with: CGSize(width: width, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            context: nil
        )
        return ceil(bounds.height)
    }

    private static func drawRoadmap(y startY: CGFloat, roadmap: [RoadmapYear]) -> CGFloat {
        var y = startY
        draw("REDUCTION ROADMAP", x: margin, y: y, font: .systemFont(ofSize: 11, weight: .bold), color: Ink.primary, tracking: 0.5)
        y += 20
        for yearBlock in roadmap {
            draw(String(yearBlock.year), x: margin, y: y, font: .monospacedSystemFont(ofSize: 11, weight: .bold), color: Ink.primary)
            y += 16
            for item in yearBlock.items {
                let mark = item.isComplete ? "DONE" : "TODO"
                let color = item.isComplete ? Ink.carbonDim : Ink.secondary
                draw("\(mark)  \(item.title)", x: margin + 12, y: y, width: pageWidth - margin * 2 - 12, font: .systemFont(ofSize: 10.5), color: color)
                y += 15
            }
            y += 6
        }
        return y
    }

    // MARK: - Verification footer (code + QR, matches ENODEUS Reports pattern)

    private static func drawVerificationFooter(verification: ReportVerification, pdfContext: UIGraphicsPDFRendererContext) {
        let footerY = pageHeight - margin - 60
        drawLine(y: footerY)

        let qrSize: CGFloat = 46
        if let qr = qrCodeImage(from: verification.verifyURLString, sizePoints: qrSize) {
            qr.draw(in: CGRect(x: margin, y: footerY + 10, width: qrSize, height: qrSize))
        }

        let textX = margin + qrSize + 14
        draw("VERIFICATION CODE", x: textX, y: footerY + 10, font: .systemFont(ofSize: 8, weight: .bold), color: Ink.tertiary, tracking: 0.5)
        draw(verification.code, x: textX, y: footerY + 20, font: .monospacedSystemFont(ofSize: 13, weight: .bold), color: Ink.primary)

        let verifyLinkY = footerY + 38
        draw("Verify at www.enodeus.ch/verify.html", x: textX, y: verifyLinkY, font: .systemFont(ofSize: 8.5), color: Ink.carbonDim)
        if let verifyURL = URL(string: verification.verifyURLString) {
            let verifyLinkRect = CGRect(x: textX, y: verifyLinkY, width: 200, height: 12)
            CGPDFContextSetURLForRect(pdfContext.cgContext, verifyURL as CFURL, verifyLinkRect)
            let qrRect = CGRect(x: margin, y: footerY + 10, width: qrSize, height: qrSize)
            CGPDFContextSetURLForRect(pdfContext.cgContext, verifyURL as CFURL, qrRect)
        }

        let disclaimerY = pageHeight - margin - 6
        draw(
            "Estimates based on typical regional emission factors, not a certified audit.",
            x: margin, y: disclaimerY, width: pageWidth - margin * 2,
            font: .systemFont(ofSize: 7), color: Ink.tertiary
        )

        let siteLineY = disclaimerY + 11
        draw("Generated by Carbonuxis - a product of ", x: margin, y: siteLineY, width: 220,
             font: .systemFont(ofSize: 7), color: Ink.tertiary)
        draw("enodeus.ch", x: margin + 148, y: siteLineY, width: 80,
             font: .systemFont(ofSize: 7, weight: .semibold), color: Ink.carbonDim)
        if let homeURL = URL(string: "https://www.enodeus.ch") {
            let homeRect = CGRect(x: margin + 148, y: siteLineY, width: 60, height: 10)
            CGPDFContextSetURLForRect(pdfContext.cgContext, homeURL as CFURL, homeRect)
        }
    }

    private static func qrCodeImage(from string: String, sizePoints: CGFloat) -> UIImage? {
        let context = CIContext()
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(string.utf8)
        filter.correctionLevel = "M"
        guard let outputImage = filter.outputImage else { return nil }
        let scale = sizePoints / outputImage.extent.width
        let transformed = outputImage.transformed(by: CGAffineTransform(scaleX: scale, y: scale))
        guard let cgImage = context.createCGImage(transformed, from: transformed.extent) else { return nil }
        return UIImage(cgImage: cgImage)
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

    private static func drawProgressBar(x: CGFloat, y: CGFloat, width: CGFloat, progress: Double, color: UIColor) {
        let ctx = UIGraphicsGetCurrentContext()
        let height: CGFloat = 6
        ctx?.setFillColor(Ink.panelFill.cgColor)
        ctx?.fill(CGRect(x: x, y: y, width: width, height: height))
        ctx?.setFillColor(color.cgColor)
        ctx?.fill(CGRect(x: x, y: y, width: width * CGFloat(max(0, min(1, progress))), height: height))
    }
}
