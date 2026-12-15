// qLOOKS — glTF binaire (.glb) : lecteur maison, géométrie, hiérarchie, matériaux PBR et textures.
// Non géré : compression Draco / Meshopt, accesseurs « sparse », animations, squelettes.
import AppKit
import Foundation
import SceneKit

enum GLB {
    struct Result { var root: SCNNode; var triangles: Int; var textured: Bool; var pbr: Bool }

    static func handles(_ url: URL) -> Bool { url.pathExtension.lowercased() == "glb" }

    static func load(_ url: URL) -> Result? {
        guard let file = try? Data(contentsOf: url, options: .mappedIfSafe), file.count > 20 else { return nil }
        func u32(_ o: Int) -> Int { Int(file.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: o, as: UInt32.self) }) }
        guard u32(0) == 0x4654_6C67 else { return nil }                       // "glTF"
        var json: [String: Any]?
        var bin = Data()
        var p = 12
        while p + 8 <= file.count {
            let len = u32(p), type = u32(p + 4)
            let s = p + 8, e = min(file.count, s + len)
            guard e >= s else { break }
            if type == 0x4E4F_534A { json = (try? JSONSerialization.jsonObject(with: file.subdata(in: s..<e))) as? [String: Any] }
            else if type == 0x004E_4942, bin.isEmpty { bin = file.subdata(in: s..<e) }
            p = s + ((len + 3) & ~3)
        }
        guard let j = json else { return nil }
        return Builder(j, bin, url.deletingLastPathComponent()).build()
    }

    private final class Builder {
        let j: [String: Any]; let bin: Data; let dir: URL
        let buffers: [[String: Any]], views: [[String: Any]], accessors: [[String: Any]]
        var tri = 0, textured = false, pbr = false
        var imageCache: [Int: CGImage] = [:]
        var materialCache: [Int: SCNMaterial] = [:]
        var meshCache: [Int: [(SCNGeometry, Int)]] = [:]
        var extBuffers: [Int: Data] = [:]

        init(_ j: [String: Any], _ bin: Data, _ dir: URL) {
            self.j = j; self.bin = bin; self.dir = dir
            buffers = j["buffers"] as? [[String: Any]] ?? []
            views = j["bufferViews"] as? [[String: Any]] ?? []
            accessors = j["accessors"] as? [[String: Any]] ?? []
        }

        func num(_ d: [String: Any], _ k: String) -> Int? { (d[k] as? NSNumber)?.intValue }

        func bufferData(_ i: Int) -> Data? {
            guard i < buffers.count else { return nil }
            if let u = buffers[i]["uri"] as? String {
                if let c = extBuffers[i] { return c }
                let d = Self.data(fromURI: u, dir: dir); if let d { extBuffers[i] = d }; return d
            }
            return i == 0 ? bin : nil
        }

        static func data(fromURI u: String, dir: URL) -> Data? {
            if u.hasPrefix("data:"), let c = u.firstIndex(of: ",") {
                let head = u[u.startIndex..<c], body = String(u[u.index(after: c)...])
                return head.hasSuffix(";base64") ? Data(base64Encoded: body) : body.removingPercentEncoding.flatMap { Data($0.utf8) }
            }
            let f = dir.appendingPathComponent(u.removingPercentEncoding ?? u)
            return try? Data(contentsOf: f)
        }

        func viewData(_ i: Int) -> Data? {
            guard i < views.count, let b = bufferData(num(views[i], "buffer") ?? 0) else { return nil }
            let off = num(views[i], "byteOffset") ?? 0, len = num(views[i], "byteLength") ?? 0
            guard off >= 0, len >= 0, off + len <= b.count else { return nil }
            return b.subdata(in: off..<(off + len))
        }

        /// Lit un accesseur en flottants (entiers normalisés convertis) ; `count` éléments de `comps` composantes.
        func floats(_ ai: Int) -> (data: [Float], comps: Int)? {
            guard ai < accessors.count else { return nil }
            let a = accessors[ai]
            guard let ct = num(a, "componentType"), let count = num(a, "count"), let type = a["type"] as? String else { return nil }
            let comps = ["SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16][type] ?? 0
            let size = [5120: 1, 5121: 1, 5122: 2, 5123: 2, 5125: 4, 5126: 4][ct] ?? 0
            guard comps > 0, size > 0, count >= 0, count < 20_000_000 else { return nil }
            let normalized = (a["normalized"] as? Bool) ?? false
            var out = [Float](repeating: 0, count: count * comps)
            guard let bv = num(a, "bufferView"), bv < views.count, let d = viewData(bv) else { return (out, comps) }   // sans vue : zéros
            let stride = max(num(views[bv], "byteStride") ?? 0, comps * size)
            let base = num(a, "byteOffset") ?? 0
            guard count == 0 || base + (count - 1) * stride + comps * size <= d.count else { return nil }
            d.withUnsafeBytes { r in
                for i in 0..<count { for c in 0..<comps {
                    let o = base + i * stride + c * size
                    let v: Float
                    switch ct {
                    case 5126: v = r.loadUnaligned(fromByteOffset: o, as: Float.self)
                    case 5120: let x = r.loadUnaligned(fromByteOffset: o, as: Int8.self); v = normalized ? max(Float(x) / 127, -1) : Float(x)
                    case 5121: let x = r.loadUnaligned(fromByteOffset: o, as: UInt8.self); v = normalized ? Float(x) / 255 : Float(x)
                    case 5122: let x = r.loadUnaligned(fromByteOffset: o, as: Int16.self); v = normalized ? max(Float(x) / 32767, -1) : Float(x)
                    case 5123: let x = r.loadUnaligned(fromByteOffset: o, as: UInt16.self); v = normalized ? Float(x) / 65535 : Float(x)
                    default: v = Float(r.loadUnaligned(fromByteOffset: o, as: UInt32.self))
                    }
                    out[i * comps + c] = v
                } }
            }
            return (out, comps)
        }

        func indices(_ ai: Int) -> [UInt32]? {
            guard ai < accessors.count, let count = num(accessors[ai], "count"), let ct = num(accessors[ai], "componentType"),
                  let bv = num(accessors[ai], "bufferView"), bv < views.count, let d = viewData(bv) else { return nil }
            let size = ct == 5125 ? 4 : ct == 5123 ? 2 : 1
            let stride = max(num(views[bv], "byteStride") ?? 0, size), base = num(accessors[ai], "byteOffset") ?? 0
            guard count == 0 || base + (count - 1) * stride + size <= d.count else { return nil }
            var out = [UInt32](repeating: 0, count: count)
            d.withUnsafeBytes { r in
                for i in 0..<count {
                    let o = base + i * stride
                    out[i] = ct == 5125 ? r.loadUnaligned(fromByteOffset: o, as: UInt32.self)
                        : ct == 5123 ? UInt32(r.loadUnaligned(fromByteOffset: o, as: UInt16.self)) : UInt32(r.loadUnaligned(fromByteOffset: o, as: UInt8.self))
                }
            }
            return out
        }

        // MARK: Images et matériaux

        func image(_ ti: Int) -> CGImage? {
            guard let tex = (j["textures"] as? [[String: Any]]).flatMap({ ti < $0.count ? $0[ti] : nil }) else { return nil }
            var src = num(tex, "source")
            if src == nil, let ext = tex["extensions"] as? [String: Any] {          // WebP / KTX : non géré, on prend un éventuel repli
                for (_, v) in ext { if let s = (v as? [String: Any]).flatMap({ num($0, "source") }) { src = s } }
            }
            guard let si = src, let imgs = j["images"] as? [[String: Any]], si < imgs.count else { return nil }
            if let c = imageCache[si] { return c }
            let im = imgs[si]
            var data: Data?
            if let bv = num(im, "bufferView") { data = viewData(bv) } else if let u = im["uri"] as? String { data = Self.data(fromURI: u, dir: dir) }
            guard let d = data, let s = CGImageSourceCreateWithData(d as CFData, nil), let img = CGImageSourceCreateImageAtIndex(s, 0, nil) else { return nil }
            // Réduit les textures géantes : 4096 px suffisent pour un aperçu.
            let out = Self.limit(img, 4096)
            imageCache[si] = out; return out
        }

        static func limit(_ img: CGImage, _ maxSide: Int) -> CGImage {
            let m = max(img.width, img.height)
            guard m > maxSide else { return img }
            let k = Double(maxSide) / Double(m), w = Int(Double(img.width) * k), h = Int(Double(img.height) * k)
            guard let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return img }
            ctx.interpolationQuality = .high; ctx.draw(img, in: CGRect(x: 0, y: 0, width: w, height: h))
            return ctx.makeImage() ?? img
        }

        /// Extrait un canal (0 = R, 1 = G, 2 = B) en niveaux de gris : glTF range rugosité (G) et métal (B) dans la même image.
        static func channel(_ img: CGImage, _ ch: Int) -> CGImage? {
            let w = img.width, h = img.height
            guard let rgba = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                       bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
            rgba.draw(img, in: CGRect(x: 0, y: 0, width: w, height: h))
            guard let px = rgba.data?.assumingMemoryBound(to: UInt8.self),
                  let g = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w, space: CGColorSpaceCreateDeviceGray(),
                                    bitmapInfo: CGImageAlphaInfo.none.rawValue), let gp = g.data?.assumingMemoryBound(to: UInt8.self) else { return nil }
            for i in 0..<(w * h) { gp[i] = px[i * 4 + ch] }
            return g.makeImage()
        }

        func color(_ a: [Any]?, _ d: [CGFloat]) -> NSColor {
            let v = (a ?? []).compactMap { ($0 as? NSNumber).map { CGFloat(truncating: $0) } }
            let c = v.count >= 3 ? v : d
            return NSColor(srgbRed: c[0], green: c[1], blue: c[2], alpha: v.count >= 4 ? v[3] : 1)
        }

        func material(_ mi: Int?) -> SCNMaterial {
            let key = mi ?? -1
            if let c = materialCache[key] { return c }
            let m = SCNMaterial(); m.lightingModel = .physicallyBased; pbr = true
            m.diffuse.contents = NSColor(white: 0.8, alpha: 1); m.metalness.contents = 0.0; m.roughness.contents = 0.6
            m.isDoubleSided = true
            if let mi, let ms = j["materials"] as? [[String: Any]], mi < ms.count {
                let d = ms[mi]
                m.isDoubleSided = (d["doubleSided"] as? Bool) ?? false
                let pm = d["pbrMetallicRoughness"] as? [String: Any] ?? [:]
                let base = color(pm["baseColorFactor"] as? [Any], [1, 1, 1])
                if let t = (pm["baseColorTexture"] as? [String: Any]).flatMap({ num($0, "index") }), let img = image(t) {
                    m.diffuse.contents = img; textured = true
                    m.multiply.contents = base                                    // facteur × texture
                } else { m.diffuse.contents = base }
                if let t = (pm["metallicRoughnessTexture"] as? [String: Any]).flatMap({ num($0, "index") }), let img = image(t) {
                    m.roughness.contents = Self.channel(img, 1); m.metalness.contents = Self.channel(img, 2)
                    // Les facteurs multiplient la texture : approximation par l'intensité du canal.
                    m.roughness.intensity = CGFloat(truncating: (pm["roughnessFactor"] as? NSNumber) ?? 1)
                    m.metalness.intensity = CGFloat(truncating: (pm["metallicFactor"] as? NSNumber) ?? 1)
                } else {
                    m.metalness.contents = (pm["metallicFactor"] as? NSNumber)?.doubleValue ?? 1.0
                    m.roughness.contents = (pm["roughnessFactor"] as? NSNumber)?.doubleValue ?? 1.0
                }
                if let t = (d["normalTexture"] as? [String: Any]).flatMap({ num($0, "index") }), let img = image(t) { m.normal.contents = img }
                if let t = (d["occlusionTexture"] as? [String: Any]).flatMap({ num($0, "index") }), let img = image(t) { m.ambientOcclusion.contents = Self.channel(img, 0) }
                if let t = (d["emissiveTexture"] as? [String: Any]).flatMap({ num($0, "index") }), let img = image(t) { m.emission.contents = img }
                else if let e = d["emissiveFactor"] as? [Any] { let c = color(e, [0, 0, 0]); if c.redComponent + c.greenComponent + c.blueComponent > 0 { m.emission.contents = c } }
                switch d["alphaMode"] as? String {
                case "BLEND": m.blendMode = .alpha; m.transparencyMode = .aOne; m.writesToDepthBuffer = false
                case "MASK": m.transparencyMode = .aOne; m.shaderModifiers = [.fragment: "if (_output.color.a < \(Self.cutoff(d))) { discard_fragment(); }"]
                default: m.transparencyMode = .aOne
                }
                if d["alphaMode"] as? String == nil || d["alphaMode"] as? String == "OPAQUE" { m.diffuse.wrapS = .repeat }
            }
            for p in [m.diffuse, m.normal, m.metalness, m.roughness, m.ambientOcclusion, m.emission, m.multiply] { p.wrapS = .repeat; p.wrapT = .repeat }
            materialCache[key] = m; return m
        }

        static func cutoff(_ d: [String: Any]) -> String { String(format: "%.3f", (d["alphaCutoff"] as? NSNumber)?.doubleValue ?? 0.5) }

        // MARK: Géométrie

        func geometries(_ mesh: Int) -> [(SCNGeometry, Int)] {
            if let c = meshCache[mesh] { return c }
            var out: [(SCNGeometry, Int)] = []
            let meshes = j["meshes"] as? [[String: Any]] ?? []
            guard mesh < meshes.count else { return [] }
            for prim in meshes[mesh]["primitives"] as? [[String: Any]] ?? [] {
                guard let attrs = prim["attributes"] as? [String: Any], let pa = (attrs["POSITION"] as? NSNumber)?.intValue,
                      let (pos, _) = floats(pa), !pos.isEmpty else { continue }
                if (prim["extensions"] as? [String: Any])?["KHR_draco_mesh_compression"] != nil { continue }
                let n = pos.count / 3
                var idx: [UInt32]
                if let ii = (prim["indices"] as? NSNumber)?.intValue { guard let i = indices(ii) else { continue }; idx = i } else { idx = (0..<UInt32(n)).map { $0 } }
                switch (prim["mode"] as? NSNumber)?.intValue ?? 4 {
                case 4: break
                case 5: idx = stride(from: 0, to: max(0, idx.count - 2), by: 1).flatMap { i in i % 2 == 0 ? [idx[i], idx[i + 1], idx[i + 2]] : [idx[i + 1], idx[i], idx[i + 2]] }
                case 6: idx = stride(from: 1, to: max(1, idx.count - 1), by: 1).flatMap { i in [idx[0], idx[i], idx[i + 1]] }
                default: continue
                }
                idx = idx.prefix(idx.count / 3 * 3).map { $0 }
                guard idx.allSatisfy({ Int($0) < n }) else { continue }
                var P = [SIMD3<Float>](); P.reserveCapacity(n)
                for i in 0..<n { P.append(SIMD3(pos[i * 3], pos[i * 3 + 1], pos[i * 3 + 2])) }
                var sources = [SCNGeometrySource(vertices: P.map { SCNVector3(CGFloat($0.x), CGFloat($0.y), CGFloat($0.z)) })]
                // Normales : celles du fichier, sinon lissées par accumulation.
                var N = [SIMD3<Float>]()
                if let na = (attrs["NORMAL"] as? NSNumber)?.intValue, let (nv, _) = floats(na), nv.count == pos.count {
                    for i in 0..<n { N.append(SIMD3(nv[i * 3], nv[i * 3 + 1], nv[i * 3 + 2])) }
                } else {
                    N = [SIMD3<Float>](repeating: .zero, count: n)
                    var t = 0
                    while t + 2 < idx.count {
                        let a = Int(idx[t]), b = Int(idx[t + 1]), c = Int(idx[t + 2])
                        let f = simd_cross(P[b] - P[a], P[c] - P[a]); N[a] += f; N[b] += f; N[c] += f; t += 3
                    }
                    N = N.map { let l = simd_length($0); return l > 0 ? $0 / l : SIMD3(0, 1, 0) }
                }
                sources.append(SCNGeometrySource(data: N.withUnsafeBufferPointer { Data(buffer: $0) }, semantic: .normal, vectorCount: n, usesFloatComponents: true,
                                                 componentsPerVector: 3, bytesPerComponent: 4, dataOffset: 0, dataStride: MemoryLayout<SIMD3<Float>>.stride))
                if let ta = (attrs["TEXCOORD_0"] as? NSNumber)?.intValue, let (uv, c) = floats(ta), c == 2, uv.count == n * 2 {
                    var U = [SIMD2<Float>](); U.reserveCapacity(n)
                    for i in 0..<n { U.append(SIMD2(uv[i * 2], 1 - uv[i * 2 + 1])) }      // glTF : origine en haut ; SceneKit : en bas
                    sources.append(SCNGeometrySource(data: U.withUnsafeBufferPointer { Data(buffer: $0) }, semantic: .texcoord, vectorCount: n, usesFloatComponents: true,
                                                     componentsPerVector: 2, bytesPerComponent: 4, dataOffset: 0, dataStride: MemoryLayout<SIMD2<Float>>.stride))
                }
                if let ca = (attrs["COLOR_0"] as? NSNumber)?.intValue, let (cv, cc) = floats(ca), cc >= 3, cv.count == n * cc, (j["materials"] as? [Any])?.isEmpty != false {
                    var C = [SIMD4<Float>](); C.reserveCapacity(n)
                    for i in 0..<n { C.append(SIMD4(cv[i * cc], cv[i * cc + 1], cv[i * cc + 2], cc == 4 ? cv[i * cc + 3] : 1)) }
                    sources.append(SCNGeometrySource(data: C.withUnsafeBufferPointer { Data(buffer: $0) }, semantic: .color, vectorCount: n, usesFloatComponents: true,
                                                     componentsPerVector: 4, bytesPerComponent: 4, dataOffset: 0, dataStride: MemoryLayout<SIMD4<Float>>.stride))
                }
                let el = SCNGeometryElement(data: idx.withUnsafeBufferPointer { Data(buffer: $0) }, primitiveType: .triangles, primitiveCount: idx.count / 3, bytesPerIndex: 4)
                let g = SCNGeometry(sources: sources, elements: [el])
                g.materials = [material((prim["material"] as? NSNumber)?.intValue)]
                out.append((g, idx.count / 3))
            }
            meshCache[mesh] = out; return out
        }

        // MARK: Nœuds

        func node(_ i: Int, depth: Int) -> SCNNode? {
            let nodes = j["nodes"] as? [[String: Any]] ?? []
            guard depth < 64, i < nodes.count else { return nil }
            let d = nodes[i]
            let n = SCNNode(); n.name = d["name"] as? String
            func f(_ k: String, _ c: Int) -> [CGFloat]? { (d[k] as? [Any]).flatMap { a in a.count == c ? a.compactMap { ($0 as? NSNumber).map { CGFloat(truncating: $0) } } : nil }.flatMap { $0.count == c ? $0 : nil } }
            if let m = f("matrix", 16) {
                n.transform = SCNMatrix4(m11: m[0], m12: m[1], m13: m[2], m14: m[3], m21: m[4], m22: m[5], m23: m[6], m24: m[7],
                                         m31: m[8], m32: m[9], m33: m[10], m34: m[11], m41: m[12], m42: m[13], m43: m[14], m44: m[15])
            } else {
                if let t = f("translation", 3) { n.position = SCNVector3(t[0], t[1], t[2]) }
                if let r = f("rotation", 4) { n.orientation = SCNQuaternion(r[0], r[1], r[2], r[3]) }
                if let s = f("scale", 3) { n.scale = SCNVector3(s[0], s[1], s[2]) }
            }
            if let mi = num(d, "mesh") {
                for (g, t) in geometries(mi) { let c = SCNNode(geometry: g); n.addChildNode(c); tri += t }
            }
            for c in d["children"] as? [Int] ?? [] { if let cn = node(c, depth: depth + 1) { n.addChildNode(cn) } }
            return n
        }

        func build() -> Result? {
            let root = SCNNode()
            let scenes = j["scenes"] as? [[String: Any]] ?? []
            let si = num(j, "scene") ?? 0
            let roots: [Int] = si < scenes.count ? (scenes[si]["nodes"] as? [Int] ?? []) : []
            for r in roots { if let n = node(r, depth: 0) { root.addChildNode(n) } }
            if tri == 0 {                                                          // pas de scène : tous les maillages à plat
                for m in 0..<(j["meshes"] as? [Any] ?? []).count { for (g, t) in geometries(m) { root.addChildNode(SCNNode(geometry: g)); tri += t } }
            }
            return tri > 0 ? Result(root: root, triangles: tri, textured: textured, pbr: pbr) : nil
        }
    }
}
