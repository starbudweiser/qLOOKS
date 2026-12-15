// qLOOKS — textures DirectDraw Surface (.dds) : l'image, ses dimensions, sa compression (BC1…BC7) et ses mipmaps.
// La vignette du Finder reste celle de macOS. Fiche reprise de l'aperçu de mORTEX.
import Foundation
import ImageIO
import UniformTypeIdentifiers

enum DDS {
    static func handles(_ url: URL) -> Bool { url.pathExtension.lowercased() == "dds" }

    struct Info { let width: Int, height: Int, mipmaps: Int; let compression: String }

    static func info(_ header: Data) -> Info? {
        guard header.count >= 128, header.starts(with: Array("DDS ".utf8)) else { return nil }
        func u32(_ o: Int) -> Int { Int(header.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: o, as: UInt32.self) }) }
        let fourCC = String(decoding: header[header.startIndex + 84..<header.startIndex + 88].prefix { $0 != 0 }, as: UTF8.self)
        let compression: String
        if fourCC == "DX10", header.count >= 148 {
            compression = dxgiName(u32(128))
        } else {
            compression = ["DXT1": "BC1 (DXT1)", "DXT3": "BC2 (DXT3)", "DXT5": "BC3 (DXT5)", "ATI1": "BC4", "BC4U": "BC4",
                           "ATI2": "BC5", "BC5U": "BC5"][fourCC] ?? (fourCC.isEmpty ? L.t("dds.raw") : fourCC)
        }
        return Info(width: u32(16), height: u32(12), mipmaps: max(1, u32(28)), compression: compression)
    }

    private static func dxgiName(_ code: Int) -> String {
        switch code {
        case 70...72: return "BC1"
        case 73...75: return "BC2"
        case 76...78: return "BC3"
        case 79...81: return "BC4"
        case 82...84: return "BC5"
        case 94...96: return "BC6H"
        case 97...99: return "BC7"
        case 27...29: return "RGBA8"
        case 87...93: return "BGRA8"
        default: return "DXGI \(code)"
        }
    }

    static func html(for url: URL) -> String? {
        guard let handle = try? FileHandle(forReadingFrom: url) else { return nil }
        defer { try? handle.close() }
        guard let header = try? handle.read(upToCount: 148), let info = info(header) else { return nil }
        let size = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0

        var picture = "<p class=\"muted\">\(escape(L.t("dds.unreadable")))</p>"
        // 1024 px au plus : l'aperçu reste léger et s'ouvre vite.
        if let source = CGImageSourceCreateWithURL(url as CFURL, nil),
           let image = CGImageSourceCreateThumbnailAtIndex(source, 0, [kCGImageSourceCreateThumbnailFromImageAlways: true,
                                                                       kCGImageSourceThumbnailMaxPixelSize: 1024] as CFDictionary) {
            let data = NSMutableData()
            if let out = CGImageDestinationCreateWithData(data, UTType.png.identifier as CFString, 1, nil) {
                CGImageDestinationAddImage(out, image, nil)
                if CGImageDestinationFinalize(out) { picture = "<img src=\"data:image/png;base64,\((data as Data).base64EncodedString())\">" }
            }
        }
        let rows = [(L.t("dds.size"), "\(info.width) × \(info.height)"), (L.t("dds.compression"), info.compression),
                    (L.t("dds.mipmaps"), "\(info.mipmaps)"),
                    (L.t("dds.weight"), ByteCountFormatter.string(fromByteCount: Int64(size), countStyle: .file))]
        let table = rows.map { "<tr><th>\(escape($0.0))</th><td>\(escape($0.1))</td></tr>" }.joined()
        return """
        <!doctype html><html><head><meta charset="utf-8">
        <meta http-equiv="Content-Security-Policy" content="default-src 'none'; img-src data:; style-src 'unsafe-inline'">
        <style>
        :root{color-scheme:dark light;--bg:#1e1e1e;--t:#fff;--tm:#aaa;--c1:#2c2c2c;--c2:#222}
        @media (prefers-color-scheme:light){:root{--bg:#f7f1e3;--t:#1c180e;--tm:#5c533d;--c1:#e6dcc4;--c2:#efe7d3}}
        body{margin:0;padding:24px;background:var(--bg);color:var(--t);font:13px/1.45 -apple-system,BlinkMacSystemFont,sans-serif}
        .cols{display:flex;gap:28px;align-items:flex-start}
        .info{flex:0 0 240px;min-width:0}
        .pic{flex:1;min-width:0;display:flex;justify-content:center}
        h1{font-size:18px;margin:0 0 14px;word-break:break-all}
        th{text-align:left;color:var(--tm);font-weight:400;padding:2px 16px 2px 0}
        table{border-collapse:collapse}td{padding:2px 0}
        img{max-width:100%;max-height:calc(100vh - 48px);border-radius:6px;background:repeating-conic-gradient(var(--c1) 0 25%,var(--c2) 0 50%) 0 0/16px 16px}
        .muted{color:var(--tm)}
        </style></head><body><div class="cols">
        <div class="info"><h1>\(escape(url.lastPathComponent))</h1><table>\(table)</table></div>
        <div class="pic">\(picture)</div>
        </div></body></html>
        """
    }

    private static func escape(_ s: String) -> String {
        s.replacingOccurrences(of: "&", with: "&amp;").replacingOccurrences(of: "<", with: "&lt;").replacingOccurrences(of: ">", with: "&gt;")
    }
}
