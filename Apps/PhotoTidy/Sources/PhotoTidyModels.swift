import Foundation
import FoundryCore
import FoundryUI
import Observation

/// Wording the review screens compute from scan results. Kept out of the view bodies so it is unit tested.
enum PhotoTidyText {
    static func trashDialogTitle(fileName: String?) -> String {
        "Move \(fileName ?? "this file") to Finder Trash?"
    }

    static func trashedMessage(for result: PhotoTidyTrashResult) -> String {
        "\(result.fileName) moved to Finder Trash. Restore it there before emptying the Trash."
    }

    static func redundantBytesSummary(_ groups: [DuplicateGroup]) -> String {
        "Estimated redundant logical bytes: \(groups.reduce(Int64(0)) { $0 + $1.duplicateBytes }.formatted(.byteCount(style: .file)))"
    }

    static func similarSummary(_ scan: VisualScan) -> String {
        "\(scan.examined) examined · \(scan.skipped) skipped · \(scan.pairs.count) candidate pairs\(scan.truncated ? " · more matches omitted" : "")"
    }
}

extension PhotoTidyCleanupCandidate {
    /// Moves this user-confirmed candidate to Trash after PhotoTidy's fresh byte-for-byte recheck.
    func moveToTrash(
        coordinator: any PhotoTidyMoveCoordinating,
        mover: any PhotoTidyTrashMoving
    ) throws -> PhotoTidyTrashResult {
        guard let result = try PhotoTidyCleanup.moveToTrash(
            file,
            groupID: groupID,
            groupFiles: groupFiles,
            accessRoot: accessRoot,
            confirmed: true,
            coordinator: coordinator,
            mover: mover
        ) else {
            throw PhotoTidyCleanupError.couldNotVerify
        }
        return result
    }
}

/// State and decisions behind the exact-duplicate review screen.
@MainActor @Observable final class DuplicateReviewModel {
    let job = UtilityJob<[DuplicateGroup]>()
    let cleanupJob = UtilityJob<PhotoTidyTrashResult>()
    var selection: String?
    private(set) var folderName = ""
    private(set) var scannedFolder: URL?
    var pendingCleanup: PhotoTidyCleanupCandidate?
    @ObservationIgnored private let coordinator: any PhotoTidyMoveCoordinating
    @ObservationIgnored private let mover: any PhotoTidyTrashMoving

    init(
        coordinator: any PhotoTidyMoveCoordinating = SystemPhotoTidyMoveCoordinator(),
        mover: any PhotoTidyTrashMoving = SystemPhotoTidyTrashMover()
    ) {
        self.coordinator = coordinator
        self.mover = mover
    }

    var subtitle: String { folderName.isEmpty ? "Choose a folder of images" : folderName }
    var scanDisabled: Bool { job.busy || cleanupJob.busy || pendingCleanup != nil }
    var trashDisabled: Bool { job.busy || cleanupJob.busy }
    var showsCleanupStatus: Bool { cleanupJob.busy || !cleanupJob.status.isEmpty || cleanupJob.error != nil }

    func startScan(_ root: URL) {
        folderName = root.lastPathComponent; scannedFolder = root; selection = nil; pendingCleanup = nil
        cleanupJob.reset()
        job.run("Comparing image sizes and SHA-256 hashes…") { try UtilityFiles.exactImageDuplicates(in: root) }
    }

    func selectedGroup(in groups: [DuplicateGroup]) -> DuplicateGroup? {
        groups.first(where: { $0.id == selection })
    }

    /// Stages one file for confirmation. Nothing moves until `confirmTrash()`.
    func requestTrash(of file: ScannedFile, in group: DuplicateGroup) {
        guard let scannedFolder else { return }
        pendingCleanup = PhotoTidyCleanupCandidate(
            file: file,
            groupID: group.id,
            groupFiles: group.files,
            accessRoot: scannedFolder
        )
    }

    func cancelTrash() { pendingCleanup = nil }

    func confirmTrash() {
        guard let candidate = pendingCleanup else { return }
        pendingCleanup = nil
        let coordinator = coordinator, mover = mover
        cleanupJob.run("Rechecking the chosen image before moving it to Trash…", publishesExternalChanges: true) {
            try candidate.moveToTrash(coordinator: coordinator, mover: mover)
        }
    }

    /// Once a file is trashed the scanned groups are stale, so the selection and results are dropped.
    func cleanupResultChanged(_ fileName: String?) {
        guard fileName != nil else { return }
        selection = nil
        job.reset()
    }

    func disappear() {
        pendingCleanup = nil
        job.cancel()
        cleanupJob.cancel()
    }
}

/// State and decisions behind the similar-photo screen.
@MainActor @Observable final class SimilarReviewModel {
    let job = UtilityJob<VisualScan>()
    var selected: String?
    var threshold = 6

    var scanDisabled: Bool { job.busy }

    func startScan(_ folder: URL) {
        let limit = threshold; selected = nil
        job.run("Comparing bounded visual fingerprints…") { try PhotoSimilarity.scan(folder, threshold: limit) }
    }

    func thresholdChanged() { job.reset(); selected = nil }

    func selectedPair(in scan: VisualScan) -> VisualPair? {
        scan.pairs.first(where: { $0.id == selected })
    }

    func disappear() { job.cancel() }
}
