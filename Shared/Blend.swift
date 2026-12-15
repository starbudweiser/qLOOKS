// qLOOKS — fichiers Blender (.blend) : lecteur maison (en-tête, blocs, description « SDNA »), maillages, transformations,
// modificateur miroir et couleurs de base des matériaux. Les autres modificateurs et les textures ne sont pas appliqués.
import AppKit
import Compression
import SceneKit

enum Blend {
    struct Result { let root: SCNNode; let triangles: Int }

    static func handles(_ url: URL) -> Bool { url.pathExtension.lowercased() == "blend" }

    // MARK: Entrées

    static func load(_ url: URL) -> Result? {
        guard let data = contents(url), let file = File(data) else { return nil }
        return Builder(file).build()
    }

    /// Image d'aperçu enregistrée par Blender (bloc « TEST », RVBA, lignes de bas en haut) : on ne décompresse que le début.
    static func embeddedThumbnail(_ url: URL) -> CGImage? {
        guard let data = contents(url, limit: 1 << 20), let h = Header(data) else { return nil }
        var p = h.size
        while let b = h.block(data, at: p) {
            if b.code == "TEST", b.length >= 8, b.start + b.length <= data.count {
                let w = data.int32(b.start), height = data.int32(b.start + 4)
                guard w > 0, height > 0, w <= 1024, height <= 1024, b.length >= 8 + w * height * 4 else { return nil }
                var pixels = Data(count: w * height * 4)
                let base = data.startIndex + b.start + 8
                for y in 0..<height {
                    let from = base + (height - 1 - y) * w * 4
                    pixels.replaceSubrange(y * w * 4..<(y + 1) * w * 4, with: data[from..<from + w * 4])
                }
                guard let provider = CGDataProvider(data: pixels as CFData) else { return nil }
                return CGImage(width: w, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w * 4,
                               space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.last.rawValue),
                               provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
            }
            if b.code == "ENDB" { break }
            p = b.start + b.length
        }
        return nil
    }

    // MARK: Décompression

    private static let maxSize = 768 << 20

    static func contents(_ url: URL, limit: Int = maxSize) -> Data? {
        guard let raw = try? Data(contentsOf: url, options: .mappedIfSafe), raw.count > 24 else { return nil }
        if raw.starts(with: [0x28, 0xB5, 0x2F, 0xFD]) { return unzstd(raw, limit: limit) }
        if raw.starts(with: [0x1F, 0x8B]) { return gunzip(raw, limit: limit) }
        return raw
    }

    private static func unzstd(_ raw: Data, limit: Int) -> Data? {
        guard let stream = ZSTD_createDStream() else { return nil }
        defer { ZSTD_freeDStream(stream) }
        var out = Data()
        var buffer = [UInt8](repeating: 0, count: 1 << 18)
        return raw.withUnsafeBytes { (src: UnsafeRawBufferPointer) -> Data? in
            var input = ZSTD_inBuffer(src: src.baseAddress, size: src.count, pos: 0)
            while out.count < limit {
                let before = input.pos
                var produced = 0
                let status = buffer.withUnsafeMutableBytes { dst -> Int in
                    var output = ZSTD_outBuffer(dst: dst.baseAddress, size: dst.count, pos: 0)
                    let r = ZSTD_decompressStream(stream, &output, &input)
                    produced = output.pos
                    return ZSTD_isError(r) != 0 ? -1 : r
                }
                if status < 0 { return out.isEmpty ? nil : out }
                out.append(contentsOf: buffer[0..<produced])
                if produced == 0 && input.pos == before { break }
                if input.pos >= input.size && produced < buffer.count { break }
            }
            return out
        }
    }

