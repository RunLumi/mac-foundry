import Foundation
import CoreGraphics

/// Facts read from the document catalog that PDFKit does not expose: the XFA key, the
/// calculation order, field actions (format/keystroke/calculate scripts) and document JavaScript.
struct CatalogInfo {
    var hasXFA = false
    var scripts = FormScripts()
}

enum CatalogProbe {
    static let maxNodes = 10_000
    static let maxDepth = 32

    static func read(_ data: Data) -> CatalogInfo {
        var info = CatalogInfo()
        guard let provider = CGDataProvider(data: data as CFData),
              let document = CGPDFDocument(provider), let catalog = document.catalog else { return info }
        var acroForm: CGPDFDictionaryRef?
        if CGPDFDictionaryGetDictionary(catalog, "AcroForm", &acroForm), let acroForm {
            var xfa: CGPDFObjectRef?
            info.hasXFA = CGPDFDictionaryGetObject(acroForm, "XFA", &xfa)
            var order: CGPDFArrayRef?
            if CGPDFDictionaryGetArray(acroForm, "CO", &order), let order {
                info.scripts.hasCalculationOrder = CGPDFArrayGetCount(order) > 0
            }
            var fields: CGPDFArrayRef?
            if CGPDFDictionaryGetArray(acroForm, "Fields", &fields), let fields {
                var budget = maxNodes
                info.scripts.fieldsWithActions = countActions(in: fields, depth: 0, budget: &budget)
            }
        }
        var names: CGPDFDictionaryRef?
        if CGPDFDictionaryGetDictionary(catalog, "Names", &names), let names {
            var javaScript: CGPDFDictionaryRef?
            info.scripts.hasDocumentJavaScript = CGPDFDictionaryGetDictionary(names, "JavaScript", &javaScript)
        }
        return info
    }

    /// Counts field nodes with an /AA (additional actions) entry. Depth and node budgets guard against
    /// cyclic or hostile field trees.
    static func countActions(in array: CGPDFArrayRef, depth: Int, budget: inout Int) -> Int {
        guard depth < maxDepth else { return 0 }
        var count = 0
        for index in 0..<CGPDFArrayGetCount(array) {
            guard budget > 0 else { break }
            budget -= 1
            var node: CGPDFDictionaryRef?
            guard CGPDFArrayGetDictionary(array, index, &node), let node else { continue }
            var actions: CGPDFDictionaryRef?
            if CGPDFDictionaryGetDictionary(node, "AA", &actions) { count += 1 }
            var kids: CGPDFArrayRef?
            if CGPDFDictionaryGetArray(node, "Kids", &kids), let kids {
                count += countActions(in: kids, depth: depth + 1, budget: &budget)
            }
        }
        return count
    }
}
