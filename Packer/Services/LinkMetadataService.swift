import Foundation
import LinkPresentation
import UIKit
import os

enum LinkMetadataService {
    private static let previewMaxDimension: CGFloat = 400
    private static let jpegQuality: CGFloat = 0.7
    private static let requestTimeout: TimeInterval = 10
    private static let htmlByteLimit = 262_144
    private static let userAgent =
        "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) " +
        "AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1"

    private static let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "Packer",
        category: "LinkMetadata"
    )

    @MainActor
    static func prefetchWishlistMetadata(for pack: Pack) {
        let targets = pack.items.filter {
            $0.inWishlist && $0.linkTitle == nil && $0.linkImageData == nil
        }
        for item in targets {
            guard let raw = item.url,
                  let url = Item.normalizedURL(from: raw.trimmingCharacters(in: .whitespacesAndNewlines))
            else { continue }
            let itemID = item.id
            Task { @MainActor in
                let (title, imageData) = await fetch(url: url)
                guard title != nil || imageData != nil else { return }
                if let match = pack.items.first(where: { $0.id == itemID }) {
                    if let title { match.linkTitle = title }
                    if let imageData { match.linkImageData = imageData }
                    pack.updatedAt = .now
                }
            }
        }
    }

    static func fetch(url: URL) async -> (title: String?, imageData: Data?) {
        let lp = await fetchViaLP(url: url)
        if lp.title != nil, lp.imageData != nil {
            return lp
        }
        let fallback = await fetchViaHTML(url: url)
        return (lp.title ?? fallback.title, lp.imageData ?? fallback.imageData)
    }

    // MARK: - LinkPresentation path

    private static func fetchViaLP(url: URL) async -> (title: String?, imageData: Data?) {
        let provider = LPMetadataProvider()
        provider.timeout = requestTimeout

        let metadata: LPLinkMetadata
        do {
            metadata = try await provider.startFetchingMetadata(for: url)
        } catch {
            logger.debug("LP fetch failed for \(url.absoluteString, privacy: .public): \(error.localizedDescription, privacy: .public)")
            return (nil, nil)
        }

        let title = metadata.title
        let imageData = await extractImage(from: metadata)
        return (title, imageData)
    }

    private static func extractImage(from metadata: LPLinkMetadata) async -> Data? {
        if let provider = metadata.imageProvider, let data = await loadImageData(from: provider) {
            return data
        }
        if let provider = metadata.iconProvider, let data = await loadImageData(from: provider) {
            return data
        }
        return nil
    }

    private static func loadImageData(from provider: NSItemProvider) async -> Data? {
        await withCheckedContinuation { continuation in
            provider.loadObject(ofClass: UIImage.self) { object, _ in
                guard let image = object as? UIImage else {
                    continuation.resume(returning: nil)
                    return
                }
                let resized = downsample(image, to: previewMaxDimension)
                continuation.resume(returning: resized.jpegData(compressionQuality: jpegQuality))
            }
        }
    }

    // MARK: - URLSession HTML fallback

    private static func fetchViaHTML(url: URL) async -> (title: String?, imageData: Data?) {
        guard let html = await downloadHTML(from: url) else {
            return (nil, nil)
        }
        let title = extractTitle(from: html)
        let imageData = await extractFallbackImage(from: html, pageURL: url)
        if title == nil, imageData == nil {
            logger.debug("HTML fallback produced nothing for \(url.absoluteString, privacy: .public)")
        }
        return (title, imageData)
    }

    private static func downloadHTML(from url: URL) async -> String? {
        var request = URLRequest(url: url, timeoutInterval: requestTimeout)
        request.setValue(userAgent, forHTTPHeaderField: "User-Agent")
        request.setValue("text/html,application/xhtml+xml,*/*;q=0.8", forHTTPHeaderField: "Accept")
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
                logger.debug("HTML fetch status \(http.statusCode) for \(url.absoluteString, privacy: .public)")
                return nil
            }
            let slice = data.prefix(htmlByteLimit)
            if let utf8 = String(data: slice, encoding: .utf8) { return utf8 }
            return String(data: slice, encoding: .isoLatin1)
        } catch {
            logger.debug("HTML fetch failed for \(url.absoluteString, privacy: .public): \(error.localizedDescription, privacy: .public)")
            return nil
        }
    }

    private static func extractTitle(from html: String) -> String? {
        if let og = matchMeta(html, key: "og:title"), !og.isEmpty { return og }
        if let tw = matchMeta(html, key: "twitter:title"), !tw.isEmpty { return tw }
        if let raw = matchCapture(html, pattern: #"<title[^>]*>([\s\S]*?)</title>"#) {
            let cleaned = decodeEntities(raw).trimmingCharacters(in: .whitespacesAndNewlines)
            if !cleaned.isEmpty { return cleaned }
        }
        return nil
    }

    private static func extractFallbackImage(from html: String, pageURL: URL) async -> Data? {
        var candidates: [String] = []
        if let og = matchMeta(html, key: "og:image") { candidates.append(og) }
        if let tw = matchMeta(html, key: "twitter:image") { candidates.append(tw) }
        if let apple = matchLinkHref(html, rel: "apple-touch-icon") { candidates.append(apple) }
        if let apple = matchLinkHref(html, rel: "apple-touch-icon-precomposed") { candidates.append(apple) }
        if let icon = matchLinkHref(html, rel: "icon") { candidates.append(icon) }
        if let shortcut = matchLinkHref(html, rel: "shortcut icon") { candidates.append(shortcut) }
        candidates.append("/favicon.ico")

        var seen = Set<String>()
        for raw in candidates {
            guard let resolved = resolveURL(raw, relativeTo: pageURL) else { continue }
            let key = resolved.absoluteString
            if !seen.insert(key).inserted { continue }
            if let data = await downloadImageData(from: resolved) {
                return data
            }
        }
        return nil
    }

    private static func downloadImageData(from url: URL) async -> Data? {
        var request = URLRequest(url: url, timeoutInterval: requestTimeout)
        request.setValue(userAgent, forHTTPHeaderField: "User-Agent")
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
                return nil
            }
            guard let image = UIImage(data: data) else { return nil }
            let resized = downsample(image, to: previewMaxDimension)
            return resized.jpegData(compressionQuality: jpegQuality)
        } catch {
            logger.debug("Image fetch failed for \(url.absoluteString, privacy: .public): \(error.localizedDescription, privacy: .public)")
            return nil
        }
    }

    // MARK: - HTML regex helpers

    private static func matchMeta(_ html: String, key: String) -> String? {
        let escaped = NSRegularExpression.escapedPattern(for: key)
        let patterns = [
            #"<meta[^>]+property\s*=\s*["']\#(escaped)["'][^>]*content\s*=\s*["']([^"']+)["'][^>]*/?>"#,
            #"<meta[^>]+content\s*=\s*["']([^"']+)["'][^>]*property\s*=\s*["']\#(escaped)["'][^>]*/?>"#,
            #"<meta[^>]+name\s*=\s*["']\#(escaped)["'][^>]*content\s*=\s*["']([^"']+)["'][^>]*/?>"#,
            #"<meta[^>]+content\s*=\s*["']([^"']+)["'][^>]*name\s*=\s*["']\#(escaped)["'][^>]*/?>"#,
        ]
        for pattern in patterns {
            if let raw = matchCapture(html, pattern: pattern) {
                let decoded = decodeEntities(raw).trimmingCharacters(in: .whitespacesAndNewlines)
                if !decoded.isEmpty { return decoded }
            }
        }
        return nil
    }

    private static func matchLinkHref(_ html: String, rel: String) -> String? {
        let escaped = NSRegularExpression.escapedPattern(for: rel)
        let patterns = [
            #"<link[^>]+rel\s*=\s*["']\#(escaped)["'][^>]*href\s*=\s*["']([^"']+)["'][^>]*/?>"#,
            #"<link[^>]+href\s*=\s*["']([^"']+)["'][^>]*rel\s*=\s*["']\#(escaped)["'][^>]*/?>"#,
        ]
        for pattern in patterns {
            if let raw = matchCapture(html, pattern: pattern) {
                let decoded = decodeEntities(raw).trimmingCharacters(in: .whitespacesAndNewlines)
                if !decoded.isEmpty { return decoded }
            }
        }
        return nil
    }

    private static func matchCapture(_ html: String, pattern: String) -> String? {
        guard let regex = try? NSRegularExpression(
            pattern: pattern,
            options: [.caseInsensitive, .dotMatchesLineSeparators]
        ) else {
            return nil
        }
        let range = NSRange(html.startIndex..., in: html)
        guard let match = regex.firstMatch(in: html, range: range),
              match.numberOfRanges > 1,
              let captured = Range(match.range(at: 1), in: html) else {
            return nil
        }
        return String(html[captured])
    }

    private static func resolveURL(_ raw: String, relativeTo base: URL) -> URL? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        if trimmed.hasPrefix("//"), let scheme = base.scheme {
            return URL(string: "\(scheme):\(trimmed)")
        }
        if let absolute = URL(string: trimmed), absolute.scheme != nil {
            return absolute
        }
        return URL(string: trimmed, relativeTo: base)?.absoluteURL
    }

    private static func decodeEntities(_ s: String) -> String {
        var r = s
        let entities: [(String, String)] = [
            ("&amp;", "&"),
            ("&lt;", "<"),
            ("&gt;", ">"),
            ("&quot;", "\""),
            ("&#39;", "'"),
            ("&apos;", "'"),
            ("&nbsp;", " "),
        ]
        for (k, v) in entities {
            r = r.replacingOccurrences(of: k, with: v, options: .caseInsensitive)
        }
        return r
    }

    // MARK: - Image processing

    private static func downsample(_ image: UIImage, to maxDimension: CGFloat) -> UIImage {
        let size = image.size
        let longest = max(size.width, size.height)
        guard longest > maxDimension else { return image }
        let scale = maxDimension / longest
        let target = CGSize(width: size.width * scale, height: size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: target, format: format)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: target))
        }
    }
}
