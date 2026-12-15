import Foundation
import PDFKit
import FoundryCore

/// Reads an AcroForm template's fields from its widget annotations.
public enum TemplateInspector {
    /// Reads the file once (inside its security scope) and inspects the bytes. The file is never written.
    public static func load(_ url: URL) throws -> FormTemplate {
        let data = try LocalFiles.withAccess(to: url) { file -> Data in
            let size = (try? file.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
            guard size <= FormTemplate.maxBytes else { throw TemplateError.tooLarge }
            return try Data(contentsOf: file)
        }
        return try inspect(data)
    }

    public static func inspect(_ data: Data) throws -> FormTemplate {
        guard data.count <= FormTemplate.maxBytes else { throw TemplateError.tooLarge }
        guard let doc = PDFDocument(data: data) else { throw TemplateError.unreadable }
        guard !doc.isLocked else { throw TemplateError.locked }
        guard !doc.isEncrypted else { throw TemplateError.encrypted }
        guard doc.pageCount > 0 else { throw TemplateError.unreadable }
        guard doc.pageCount <= FormTemplate.maxPages else { throw TemplateError.tooManyPages(doc.pageCount) }
        let catalog = CatalogProbe.read(data)
        let fields = collectFields(doc)
        guard fields.count <= FormTemplate.maxFields else { throw TemplateError.tooManyFields(fields.count) }
        let fillable = fields.contains(where: \.isFillable)
        if catalog.hasXFA { throw fillable ? TemplateError.xfaHybrid : TemplateError.xfaOnly }
        guard fillable else { throw TemplateError.noFields }
        return FormTemplate(data: data, pageCount: doc.pageCount, fields: fields, scripts: catalog.scripts)
    }

    /// Widgets sharing a name become one field, in order of first appearance.
    static func collectFields(_ doc: PDFDocument) -> [FormField] {
        var order: [String] = []
        var groups: [String: FieldAccumulator] = [:]
        for index in 0..<doc.pageCount {
            guard let page = doc.page(at: index) else { continue }
            for widget in page.annotations where isWidget(widget) {
                guard let name = widget.fieldName, !name.isEmpty else { continue }
                if groups[name] == nil { order.append(name) }
                var group = groups[name] ?? FieldAccumulator(kind: kind(of: widget))
                group.add(widget, page: index + 1)
                groups[name] = group
            }
        }
        return order.compactMap { name in groups[name]?.field(named: name) }
    }

    /// `PDFAnnotation.type` is "Widget" while `PDFAnnotationSubtype.widget.rawValue` is "/Widget".
    static func isWidget(_ annotation: PDFAnnotation) -> Bool {
        guard let type = annotation.type else { return false }
        return type == PDFAnnotationSubtype.widget.rawValue || "/" + type == PDFAnnotationSubtype.widget.rawValue
    }

    static func kind(of widget: PDFAnnotation) -> FormFieldKind {
        switch widget.widgetFieldType {
        case .text: return .text
        case .choice: return .choice
        case .signature: return .signature
        case .button:
            switch widget.widgetControlType {
            case .checkBoxControl: return .checkbox
            case .radioButtonControl: return .radio
            case .pushButtonControl: return .pushButton
            default: return .unsupported
            }
        default: return .unsupported
        }
    }
}

/// Collects the properties of every widget that shares one field name.
struct FieldAccumulator {
    var kind: FormFieldKind
    var pages: [Int] = []
    var options: [String] = []
    var onState: String?
    var maxLength: Int?
    var readOnly = false
    var count = 0

    init(kind: FormFieldKind) { self.kind = kind }

    mutating func add(_ widget: PDFAnnotation, page: Int) {
        count += 1
        if !pages.contains(page) { pages.append(page) }
        if TemplateInspector.kind(of: widget) != kind { kind = .unsupported }
        readOnly = readOnly || widget.isReadOnly
        if widget.maximumLength > 0 { maxLength = widget.maximumLength }
        switch kind {
        case .choice where options.isEmpty:
            options = (widget.choices ?? []).filter { !$0.isEmpty }
        case .radio:
            let state = widget.buttonWidgetStateString
            if !state.isEmpty, !options.contains(state) { options.append(state) }
        case .checkbox where onState == nil:
            let state = widget.buttonWidgetStateString
            onState = state.isEmpty ? "Yes" : state
        default: break
        }
    }

    func field(named name: String) -> FormField {
        FormField(name: name, kind: kind, pages: pages.sorted(), options: options, onState: onState,
                  maxLength: maxLength, isReadOnly: readOnly, widgetCount: count)
    }
}
