import SwiftUI

/// Job details: who, what and the two numbers every check depends on (contract sum and retainage).
struct JobDetailsSheet: View {
    let job: Job
    let save: (Job) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var owner = ""
    @State private var contractor = ""
    @State private var projectNumber = ""
    @State private var contractSum = ""
    @State private var retainage = ""

    private var sumValue: Cents? { contractSum.trimmingCharacters(in: .whitespaces).isEmpty ? 0 : Money.parse(contractSum) }
    private var retainageValue: Int? {
        let text = retainage.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return nil }
        return Money.parsePercentBP(text.hasSuffix("%") ? text : text + "%")
    }
    private var valid: Bool { sumValue != nil && retainageValue.map { (0...10_000).contains($0) } == true }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Job Details").font(.title2.weight(.semibold))
            Form {
                TextField("Project", text: $name)
                TextField("Owner", text: $owner)
                TextField("Contractor billed", text: $contractor)
                TextField("Project number", text: $projectNumber)
                TextField("Contract sum", text: $contractSum, prompt: Text("As written in the subcontract"))
                    .accessibilityHint("Draw checks that the schedule of values adds up to this amount.")
                TextField("Retainage", text: $retainage, prompt: Text("10%"))
                    .accessibilityHint("A percentage from 0 to 100. It applies to the newest application and later ones; sent applications keep theirs.")
                if sumValue == nil { Text("The contract sum is not a dollar amount.").font(.caption).foregroundStyle(.red) }
                if retainageValue.map({ (0...10_000).contains($0) }) != true { Text("Retainage must be a percentage from 0% to 100%.").font(.caption).foregroundStyle(.red) }
            }
            .formStyle(.columns)
            HStack {
                Spacer()
                Button("Cancel", role: .cancel) { dismiss() }.keyboardShortcut(.cancelAction)
                Button("Done") {
                    var copy = job
                    copy.name = name.trimmingCharacters(in: .whitespaces)
                    copy.owner = owner.trimmingCharacters(in: .whitespaces)
                    copy.contractor = contractor.trimmingCharacters(in: .whitespaces)
                    copy.projectNumber = projectNumber.trimmingCharacters(in: .whitespaces)
                    copy.contractSumCents = sumValue ?? 0
                    copy.setRetainage(retainageValue ?? 1000)
                    save(copy)
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .disabled(!valid)
            }
        }
        .padding(24)
        .frame(width: 460)
        .onAppear {
            name = job.name; owner = job.owner; contractor = job.contractor; projectNumber = job.projectNumber
            contractSum = job.contractSumCents == 0 ? "" : Money.cell(job.contractSumCents)
            retainage = Money.percentText(job.applications.last?.retainageBP ?? job.retainageBP)
        }
    }
}

/// The schedule of values and its change orders. Lines that already carry billing cannot be deleted.
struct ScheduleEditor: View {
    let job: Job
    let save: (Job) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var lines: [Line] = []
    @State private var amounts: [Line.ID: String] = [:]

    @State private var billedIDs: Set<Line.ID> = []
    private func billed(_ id: Line.ID) -> Bool { billedIDs.contains(id) }
    private func parsed(_ id: Line.ID) -> Cents? { amounts[id].flatMap(Money.parse) }
    private var valid: Bool { lines.allSatisfy { parsed($0.id) != nil } }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Schedule of Values").font(.title2.weight(.semibold))
            Text("Change orders count toward the contract once they are marked approved.")
                .font(.callout).foregroundStyle(.secondary)
            List {
                ForEach($lines) { $line in
                    HStack(spacing: 8) {
                        TextField("No.", text: $line.number).frame(width: 46)
                        TextField("Description", text: $line.title)
                        if let order = line.changeOrder {
                            TextField("CO", text: Binding(get: { order }, set: { line.changeOrder = $0 })).frame(width: 60)
                            Toggle("Approved", isOn: $line.approved).toggleStyle(.checkbox)
                        }
                        TextField("Amount", text: Binding(get: { amounts[line.id] ?? "" }, set: { amounts[line.id] = $0 }))
                            .multilineTextAlignment(.trailing).frame(width: 110)
                            .foregroundStyle(parsed(line.id) == nil ? Color.red : .primary)
                            .accessibilityLabel("Scheduled value for \(line.title)")
                        Button(role: .destructive) { lines.removeAll { $0.id == line.id } } label: { Image(systemName: "minus.circle") }
                            .buttonStyle(.borderless)
                            .disabled(billed(line.id))
                            .help(billed(line.id) ? "This line has billing and cannot be removed." : "Remove this line")
                            .accessibilityLabel("Remove \(line.title)")
                    }
                }
            }
            .frame(minHeight: 280)
            HStack {
                Button("Add Line") { add(changeOrder: nil) }
                Button("Add Change Order") { add(changeOrder: nextChangeOrder()) }
                Spacer()
                Button("Cancel", role: .cancel) { dismiss() }.keyboardShortcut(.cancelAction)
                Button("Done") {
                    var copy = job
                    copy.lines = lines.map { line in
                        var updated = line
                        updated.scheduledCents = parsed(line.id) ?? line.scheduledCents
                        updated.title = line.title.trimmingCharacters(in: .whitespaces)
                        if updated.changeOrder == nil { updated.approved = true }
                        return updated
                    }
                    let known = Set(copy.lines.map(\.id))
                    for index in copy.applications.indices { copy.applications[index].entries.removeAll { !known.contains($0.lineID) } }
                    save(copy)
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .disabled(!valid)
            }
        }
        .padding(24)
        .frame(width: 720, height: 460)
        .onAppear {
            lines = job.lines
            billedIDs = Set(job.applications.flatMap(\.entries).filter { $0.workCents != 0 || $0.storedCents != 0 }.map(\.lineID))
            amounts = Dictionary(uniqueKeysWithValues: job.lines.map { ($0.id, Money.cell($0.scheduledCents)) })
        }
    }

    private func nextChangeOrder() -> String {
        let used = Set(lines.compactMap(\.changeOrder))
        var number = used.count + 1
        while used.contains("CO-\(number)") { number += 1 }
        return "CO-\(number)"
    }

    private func add(changeOrder: String?) {
        let line = Line(number: String((lines.count) + 1), title: "", scheduledCents: 0, changeOrder: changeOrder, approved: changeOrder == nil)
        lines.append(line)
        amounts[line.id] = "0.00"
    }
}

/// First launch of an empty job: one way forward, with the free-tier promise stated up front elsewhere.
struct WelcomeView: View {
    let importSchedule: () -> Void
    let useSample: () -> Void
    let details: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "list.bullet.rectangle.portrait").font(.system(size: 44, weight: .light)).foregroundStyle(DrawStyle.accent)
                .accessibilityHidden(true)
            Text("Start with the schedule of values").font(.title2.weight(.semibold))
            Text("Bring the lines from your subcontract as a CSV exported from your spreadsheet. Draw carries every month's billing forward and checks the arithmetic before you send it. Your files never leave this Mac.")
                .multilineTextAlignment(.center).foregroundStyle(.secondary).frame(maxWidth: 440)
            HStack(spacing: 12) {
                Button("Import Schedule…", action: importSchedule).buttonStyle(.borderedProminent).tint(DrawStyle.buttonFill)
                    .keyboardShortcut("i", modifiers: .command)
                Button("Job Details…", action: details)
            }
            Button("Try the sample job", action: useSample).buttonStyle(.link)
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