    /// Ancienne compression de Blender (avant 3.0) : gzip.
    private static func gunzip(_ raw: Data, limit: Int) -> Data? {
        let flags = raw[raw.startIndex + 3]
        var p = 10
        if flags & 4 != 0 { p += 2 + Int(raw[raw.startIndex + 10]) | Int(raw[raw.startIndex + 11]) << 8 }
        for bit in [UInt8(8), 16] where flags & bit != 0 {
            while p < raw.count, raw[raw.startIndex + p] != 0 { p += 1 }
            p += 1
        }
        if flags & 2 != 0 { p += 2 }
        guard p < raw.count else { return nil }
        var out = Data(), offset = p
        do {
            let filter = try InputFilter(.decompress, using: .zlib) { count -> Data? in
                let n = min(count, raw.count - offset)
                guard n > 0 else { return nil }
                defer { offset += n }
                return raw.subdata(in: raw.startIndex + offset..<raw.startIndex + offset + n)
            }
            while out.count < limit, let chunk = try filter.readData(ofLength: 1 << 18) { out.append(chunk) }
        } catch { return out.isEmpty ? nil : out }
        return out
    }

    // MARK: En-tête et blocs

    struct Block { let code: String; let start: Int; let length: Int; let old: UInt64; let sdna: Int; let count: Int; var owner = -1 }

    /// Deux formats : « BLENDER-v402 » (12 octets) et, depuis Blender 5.0, « BLENDER17-01v0500 » (17 octets, blocs 64 bits).
    struct Header {
        let size: Int, pointer: Int, large: Bool

        init?(_ d: Data) {
            guard d.count > 17, d.starts(with: Array("BLENDER".utf8)) else { return nil }
            let c = d[d.startIndex + 7]
            if c == UInt8(ascii: "_") || c == UInt8(ascii: "-") {
                guard d[d.startIndex + 8] == UInt8(ascii: "v") else { return nil }      // gros-boutiste : abandonné depuis longtemps
                size = 12; pointer = c == UInt8(ascii: "_") ? 4 : 8; large = false
            } else {
                guard d[d.startIndex + 12] == UInt8(ascii: "v") else { return nil }
                size = 17; pointer = 8; large = true
            }
        }

        func block(_ d: Data, at p: Int) -> Block? {
            let head = large ? 32 : 16 + pointer
            guard p + head <= d.count else { return nil }
            let code = String(decoding: d[d.startIndex + p..<d.startIndex + p + 4].prefix { $0 != 0 }, as: UTF8.self)
            let b: Block
            if large {
                b = Block(code: code, start: p + head, length: d.int64(p + 16), old: UInt64(bitPattern: Int64(d.int64(p + 8))), sdna: d.int32(p + 4), count: d.int64(p + 24))
            } else {
                let old = pointer == 8 ? UInt64(bitPattern: Int64(d.int64(p + 8))) : UInt64(UInt32(truncatingIfNeeded: d.int32(p + 8)))
                b = Block(code: code, start: p + head, length: d.int32(p + 4), old: old, sdna: d.int32(p + 8 + pointer), count: d.int32(p + 12 + pointer))
            }
            return b.length >= 0 ? b : nil
        }
    }

    // MARK: Description des structures

    struct Field { let type: String; let offset: Int; let size: Int; let isPointer: Bool }
    struct Struct { let name: String; let size: Int; let fields: [String: Field] }

    final class File {
        let data: Data
        let header: Header
        private(set) var blocks: [Block] = []
        /// Les adresses ne sont uniques qu'à l'intérieur d'un élément (maillage, objet…) : Blender 5 les réutilise de l'un à l'autre.
        private var identified: [UInt64: Int] = [:]
        private var local: [Int: [UInt64: Int]] = [:]
        private(set) var structs: [Struct] = []
        private var byName: [String: Int] = [:]

        init?(_ d: Data) {
            data = d
            guard let h = Header(d) else { return nil }
            header = h
            var p = h.size
            var dna: Block?
            var owner = -1
            while var b = h.block(d, at: p), b.code != "ENDB", b.start + b.length <= d.count {
                if b.code == "DNA1" { dna = b } else {
                    if b.code == "DATA" { b.owner = owner; local[owner, default: [:]][b.old] = blocks.count }
                    else { owner = blocks.count; b.owner = owner; identified[b.old] = owner }
                    blocks.append(b)
                }
                p = b.start + b.length
            }
            guard let dna, parse(dna) else { return nil }
        }

