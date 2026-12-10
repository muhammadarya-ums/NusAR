import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController

    // Ukuran awal seperti tablet lanskap (tata letak lebar), tetapi tidak
    // melebihi 90% layar. Ukuran minimum = ponsel terkecil yang diuji,
    // agar tata letak tidak pernah terpotong saat jendela dikecilkan.
    let visible = (self.screen ?? NSScreen.main)?.visibleFrame
      ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
    self.contentMinSize = NSSize(width: 400, height: 640)
    self.setContentSize(NSSize(
      width: max(400, min(1280, visible.width * 0.9)),
      height: max(640, min(820, visible.height * 0.9))))
    self.title = "NusAR"
    self.center()

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()
  }
}
