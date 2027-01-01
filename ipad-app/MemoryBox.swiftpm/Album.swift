import Foundation
import Photos

/// Everything guests keep, as ordinary files: On My iPad > The Memory Box > (event) > Album or Not sent by guest.
actor Album {
    struct Item: Sendable { let name: String; let size: Int; let sent: Bool }
    struct Problem: LocalizedError { let errorDescription: String? }

    static let root = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    private static let sentFolder = "Album", unsentFolder = "Not sent by guest"
    private let files = FileManager.default
    private var writing: [String: FileHandle] = [:]

    private func part(_ name: String) throws -> URL {
        guard name.range(of: "^[A-Za-z0-9_-]+\\.[a-z0-9]+$", options: .regularExpression) != nil else {
            throw Problem(errorDescription: "That file name can’t be used")
        }
        return files.temporaryDirectory.appendingPathComponent(name)
    }

    // a file is written in pieces to a temporary place and only appears in the album once it is whole
    func begin(_ name: String) throws {
        let url = try part(name)
        try Data().write(to: url)
        writing[name] = try FileHandle(forWritingTo: url)
    }

    func add(_ text: String, to name: String) throws {
        guard let handle = writing[name], let data = Data(base64Encoded: text) else {
            throw Problem(errorDescription: "The file could not be written")
        }
        try handle.write(contentsOf: data)
    }

    func finish(_ name: String, event: String, sent: Bool, size: Int) throws -> URL {
        let url = try part(name)
        guard let handle = writing.removeValue(forKey: name) else { throw Problem(errorDescription: "The file could not be written") }
        try handle.synchronize()
        try handle.close()
        let written = try files.attributesOfItem(atPath: url.path)[.size] as? Int ?? 0
        guard written == size, size > 0 else {
            try? files.removeItem(at: url)
            throw Problem(errorDescription: "The file was not saved whole")
        }
        let folder = Self.root.appendingPathComponent(Self.folderName(event)).appendingPathComponent(sent ? Self.sentFolder : Self.unsentFolder)
        try files.createDirectory(at: folder, withIntermediateDirectories: true)
        let home = folder.appendingPathComponent(name)
        try files.moveItem(at: url, to: home)
        return home
    }

    /// Moves files into the album and returns the ones that moved. Sending twice is harmless.
    func send(_ names: [String]) throws -> [URL] {
        var moved: [URL] = []
        for name in names {
            guard let file = everything().first(where: { $0.lastPathComponent == name }) else {
                throw Problem(errorDescription: "A saved file could not be found")
            }
            let folder = file.deletingLastPathComponent()
            if folder.lastPathComponent == Self.sentFolder { continue }
            let album = folder.deletingLastPathComponent().appendingPathComponent(Self.sentFolder)
            try files.createDirectory(at: album, withIntermediateDirectories: true)
            let home = album.appendingPathComponent(name)
            try files.moveItem(at: file, to: home)
            moved.append(home)
        }
        return moved
    }

    func list() -> [Item] {
        everything().map {
            Item(name: $0.lastPathComponent, size: (try? $0.resourceValues(forKeys: [.fileSizeKey]))?.fileSize ?? 0,
                 sent: $0.deletingLastPathComponent().lastPathComponent == Self.sentFolder)
        }
    }

    func free() -> Int {
        let room = (try? Self.root.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey]))?.volumeAvailableCapacityForImportantUsage
        return Int(room ?? 0)
    }

    private func everything() -> [URL] {
        let events = (try? files.contentsOfDirectory(at: Self.root, includingPropertiesForKeys: nil, options: .skipsHiddenFiles)) ?? []
        return events.flatMap { event in
            [Self.sentFolder, Self.unsentFolder].flatMap { folder in
                (try? files.contentsOfDirectory(at: event.appendingPathComponent(folder), includingPropertiesForKeys: [.fileSizeKey], options: .skipsHiddenFiles)) ?? []
            }
        }
    }

    private static func folderName(_ event: String) -> String {
        let safe = event.components(separatedBy: CharacterSet(charactersIn: "/\\:").union(.controlCharacters)).joined(separator: " ")
            .trimmingCharacters(in: CharacterSet.whitespaces.union(CharacterSet(charactersIn: ".")))
        return safe.isEmpty ? "Event" : String(safe.prefix(80))
    }

    nonisolated static func plain(_ error: Error) -> String {
        let e = error as NSError
        let full = (e.domain == NSCocoaErrorDomain && e.code == NSFileWriteOutOfSpaceError) || (e.domain == NSPOSIXErrorDomain && e.code == Int(ENOSPC))
        return full ? "the iPad is out of space" : e.localizedDescription
    }
}

/// An album called The Memory Box in the Photos app. The files above stay the master copy.
enum PhotosAlbum {
    private static let title = "The Memory Box"

    static var status: String {
        switch PHPhotoLibrary.authorizationStatus(for: .readWrite) {
        case .authorized: return "on"
        case .notDetermined: return "ask"
        default: return "off"
        }
    }

    static func ask() async {
        _ = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
    }

    static func add(_ files: [URL]) async {
        // Photos takes pictures and videos; voice messages stay in Files
        let media = files.filter { ["jpg", "jpeg", "png", "mp4", "mov"].contains($0.pathExtension) }
        guard !media.isEmpty, status == "on" else { return }
        do {
            if find() == nil {
                try await PHPhotoLibrary.shared().performChanges {
                    _ = PHAssetCollectionChangeRequest.creationRequestForAssetCollection(withTitle: title)
                }
            }
            let album = find()
            for file in media {
                try await PHPhotoLibrary.shared().performChanges {
                    let request = PHAssetCreationRequest.forAsset()
                    request.addResource(with: ["mp4", "mov"].contains(file.pathExtension) ? .video : .photo, fileURL: file, options: nil)
                    if let album = album, let item = request.placeholderForCreatedAsset {
                        PHAssetCollectionChangeRequest(for: album)?.addAssets([item] as NSArray)
                    }
                }
            }
        } catch {
            NSLog("[Memory Box] Photos: %@", error.localizedDescription)
        }
    }

    private static func find() -> PHAssetCollection? {
        let options = PHFetchOptions()
        options.predicate = NSPredicate(format: "title = %@", title)
        return PHAssetCollection.fetchAssetCollections(with: .album, subtype: .albumRegular, options: options).firstObject
    }
}