        private func parse(_ b: Block) -> Bool {
            var p = b.start
            let end = b.start + b.length
            func tag() -> String {
                p = b.start + ((p - b.start + 3) & ~3)
                guard p + 4 <= end else { return "" }
                defer { p += 4 }
                return String(decoding: data[data.startIndex + p..<data.startIndex + p + 4], as: UTF8.self)
            }
            func u32() -> Int { guard p + 4 <= end else { return 0 }; defer { p += 4 }; return data.int32(p) }
            func u16() -> Int { guard p + 2 <= end else { return 0 }; defer { p += 2 }; return data.int16(p) & 0xFFFF }
            func strings(_ n: Int) -> [String] {
                var out: [String] = []
                for _ in 0..<max(0, n) {
                    var q = p
                    while q < end, data[data.startIndex + q] != 0 { q += 1 }
                    out.append(String(decoding: data[data.startIndex + p..<data.startIndex + q], as: UTF8.self))
                    p = q + 1
                    if p >= end { break }
                }
                return out
            }
            guard tag() == "SDNA", tag() == "NAME" else { return false }
            let names = strings(u32())
            guard tag() == "TYPE" else { return false }
            let types = strings(u32())
            guard tag() == "TLEN" else { return false }
            let lengths = types.map { _ in u16() }
            guard tag() == "STRC" else { return false }
            for _ in 0..<u32() {
                let t = u16(), n = u16()
                guard t < types.count else { return false }
                var fields: [String: Field] = [:], offset = 0
                for _ in 0..<n {
                    let ft = u16(), fn = u16()
                    guard ft < types.count, fn < names.count else { return false }
                    var name = Substring(names[fn])
                    let pointer = name.hasPrefix("*") || name.hasPrefix("(")
                    var count = 1
                    while let open = name.lastIndex(of: "["), name.hasSuffix("]") {
                        count *= Int(name[name.index(after: open)..<name.index(before: name.endIndex)]) ?? 1
                        name = name[..<open]
                    }
                    let bare = String(name.drop { $0 == "*" || $0 == "(" }.prefix { $0 != ")" })
                    let size = (pointer ? header.pointer : lengths[ft]) * count
                    fields[bare] = Field(type: types[ft], offset: offset, size: size, isPointer: pointer)
                    offset += size
                }
                byName[types[t]] = structs.count
                structs.append(Struct(name: types[t], size: lengths[t], fields: fields))
            }
            return !structs.isEmpty
        }

        func structure(_ name: String) -> Struct? { byName[name].map { structs[$0] } }

        func block(_ pointer: UInt64, in owner: Int) -> Block? {
            pointer == 0 ? nil : (local[owner]?[pointer] ?? identified[pointer]).map { blocks[$0] }
        }

        func view(_ b: Block) -> View? {
            guard b.sdna < structs.count else { return nil }
            return View(file: self, base: b.start, type: structs[b.sdna], owner: b.owner)
        }

        /// Liste chaînée de Blender (`ListBase`).
        func list(_ base: View?, type: String? = nil) -> [View] {
            guard let base else { return [] }
            var p = base.pointer("first")
            var out: [View] = [], seen = Set<UInt64>()
            var from = base
            while p != 0, seen.insert(p).inserted, out.count < 100_000, let v = from.object(p, type: type) {
                out.append(v); from = v
                p = v.pointer("next") != 0 ? v.pointer("next") : (v.sub("link")?.pointer("next") ?? 0)
            }
            return out
        }
    }

    /// Une structure à une position donnée du fichier.
    struct View {
        let file: File
        let base: Int
        let type: Struct
        let owner: Int

        func block(_ pointer: UInt64) -> Block? { file.block(pointer, in: owner) }

        /// Structure pointée ; `type` force la lecture quand le bloc est générique.
        func object(_ pointer: UInt64, type forced: String? = nil, index: Int = 0) -> View? {
            guard let b = block(pointer) else { return nil }
            let s = forced.flatMap { file.structure($0) } ?? (b.sdna < file.structs.count ? file.structs[b.sdna] : nil)
            guard let s, (index + 1) * s.size <= b.length else { return nil }
            return View(file: file, base: b.start + index * s.size, type: s, owner: b.owner)
        }

