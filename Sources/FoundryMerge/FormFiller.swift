import Foundation
import PDFKit
import CoreGraphics

enum FormFiller {
    /// A fresh document from the template bytes with `values` applied.
    static func filledDocument(_ template: FormTemplate, values: [String: FieldValue]) throws -> PDFDocument {
        guard let doc = PDFDocument(data: template.data) else { throw MergeError.cannotCreateOutput }
        apply(values, to: doc)
        return doc
    }

    static func widgets(in doc: PDFDocument) -> [String: [PDFAnnotation]] {
        var groups: [String: [PDFAnnotation]] = [:]
        for index in 0..<doc.pageCount {
            guard let page = doc.page(at: index) else { continue }
            for widget in page.annotations where TemplateInspector.isWidget(widget) {
                guard let name = widget.fieldName else { continue }
                groups[name, default: []].append(widget)
            }
        }
        return groups
    }

    static func apply(_ values: [String: FieldValue], to doc: PDFDocument) {
        let groups = widgets(in: doc)
        for (name, value) in values {
            guard let group = groups[name] else { continue }
            switch value {
            case .text(let text):
                group.forEach { $0.widgetStringValue = text }
            case .checkbox(let on):
                group.forEach { $0.buttonWidgetState = on ? .onState : .offState }
            case .radio(let selected):
                // Turning a sibling off after selecting clears the group's value in PDFKit,
                // so every other widget goes off first and the selection is applied last.
                group.filter { $0.buttonWidgetStateString != selected }.forEach { $0.buttonWidgetState = .offState }
                group.filter { $0.buttonWidgetStateString == selected }.forEach { $0.buttonWidgetState = .onState }
            case .choice(let option):
                group.forEach { $0.widgetStringValue = option ?? "" }
            }
        }
    }

    /// The bytes to publish: editable, or flattened so no widget remains.
    static func output(_ doc: PDFDocument, flatten: Bool) throws -> Data {
        guard flatten else {
            guard let data = doc.dataRepresentation() else { throw MergeError.cannotCreateOutput }
            return data
        }
        return try Flattener.flatten(doc)
    }
}

enum Flattener {
    /// Burns annotations into page content (PDFDocumentWriteOption, macOS 13+). If any widget
    /// survives, falls back to drawing every page, annotations included, into a new PDF.
    static func flatten(_ doc: PDFDocument) throws -> Data {
        if let burned = doc.dataRepresentation(options: [PDFDocumentWriteOption.burnInAnnotationsOption: true]),
           let check = PDFDocument(data: burned), check.pageCount == doc.pageCount, widgetCount(check) == 0 {
            return burned
        }
        return try drawFlattened(doc)
    }

    /// Draws each page with PDFKit (which renders annotation appearances) into a Core Graphics PDF.
    static func drawFlattened(_ doc: PDFDocument) throws -> Data {
        let buffer = NSMutableData()
        guard let consumer = CGDataConsumer(data: buffer as CFMutableData) else { throw MergeError.cannotCreateOutput }
        var fallback = CGRect(x: 0, y: 0, width: 612, height: 792)
        guard let context = CGContext(consumer: consumer, mediaBox: &fallback, nil) else { throw MergeError.cannotCreateOutput }
        for index in 0..<doc.pageCount {
            guard let page = doc.page(at: index) else { throw MergeError.cannotCreateOutput }
            let bounds = page.bounds(for: .mediaBox)
            let quarterTurn = abs(page.rotation) % 180 == 90
            var box = CGRect(x: 0, y: 0, width: quarterTurn ? bounds.height : bounds.width,
                             height: quarterTurn ? bounds.width : bounds.height)
            let boxData = Data(bytes: &box, count: MemoryLayout<CGRect>.size)
            context.beginPDFPage([kCGPDFContextMediaBox: boxData] as CFDictionary)
            context.saveGState()
            page.transform(context, for: .mediaBox)
            page.draw(with: .mediaBox, to: context)
            context.restoreGState()
            context.endPDFPage()
        }
        context.closePDF()
        return buffer as Data
    }

    static func widgetCount(_ doc: PDFDocument) -> Int {
        (0..<doc.pageCount).reduce(0) { total, index in
            total + (doc.page(at: index)?.annotations.filter(TemplateInspector.isWidget).count ?? 0)
        }
    }
}

/// Reopens an output and confirms it says what was intended. This uses PDFKit, the same framework
/// that wrote the file, so it is a consistency check rather than independent verification.
enum OutputCheck {
    static func verify(_ data: Data, template: FormTemplate, values: [String: FieldValue], flattened: Bool) throws {
        guard let doc = PDFDocument(data: data), doc.pageCount == template.pageCount else {
            throw MergeError.outputCheckFailed("the output does not reopen with \(template.pageCount) pages")
        }
        if flattened {
            guard Flattener.widgetCount(doc) == 0 else { throw MergeError.outputCheckFailed("form fields remain after flattening") }
            return
        }
        let groups = FormFiller.widgets(in: doc)
        for (name, expected) in values {
            guard let widget = groups[name]?.first else { throw MergeError.outputCheckFailed("“\(name)” is missing") }
            guard matches(widget, expected) else { throw MergeError.outputCheckFailed("“\(name)” does not read back as written") }
        }
    }

    static func matches(_ widget: PDFAnnotation, _ expected: FieldValue) -> Bool {
        let stored = widget.widgetStringValue ?? ""
        switch expected {
        case .text(let text): return normalized(stored) == normalized(text)
        case .checkbox(let on): return (stored != "" && stored != "Off") == on
        case .choice(let option): return stored == (option ?? "")
        case .radio(let selected): return (selected ?? "Off") == (stored.isEmpty ? "Off" : stored)
        }
    }

    static func normalized(_ text: String) -> String {
        text.replacingOccurrences(of: "\r\n", with: "\n").replacingOccurrences(of: "\r", with: "\n")
    }
}

public enum MergeError: Error, LocalizedError, Equatable {
    case notReady(errors: Int)
    case folderUnavailable
    case cannotCreateOutput
    case noFreeName(String)
    case outputCheckFailed(String)

    public var errorDescription: String? {
        switch self {
        case .notReady(let errors): "Resolve \(errors) problem\(errors == 1 ? "" : "s") before merging."
        case .folderUnavailable: "The output folder is not available. Choose it again."
        case .cannotCreateOutput: "The filled PDF could not be created."
        case .noFreeName(let name): "No free file name was found for “\(name)”."
        case .outputCheckFailed(let detail): "Output check failed: \(detail)."
        }
    }
}
