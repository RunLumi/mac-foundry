import SwiftUI
import FoundryUI
import FoundryFonts

struct ProblemSnapshot: Sendable {
    let groups: [DuplicateGroup]
    let clashes: [InstalledClash]
    let gaps: [FamilyGap]

    static func compute(_ faces: [FontFace]) -> ProblemSnapshot {
        ProblemSnapshot(groups: FontProblems.duplicates(in: faces),
                        clashes: FontProblems.installedClashes(in: faces),
                        gaps: FontProblems.familyGaps(in: faces))
    }
}

struct ProblemsView: View {
    @Environment(LibraryModel.self) private var model
    @Binding var selection: Set<String>
    @State private var snapshot: ProblemSnapshot?

    var body: some View {
        Group {
            if let snapshot { list(snapshot) } else { ProgressView("Checking the case…").frame(maxHeight: .infinity) }
        }
        .task(id: model.faces.count) {
            let faces = model.faces
            snapshot = await Task.detached(priority: .userInitiated) { ProblemSnapshot.compute(faces) }.value
        }
    }

    private func list(_ snapshot: ProblemSnapshot) -> some View {
        let conflicts = snapshot.groups.filter { $0.kind == .conflict }
        let duplicates = snapshot.groups.filter { $0.kind == .duplicate }
        return List(selection: $selection) {
            section("Conflicts: same PostScript name, different files", conflicts.isEmpty) {
                ForEach(conflicts) { group in groupRows(group, symbol: "exclamationmark.2") }
            }
            section("Duplicates: identical copies", duplicates.isEmpty) {
                ForEach(duplicates) { group in groupRows(group, symbol: "doc.on.doc") }
            }
            section("Clashes with installed fonts", snapshot.clashes.isEmpty) {
                ForEach(snapshot.clashes) { clash in
                    Label("\(clash.face.postScriptName) is also installed \(clash.isSystemFont ? "as a macOS system font" : "") at \(clash.installedPath)",
                          systemImage: "rectangle.on.rectangle")
                        .tag(clash.face.id)
                }
            }
            section("Family gaps (heuristic, from weight traits)", snapshot.gaps.isEmpty) {
                ForEach(snapshot.gaps) { gap in Label("\(gap.family): \(gap.note)", systemImage: "square.dashed") }
            }
            section("Unreadable files", model.library.issues.isEmpty) {
                ForEach(model.library.issues) { issue in
                    Label { Text(issue.fileName).fontWeight(.medium); Text(issue.reason).foregroundStyle(.foundrySecondary) }
                        icon: { Image(systemName: "xmark.octagon") }
                        .help(issue.filePath)
                }
            }
        }
    }

    @ViewBuilder private func section<Content: View>(_ title: String, _ empty: Bool, @ViewBuilder content: () -> Content) -> some View {
        Section(title) {
            if empty { Text("None found.").foregroundStyle(.foundrySecondary) } else { content() }
        }
    }

    @ViewBuilder private func groupRows(_ group: DuplicateGroup, symbol: String) -> some View {
        Label("\(group.postScriptName) · \(group.faces.count) copies · \(group.distinctFiles == 1 ? "1 distinct file" : "\(group.distinctFiles) distinct files")", systemImage: symbol)
            .fontWeight(.medium)
        ForEach(group.faces) { face in
            Text(face.filePath).font(.callout).foregroundStyle(.foundrySecondary).padding(.leading, 24).tag(face.id)
        }
    }
}