        private func at(_ name: String) -> (Field, Int)? {
            guard let f = type.fields[name] else { return nil }
            return (f, base + f.offset)
        }
        func has(_ name: String) -> Bool { type.fields[name] != nil }
        func int(_ name: String) -> Int {
            guard let (f, o) = at(name), o + f.size <= file.data.count else { return 0 }
            switch f.type {
            case "char", "uchar", "int8_t", "uint8_t": return Int(Int8(bitPattern: file.data[file.data.startIndex + o]))
            case "short", "ushort", "int16_t": return file.data.int16(o)
            case "int64_t", "uint64_t": return file.data.int64(o)
            default: return file.data.int32(o)
            }
        }
        func float(_ name: String, _ i: Int = 0) -> Float {
            guard let (f, o) = at(name), (i + 1) * 4 <= f.size, o + f.size <= file.data.count else { return 0 }
            return file.data.float(o + i * 4)
        }
        func pointer(_ name: String) -> UInt64 {
            guard let (f, o) = at(name), f.isPointer, o + file.header.pointer <= file.data.count else { return 0 }
            return file.header.pointer == 8 ? UInt64(bitPattern: Int64(file.data.int64(o))) : UInt64(UInt32(truncatingIfNeeded: file.data.int32(o)))
        }
        func string(_ name: String) -> String {
            guard let (f, o) = at(name), o + f.size <= file.data.count else { return "" }
            return String(decoding: file.data[file.data.startIndex + o..<file.data.startIndex + o + f.size].prefix { $0 != 0 }, as: UTF8.self)
        }
        /// Chaîne allouée à part (`char *name`).
        func text(_ name: String) -> String {
            guard let b = block(pointer(name)) else { return "" }
            return String(decoding: file.data[file.data.startIndex + b.start..<file.data.startIndex + b.start + b.length].prefix { $0 != 0 }, as: UTF8.self)
        }
        func sub(_ name: String) -> View? {
            guard let (f, o) = at(name), !f.isPointer, let s = file.structure(f.type) else { return nil }
            return View(file: file, base: o, type: s, owner: owner)
        }
        func matrix(_ name: String) -> simd_float4x4 {
            guard has(name) else { return matrix_identity_float4x4 }
            var m = simd_float4x4()
            for c in 0..<4 { for r in 0..<4 { m[c][r] = float(name, c * 4 + r) } }
            return m
        }
    }

    // MARK: Scène

    private final class Builder {
        let file: File
        private var worlds: [Int: simd_float4x4] = [:]
        private var materials: [UInt64: SCNMaterial] = [:]
        private var triangles = 0
        private let limit = 3_000_000

        init(_ f: File) { file = f }

        func build() -> Result? {
            let root = SCNNode()
            for ob in objects() where ob.int("type") == 1 {                   // 1 : maillage
                guard triangles < limit, let mesh = ob.object(ob.pointer("data")), mesh.type.name == "Mesh",
                      let node = node(mesh, ob) else { continue }
                node.simdTransform = world(ob, depth: 0)
                root.addChildNode(node)
            }
            return triangles > 0 ? Result(root: root, triangles: triangles) : nil
        }

        /// Objets visibles de la scène courante ; à défaut, tous ceux du fichier.
        private func objects() -> [View] {
            var out: [View] = [], seen = Set<Int>()
            func visible(_ ob: View) -> Bool { (ob.has("visibility_flag") ? ob.int("visibility_flag") : ob.int("restrictflag")) & 1 == 0 }
            func walk(_ c: View, depth: Int) {
                guard depth < 32, c.int("flag") & 1 == 0 else { return }      // collection masquée dans les vues
                for link in file.list(c.sub("gobject")) {
                    if let ob = link.object(link.pointer("ob")), seen.insert(ob.base).inserted, visible(ob) { out.append(ob) }
                }
                for link in file.list(c.sub("children")) {
                    if let child = link.object(link.pointer("collection")) { walk(child, depth: depth + 1) }
                }
            }
            if let glob = file.blocks.first(where: { $0.code == "GLOB" }).flatMap({ file.view($0) }),
               let scene = glob.object(glob.pointer("curscene")), let master = scene.object(scene.pointer("master_collection")) {
                walk(master, depth: 0)
            }
            if out.isEmpty { out = file.blocks.filter { $0.code == "OB" }.compactMap { file.view($0) }.filter(visible) }
            return out
        }

