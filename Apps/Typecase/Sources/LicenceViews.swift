import SwiftUI
import UniformTypeIdentifiers
import FoundryUI
import FoundryFonts

struct LicenceLedger: View {
    @Environment(LibraryModel.self) private var model
    @Binding var selection: UUID?
    @State private var editing: LicenceRecord?

    var body: some View {
        // The notice sits in a safe-area inset: a fixed-size notice stacked above the Table in a
        // VStack stopped the whole window rendering on macOS 27 (blank sidebar, table and inspector).
        Group {
            if model.library.licences.isEmpty {
                ContentUnavailableView {
                    Label("No licence records", systemImage: "doc.text.magnifyingglass")
                } description: {
                    Text("Record who each licence was issued to and which clients it covers. Project coverage reads these records.")
                } actions: {
                    Button("New Licence Record…") { editing = LicenceRecord(vendor: "", families: []) }.buttonStyle(.borderedProminent)
                }
                .frame(maxHeight: .infinity)
            } else {
                table
            }
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            Label("Licence tracking is record-keeping, not legal advice. Typecase checks your records, not the EULA itself. It stores a link to each licence document, never a copy.",
                  systemImage: "info.circle")
                .font(.callout).foregroundStyle(.foundrySecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(.bar)
        }
        .toolbar {
            ToolbarItem { Button("New Licence", systemImage: "plus") { editing = LicenceRecord(vendor: "", families: []) } }
        }
        .sheet(item: $editing) { record in
            LicenceEditor(record: record) { saved in model.upsert(saved); selection = saved.id }
        }
    }

    private var table: some View {
        Table(model.library.licences, selection: $selection) {
            TableColumn("Vendor") { Text($0.vendor) }
            TableColumn("Families") { Text($0.families.joined(separator: ", ")) }
            TableColumn("Type") { Text($0.type.label) }.width(70)
            TableColumn("Licensee") { Text($0.licensee.label) }
            TableColumn("Clients covered") { licence in
                Text(licence.coveredClients.isEmpty ? (licence.allowsClientWork ? "Any (client work allowed)" : "—")
                     : licence.coveredClients.joined(separator: ", "))
            }
            TableColumn("Order") { Text($0.orderReference) }.width(90)
        }
        .contextMenu(forSelectionType: UUID.self) { ids in
            if let id = ids.first, let record = model.library.licences.first(where: { $0.id == id }) {
                Button("Edit…") { editing = record }
                Button("Delete Record", role: .destructive) { model.deleteLicence(id) }
            }
        } primaryAction: { ids in
            if let id = ids.first { editing = model.library.licences.first { $0.id == id } }
        }
    }
}

/// Sheet for creating or editing one licence record.
struct LicenceEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State var record: LicenceRecord
    let onSave: (LicenceRecord) -> Void
    @State private var families = ""
    @State private var clients = ""
    @State private var clientLicensee = ""
    @State private var seats = ""
    @State private var hasDate = false
    @State private var date = Date()
    @State private var pickingDocument = false
    @State private var documentError: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Form { fields }.formStyle(.grouped)
            HStack {
                Text("Record-keeping only, not legal advice.").font(.caption).foregroundStyle(.foundrySecondary)
                Spacer()
                Button("Cancel", role: .cancel) { dismiss() }.keyboardShortcut(.cancelAction)
                Button("Save") { save() }.keyboardShortcut(.defaultAction).disabled(!isValid)
            }.padding(16)
        }
        .frame(width: 520, height: 640)
        .onAppear(perform: loadFields)
        .fileImporter(isPresented: $pickingDocument, allowedContentTypes: [.pdf, .plainText, .rtf, .html, .data]) { result in
            attachDocument(result)
        }
    }

    @ViewBuilder private var fields: some View {
        Section("Licence") {
            TextField("Foundry or vendor", text: $record.vendor)
            TextField("Families covered (comma-separated)", text: $families)
            Picker("Licence type", selection: $record.type) { ForEach(LicenceType.allCases) { Text($0.label).tag($0) } }
            TextField("Seats or users", text: $seats)
            TextField("Order or invoice reference", text: $record.orderReference)
            Toggle("Purchase date known", isOn: $hasDate)
            if hasDate { DatePicker("Purchase date", selection: $date, displayedComponents: .date) }
        }
        Section("Who it covers") {
            Picker("Licensee", selection: Binding(get: { record.licensee == .studio }, set: { record.licensee = $0 ? .studio : .client(clientLicensee) })) {
                Text("Your studio").tag(true)
                Text("A client").tag(false)
            }.pickerStyle(.radioGroup)
            if record.licensee == .studio {
                Toggle("The EULA allows using this studio licence for client work", isOn: $record.allowsClientWork)
            } else {
                TextField("Client name", text: $clientLicensee)
            }
            TextField("Other clients covered (comma-separated)", text: $clients)
        }
        Section("Document and notes") {
            HStack {
                Text(record.documentPath.map { ($0 as NSString).lastPathComponent } ?? "No document linked")
                    .foregroundStyle(record.documentPath == nil ? AnyShapeStyle(.foundrySecondary) : AnyShapeStyle(.primary))
                Spacer()
                if record.documentPath != nil { Button("Unlink") { record.documentPath = nil; record.documentBookmark = nil } }
                Button("Link EULA or Receipt…") { pickingDocument = true }
            }
            if let documentError { Text(documentError).foregroundStyle(.red) }
            TextField("Notes", text: $record.notes, axis: .vertical).lineLimit(3...6)
        }
    }

    private var isValid: Bool {
        Self.isValid(record, families: families, clientLicensee: clientLicensee, seats: seats)
    }

    nonisolated static func isValid(_ record: LicenceRecord, families: String, clientLicensee: String, seats: String) -> Bool {
        !record.vendor.trimmingCharacters(in: .whitespaces).isEmpty && !Names.list(families).isEmpty
            && (record.licensee == .studio || !clientLicensee.trimmingCharacters(in: .whitespaces).isEmpty)
            && (seats.isEmpty || Int(seats).map { $0 > 0 } == true)
    }

    private func loadFields() {
        families = record.families.joined(separator: ", ")
        clients = record.coveredClients.joined(separator: ", ")
        if case .client(let name) = record.licensee { clientLicensee = name }
        seats = record.seats.map(String.init) ?? ""
        hasDate = record.purchaseDate != nil
        date = record.purchaseDate ?? Date()
    }

    private func save() {
        onSave(Self.saved(record, families: families, clients: clients, clientLicensee: clientLicensee,
                          seats: seats, date: hasDate ? date : nil))
        dismiss()
    }

    nonisolated static func saved(_ record: LicenceRecord, families: String, clients: String, clientLicensee: String,
                                  seats: String, date: Date?) -> LicenceRecord {
        var saved = record
        saved.vendor = record.vendor.trimmingCharacters(in: .whitespaces)
        saved.families = Names.list(families)
        saved.coveredClients = Names.list(clients)
        saved.seats = Int(seats)
        saved.purchaseDate = date
        if record.licensee != .studio { saved.licensee = .client(clientLicensee.trimmingCharacters(in: .whitespaces)); saved.allowsClientWork = false }
        return saved
    }

    private func attachDocument(_ result: Result<URL, Error>) {
        do {
            let url = try result.get()
            let granted = url.startAccessingSecurityScopedResource()
            defer { if granted { url.stopAccessingSecurityScopedResource() } }
            record.documentBookmark = try SecurityScopedBookmarks().makeBookmark(for: url)
            record.documentPath = url.path
            documentError = nil
        } catch {
            documentError = "Could not link the document: \(error.localizedDescription)"
        }
    }
}
