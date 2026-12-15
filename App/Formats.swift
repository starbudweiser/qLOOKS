// qLOOKS — registre des formats pris en charge, version par version. Pour ajouter un format : une ligne dans `all` avec la version
// qui l'apporte ; la liste des versions et la page « Formats » s'en déduisent.
import Foundation

enum FormatCategory: String, CaseIterable, Identifiable {
    case video, image, model, archive, document, font, dev, geo
    var id: String { rawValue }
    var titleKey: String { "fm.cat." + rawValue }
    var symbol: String {
        switch self {
        case .video: return "film"
        case .image: return "photo"
        case .model: return "cube"
        case .archive: return "archivebox"
        case .document: return "doc.text"
        case .font: return "textformat"
        case .dev: return "chevron.left.forwardslash.chevron.right"
        case .geo: return "map"
        }
    }
}

struct FormatEntry: Identifiable {
    let name: String
    let exts: [String]
    let category: FormatCategory
    let since: String
    let preview: Bool
    let thumbnail: Bool
    var noteKey: String?
    /// Clé du nom affiché quand il doit être traduit (`name` reste l'identifiant).
    var nameKey: String?
    var id: String { name }
    var title: String { nameKey.map { L.t($0) } ?? name }
}

enum Formats {
    /// Versions ayant apporté un format, de la plus ancienne à la plus récente.
    static let versions = Set(all.map(\.since)).sorted { $0.compare($1, options: .numeric) == .orderedAscending }