        private func world(_ ob: View, depth: Int) -> simd_float4x4 {
            if let m = worlds[ob.base] { return m }
            func v3(_ a: String, _ d: Float) -> SIMD3<Float> {
                ob.has(a) ? SIMD3(ob.float(a, 0), ob.float(a, 1), ob.float(a, 2)) : SIMD3(repeating: d)
            }
            let loc = v3("loc", 0) + v3("dloc", 0)
            var scale = v3(ob.has("size") ? "size" : "scale", 1)
            if ob.has("dscale") { scale *= v3("dscale", 1) }
            var rotation = matrix_identity_float4x4
            let mode = ob.int("rotmode")
            if mode == 0 {
                let q = simd_quatf(ix: ob.float("quat", 1), iy: ob.float("quat", 2), iz: ob.float("quat", 3), r: ob.float("quat", 0))
                if simd_length(q.vector) > 0 { rotation = simd_float4x4(q.normalized) }
            } else if mode == -1 {
                let axis = v3("rotAxis", 0)
                if simd_length(axis) > 0 { rotation = simd_float4x4(simd_quatf(angle: ob.float("rotAngle"), axis: simd_normalize(axis))) }
            } else {
                let orders = [[0, 1, 2], [0, 2, 1], [1, 0, 2], [1, 2, 0], [2, 0, 1], [2, 1, 0]]
                for axis in orders[max(0, min(5, mode - 1))] {
                    var a = SIMD3<Float>(); a[axis] = 1
                    rotation = simd_float4x4(simd_quatf(angle: ob.float("rot", axis), axis: a)) * rotation
                }
            }
            var local = rotation * simd_float4x4(diagonal: SIMD4(scale, 1))
            local.columns.3 = SIMD4(loc, 1)
            if depth < 32, let parent = ob.object(ob.pointer("parent")) {
                local = world(parent, depth: depth + 1) * ob.matrix("parentinv") * local
            }
            worlds[ob.base] = local
            return local
        }

        // MARK: Données d'un maillage

        private func floats(_ mesh: View, _ pointer: UInt64, _ count: Int) -> [Float]? {
            guard count > 0, let b = mesh.block(pointer), b.length >= count * 4 else { return nil }
            return file.data.array(b.start, count)
        }
        private func ints(_ mesh: View, _ pointer: UInt64, _ count: Int) -> [Int32]? {
            guard count > 0, let b = mesh.block(pointer), b.length >= count * 4 else { return nil }
            return file.data.array(b.start, count)
        }

        /// Attribut nommé : stockage de Blender 5 (`attribute_storage`), sinon couches `CustomData`.
        private func attribute(_ mesh: View, _ name: String, domain: String) -> UInt64 {
            if let storage = mesh.sub("attribute_storage") {
                let n = storage.int("dna_attributes_num")
                for i in 0..<max(0, min(n, 4096)) {
                    guard let a = storage.object(storage.pointer("dna_attributes"), index: i), a.text("name") == name else { continue }
                    guard a.int("storage_type") == 0, let array = a.object(a.pointer("data")) else { return 0 }
                    return array.pointer("data")
                }
            }
            guard let custom = mesh.sub(domain) else { return 0 }
            for i in 0..<max(0, min(custom.int("totlayer"), 4096)) {
                if let layer = custom.object(custom.pointer("layers"), index: i), layer.string("name") == name { return layer.pointer("data") }
            }
            return 0
        }

        private struct Geometry {
            var positions: [SIMD3<Float>]
            var corners: [Int32]
            var offsets: [Int32]
            var material: [Int32]
            var flat: [UInt8]
        }

