import SwiftUI

struct ZandarApp: App {
    var body: some Scene {
        WindowGroup {
            RootView(startsInGame: ProcessInfo.processInfo.arguments.contains("-demo"))
        }
    }
}

@_cdecl("main")
func main(argc: Int32, argv: UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>) -> Int32 {
    ZandarApp.main()
    return 0
}