    static let all: [FormatEntry] = [
        // 1.0.0
        FormatEntry(name: "QuickTime", exts: ["mov"], category: .video, since: "1.0.0", preview: true, thumbnail: true, noteKey: "fm.note.mov"),
        FormatEntry(name: "Matroska", exts: ["mkv"], category: .video, since: "1.0.0", preview: true, thumbnail: true, noteKey: "fm.note.mkv"),
        // 1.1.0
        FormatEntry(name: "SVG", exts: ["svg"], category: .image, since: "1.1.0", preview: false, thumbnail: true, noteKey: "fm.note.svg"),
        FormatEntry(name: "EPS", exts: ["eps"], category: .image, since: "1.1.0", preview: true, thumbnail: true, noteKey: "fm.note.eps"),
        FormatEntry(name: "Illustrator / FreeHand", exts: ["ai"], category: .image, since: "1.1.0", preview: true, thumbnail: false, noteKey: "fm.note.ai"),
        FormatEntry(name: "STL", exts: ["stl"], category: .model, since: "1.1.0", preview: true, thumbnail: true),
        FormatEntry(name: "OBJ", exts: ["obj"], category: .model, since: "1.1.0", preview: true, thumbnail: true),
        FormatEntry(name: "PLY", exts: ["ply"], category: .model, since: "1.1.0", preview: true, thumbnail: true),
        FormatEntry(name: "USD", exts: ["usd", "usda", "usdc", "usdz"], category: .model, since: "1.1.0", preview: true, thumbnail: true),
        FormatEntry(name: "Alembic", exts: ["abc"], category: .model, since: "1.1.0", preview: true, thumbnail: true),
        FormatEntry(name: "Collada", exts: ["dae"], category: .model, since: "1.1.0", preview: true, thumbnail: true),
        FormatEntry(name: "SceneKit", exts: ["scn"], category: .model, since: "1.1.0", preview: true, thumbnail: true),
        FormatEntry(name: "3MF", exts: ["3mf"], category: .model, since: "1.1.0", preview: true, thumbnail: true),
        FormatEntry(name: "3D Studio", exts: ["3ds"], category: .model, since: "1.1.0", preview: true, thumbnail: true),
        FormatEntry(name: "LightWave", exts: ["lwo", "lws"], category: .model, since: "1.1.0", preview: true, thumbnail: true),
        FormatEntry(name: "Cinema 4D", exts: ["c4d"], category: .model, since: "1.1.0", preview: true, thumbnail: true, noteKey: "fm.note.c4d"),
        FormatEntry(name: "3ds Max", exts: ["max"], category: .model, since: "1.1.0", preview: true, thumbnail: true, noteKey: "fm.note.max"),
        FormatEntry(name: "ZIP", exts: ["zip"], category: .archive, since: "1.1.0", preview: true, thumbnail: false),
        FormatEntry(name: "TAR / TGZ / GZ", exts: ["tar", "tgz", "tar.gz", "gz"], category: .archive, since: "1.1.0", preview: true, thumbnail: false),
        FormatEntry(name: "RAR", exts: ["rar"], category: .archive, since: "1.1.0", preview: true, thumbnail: false),
        FormatEntry(name: "7-Zip", exts: ["7z"], category: .archive, since: "1.1.0", preview: true, thumbnail: false),
        FormatEntry(name: "DMG", exts: ["dmg"], category: .archive, since: "1.1.0", preview: true, thumbnail: false, noteKey: "fm.note.dmg"),
        FormatEntry(name: "Dossiers", exts: [], category: .archive, since: "1.1.0", preview: true, thumbnail: false, nameKey: "fm.name.folders"),
        FormatEntry(name: "Markdown", exts: ["md", "markdown", "qmd", "rmd"], category: .document, since: "1.1.0", preview: true, thumbnail: false),
        FormatEntry(name: "Code source", exts: ["swift", "py", "js", "ts", "c", "cpp", "h", "m", "java", "go", "rs", "rb", "php", "sh", "json", "yml", "xml", "sql", "css"], category: .dev, since: "1.1.0", preview: true, thumbnail: false, noteKey: "fm.note.code", nameKey: "fm.name.code"),
        FormatEntry(name: "Applications et modules", exts: ["app", "appex", "framework", "bundle", "plugin", "dylib"], category: .dev, since: "1.1.0", preview: true, thumbnail: false, noteKey: "fm.note.apps", nameKey: "fm.name.apps"),
        FormatEntry(name: "GPX", exts: ["gpx"], category: .geo, since: "1.1.0", preview: true, thumbnail: false),
        // 1.2.0
        FormatEntry(name: "WebM", exts: ["webm"], category: .video, since: "1.2.0", preview: true, thumbnail: true, noteKey: "fm.note.ff"),
        FormatEntry(name: "AVI", exts: ["avi"], category: .video, since: "1.2.0", preview: true, thumbnail: true, noteKey: "fm.note.ff"),
        FormatEntry(name: "Windows Media", exts: ["wmv", "asf"], category: .video, since: "1.2.0", preview: true, thumbnail: true, noteKey: "fm.note.ff"),
        FormatEntry(name: "Flash Video", exts: ["flv", "f4v"], category: .video, since: "1.2.0", preview: true, thumbnail: true, noteKey: "fm.note.ff"),
        FormatEntry(name: "Ogg Video", exts: ["ogv", "ogm"], category: .video, since: "1.2.0", preview: true, thumbnail: true, noteKey: "fm.note.ff"),
        FormatEntry(name: "RealMedia", exts: ["rm", "rmvb"], category: .video, since: "1.2.0", preview: true, thumbnail: true, noteKey: "fm.note.ff"),
        FormatEntry(name: "MXF", exts: ["mxf"], category: .video, since: "1.2.0", preview: true, thumbnail: true, noteKey: "fm.note.ff"),
        FormatEntry(name: "DivX", exts: ["divx"], category: .video, since: "1.2.0", preview: true, thumbnail: true, noteKey: "fm.note.ff"),
        // 1.3.0
        FormatEntry(name: "Nadeo GBX", exts: ["gbx"], category: .model, since: "1.3.0", preview: true, thumbnail: true, noteKey: "fm.note.gbx"),
        // 1.4.0
        FormatEntry(name: "ePUB", exts: ["epub"], category: .document, since: "1.4.0", preview: true, thumbnail: true, noteKey: "fm.note.epub", nameKey: "fm.name.epub"),
        // 1.5.0
        FormatEntry(name: "TrueType / OpenType", exts: ["ttf", "otf", "ttc", "otc", "dfont"], category: .font, since: "1.5.0", preview: true, thumbnail: true, noteKey: "fm.note.font", nameKey: "fm.name.font"),
        // 1.6.0
        FormatEntry(name: "glTF binaire", exts: ["glb"], category: .model, since: "1.6.0", preview: true, thumbnail: false, noteKey: "fm.note.glb"),
        // 1.7.0
        FormatEntry(name: "Blender", exts: ["blend"], category: .model, since: "1.7.0", preview: true, thumbnail: true, noteKey: "fm.note.blend"),
        FormatEntry(name: "DirectDraw Surface", exts: ["dds"], category: .image, since: "1.7.0", preview: true, thumbnail: false, noteKey: "fm.note.dds"),
    ]

    static func supported(in version: String) -> [FormatEntry] { all.filter { $0.since.compare(version, options: .numeric) != .orderedDescending } }
    static func isNew(_ e: FormatEntry, in version: String) -> Bool { e.since == version }
}