        private func geometry(_ mesh: View) -> Geometry? {
            let nv = mesh.int("totvert"), nf = mesh.int("totpoly"), nc = mesh.int("totloop")
            guard nv > 0, nf > 0, nc > 0, nv < 20_000_000, nc < 40_000_000, nf < 20_000_000 else { return nil }
            var g = Geometry(positions: [], corners: [], offsets: [], material: [], flat: [])
            var p = attribute(mesh, "position", domain: "vdata")
            if p != 0, let f = floats(mesh, p, nv * 3) {
                g.positions = (0..<nv).map { SIMD3(f[$0 * 3], f[$0 * 3 + 1], f[$0 * 3 + 2]) }
            } else if let v = mesh.object(mesh.pointer("mvert"), type: "MVert"), let b = mesh.block(mesh.pointer("mvert")), b.length >= nv * v.type.size {
                g.positions = (0..<nv).map { let o = b.start + $0 * v.type.size; return SIMD3(file.data.float(o), file.data.float(o + 4), file.data.float(o + 8)) }
            } else { return nil }

            p = attribute(mesh, ".corner_vert", domain: "ldata")
            if p != 0, let c = ints(mesh, p, nc) {
                g.corners = c
            } else if let b = mesh.block(mesh.pointer("mloop")), b.length >= nc * 8 {
                g.corners = (0..<nc).map { Int32(file.data.int32(b.start + $0 * 8)) }
            } else { return nil }

            if let o = ints(mesh, mesh.pointer("poly_offset_indices"), nf + 1) {
                g.offsets = o
                let m = attribute(mesh, "material_index", domain: "pdata")
                if m != 0, let idx = ints(mesh, m, nf) { g.material = idx }
                let s = attribute(mesh, "sharp_face", domain: "pdata")
                if s != 0, let b = mesh.block(s), b.length >= nf { g.flat = file.data.array(b.start, nf) }
            } else if let poly = mesh.object(mesh.pointer("mpoly"), type: "MPoly"), let b = mesh.block(mesh.pointer("mpoly")), b.length >= nf * poly.type.size {
                var offsets: [Int32] = [], end = 0
                for i in 0..<nf {
                    let v = View(file: file, base: b.start + i * poly.type.size, type: poly.type, owner: b.owner)
                    offsets.append(Int32(v.int("loopstart"))); end = v.int("loopstart") + v.int("totloop")
                    g.material.append(Int32(v.int("mat_nr")))
                    g.flat.append(v.int("flag") & 1 == 0 ? 1 : 0)
                }
                g.offsets = offsets + [Int32(end)]
            } else { return nil }
            return g
        }

