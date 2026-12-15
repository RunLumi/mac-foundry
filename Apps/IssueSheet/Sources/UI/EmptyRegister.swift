import SwiftUI

/// First launch of a register: name the project, then drop the first issue's drawings.
struct EmptyRegister: View {
    @Binding var project: String
    let reading: Bool
    let targeted: Bool
    let onAdd: () -> Void
    let onCancel: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            SheetGlyph().frame(width: 132, height: 96).accessibilityHidden(true)
            VStack(spacing: 8) {
                Text("Start the drawing register").font(.title2.weight(.semibold))
                Text("Drop the drawings for your first issue here, or a folder of them. Each filename's sheet number and revision become the first column of the issue sheet.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: 440)
                    .fixedSize(horizontal: false, vertical: true)
            }
            TextField("Project", text: $project, prompt: Text("Project name"))
                .textFieldStyle(.roundedBorder)
                .frame(width: 280)
            if reading {
                HStack(spacing: 10) {
                    ProgressView().controlSize(.small)
                    Text("Reading drawings…")
                    Button("Cancel", action: onCancel).keyboardShortcut(.cancelAction)
                }
            } else {
                Button("Add Drawings…", action: onAdd)
                    .keyboardShortcut("o", modifiers: [.command, .shift])
                    .buttonStyle(.borderedProminent)
                    .tint(SheetStyle.ink)
                    .controlSize(.large)
            }
            Text("PDF, DWG, DXF, IFC, RVT, PLN and VWX files are read on this Mac and never changed.")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(targeted ? SheetStyle.ink : Color.secondary.opacity(0.35),
                              style: StrokeStyle(lineWidth: targeted ? 3 : 1.5, dash: [8, 6]))
                .padding(24)
        }
    }
}

/// The app's motif: a grid of issue columns with the next one inked in.
struct SheetGlyph: View {
    var body: some View {
        Canvas { context, size in
            let columns = 5, rows = 4
            let w = size.width / CGFloat(columns), h = size.height / CGFloat(rows)
            for r in 0...rows {
                var path = Path()
                path.move(to: CGPoint(x: 0, y: CGFloat(r) * h))
                path.addLine(to: CGPoint(x: size.width, y: CGFloat(r) * h))
                context.stroke(path, with: .color(.secondary.opacity(0.5)), lineWidth: 1)
            }
            for c in 0...columns {
                var path = Path()
                path.move(to: CGPoint(x: CGFloat(c) * w, y: 0))
                path.addLine(to: CGPoint(x: CGFloat(c) * w, y: size.height))
                context.stroke(path, with: .color(.secondary.opacity(0.5)), lineWidth: 1)
            }
            let next = CGRect(x: CGFloat(columns - 1) * w, y: 0, width: w, height: size.height)
            context.fill(Path(next), with: .color(SheetStyle.ink.opacity(0.18)))
            context.stroke(Path(next), with: .color(SheetStyle.ink), lineWidth: 2)
            let letters = ["A", "B", "B", "C"]
            for (r, letter) in letters.enumerated() {
                context.draw(Text(letter).font(.system(size: h * 0.5, weight: .bold, design: .monospaced))
                    .foregroundStyle(SheetStyle.ink),
                             at: CGPoint(x: next.midX, y: CGFloat(r) * h + h / 2))
            }
        }
    }
}
