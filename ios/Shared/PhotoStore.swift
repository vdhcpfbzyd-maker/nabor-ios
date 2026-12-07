import UIKit

enum PhotoStore {
    static let group = "group.app.nabor.ios"

    static var canShare: Bool {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group) != nil
    }

    static func file(slot: Int) -> URL? {
        FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: group)?
            .appendingPathComponent("photo-\(slot).jpg")
    }

    static func save(_ image: UIImage, slot: Int) {
        let longest = max(image.size.width, image.size.height)
        let scale = min(1, 900 / max(longest, 1))
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let scaled = UIGraphicsImageRenderer(size: size).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
        guard let data = scaled.jpegData(compressionQuality: 0.72), let url = file(slot: slot) else { return }
        try? data.write(to: url, options: .atomic)
    }

    static func load(slot: Int) -> UIImage? {
        guard let url = file(slot: slot), let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }
}
