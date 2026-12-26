import Foundation
import FoundryCore

enum TypecaseText {
    static func specimenIn(_ fullName: String) -> String {
        String(format: String(localized: "Specimen in %@"), fullName)
    }

    static func removeFromProject(_ fullName: String) -> String {
        String(format: String(localized: "Remove %@ from this project"), fullName)
    }

    static func licenceStatus(_ label: String) -> String {
        String(format: String(localized: "Licence status: %@"), label)
    }

    /// Status line after adding fonts to a project. Counts describe the request, so the user can see
    /// which fonts were new and which were already in the project.
    static func addStatus(added: Int, alreadyThere: Int, project: String) -> String {
        if alreadyThere == 0 {
            return String(format: String(localized: "%@ added to %@."), counted(added, "font"), project)
        }
        if added == 0 {
            if alreadyThere == 1 {
                return String(format: String(localized: "The font was already in %@."), project)
            }
            return String(format: String(localized: "All %@ were already in %@."), counted(alreadyThere, "font"), project)
        }
        return String(format: String(localized: "%@ added to %@, %lld already there."),
                      counted(added, "font"), project, Int64(alreadyThere))
    }

    static var addSelectionToProject: String { String(localized: "Add Selection to Project") }
}
