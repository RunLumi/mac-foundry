import Foundation

/// The kinds of AcroForm field Form Merge recognises. Only text, checkbox, radio and choice are filled.
public enum FormFieldKind: String, Sendable, CaseIterable {
    case text, checkbox, radio, choice, signature, pushButton, unsupported

    public var label: String {
        switch self {
        case .text: "Text"
        case .checkbox: "Checkbox"
        case .radio: "Radio group"
        case .choice: "Choice"
        case .signature: "Signature (not filled)"
        case .pushButton: "Button (not filled)"
        case .unsupported: "Unsupported"
        }
    }
}

/// One named form field, grouping every widget annotation that shares its name.
public struct FormField: Sendable, Equatable, Hashable, Identifiable {
    public var id: String { name }
    public let name: String
    public let kind: FormFieldKind
    /// 1-based page numbers holding a widget of this field, ascending.
    public let pages: [Int]
    /// Choice options, or the on-state of each radio widget in page order.
    public let options: [String]
    /// The checkbox on-state (export value), e.g. "Yes".
    public let onState: String?
    public let maxLength: Int?
    public let isReadOnly: Bool
    public let widgetCount: Int

    public init(name: String, kind: FormFieldKind, pages: [Int], options: [String] = [], onState: String? = nil,
                maxLength: Int? = nil, isReadOnly: Bool = false, widgetCount: Int = 1) {
        self.name = name
        self.kind = kind
        self.pages = pages
        self.options = options
        self.onState = onState
        self.maxLength = maxLength
        self.isReadOnly = isReadOnly
        self.widgetCount = widgetCount
    }

    public var isFillable: Bool {
        guard !isReadOnly else { return false }
        return kind == .text || kind == .checkbox || kind == .radio || kind == .choice
    }

    /// PDFKit writes button states as strings and collapses the appearance dictionary when it saves.
    /// When PDFKit (and so Preview) reopens the file, only a checkbox whose on-state is "Yes" still
    /// shows as ticked. Radios and other checkboxes therefore need flattened output.
    /// Measured on macOS 27.2; see `editableRoundTripMatchesPDFKitBehaviour` in the tests.
    public var keepsStateWhenEditable: Bool {
        switch kind {
        case .checkbox: onState == "Yes"
        case .radio: false
        default: true
        }
    }
}

/// Form features Form Merge detects but does not run.
public struct FormScripts: Sendable, Equatable {
    public var hasCalculationOrder = false
    public var fieldsWithActions = 0
    public var hasDocumentJavaScript = false
    public init() {}
    public var any: Bool { hasCalculationOrder || fieldsWithActions > 0 || hasDocumentJavaScript }
}

/// An inspected, fillable template. Holds the template bytes; the source file is never written.
public struct FormTemplate: Sendable {
    public static let maxBytes = 100_000_000
    public static let maxPages = 200
    public static let maxFields = 2_000

    public let data: Data
    public let pageCount: Int
    public let fields: [FormField]
    public let scripts: FormScripts

    public init(data: Data, pageCount: Int, fields: [FormField], scripts: FormScripts) {
        self.data = data
        self.pageCount = pageCount
        self.fields = fields
        self.scripts = scripts
    }

    public var fillableFields: [FormField] { fields.filter(\.isFillable) }
    public func field(named name: String) -> FormField? { fields.first { $0.name == name } }
}

public enum TemplateError: Error, LocalizedError, Equatable {
    case unreadable, tooLarge, locked, encrypted, noFields, xfaOnly, xfaHybrid
    case tooManyPages(Int), tooManyFields(Int)

    public var errorDescription: String? {
        switch self {
        case .unreadable: "This file could not be opened as a PDF."
        case .tooLarge: "This PDF is larger than 100 MB."
        case .locked: "This PDF is password-protected. Open it with its password elsewhere and save an unprotected copy."
        case .encrypted: "This PDF is encrypted with permission restrictions. Form Merge does not change protected PDFs; ask the form owner for an unprotected copy."
        case .noFields: "This PDF has no fillable fields."
        case .xfaOnly: "This is an XFA (dynamic) form. Form Merge fills standard AcroForm fields only, and this PDF has none."
        case .xfaHybrid: "This PDF contains an XFA (dynamic) form as well as standard fields. Acrobat shows the XFA data instead of the fields Form Merge fills, so outputs could look blank there. XFA forms are not supported."
        case .tooManyPages(let count): "This PDF has \(count) pages; the limit is \(FormTemplate.maxPages)."
        case .tooManyFields(let count): "This PDF has \(count) fields; the limit is \(FormTemplate.maxFields)."
        }
    }
}
