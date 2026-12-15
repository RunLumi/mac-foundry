import Foundation

/// Why a drop cannot be used. Each case has the sentence shown to the person.
enum InputDropError: Error, Equatable {
    case empty, tooMany, folder, twoTemplates, twoSpreadsheets, unsupported(String)

    var message: String {
        switch self {
        case .empty: String(localized: "Drop a fillable PDF or a CSV file.")
        case .tooMany: String(localized: "Drop at most two files: one PDF and one CSV.")
        case .folder: String(localized: "Drop files, not a folder.")
        case .twoTemplates: String(localized: "Drop one template PDF at a time.")
        case .twoSpreadsheets: String(localized: "Drop one spreadsheet at a time.")
        case .unsupported(let name):
            String(localized: "“\(name)” is not a PDF or a CSV file. Export spreadsheets from Numbers or Excel as CSV.")
        }
    }
}

/// Sorts dropped files into the template and spreadsheet slots. Pure: only checks whether a URL is a folder.
enum InputDrop {
    struct Plan: Equatable {
        var template: URL?
        var spreadsheet: URL?
    }

    static func route(_ urls: [URL]) -> Result<Plan, InputDropError> {
        if urls.isEmpty { return .failure(.empty) }
        if urls.count > 2 { return .failure(.tooMany) }
        if urls.contains(where: isFolder) { return .failure(.folder) }

        var plan = Plan()
        for url in urls {
            switch url.pathExtension.lowercased() {
            case "pdf":
                guard plan.template == nil else { return .failure(.twoTemplates) }
                plan.template = url
            case "csv", "tsv", "txt":
                guard plan.spreadsheet == nil else { return .failure(.twoSpreadsheets) }
                plan.spreadsheet = url
            default:
                return .failure(.unsupported(url.lastPathComponent))
            }
        }
        return .success(plan)
    }

    private static func isFolder(_ url: URL) -> Bool {
        url.hasDirectoryPath || (try? url.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory == true
    }
}