        private func node(_ mesh: View, _ ob: View) -> SCNNode? {
            guard let g = geometry(mesh) else { return nil }
            let nf = g.offsets.count - 1

            // Normales de faces (Newell) puis de sommets, pour le lissage.
            var faceNormals = [SIMD3<Float>](repeating: SIMD3(0, 0, 1), count: nf)
            var smooth = [SIMD3<Float>](repeating: .zero, count: g.positions.count)
            var faces = [[Int]](repeating: [], count: nf)
            for f in 0..<nf {
                let a = Int(g.offsets[f]), b = Int(g.offsets[f + 1])
                guard a >= 0, b - a >= 3, b <= g.corners.count else { continue }
                let verts = (a..<b).map { Int(g.corners[$0]) }
                guard verts.allSatisfy({ $0 >= 0 && $0 < g.positions.count }) else { continue }
                var n = SIMD3<Float>.zero
                for i in verts.indices {
                    let p = g.positions[verts[i]], q = g.positions[verts[(i + 1) % verts.count]]
                    n += SIMD3((p.y - q.y) * (p.z + q.z), (p.z - q.z) * (p.x + q.x), (p.x - q.x) * (p.y + q.y))
                }
                if simd_length(n) > 0 { faceNormals[f] = simd_normalize(n) }
                for v in verts { smooth[v] += faceNormals[f] }
                faces[f] = verts
            }

            var parts: [Int: (p: [SIMD3<Float>], n: [SIMD3<Float>])] = [:]
            for f in 0..<nf where !faces[f].isEmpty {
                let verts = faces[f]
                let slot = f < g.material.count ? Int(g.material[f]) : 0
                let flat = f < g.flat.count && g.flat[f] != 0
                for t in Self.triangulate(verts.map { g.positions[$0] }, normal: faceNormals[f]) {
                    let v = verts[t]
                    parts[slot, default: ([], [])].p.append(g.positions[v])
                    parts[slot, default: ([], [])].n.append(flat || simd_length(smooth[v]) == 0 ? faceNormals[f] : simd_normalize(smooth[v]))
                }
            }

            for axis in mirrors(ob) {
                for (slot, part) in parts where triangles + part.p.count / 3 < limit {
                    var p = part.p, n = part.n
                    for i in stride(from: 0, to: p.count, by: 3) {          // ordre inversé : les faces restent tournées vers l'extérieur
                        var tp = [p[i], p[i + 2], p[i + 1]], tn = [n[i], n[i + 2], n[i + 1]]
                        for k in 0..<3 { tp[k][axis] = -tp[k][axis]; tn[k][axis] = -tn[k][axis]; p[i + k] = tp[k]; n[i + k] = tn[k] }
                    }
                    parts[slot]!.p += p; parts[slot]!.n += n
                }
            }

            let node = SCNNode()
            for (slot, part) in parts.sorted(by: { $0.key < $1.key }) where !part.p.isEmpty {
                let positions = SCNGeometrySource(vertices: part.p.map { SCNVector3($0.x, $0.y, $0.z) })
                let normals = SCNGeometrySource(normals: part.n.map { SCNVector3($0.x, $0.y, $0.z) })
                let element = SCNGeometryElement(indices: Array(0..<Int32(part.p.count)), primitiveType: .triangles)
                let geo = SCNGeometry(sources: [positions, normals], elements: [element])
                geo.materials = [material(mesh, ob, slot)]
                node.addChildNode(SCNNode(geometry: geo))
                triangles += part.p.count / 3
            }
            return node.childNodes.isEmpty ? nil : node
        }

        /// Axes des modificateurs miroir actifs (bits 3, 4, 5 : X, Y, Z), autour de l'origine de l'objet.
        private func mirrors(_ ob: View) -> [Int] {
            var out: [Int] = []
            for m in file.list(ob.sub("modifiers")) where m.type.name == "MirrorModifierData" {
                guard let head = m.sub("modifier"), head.int("mode") & 1 != 0, m.pointer("mirror_ob") == 0 else { continue }
                let flag = m.int("flag")
                for axis in 0..<3 where flag & (1 << (3 + axis)) != 0 { out.append(axis) }
            }
            return out
        }

        /// Découpage en triangles d'une face quelconque (oreilles), indices locaux à la face.
        static func triangulate(_ p: [SIMD3<Float>], normal: SIMD3<Float>) -> [Int] {
            let n = p.count
            if n == 3 { return [0, 1, 2] }
            if n == 4 { return [0, 1, 2, 0, 2, 3] }
            var out: [Int] = []
            func fan(_ r: [Int]) { for i in 1..<r.count - 1 { out += [r[0], r[i], r[i + 1]] } }
            var ring = Array(0..<n)
            if n > 256 { fan(ring); return out }
            let a = abs(normal)
            let (u, v) = a.z >= a.x && a.z >= a.y ? (0, 1) : a.y >= a.x ? (2, 0) : (1, 2)
            let sign: Float = normal[3 - u - v] < 0 ? -1 : 1
            let q = p.map { SIMD2($0[u], $0[v] * sign) }
            func cross(_ a: SIMD2<Float>, _ b: SIMD2<Float>, _ c: SIMD2<Float>) -> Float { (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x) }
            while ring.count > 3 {
                var cut = false
                for i in ring.indices {
                    let i0 = ring[(i + ring.count - 1) % ring.count], i1 = ring[i], i2 = ring[(i + 1) % ring.count]
                    guard cross(q[i0], q[i1], q[i2]) > 0 else { continue }
                    if ring.contains(where: { k in
                        k != i0 && k != i1 && k != i2 && cross(q[i0], q[i1], q[k]) >= 0 && cross(q[i1], q[i2], q[k]) >= 0 && cross(q[i2], q[i0], q[k]) >= 0
                    }) { continue }
                    out += [i0, i1, i2]; ring.remove(at: i); cut = true
                    break
                }
                if !cut { break }
            }
            fan(ring)
            return out
        }

