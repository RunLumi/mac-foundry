import SwiftUI

/// The summary as a running tape: nine ledger lines, the amount due set large, then the checks.
struct TapeView: View {
    let job: Job
    let sheet: Sheet
    let findings: [Finding]
    let editable: Bool
    let showLine: (Line.ID) -> Void

    private var verdict: Verdict { Verdict(findings) }

    var body: some View {
        VStack(spacing: 0) {
            Perforation().fill(Color.primary.opacity(0.14)).frame(height: 10)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header
                    ledger
                    due
                    verdictRow
                    findingsList
                }
                .padding(.horizontal, 22)
                .padding(.vertical, 14)
            }
            Perforation().fill(Color.primary.opacity(0.14)).frame(height: 10)
        }
        .frame(width: DrawStyle.tapeWidth)
        .background(DrawStyle.paper)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Application summary")
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("APPLICATION \(sheet.applicationNumber)")
                .font(.caption.weight(.semibold)).tracking(1.2).foregroundStyle(.secondary)
            Text("Through \(PeriodDate.display(sheet.periodTo))").font(.callout)
            if !editable {
                Label("Sent: read-only", systemImage: "lock.fill").font(.caption).foregroundStyle(.secondary)
                    .padding(.top, 2)
            }
        }
        .padding(.bottom, 14)
    }

    private var ledger: some View {
        let s = sheet.summary
        return VStack(spacing: 7) {
            row("1", "Original contract", s.originalContract)
            row("2", "Approved change orders", s.netChangeOrders)
            row("3", "Contract to date", s.contractToDate, strong: true)
            row("4", "Completed and stored", s.completedAndStored)
            row("5", "Retainage \(Money.percentText(sheet.retainageBP))", s.retainage, negative: true)
            row("6", "Earned less retainage", s.earnedLessRetainage, strong: true)
            row("7", "Previous certificates", s.previousCertificates, negative: true)
        }
    }

    private func row(_ number: String, _ title: String, _ cents: Cents, strong: Bool = false, negative: Bool = false) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(number).font(.caption2).foregroundStyle(.tertiary).frame(width: 12, alignment: .leading)
            Text(title).font(strong ? .callout.weight(.medium) : .callout).lineLimit(1).fixedSize()
            DottedLeader()
            Text((negative && cents != 0 ? "−" : "") + Money.cell(cents)).monospacedDigit()
                .font(strong ? .callout.weight(.medium) : .callout).lineLimit(1).fixedSize()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title)")
        .accessibilityValue(Money.spoken(cents))
    }

    private var due: some View {
        VStack(alignment: .leading, spacing: 4) {
            Divider().padding(.vertical, 10)
            Text("8  CURRENT PAYMENT DUE").font(.caption.weight(.semibold)).tracking(1).foregroundStyle(.secondary)
            Text(Money.format(sheet.summary.currentDue))
                .font(.system(size: 34, weight: .semibold, design: .rounded)).monospacedDigit()
                .minimumScaleFactor(0.6).lineLimit(1)
                .foregroundStyle(sheet.summary.currentDue < 0 ? Color.orange : Color.primary)
                .contentTransition(.numericText())
                .accessibilityLabel("Current payment due")
                .accessibilityValue(Money.spoken(sheet.summary.currentDue))
                .accessibilityIdentifier("current-due")
            HStack {
                Text("9  Balance to finish").font(.caption).foregroundStyle(.secondary).lineLimit(1).fixedSize()
                DottedLeader()
                Text(Money.cell(sheet.summary.balanceToFinish)).font(.caption).monospacedDigit().foregroundStyle(.secondary).lineLimit(1).fixedSize()
            }
            .padding(.top, 2)
            Divider().padding(.vertical, 10)
        }
    }

    private var verdictRow: some View {
        Label {
            Text(verdict.headline).font(.callout.weight(.medium)).fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: DrawStyle.symbol(verdict.level)).foregroundStyle(DrawStyle.tint(verdict.level))
        }
        .padding(.bottom, 8)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(verdict.headline)
        .accessibilityIdentifier("verdict")
    }

    private var findingsList: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(findings) { finding in
                Button {
                    if let id = finding.lineID { showLine(id) }
                } label: {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: DrawStyle.symbol(finding.severity)).foregroundStyle(DrawStyle.tint(finding.severity)).font(.caption)
                            .padding(.top, 2)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(finding.title).font(.callout).multilineTextAlignment(.leading)
                            Text(finding.detail).font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.leading)
                        }
                        Spacer(minLength: 0)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(finding.lineID == nil ? "" : "Selects the line")
            }
        }
    }
}

/// A row of dots joining a title to its amount, like the leaders on a printed ledger.
struct DottedLeader: View {
    var body: some View {
        GeometryReader { proxy in
            Path { path in
                path.move(to: CGPoint(x: 0, y: proxy.size.height - 3))
                path.addLine(to: CGPoint(x: proxy.size.width, y: proxy.size.height - 3))
            }
            .stroke(Color.primary.opacity(0.25), style: StrokeStyle(lineWidth: 1, lineCap: .round, dash: [0.5, 4]))
        }
        .frame(height: 14)
        .accessibilityHidden(true)
    }
}
