import SwiftUI
import ARKit
import RealityKit
import UIKit
import simd

// Add this file to an iOS SwiftUI App target and use ArenaScannerView()
// from ContentView. Set NSCameraUsageDescription in the target's Info.
struct ArenaScannerView: View {
    @StateObject private var scanner = ArenaScanner()
    @State private var clearArea = false

    var body: some View {
        ZStack(alignment: .bottom) {
            ScannerCamera(scanner: scanner).ignoresSafeArea()
            VStack(alignment: .leading, spacing: 12) {
                Text("REALZONE AR · Escanear arena").font(.headline)
                Text(scanner.status).font(.subheadline)
                Toggle("Confirmo que el piso está despejado", isOn: $clearArea)
                Button("Iniciar / reiniciar escaneo") {
                    clearArea = false
                    scanner.start()
                }
                .buttonStyle(.bordered)
                Button("Generar objetos de prueba") {
                    scanner.placeMarkers()
                }
                .buttonStyle(.borderedProminent)
                .disabled(!clearArea || !scanner.isScanning)
                Text("Camina despacio. No corras mirando la pantalla. Revisa los puntos antes de jugar.")
                    .font(.caption)
            }
            .padding()
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22))
            .padding()
        }
        .onDisappear { scanner.stop() }
    }
}

@MainActor
final class ArenaScanner: ObservableObject {
    @Published private(set) var status = "Inicia el escaneo y apunta hacia el piso y las paredes."
    @Published private(set) var isScanning = false
    let view = ARView(frame: .zero, cameraMode: .ar, automaticallyConfigureSession: false)
    private var markers: [AnchorEntity] = []

    func start() {
        guard ARWorldTrackingConfiguration.isSupported,
              ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh) else {
            status = "Este prototipo necesita un dispositivo compatible con reconstrucción LiDAR."
            return
        }
        clearMarkers()
        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal, .vertical]
        config.sceneReconstruction = ARWorldTrackingConfiguration.supportsSceneReconstruction(.meshWithClassification) ? .meshWithClassification : .mesh
        config.environmentTexturing = .automatic
        view.debugOptions.insert(.showSceneUnderstanding)
        view.session.run(config, options: [.resetTracking, .removeExistingAnchors])
        isScanning = true
        status = "Escaneando. Recorre despacio el área despejada y mira hacia sus superficies."
    }

    func stop() {
        view.session.pause()
        isScanning = false
    }

    private func clearMarkers() {
        for marker in markers { view.scene.removeAnchor(marker) }
        markers.removeAll()
    }

    func placeMarkers() {
        guard isScanning, let frame = view.session.currentFrame else { return }
        guard case .normal = frame.camera.trackingState else {
            status = "Seguimiento insuficiente. Continúa escaneando con buena iluminación."
            return
        }
        let floors = frame.anchors.compactMap { $0 as? ARPlaneAnchor }
            .filter { $0.alignment == .horizontal && $0.classification == .floor }
        guard let floor = floors.max(by: { $0.extent.x * $0.extent.z < $1.extent.x * $1.extent.z }),
              floor.extent.x >= 1.8, floor.extent.z >= 1.2 else {
            status = "Todavía no se detecta una superficie de piso suficientemente amplia."
            return
        }
        clearMarkers()
        // Provisional points inside the largest detected floor's estimated extent.
        // The player must visually verify them; this is not obstacle/path validation.
        let offset = min(floor.extent.x * 0.2, 0.6)
        let spots: [(Float, UIColor, String)] = [
            (-offset, .systemCyan, "shield"), (offset, .systemGreen, "energy")
        ]
        for (x, color, name) in spots {
            let local = SIMD4<Float>(floor.center.x + x, floor.center.y + 0.65, floor.center.z, 1)
            let world = floor.transform * local
            let anchor = AnchorEntity(world: SIMD3<Float>(world.x, world.y, world.z))
            anchor.name = name
            let marker = ModelEntity(mesh: .generateSphere(radius: 0.10),
                                     materials: [SimpleMaterial(color: color, isMetallic: true)])
            anchor.addChild(marker)
            view.scene.addAnchor(anchor)
            markers.append(anchor)
        }
        view.debugOptions.remove(.showSceneUnderstanding)
        status = "Dos puntos de prueba anclados: azul = escudo; verde = energía. Comprueba que estén en lugares seguros."
    }
}

private struct ScannerCamera: UIViewRepresentable {
    let scanner: ArenaScanner
    func makeUIView(context: Context) -> ARView { scanner.view }
    func updateUIView(_ uiView: ARView, context: Context) {}
}
