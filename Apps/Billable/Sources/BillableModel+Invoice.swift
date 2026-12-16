import SwiftUI
import UniformTypeIdentifiers
import FoundryInvoice

/// Draft, issue and export. The draft is recomputed from current controls on every read, so the
/// preview can never show figures that differ from what "Issue invoice" would produce.
extension BillableModel {
    var request: Result<InvoiceRequest, Error> {
        Result {
            guard let client = selectedClient else { throw InvoiceError.noEntries(client: String(localized: "the selected client")) }
            return InvoiceRequest(client: client, period: period, grouping: grouping, rounding: rounding,
                                  useCSVRates: useCSVRates, excluded: excluded, discount: try discount(),
                                  tax: try tax(), currency: currency)
        }
    }

    var draft: Result<InvoiceDraft, Error> {
        request.flatMap { request in
            Result { try InvoiceBuilder.build(entries: imported?.entries ?? [], request: request, rates: store.rates) }
        }
    }

    var doubleBilling: DoubleBillingCheck? {
        guard case .success(let draft) = draft else { return nil }
        return store.check(draft)
    }

    private func discount() throws -> Discount? {
        guard discountKind != .none else { return nil }
        guard case .success(let value) = DecimalParser.parse(discountText, allowCurrency: discountKind == .fixed) else {
            throw InvoiceError.invalidDiscount(String(localized: "\"\(discountText)\" is not a number"))
        }
        return discountKind == .percent ? .percent(value) : .fixed(value)
    }

    private func tax() throws -> TaxLine? {
        guard taxEnabled else { return nil }
        guard case .success(let value) = DecimalParser.parse(taxPercentText) else {
            throw InvoiceError.invalidTax(String(localized: "\"\(taxPercentText)\" is not a percentage"))
        }
        return TaxLine(label: taxLabel, percent: value)
    }

    /// The number the next invoice will get (shown before issuing; assigned only on save).
    func previewNumber(on day: DayDate) -> String {
        (try? store.nextNumber(on: day)) ?? String(localized: "invalid pattern — fix it in Settings")
    }

    // MARK: Issue

    /// Numbers the draft and asks where to save the PDF. Nothing enters the ledger until the PDF is saved.
    func issue(on day: DayDate, clientAddress: String, acknowledgeRebilling: Bool) {
        dismissedItem = nil
        if let storeProblem {
            error = String(localized: "Invoices cannot be issued while the saved ledger is unreadable (\(storeProblem)). Nothing was issued.")
            return
        }
        var number: String?
        do {
            let draft = try draft.get()
            let invoice = try store.prepareInvoice(draft, issueDate: day, clientAddress: clientAddress,
                                                   acknowledgeRebilling: acknowledgeRebilling)
            number = invoice.number
            let pdf = try checkedPDF(for: invoice)
            exportItem = ExportItem(kind: .invoicePDF(invoice), data: pdf, type: .pdf,
                                    fileName: "\(invoice.number) \(Self.safe(invoice.clientName)).pdf")
            issuing = false
        } catch let problem as InvoicePDFCheck.Problem {
            // No export item is created, so the ledger and the number sequence are unchanged.
            let reason = problem.errorDescription ?? String(localized: "The invoice PDF failed its check.")
            let numberText = number ?? String(localized: "the invoice number")
            self.error = String(localized: "\(reason) Nothing was issued and \(numberText) was not used.")
        } catch {
            self.error = error.localizedDescription
        }
    }

    /// Renders the invoice and re-opens the bytes to confirm the figures the user will rely on are drawn.
    func checkedPDF(for invoice: Invoice) throws -> Data {
        let paper = store.preferences.paperSize
        let pdf = try InvoicePDF.render(invoice, paper: paper)
        _ = try InvoicePDFCheck.verify(pdf, invoice: invoice, expectedPages: InvoicePDF.pageCount(invoice, paper: paper))
        return pdf
    }

    func exportLines() {
        guard let invoice = lastIssued else { return }
        exportItem = ExportItem(kind: .linesCSV, data: InvoiceCSV.data(invoice), type: .commaSeparatedText,
                                fileName: "\(invoice.number) lines.csv")
    }

    func exportSnapshot() {
        guard let invoice = lastIssued else { return }
        do {
            let data = try InvoiceSnapshot(invoice: invoice, rates: store.rates).encoded()
            exportItem = ExportItem(kind: .snapshotJSON, data: data, type: .json, fileName: "\(invoice.number) snapshot.json")
        } catch { self.error = error.localizedDescription }
    }

    /// Called by the save panel. Only a saved invoice PDF records the invoice in the ledger.
    /// The save panel reports a save through `finishExport`; a cancel may only close the panel.
    /// Either order is handled: a late success for a dismissed item still records the invoice.
    func finishExport(_ result: Result<URL, Error>) {
        guard let item = exportItem ?? dismissedItem else { return }
        exportItem = nil
        dismissedItem = nil
        switch (item.kind, result) {
        case (.invoicePDF(let invoice), .success(let url)):
            do {
                try commit(try store.recording(invoice))
                lastIssued = invoice
                lastSavedPDF = url
                excluded.formUnion(invoice.draft.entries.map(\.id))
                // Billed entries must not be re-included by undo, so the journal history is dropped here.
                clearJournalUndo()
                let pages = InvoicePDFCheck.pageCount(of: item.data) ?? 0
                let total = invoice.currency.format(invoice.totals.total)
                message = String(localized: "\(invoice.number) issued for \(total) and saved as \(url.lastPathComponent). PDF checked: \(BillableCount.pages(pages)); number, client and total found.")
            } catch {
                self.error = String(localized: "The PDF was saved as \(url.lastPathComponent), but the ledger could not be updated: \(error.localizedDescription) Treat \(invoice.number) as not recorded.")
            }
        case (.invoicePDF(let invoice), .failure):
            message = String(localized: "Not issued: the PDF was not saved. \(invoice.number) was not used.")
        case (_, .success(let url)):
            message = String(localized: "Saved \(url.lastPathComponent).")
        case (_, .failure(let failure)):
            if (failure as? CocoaError)?.code != .userCancelled { self.error = failure.localizedDescription }
        }
    }

    func exporterDismissed() {
        guard let item = exportItem else { return }
        dismissedItem = item
        exportItem = nil
        if case .invoicePDF(let invoice) = item.kind {
            message = String(localized: "Not issued unless the PDF was saved. \(invoice.number) is used only after a save.")
        }
    }

    // MARK: Saved PDF follow-through

    var canRevealSavedPDF: Bool { lastSavedPDF != nil }

    func revealSavedPDF() {
        guard let url = existingSavedPDF() else { return }
        revealer.reveal(url)
    }

    func openSavedPDF() {
        guard let url = existingSavedPDF() else { return }
        revealer.open(url)
    }

    /// The saved PDF if it is still on disk; otherwise explains why nothing happened.
    private func existingSavedPDF() -> URL? {
        guard let url = lastSavedPDF else { return nil }
        guard fileExists(url) else {
            error = String(localized: "\(url.lastPathComponent) is no longer where it was saved. It may have been moved or deleted; the ledger still records the invoice.")
            return nil
        }
        return url
    }

    static func safe(_ name: String) -> String {
        String(name.map { "/:\\".contains($0) ? "-" : $0 }.prefix(60))
    }
}
