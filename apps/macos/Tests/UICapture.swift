#if TESTING
import SwiftUI
import AppKit

@main @MainActor struct FictionalUICapture {
    private var model:AppModel
    private let output:String
    init(){
        let args=CommandLine.arguments
        output=args.last ?? ""
        let store=VaultStore(directory:FileManager.default.temporaryDirectory.appendingPathComponent("autarke-fictional-ui-"+UUID().uuidString))
        let model=AppModel(store:store)
        model.preferences.language=args.contains("--english") ? "en":"es"
        model.preferences.appearance=args.contains("--light") ? "light":"dark"
        if !args.contains("--onboarding") {
            let phrase=String(repeating:"abandon ",count:23)+"art"
            if let keys=try? CryptoBridge.keys(phrase){
                let params=Derivation(originalDomain:"https://www.example.test:443",domain:"www.example.test:443",username:"alice@example.test")
                let deterministic=Credential(title:"Ejemplo / Example",url:"https://www.example.test",displayUsername:"Alice (descriptivo / display)",notes:"Datos públicos ficticios / Public fictional data",favorite:true,derivation:params)
                let conventional=Credential(title:"Convencional / Conventional",kind:"conventional",password:"PUBLIC-FICTIONAL-ONLY-2026!")
                var state=VaultState();state.credentials=[deterministic,conventional]
                #if SOVEREIGN
                if args.contains("--sovereignty"), let result=try? Sovereignty.enrollment(phrase) {
                    state.sovereignty=result.0
                    model.page="sovereignty"
                }
                #endif
                if let data=try? store.save(state,key:keys.vault,expected:nil,cancel:Cancellation()){
                    model.installFictionalState(state,keys:keys,ciphertext:data);model.selection=deterministic.id
                }
            }
        }
        if args.contains("--settings"){model.page="settings"}
        self.model=model
    }
    static func main(){
        let capture=FictionalUICapture()
        let app=NSApplication.shared
        app.setActivationPolicy(.regular)
        let window=NSWindow(contentRect:NSRect(x:0,y:0,width:1100,height:760),styleMask:[.titled,.closable,.resizable],backing:.buffered,defer:false)
        window.title="Autarké — simulated UI / interfaz simulada"
        window.appearance=NSAppearance(named:capture.model.preferences.appearance=="dark" ? .darkAqua:.aqua)
        let content=VStack(spacing:0){
            Text(capture.model.t("SIMULATED UI · public fictional keys · no Keychain authentication verified","INTERFAZ SIMULADA · claves públicas ficticias · Keychain no verificado"))
                .font(.caption.weight(.semibold)).foregroundStyle(Color.black).frame(maxWidth:.infinity).frame(height:30)
                .background(Color(red:196.0/255,green:154.0/255,blue:98.0/255))
            RootView().environmentObject(capture.model)
        }.preferredColorScheme(capture.model.preferences.appearance=="dark" ? .dark:.light)
        window.contentView=NSHostingView(rootView:content)
        window.center();window.makeKeyAndOrderFront(nil);app.activate(ignoringOtherApps:true)
        DispatchQueue.main.asyncAfter(deadline:.now()+2){capture.capture()}
        withExtendedLifetime(window){app.run()}
    }
    private func capture(){
        guard let view=NSApp.windows.first(where:{$0.isVisible})?.contentView,let bitmap=view.bitmapImageRepForCachingDisplay(in:view.bounds) else{exit(2)}
        view.cacheDisplay(in:view.bounds,to:bitmap)
        if let data=bitmap.representation(using:.png,properties:[:]){try? data.write(to:URL(fileURLWithPath:output),options:.atomic)}
        try? FileManager.default.removeItem(at:model.store.directory)
        exit(0)
    }
}
#endif
