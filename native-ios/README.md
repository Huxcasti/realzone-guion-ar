# REALZONE AR — prototipo nativo iOS

La versión web permanece intacta. Esta carpeta contiene una vista SwiftUI que utiliza ARKit y RealityKit para activar la reconstrucción LiDAR, detectar planos horizontales y verticales, visualizar la malla de reconstrucción y colocar dos marcadores de prueba anclados al mundo.

## Configuración en Mac
1. Instala una versión de Xcode compatible con tu macOS y tu iPhone: https://developer.apple.com/xcode/system-requirements/
2. Crea un proyecto iOS App, Product Name REALZONE AR, interfaz SwiftUI, lenguaje Swift.
3. Añade ArenaScannerView.swift al target de la app.
4. En ContentView, devuelve ArenaScannerView() desde body.
5. En la pestaña Info del target añade Privacy - Camera Usage Description (NSCameraUsageDescription): "REALZONE AR usa la cámara para escanear la arena y colocar objetos virtuales".
6. En Signing & Capabilities selecciona tu equipo de desarrollo. Conecta un iPhone compatible con LiDAR, habilita Developer Mode si se solicita y ejecuta el proyecto en el dispositivo.
7. En un lugar despejado, inicia el escaneo, camina despacio, confirma que el piso está despejado y genera los marcadores. Comprueba visualmente su ubicación.

## Alcance y límites
- Prototipo de código fuente, todavía no compilado ni probado en un iPhone.
- Los marcadores utilizan la extensión estimada de un piso detectado. No hay todavía detección integral de obstáculos, garantía de accesibilidad ni validación de rutas.
- Los puntos permanecen anclados durante la sesión; persistencia entre sesiones, generación avanzada de posiciones, recolección y multijugador quedan pendientes.
- No se guardan ni se transmiten imágenes ni mapas en esta versión.
- No correr mirando la pantalla. No jugar cerca de tráfico, escaleras ni zonas peligrosas.

## Próxima etapa
Validar el escaneo en un dispositivo real, filtrar puntos por la geometría reconstruida y compartir el sistema de coordenadas con otro jugador mediante ARWorldMap o sesiones colaborativas.

Documentación:
- https://developer.apple.com/documentation/arkit/visualizing-and-interacting-with-a-reconstructed-scene
- https://developer.apple.com/documentation/arkit/creating-a-multiuser-ar-experience