        // MARK: Matériaux

        private func material(_ mesh: View, _ ob: View, _ slot: Int) -> SCNMaterial {
            var pointer: UInt64 = 0
            var holder = mesh
            // Un emplacement peut être porté par l'objet (matbits) au lieu du maillage.
            if slot >= 0, slot < ob.int("totcol"), let bits = ob.block(ob.pointer("matbits")), slot < bits.length,
               file.data[file.data.startIndex + bits.start + slot] != 0 {
                holder = ob; pointer = entry(ob, ob.pointer("mat"), slot)
            } else if slot >= 0, slot < mesh.int("totcol") {
                pointer = entry(mesh, mesh.pointer("mat"), slot)
            }
            if let m = materials[pointer] { return m }
            var color = SIMD3<Float>(repeating: 0.6), metallic: Float = 0, roughness: Float = 0.5
            if let m = holder.object(pointer) {
                color = SIMD3(m.float("r"), m.float("g"), m.float("b")); metallic = m.float("metallic"); roughness = m.float("roughness")
                if let tree = m.object(m.pointer("nodetree")),
                   let bsdf = file.list(tree.sub("nodes")).first(where: { $0.string("idname") == "ShaderNodeBsdfPrincipled" }) {
                    for socket in file.list(bsdf.sub("inputs")) {
                        guard let value = socket.object(socket.pointer("default_value")) else { continue }
                        switch socket.string("name") {
                        case "Base Color": color = SIMD3(value.float("value", 0), value.float("value", 1), value.float("value", 2))
                        case "Metallic": metallic = value.float("value")
                        case "Roughness": roughness = value.float("value")
                        default: break
                        }
                    }
                }
            }
            let out = SCNMaterial()
            out.lightingModel = .blinn            // comme la vue « solide » de Blender : la couleur reste lisible
            // Couleurs de Blender : linéaires.
            let linear = CGColorSpace(name: CGColorSpace.linearSRGB)!
            out.diffuse.contents = CGColor(colorSpace: linear, components: [CGFloat(color.x), CGFloat(color.y), CGFloat(color.z), 1]).flatMap { NSColor(cgColor: $0) } ?? NSColor.gray
            let shine = CGFloat(min(1, max(0, 1 - roughness)))
            out.specular.contents = NSColor(white: 0.08 + 0.4 * shine * CGFloat(0.5 + 0.5 * min(1, max(0, metallic))), alpha: 1)
            out.shininess = 0.1 + 0.7 * shine
            out.isDoubleSided = true
            materials[pointer] = out
            return out
        }

        private func entry(_ holder: View, _ array: UInt64, _ i: Int) -> UInt64 {
            let size = file.header.pointer
            guard let b = holder.block(array), (i + 1) * size <= b.length else { return 0 }
            let o = b.start + i * size
            return size == 8 ? UInt64(bitPattern: Int64(file.data.int64(o))) : UInt64(UInt32(truncatingIfNeeded: file.data.int32(o)))
        }
    }
}

private extension Data {
    func int16(_ o: Int) -> Int { Int(withUnsafeBytes { $0.loadUnaligned(fromByteOffset: o, as: Int16.self) }) }
    func int32(_ o: Int) -> Int { Int(withUnsafeBytes { $0.loadUnaligned(fromByteOffset: o, as: Int32.self) }) }
    func int64(_ o: Int) -> Int { Int(withUnsafeBytes { $0.loadUnaligned(fromByteOffset: o, as: Int64.self) }) }
    func float(_ o: Int) -> Float { withUnsafeBytes { $0.loadUnaligned(fromByteOffset: o, as: Float.self) } }
    func array<T: BitwiseCopyable>(_ o: Int, _ count: Int) -> [T] {
        withUnsafeBytes { raw in (0..<count).map { raw.loadUnaligned(fromByteOffset: o + $0 * MemoryLayout<T>.stride, as: T.self) } }
    }
}
