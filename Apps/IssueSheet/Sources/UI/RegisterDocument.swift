import SwiftUI
import UniformTypeIdentifiers

extension UTType {
    static let issueSheetRegister = UTType(exportedAs: "com.runlumi.issuesheet.register", conformingTo: .json)
}

/// One register per project, saved by the system document architecture (autosave, versions,
/// duplicate, revert, iCloud Drive or any folder the person chooses).
struct RegisterDocument: FileDocument {
    static let readableContentTypes: [UTType] = [.issueSheetRegister]

    var register: Register

    init(register: Register = Register(project: "")) {
        self.register = register
    }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else { throw RegisterCoding.Failure.unreadable }
        register = try RegisterCoding.decode(data)
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: try RegisterCoding.encode(register))
    }
}
