import AVFoundation
import AVKit
import Flutter
import ImageIO
import PhotosUI
import UIKit

final class NailFreePhotoBridge: NSObject, PHPickerViewControllerDelegate,
    UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    private static let channelName = "com.nailfree/photos"
    private let storage = DispatchQueue(label: "com.nailfree.photos.storage", qos: .userInitiated)
    private var importResult: FlutterResult?
    private var importHand = "unspecified"

    private struct Entry: Codable {
        let id: String
        var date: Double
        var hand: String
    }

    private struct ExportOptions {
        let width: Int
        let height: Int
        let caption: String
        let branding: Bool
        let dates: [String]
        let clips: [Entry]
    }

    private enum PhotoError: String, Error {
        case noPresenter, busy, cameraUnavailable, cameraDenied, invalidImage, invalidSelection
        case exportFailed, unsupported
    }

    static func register(with messenger: FlutterBinaryMessenger) {
        let bridge = NailFreePhotoBridge()
        let channel = FlutterMethodChannel(name: channelName, binaryMessenger: messenger)
        channel.setMethodCallHandler { call, result in bridge.handle(call, result: result) }
        bridge.storage.async {
            try? FileManager.default.removeItem(at: bridge.exportDirectory)
        }
    }

    private var presentingController: UIViewController? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        var active = scenes.first(where: { $0.activationState == .foregroundActive })?
            .windows.first(where: \.isKeyWindow)?.rootViewController
        while let next = active?.presentedViewController { active = next }
        return active
    }

    private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let args = call.arguments as? [String: Any] ?? [:]
        switch call.method {
        case "import":
            beginImport(camera: args["camera"] as? Bool ?? false,
                        hand: args["hand"] as? String ?? "unspecified", result: result)
        case "shareMilestonePng":
            guard let png = (args["png"] as? FlutterStandardTypedData)?.data,
                  png.count <= 5_000_000,
                  png.starts(with: [137, 80, 78, 71, 13, 10, 26, 10]) else {
                result(makeError(PhotoError.invalidImage))
                return
            }
            storage.async {
                let file = self.exportDirectory
                    .appendingPathComponent("NailFree-\(UUID().uuidString).png")
                do {
                    try FileManager.default.createDirectory(at: self.exportDirectory,
                                                            withIntermediateDirectories: true)
                    try png.write(to: file, options: [.atomic, .completeFileProtection])
                    DispatchQueue.main.async {
                        self.presentShare(file, deleting: file, result: result)
                    }
                } catch {
                    DispatchQueue.main.async { result(self.makeError(error)) }
                }
            }
        case "shareText":
            guard let text = args["text"] as? String else {
                result(makeError(PhotoError.invalidSelection))
                return
            }
            presentShare(text, deleting: nil, result: result)
        case "shareExport", "viewVideo", "discardExport":
            guard let file = exportFile(args["file"] as? String) else {
                result(makeError(PhotoError.invalidSelection))
                return
            }
            switch call.method {
            case "shareExport":
                presentShare(file, deleting: file, result: result)
            case "viewVideo":
                guard file.pathExtension == "mp4", let controller = presentingController else {
                    result(makeError(PhotoError.noPresenter))
                    return
                }
                let player = AVPlayerViewController()
                player.player = AVPlayer(url: file)
                controller.present(player, animated: true) {
                    player.player?.play()
                    result(nil)
                }
            default:
                storage.async {
                    try? FileManager.default.removeItem(at: file)
                    DispatchQueue.main.async { result(nil) }
                }
            }
        case "list", "remove", "deleteAll", "setHand", "setDate", "prepareExport":
            if call.method == "deleteAll", importResult != nil {
                result(makeError(PhotoError.busy))
                return
            }
            storage.async {
                do {
                    let output = try self.perform(call.method, args: args)
                    DispatchQueue.main.async { result(output) }
                } catch {
                    DispatchQueue.main.async { result(self.makeError(error)) }
                }
            }
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func makeError(_ error: Error) -> FlutterError {
        let code = (error as? PhotoError)?.rawValue ?? "storageFailed"
        return FlutterError(code: code, message: nil, details: nil)
    }

    private var exportDirectory: URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("NailFreeExport", isDirectory: true)
    }

    private func exportFile(_ filename: String?) -> URL? {
        guard let filename = filename else { return nil }
        let candidate = URL(fileURLWithPath: filename).standardizedFileURL
        guard candidate.deletingLastPathComponent().resolvingSymlinksInPath() ==
                exportDirectory.standardizedFileURL.resolvingSymlinksInPath(),
              FileManager.default.fileExists(atPath: candidate.path) else { return nil }
        return candidate
    }

    private func photoDirectory() throws -> URL {
        let fileManager = FileManager.default
        var directory = try fileManager.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                            appropriateFor: nil, create: true)
            .appendingPathComponent("NailFreePhotos", isDirectory: true)
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true,
                                        attributes: [.protectionKey: FileProtectionType.complete])
        var resources = URLResourceValues()
        resources.isExcludedFromBackup = true
        try directory.setResourceValues(resources)
        return directory
    }

    private func index(in directory: URL) throws -> [Entry] {
        let url = directory.appendingPathComponent("index.json")
        guard FileManager.default.fileExists(atPath: url.path) else { return [] }
        return try JSONDecoder().decode([Entry].self, from: Data(contentsOf: url))
    }

    private func writeIndex(_ entries: [Entry], in directory: URL) throws {
        try JSONEncoder().encode(entries).write(to: directory.appendingPathComponent("index.json"),
                                                options: [.atomic, .completeFileProtection])
    }

    private func photoURL(_ id: String, in directory: URL) -> URL {
        directory.appendingPathComponent(id).appendingPathExtension("jpg")
    }

    private func photoRecord(_ entry: Entry, in directory: URL) -> [String: Any] {
        ["id": entry.id, "date": entry.date, "hand": entry.hand,
         "file": photoURL(entry.id, in: directory).path]
    }

    private func perform(_ method: String, args: [String: Any]) throws -> Any? {
        let files = FileManager.default
        let directory = try photoDirectory()
        if method == "deleteAll" {
            try files.removeItem(at: directory)
            if files.fileExists(atPath: exportDirectory.path) { try files.removeItem(at: exportDirectory) }
            return nil
        }

        var entries = try index(in: directory)
        switch method {
        case "list":
            var changed = false
            let knownFiles = Set(entries.map { photoURL($0.id, in: directory).lastPathComponent })
            for file in try files.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
                where file.pathExtension == "jpg" && !knownFiles.contains(file.lastPathComponent) {
                try files.removeItem(at: file)
            }
            entries.removeAll {
                let exists = files.fileExists(atPath: photoURL($0.id, in: directory).path)
                changed = changed || !exists
                return !exists
            }
            if changed { try writeIndex(entries, in: directory) }
            return entries.sorted(by: { $0.date > $1.date }).map { photoRecord($0, in: directory) }
        case "remove":
            guard let id = args["id"] as? String,
                  let entry = entries.first(where: { $0.id == id }) else { return nil }
            let url = photoURL(entry.id, in: directory)
            if files.fileExists(atPath: url.path) { try files.removeItem(at: url) }
            entries.removeAll { $0.id == entry.id }
            try writeIndex(entries, in: directory)
            return nil
        case "setHand":
            guard let id = args["id"] as? String, let hand = args["hand"] as? String,
                  let position = entries.firstIndex(where: { $0.id == id }) else {
                throw PhotoError.invalidSelection
            }
            entries[position].hand = validatedHand(hand)
            try writeIndex(entries, in: directory)
            return nil
        case "setDate":
            guard let id = args["id"] as? String, let date = args["date"] as? Double,
                  date.isFinite, date >= -2208988800, date <= Date().timeIntervalSince1970,
                  let position = entries.firstIndex(where: { $0.id == id }) else {
                throw PhotoError.invalidSelection
            }
            entries[position].date = date
            try writeIndex(entries, in: directory)
            return nil
        case "prepareExport":
            return try prepareExport(args, entries: entries, directory: directory).path
        default:
            throw PhotoError.unsupported
        }
    }

    private func validatedHand(_ hand: String) -> String {
        ["left", "right", "both"].contains(hand) ? hand : "unspecified"
    }

    private func beginImport(camera: Bool, hand: String, result: @escaping FlutterResult) {
        guard importResult == nil else {
            result(makeError(PhotoError.busy))
            return
        }
        guard let controller = presentingController else {
            result(makeError(PhotoError.noPresenter))
            return
        }
        importResult = result
        importHand = validatedHand(hand)
        if camera {
            guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
                finishImport(.failure(PhotoError.cameraUnavailable))
                return
            }
            switch AVCaptureDevice.authorizationStatus(for: .video) {
            case .authorized: showCamera(from: controller)
            case .notDetermined:
                AVCaptureDevice.requestAccess(for: .video) { granted in
                    DispatchQueue.main.async {
                        guard granted else {
                            self.finishImport(.failure(PhotoError.cameraDenied))
                            return
                        }
                        self.showCamera(from: controller)
                    }
                }
            default: finishImport(.failure(PhotoError.cameraDenied))
            }
        } else {
            var configuration = PHPickerConfiguration()
            configuration.filter = .images
            configuration.selectionLimit = 1
            let picker = PHPickerViewController(configuration: configuration)
            picker.delegate = self
            picker.isModalInPresentation = true
            controller.present(picker, animated: true)
        }
    }

    private func showCamera(from controller: UIViewController) {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = self
        let bounds = controller.view.bounds
        let guide = CameraGuide(frame: bounds)
        guide.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        guide.isUserInteractionEnabled = false
        guide.isAccessibilityElement = false
        guide.backgroundColor = .clear
        picker.cameraOverlayView = guide
        controller.present(picker, animated: true)
    }

    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        guard let provider = results.first?.itemProvider else {
            finishImport(.success(nil))
            return
        }
        provider.loadFileRepresentation(forTypeIdentifier: "public.image") { file, error in
            guard let file = file else {
                DispatchQueue.main.async { self.finishImport(.failure(error ?? PhotoError.invalidImage)) }
                return
            }
            // The provider-owned URL expires as soon as its callback returns.
            let output: Result<[String: Any]?, Error> = Result {
                try self.storage.sync {
                    guard let source = CGImageSourceCreateWithURL(file as CFURL, nil),
                          let image = self.thumbnail(source) else { throw PhotoError.invalidImage }
                    return try self.store(image)
                }
            }
            DispatchQueue.main.async { self.finishImport(output) }
        }
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
        finishImport(.success(nil))
    }

    func imagePickerController(_ picker: UIImagePickerController,
        didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        picker.dismiss(animated: true)
        guard let original = info[.originalImage] as? UIImage else {
            finishImport(.failure(PhotoError.invalidImage))
            return
        }
        storage.async {
            let output: Result<[String: Any]?, Error> = Result {
                let size = original.size
                guard size.width > 0, size.height > 0 else { throw PhotoError.invalidImage }
                let ratio = min(1, 2000 / max(size.width, size.height))
                let target = CGSize(width: size.width * ratio, height: size.height * ratio)
                let format = UIGraphicsImageRendererFormat()
                format.scale = 1
                format.opaque = true
                let normalized = UIGraphicsImageRenderer(size: target, format: format).image { _ in
                    original.draw(in: CGRect(origin: .zero, size: target))
                }
                return try self.store(normalized)
            }
            DispatchQueue.main.async { self.finishImport(output) }
        }
    }

    private func thumbnail(_ source: CGImageSource, maxDimension: Int = 2000) -> UIImage? {
        let settings: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxDimension,
            kCGImageSourceShouldCacheImmediately: true,
        ]
        return CGImageSourceCreateThumbnailAtIndex(source, 0, settings as CFDictionary).map {
            UIImage(cgImage: $0)
        }
    }

    private func store(_ image: UIImage) throws -> [String: Any] {
        let directory = try photoDirectory()
        var entries = try index(in: directory)
        let entry = Entry(id: UUID().uuidString, date: Date().timeIntervalSince1970, hand: importHand)
        let file = photoURL(entry.id, in: directory)
        guard let imageData = image.jpegData(compressionQuality: 0.9) else {
            throw PhotoError.invalidImage
        }
        try imageData.write(to: file, options: [.atomic, .completeFileProtection])
        entries.append(entry)
        do {
            try writeIndex(entries, in: directory)
        } catch {
            try? FileManager.default.removeItem(at: file)
            throw error
        }
        return photoRecord(entry, in: directory)
    }

    private func finishImport(_ outcome: Result<[String: Any]?, Error>) {
        let result = importResult
        importResult = nil
        switch outcome {
        case .success(let entry): result?(entry)
        case .failure(let error): result?(makeError(error))
        }
    }

    private func presentShare(_ item: Any, deleting file: URL?, result: @escaping FlutterResult) {
        guard let controller = presentingController else {
            if let file = file { try? FileManager.default.removeItem(at: file) }
            result(makeError(PhotoError.noPresenter))
            return
        }
        let activity = UIActivityViewController(activityItems: [item], applicationActivities: nil)
        if let popover = activity.popoverPresentationController {
            popover.sourceView = controller.view
            popover.sourceRect = CGRect(x: controller.view.bounds.midX,
                                        y: controller.view.bounds.midY, width: 1, height: 1)
        }
        activity.completionWithItemsHandler = { _, completed, _, error in
            if let file = file { try? FileManager.default.removeItem(at: file) }
            if let error = error { result(self.makeError(error)) }
            else { result(completed) }
        }
        controller.present(activity, animated: true)
    }

    private func prepareExport(_ args: [String: Any], entries: [Entry], directory: URL) throws -> URL {
        let ids = (args["ids"] as? [String] ?? []).prefix(18)
        let mapped = ids.compactMap { id in entries.first(where: { $0.id == id }) }
        let video = args["video"] as? Bool == true
        guard mapped.count >= (video ? 2 : 1), mapped.count == ids.count else {
            throw PhotoError.invalidSelection
        }
        let aspect = video ? "9:16" : args["aspect"] as? String
        let height = aspect == "9:16" ? 1280 : (aspect == "4:5" ? 900 : 720)
        let options = ExportOptions(width: 720, height: height,
            caption: String((args["caption"] as? String ?? "").prefix(120)),
            branding: args["branding"] as? Bool == true,
            dates: args["dates"] as? [String] ?? [], clips: mapped)
        try FileManager.default.createDirectory(at: exportDirectory, withIntermediateDirectories: true,
                                                attributes: [.protectionKey: FileProtectionType.complete])
        let target = exportDirectory.appendingPathComponent(UUID().uuidString)
            .appendingPathExtension(video ? "mp4" : "jpg")
        do {
            if video {
                let seconds = min(20, max(4, args["seconds"] as? Int ?? 8))
                try exportVideo(options, at: target, from: directory, seconds: seconds,
                                crossfade: args["crossfade"] as? Bool == true)
            } else {
                let image = try render(options, directory: directory, positions: Array(mapped.indices))
                guard let data = image.jpegData(compressionQuality: 0.94) else {
                    throw PhotoError.exportFailed
                }
                try data.write(to: target, options: [.atomic, .completeFileProtection])
            }
            return target
        } catch {
            try? FileManager.default.removeItem(at: target)
            throw error
        }
    }

    private func render(_ options: ExportOptions, directory: URL, positions: [Int]) throws -> UIImage {
        let size = CGSize(width: options.width, height: options.height)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        var missingImage = false
        let image = UIGraphicsImageRenderer(size: size, format: format).image { renderer in
            let bounds = CGRect(origin: .zero, size: size)
            UIColor(red: 0.99, green: 0.97, blue: 0.94, alpha: 1).setFill()
            renderer.fill(bounds)

            let count = positions.count
            let columns = count == 1 || (size.height > size.width * 1.5 && count == 2) ? 1 :
                (count > 6 ? 3 : 2)
            let rows = Int(ceil(Double(count) / Double(columns)))
            let top: CGFloat = options.branding ? 75 : 30
            let footer: CGFloat = options.caption.isEmpty ? 28 : 140
            let gutter: CGFloat = 12
            let width = (size.width - 56 - CGFloat(columns - 1) * gutter) / CGFloat(columns)
            let height = (size.height - top - footer - CGFloat(rows - 1) * gutter) / CGFloat(rows)
            if options.branding {
                drawText("NailFree", in: CGRect(x: 28, y: 20, width: size.width - 56, height: 48),
                         size: 33, semibold: true)
            }
            for (index, dateIndex) in positions.enumerated() {
                let x = 28 + CGFloat(index % columns) * (width + gutter)
                let y = top + CGFloat(index / columns) * (height + gutter)
                let date = options.dates.indices.contains(dateIndex) ? options.dates[dateIndex] : ""
                let labelHeight: CGFloat = date.isEmpty ? 0 : (count > 6 ? 26 : 40)
                let cell = CGRect(x: x, y: y, width: width, height: height - labelHeight)
                UIColor(red: 0.94, green: 0.89, blue: 0.85, alpha: 1).setFill()
                UIBezierPath(roundedRect: cell, cornerRadius: 16).fill()
                let photoFile = photoURL(options.clips[dateIndex].id, in: directory)
                autoreleasepool {
                    guard let source = CGImageSourceCreateWithURL(photoFile as CFURL, nil),
                          let photo = thumbnail(source, maxDimension: Int(max(cell.width, cell.height))) else {
                        missingImage = true
                        return
                    }
                    let scale = min(cell.width / photo.size.width, cell.height / photo.size.height)
                    let target = CGSize(width: photo.size.width * scale, height: photo.size.height * scale)
                    renderer.cgContext.saveGState()
                    UIBezierPath(roundedRect: cell, cornerRadius: 16).addClip()
                    photo.draw(in: CGRect(x: cell.midX - target.width / 2, y: cell.midY - target.height / 2,
                                          width: target.width, height: target.height))
                    renderer.cgContext.restoreGState()
                }
                if !date.isEmpty {
                    drawText(date, in: CGRect(x: x, y: cell.maxY + 4, width: width, height: labelHeight),
                             size: count > 6 ? 15 : 23, semibold: false)
                }
            }
            if !options.caption.isEmpty {
                drawText(options.caption, in: CGRect(x: 28, y: size.height - footer + 14,
                                                      width: size.width - 56, height: footer - 28),
                         size: 27, semibold: true)
            }
        }
        if missingImage { throw PhotoError.invalidImage }
        return image
    }

    private func drawText(_ text: String, in bounds: CGRect, size: CGFloat, semibold: Bool) {
        let style = NSMutableParagraphStyle()
        style.alignment = .center
        style.lineBreakMode = .byTruncatingTail
        (text as NSString).draw(with: bounds, options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine],
            attributes: [.font: UIFont.systemFont(ofSize: size, weight: semibold ? .semibold : .regular),
                         .foregroundColor: UIColor(red: 0.24, green: 0.17, blue: 0.14, alpha: 1),
                         .paragraphStyle: style], context: nil)
    }

    private func exportVideo(_ options: ExportOptions, at url: URL, from directory: URL,
                             seconds: Int, crossfade: Bool) throws {
        let writer = try AVAssetWriter(outputURL: url, fileType: .mp4)
        let input = AVAssetWriterInput(mediaType: .video, outputSettings: [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: options.width,
            AVVideoHeightKey: options.height,
        ])
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input,
            sourcePixelBufferAttributes: [
                kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB,
                kCVPixelBufferWidthKey as String: options.width,
                kCVPixelBufferHeightKey as String: options.height,
                kCVPixelBufferCGImageCompatibilityKey as String: true,
                kCVPixelBufferCGBitmapContextCompatibilityKey as String: true,
            ])
        guard writer.canAdd(input) else { throw PhotoError.exportFailed }
        writer.add(input)
        guard writer.startWriting() else { throw writer.error ?? PhotoError.exportFailed }
        writer.startSession(atSourceTime: .zero)
        defer { if writer.status == .writing { writer.cancelWriting() } }

        let fps: Int32 = 24
        let frames = seconds * Int(fps)
        let count = options.clips.count
        var current: UIImage?
        var next: UIImage?
        var currentIndex = -1
        for frame in 0..<frames {
            try autoreleasepool {
                let position = Double(frame * count) / Double(frames)
                let clip = Int(position)
                if clip != currentIndex {
                    if let prefetched = next { current = prefetched }
                    else { current = try render(options, directory: directory, positions: [clip]) }
                    next = nil
                    currentIndex = clip
                }
                var amount: CGFloat = 0
                if crossfade, clip + 1 < count {
                    amount = max(0, CGFloat(position - Double(clip) - 0.75) * 4)
                    if amount > 0, next == nil {
                        next = try render(options, directory: directory, positions: [clip + 1])
                    }
                }
                let deadline = Date().addingTimeInterval(4)
                while !input.isReadyForMoreMediaData && writer.status == .writing && Date() < deadline {
                    Thread.sleep(forTimeInterval: 0.004)
                }
                guard writer.status == .writing, input.isReadyForMoreMediaData, let current = current,
                      let pool = adaptor.pixelBufferPool else { throw writer.error ?? PhotoError.exportFailed }
                let buffer = try videoBuffer(pool, current: current, next: next, amount: amount)
                let time = CMTime(value: Int64(frame), timescale: fps)
                guard adaptor.append(buffer, withPresentationTime: time) else {
                    throw writer.error ?? PhotoError.exportFailed
                }
            }
        }
        writer.endSession(atSourceTime: CMTime(value: Int64(frames), timescale: fps))
        input.markAsFinished()
        let finished = DispatchSemaphore(value: 0)
        writer.finishWriting { finished.signal() }
        guard finished.wait(timeout: .now() + 30) == .success, writer.status == .completed else {
            throw writer.error ?? PhotoError.exportFailed
        }
        try FileManager.default.setAttributes([.protectionKey: FileProtectionType.complete],
                                              ofItemAtPath: url.path)
    }

    private func videoBuffer(_ pool: CVPixelBufferPool, current: UIImage, next: UIImage?,
                             amount: CGFloat) throws -> CVPixelBuffer {
        var buffer: CVPixelBuffer?
        guard CVPixelBufferPoolCreatePixelBuffer(kCFAllocatorDefault, pool, &buffer) == kCVReturnSuccess,
              let buffer = buffer, let image = current.cgImage else { throw PhotoError.exportFailed }
        CVPixelBufferLockBaseAddress(buffer, [])
        defer { CVPixelBufferUnlockBaseAddress(buffer, []) }
        let width = CVPixelBufferGetWidth(buffer)
        let height = CVPixelBufferGetHeight(buffer)
        guard let context = CGContext(data: CVPixelBufferGetBaseAddress(buffer), width: width,
            height: height, bitsPerComponent: 8, bytesPerRow: CVPixelBufferGetBytesPerRow(buffer),
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue)
        else { throw PhotoError.exportFailed }
        let rect = CGRect(x: 0, y: 0, width: width, height: height)
        context.draw(image, in: rect)
        if let nextImage = next?.cgImage, amount > 0 {
            context.setAlpha(amount)
            context.draw(nextImage, in: rect)
        }
        return buffer
    }
}

private final class CameraGuide: UIView {
    override func draw(_ rect: CGRect) {
        let area = CGRect(x: bounds.width * 0.12, y: bounds.height * 0.25,
                          width: bounds.width * 0.76, height: bounds.height * 0.41)
        let frame = UIBezierPath(roundedRect: area, cornerRadius: 20)
        let dashes: [CGFloat] = [8, 6]
        frame.setLineDash(dashes, count: dashes.count, phase: 0)
        frame.lineWidth = 2
        UIColor.white.withAlphaComponent(0.9).setStroke()
        frame.stroke()
        let middle = UIBezierPath()
        middle.move(to: CGPoint(x: area.midX - 10, y: area.midY))
        middle.addLine(to: CGPoint(x: area.midX + 10, y: area.midY))
        middle.move(to: CGPoint(x: area.midX, y: area.midY - 10))
        middle.addLine(to: CGPoint(x: area.midX, y: area.midY + 10))
        middle.lineWidth = 1.5
        middle.stroke()
    }
}
