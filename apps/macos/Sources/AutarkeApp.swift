import SwiftUI

@main struct AutarkeApp:App {
    @StateObject private var model=AppModel()
    var body:some Scene {
        WindowGroup("Autarké"){RootView().environmentObject(model).preferredColorScheme(model.preferences.appearance=="system" ? nil:(model.preferences.appearance=="dark" ? .dark:.light))}
        .commands {
            CommandGroup(replacing:.newItem){Button(model.t("Lock Autarké","Bloquear Autarké")){model.lock()}.keyboardShortcut("l",modifiers:[.command,.shift])}
        }
    }
}
