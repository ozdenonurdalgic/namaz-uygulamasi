import SwiftUI

@main
struct NamazApp: App {
    @State private var depo = DuaDepo()

    init() { Fontlar.kaydet() }

    var body: some Scene {
        WindowGroup {
            KokGorunum().environment(depo)
        }
    }
}
