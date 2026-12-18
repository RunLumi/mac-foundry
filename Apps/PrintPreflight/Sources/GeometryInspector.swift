import SwiftUI
import FoundryDocuments

/// Pure layout for the page-box diagram: scales the boxes into a canvas, top-left origin, aspect kept.
enum GeometryDiagram {
    struct Layout: Equatable, Sendable {
        let media: CGRect
        let bleed: CGRect
        let trim: CGRect
    }

    static func layout(media: CGRect, bleed: CGRect, trim: CGRect, in canvas: CGSize, padding: CGFloat = 14) -> Layout? {
        let reference = [media, bleed, trim].filter { !$0.isEmpty && $0.isFinite }.reduce(CGRect.null) { $0.union($1) }
        let available = CGSize(width: canvas.width - padding * 2, height: canvas.height - padding * 2)
        guard !reference.isNull, reference.width > 0, reference.height > 0,
              available.width > 0, available.height > 0 else { return nil }
        let scale = min(available.width / reference.width, available.height / reference.height)
        let origin = CGPoint(x: (canvas.width - reference.width * scale) / 2,
                             y: (canvas.height - reference.height * scale) / 2)
        func convert(_ rect: CGRect) -> CGRect {
            guard !rect.isEmpty, rect.isFinite else { return .zero }
            return CGRect(x: origin.x + (rect.minX - reference.minX) * scale,
                          y: origin.y + (reference.maxY - rect.maxY) * scale,
                          width: rect.width * scale, height: rect.height * scale)
        }
        return Layout(media: convert(media), bleed: convert(bleed), trim: convert(trim))
    }

    /// The trim edge as a line segment in canvas coordinates, for marking a short edge.
    static func segment(_ edge: PageEdge, of trim: CGRect) -> (CGPoint, CGPoint) {
        switch edge {
        case .left: return (CGPoint(x: trim.minX, y: trim.minY), CGPoint(x: trim.minX, y: trim.maxY))
        case .right: return (CGPoint(x: trim.maxX, y: trim.minY), CGPoint(x: trim.maxX, y: trim.maxY))
        case .top: return (CGPoint(x: trim.minX, y: trim.minY), CGPoint(x: trim.maxX, y: trim.minY))
        case .bottom: return (CGPoint(x: trim.minX, y: trim.maxY), CGPoint(x: trim.maxX, y: trim.maxY))
        }
    }
}

private extension CGRect {
    var isFinite: Bool { origin.x.isFinite && origin.y.isFinite && width.isFinite && height.isFinite }
}

/// Right-hand inspector: the selected finding's page boxes, drawn to scale, with measured bleed per edge.
struct GeometryInspector: View {
    let finding: PreflightFinding?
    let url: URL?
    let requiredMM: Double

    @State private var geometry: PageGeometry?
    @State private var failure: String?

    private struct Request: Equatable { let url: URL?; let page: Int? }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Page boxes").font(.headline)
            content
            Spacer(minLength: 0)
            Text("Page boxes only. Artwork is not shown or checked.")
                .font(.caption).foregroundStyle(.foundrySecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxHeight: .infinity, alignment: .top)
        .task(id: Request(url: url, page: finding?.page)) { await load() }
    }

    @ViewBuilder private var content: some View {
        if finding?.page == nil || url == nil {
            Text("Select a page finding to see its boxes.")
                .foregroundStyle(.foundrySecondary)
                .fixedSize(horizontal: false, vertical: true)
        } else if let failure {
            Label(failure, systemImage: "exclamationmark.circle").foregroundStyle(.foundrySecondary)
        } else if let geometry {
            GeometryDetails(geometry: geometry, requiredMM: requiredMM)
        } else {
            ProgressView().controlSize(.small)
        }
    }

    private func load() async {
        geometry = nil
        failure = nil
        guard let url, let page = finding?.page else { return }
        do {
            let read = try await Task.detached(priority: .userInitiated) {
                try PageGeometry.read(url: url, page: page)
            }.value
            guard !Task.isCancelled else { return }
            geometry = read
        } catch {
            guard !Task.isCancelled else { return }
            failure = String(localized: "This page could not be measured.")
        }
    }
}

/// Measured page boxes for one page: diagram, trim size, bleed per edge and the requirement.
struct GeometryDetails: View {
    let geometry: PageGeometry
    let requiredMM: Double

    var body: some View {
        let short = geometry.shortEdges(requiredMM: requiredMM)
        let size = geometry.trimSizeMM
        return VStack(alignment: .leading, spacing: 8) {
            diagram(geometry, short: short)
                .frame(height: 220)
                .accessibilityHidden(true)
            Text("Page \(geometry.page)").font(.subheadline.weight(.semibold))
            Text(verbatim: String(localized: "Trim \(GeometryText.mm(size.width)) × \(GeometryText.mm(size.height)) mm"))
            ForEach(PageEdge.allCases, id: \.self) { edge in
                edgeRow(edge, geometry: geometry, short: short.contains(edge))
            }
            Text("Required \(GeometryText.mm(requiredMM)) mm").foregroundStyle(.foundrySecondary)
            if !geometry.trimExplicit || !geometry.bleedExplicit {
                Text("A box is not written in the file; the effective fallback is shown.")
                    .font(.caption).foregroundStyle(.foundrySecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            legend
        }
        .monospacedDigit()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(GeometryText.sentence(geometry, requiredMM: requiredMM))
    }

    private func edgeRow(_ edge: PageEdge, geometry: PageGeometry, short: Bool) -> some View {
        let value = geometry.edges.millimetres(at: edge)
        return HStack(spacing: 6) {
            Image(systemName: short ? "exclamationmark.triangle.fill" : "checkmark.circle")
                .foregroundStyle(short ? Color.orange : Color.secondary)
            Text(edge.title)
            Spacer()
            Text("\(GeometryText.mm(value, short: short)) mm")
            if short { Text("short").font(.caption.bold()) }
        }
    }

    private var legend: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Solid: trim · Dashed: bleed · Dotted: media")
                .font(.caption).foregroundStyle(.foundrySecondary)
        }
    }

    private func diagram(_ geometry: PageGeometry, short: [PageEdge]) -> some View {
        Canvas { context, size in
            guard let layout = GeometryDiagram.layout(media: geometry.media, bleed: geometry.bleed,
                                                      trim: geometry.trim, in: size) else { return }
            let ink = GraphicsContext.Shading.color(.primary)
            context.stroke(Path(layout.media), with: .color(.secondary),
                           style: StrokeStyle(lineWidth: 1, dash: [1, 3]))
            context.stroke(Path(layout.bleed), with: ink, style: StrokeStyle(lineWidth: 1, dash: [6, 3]))
            context.stroke(Path(layout.trim), with: ink, lineWidth: 1.5)
            for edge in short {
                let (start, end) = GeometryDiagram.segment(edge, of: layout.trim)
                var line = Path()
                line.move(to: start)
                line.addLine(to: end)
                context.stroke(line, with: .color(.orange), lineWidth: 4)
            }
        }
        .background(Color(nsColor: .textBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 6))
        .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(Color.secondary.opacity(0.4)))
    }

}
