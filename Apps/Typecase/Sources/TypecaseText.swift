import Foundation

enum TypecaseText {
    static func specimenIn(_ fullName: String) -> String {
        String(format: String(localized: "Specimen in %@"), fullName)
    }

    static func removeFromProject(_ fullName: String) -> String {
        String(format: String(localized: "Remove %@ from this project"), fullName)
    }
}
