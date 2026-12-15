// qLOOKS — vue d'aperçu d'un modèle 3D : rotation à la souris, rotation lente au départ, informations en pied.
import AppKit
import SceneKit

/// SceneKit fait glisser la vue avec la molette : on la remplace par un zoom (rapprochement vers le centre d'orbite).
final class ZoomSCNView: SCNView {
    var onZoom: (() -> Void)?

    override func scrollWheel(with event: NSEvent) {
        let step = event.scrollingDeltaY * (event.hasPreciseScrollingDeltas ? 0.1 : 1)
        guard step != 0, let cam = pointOfView else { return }
        onZoom?()
        let t = defaultCameraController.target, p = cam.worldPosition
        let d = SCNVector3(p.x - t.x, p.y - t.y, p.z - t.z)
        let dist = (d.x * d.x + d.y * d.y + d.z * d.z).squareRoot()
        guard dist > 0 else { return }
        let k = min(20, max(0.2, dist * pow(0.9, max(-4, min(4, step))))) / dist
        cam.worldPosition = SCNVector3(t.x + d.x * k, t.y + d.y * k, t.z + d.z * k)
    }
}

@MainActor
final class ModelView: NSView {
    private let scn = ZoomSCNView()
    private let info = NSTextField(labelWithString: "")
    private let holderKey = "turn"

    init(loaded: Model3D.Loaded) {
        super.init(frame: NSRect(x: 0, y: 0, width: 720, height: 520))
        appearance = NSAppearance(named: .darkAqua)
        wantsLayer = true
        layer?.backgroundColor = CGColor(srgbRed: 0.118, green: 0.118, blue: 0.118, alpha: 1)
        scn.translatesAutoresizingMaskIntoConstraints = false
        info.translatesAutoresizingMaskIntoConstraints = false
        addSubview(scn); addSubview(info)
        info.font = .monospacedDigitSystemFont(ofSize: 11, weight: .regular)
        info.textColor = NSColor(srgbRed: 0.667, green: 0.667, blue: 0.667, alpha: 1)
        NSLayoutConstraint.activate([
            scn.topAnchor.constraint(equalTo: topAnchor), scn.leadingAnchor.constraint(equalTo: leadingAnchor), scn.trailingAnchor.constraint(equalTo: trailingAnchor),
            scn.bottomAnchor.constraint(equalTo: info.topAnchor, constant: -6),
            info.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14), info.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            info.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8),
        ])
        if let root = loaded.root {
            let (x, y, z) = Model3D.dimensions(root)
            let f = NumberFormatter(); f.maximumFractionDigits = 2; f.locale = L.locale
            let dims = [x, y, z].map { f.string(from: NSNumber(value: $0)) ?? "" }.joined(separator: " × ")
            let tri = NumberFormatter(); tri.numberStyle = .decimal; tri.locale = L.locale
            info.stringValue = [loaded.format, L.t("m3d.tris", tri.string(from: NSNumber(value: loaded.triangles)) ?? ""), dims].joined(separator: "  ·  ")
            let scene = Model3D.scene(for: root, pbr: loaded.pbr)
            scn.scene = scene
            scn.allowsCameraControl = true
            scn.onZoom = { [weak self] in self?.stopTurning() }
            scn.preferredFramesPerSecond = 60
            scn.antialiasingMode = .multisampling4X
            scn.backgroundColor = NSColor(srgbRed: 0.118, green: 0.118, blue: 0.118, alpha: 1)
            if let holder = scene.rootNode.childNodes.first {
                holder.runAction(.repeatForever(.rotateBy(x: 0, y: .pi * 2, z: 0, duration: 28)), forKey: holderKey)
            }
        }
    }

    required init?(coder: NSCoder) { fatalError() }

    private func stopTurning() {
        scn.scene?.rootNode.childNodes.first?.removeAction(forKey: holderKey)    // l'utilisateur prend la main : fin de la rotation lente
    }

    override func mouseDown(with event: NSEvent) {
        stopTurning()
        super.mouseDown(with: event)
    }
}
