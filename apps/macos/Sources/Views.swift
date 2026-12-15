import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct SecretEntry:View {
    var label:String
    @Binding var value:String
    @State private var visible=false
    @EnvironmentObject var model:AppModel
    var body:some View {
        VStack(alignment:.leading){
            if visible{TextEditor(text:$value).accessibilityLabel(label).font(.system(.body,design:.monospaced)).frame(minHeight:65,maxHeight:110)}else{SecureField(label,text:$value)}
            Button(model.t(visible ? "Hide":"Show",visible ? "Ocultar":"Mostrar")){visible.toggle()}.buttonStyle(.link)
        }.onPasteCommand(of:[UTType.plainText]){_ in if let raw=NSPasteboard.general.string(forType:.string){value=raw}}
        .privacySensitive()
    }
}
struct RootView:View {
    @EnvironmentObject var model:AppModel
    @Environment(\.colorScheme) var scheme
    var body:some View {
        VStack(spacing:0){
            HStack{Text("Autarké").font(.title2.weight(.semibold));Spacer();Text(model.t("Experimental · fictional credentials only","Experimental · solo credenciales ficticias")).font(.caption).foregroundStyle(.secondary);Picker(model.t("Language","Idioma"),selection:$model.preferences.language){Text("Español").tag("es");Text("English").tag("en")}.labelsHidden().frame(width:110).onChange(of:model.preferences.language){ model.savePreferences()}}
                .padding()
            if let message=model.message{Text(model.t(message.0,message.1)).font(.callout).padding().frame(maxWidth:.infinity,alignment:.leading).background(Color.orange.opacity(0.13)).accessibilityIdentifier("status")}
            if model.unlocked{UnlockedView().id(model.session)}else{OnboardingView().id(model.session)}
        }.frame(minWidth:900,minHeight:650)
        .background(Color(red:scheme == .dark ? 16.0/255:243.0/255,green:scheme == .dark ? 23.0/255:244.0/255,blue:scheme == .dark ? 20.0/255:236.0/255))
        .tint(scheme == .dark ? Color(red:165.0/255,green:189.0/255,blue:157.0/255):Color(red:82.0/255,green:115.0/255,blue:77.0/255))
        .sheet(item:$model.editor){EditorView(credential:$0).environmentObject(model)}
        .sheet(item:$model.renewal){RenewalView(credential:$0).environmentObject(model)}
        .toolbar {Button{model.lock()}label:{Label(model.t("Lock","Bloquear"),systemImage:"lock.fill")}}
    }
}
struct OnboardingView:View {
    @EnvironmentObject var model:AppModel
    @State private var restoring=false
    @State private var revealGenerated=false
    var body:some View {
        ScrollView{VStack(alignment:.leading,spacing:22){
            Text(model.hasVault ? model.t("Unlock your local vault","Desbloquea tu bóveda local"):model.t("Your seed. Your passwords. Your freedom.","Tu semilla. Tus contraseñas. Tu libertad.")).font(.largeTitle.weight(.medium))
            Text(model.t("Free. Private. Independent.","Gratis. Privado. Independiente.")).foregroundStyle(.secondary)
            Text(model.t("Not audited. Never use real credentials. A compromised device or modified application can expose all secrets. Keep the 24 words offline; conventional passwords and notes cannot be recreated from the seed alone.","Sin auditoría. No uses credenciales reales. Un dispositivo comprometido o una aplicación manipulada puede exponer todos los secretos. Conserva las 24 palabras offline; la frase sola no reconstruye contraseñas convencionales ni notas."))
            if !KeychainStore.hasProfile {Label(model.t("macOS provisioning required. The approved Keychain protection is retained; no weaker store is used.","Hace falta aprovisionamiento macOS. Se conserva la protección Keychain aprobada; no se usa un almacén más débil."),systemImage:"exclamationmark.shield").padding().background(Color.orange.opacity(0.12))}
            if model.hasVault{Button(model.t("Unlock with the system","Desbloquear mediante el sistema")){model.unlock()}.buttonStyle(.borderedProminent).disabled(model.busy)}
            HStack{
                if !model.hasVault{Button(model.t("Create a fictional identity","Crear identidad ficticia")){restoring=false;revealGenerated=false;model.newIdentity()}.disabled(model.busy)}
                Button(model.t("Restore with 24 words","Restaurar con 24 palabras")){model.seed="";model.generated=false;model.allowEmpty=false;restoring=true}.disabled(model.busy)
                if restoring||model.generated{Button(model.t("Cancel and clear","Cancelar y limpiar")){model.lock();restoring=false}}
            }
            if restoring || model.generated {
                if model.generated {
                    Text(revealGenerated ? model.seed:"••••••••  × 24").font(.body.monospaced()).textSelection(.enabled).privacySensitive()
                    Button(model.t(revealGenerated ? "Hide generated seed":"Show generated seed",revealGenerated ? "Ocultar frase generada":"Mostrar frase generada")){revealGenerated.toggle()}
                }else{SecretEntry(label:model.t("24 English BIP39 words","24 palabras inglesas BIP39"),value:$model.seed)}
                if model.generated {
                    Text(model.t("The words were generated by the OS CSPRNG. Record them offline, then confirm words 1, 12 and 24. You cannot choose new identity words manually.","Las palabras proceden del CSPRNG del sistema. Anótalas offline y confirma las palabras 1, 12 y 24. No puedes elegir manualmente las palabras de una identidad nueva."))
                    ForEach(0..<3,id:\.self){index in SecureField(model.t("Word","Palabra")+" \([1,12,24][index])",text:$model.confirmationWords[index])}
                }
                if !model.hasVault {Toggle(model.t("I explicitly authorize creating an empty encrypted vault. This is not recovery of missing conventional passwords or notes.","Autorizo expresamente crear una bóveda cifrada vacía. Esto no recupera contraseñas convencionales ni notas perdidas."),isOn:$model.allowEmpty)}
                Button(model.t("Confirm identity","Confirmar identidad")){model.completeIdentity(restoring:restoring)}.buttonStyle(.borderedProminent).disabled(model.busy || (!restoring && !model.seedConfirmed) || (!model.hasVault && !model.allowEmpty))
            }
            #if SOVEREIGN
            SovereignRecoveryPanel(allowRestore:!model.hasVault)
            #endif
            if model.busy{ProgressView()}
            Text("autarkeproject.org · autarke/v1 · domain-v1").font(.caption.monospaced()).foregroundStyle(.secondary)
        }.padding(35).frame(maxWidth:760,alignment:.leading).frame(maxWidth:.infinity)}
    }
}
struct UnlockedView:View {
    @EnvironmentObject var model:AppModel
    @Environment(\.colorScheme) var scheme
    var body:some View {
        NavigationSplitView {
            List(selection:$model.page){
                sidebarItem("Credentials","Credenciales","key","credentials")
                sidebarItem("Favorites","Favoritos","star","favorites")
                sidebarItem("Trash","Papelera","trash","trash")
                sidebarItem("My identity","Mi identidad","person.crop.circle","identity")
                sidebarItem("Settings","Ajustes","gearshape","settings")
                #if SOVEREIGN
                sidebarItem("Sovereignty","Soberanía","shield","sovereignty")
                #endif
            }.navigationSplitViewColumnWidth(min:160,ideal:180)
        } detail: {
            #if SOVEREIGN
            if model.page=="sovereignty" { SovereigntyView() }
            else { ordinaryDetail }
            #else
            ordinaryDetail
            #endif
        }
    }
    @ViewBuilder private var ordinaryDetail:some View {
            if model.page=="settings"{SettingsView()}
            else if model.page=="identity"{IdentityView()}
            else{CredentialsView()}
    }
    private var sidebarColor:Color {scheme == .dark ? Color(red:232.0/255,green:233.0/255,blue:223.0/255):Color(red:32.0/255,green:43.0/255,blue:37.0/255)}
    private func sidebarItem(_ en:String,_ es:String,_ symbol:String,_ tag:String)->some View {
        Label{Text(model.t(en,es)).foregroundStyle(model.page==tag ? Color(red:232.0/255,green:233.0/255,blue:223.0/255):sidebarColor)}icon:{Image(systemName:symbol).foregroundStyle(model.page==tag ? Color(red:232.0/255,green:233.0/255,blue:223.0/255):sidebarColor)}.tag(tag)
    }
}
struct CredentialsView:View {
    @EnvironmentObject var model:AppModel
    var filtered:[Credential] {(model.vault?.credentials ?? []).filter{c in
        let scope=model.page=="trash" ? c.deletedAt != nil : (c.deletedAt==nil && (model.page != "favorites" || c.favorite))
        return scope && (model.search.isEmpty || [c.title,c.url,c.displayUsername,c.notes,c.derivation?.domain ?? ""].contains{$0.localizedCaseInsensitiveContains(model.search)})
    }}
    var body:some View {
        HSplitView{
            VStack(alignment:.leading){
                TextField(model.t("Search locally","Buscar localmente"),text:$model.search).textFieldStyle(.roundedBorder).padding(.horizontal)
                HStack{Button(model.t("New deterministic","Nueva determinista")){model.editor=Credential(derivation:Derivation(originalDomain:"",domain:"",username:""))};Button(model.t("New conventional","Nueva convencional")){model.editor=Credential(kind:"conventional",password:"")}}.padding(.horizontal).disabled(model.busy)
                List(filtered,selection:$model.selection){c in VStack(alignment:.leading){Text(c.title.isEmpty ? model.t("Untitled","Sin título"):c.title);Text(c.derivation?.domain ?? c.url).font(.caption).foregroundStyle(.secondary)}.tag(c.id)}.disabled(model.busy)
            }.frame(minWidth:270,idealWidth:330)
            if let c=model.vault?.credentials.first(where:{$0.id==model.selection}){CredentialDetail(credential:c).id(c.id)}else{VStack{Image(systemName:"key").font(.largeTitle);Text(model.t("Select a credential","Selecciona una credencial"))}.frame(maxWidth:.infinity,maxHeight:.infinity).foregroundStyle(.secondary)}
        }.onChange(of:model.selection){ model.shownPassword=""}
    }
}
struct CredentialDetail:View {
    let credential:Credential
    @EnvironmentObject var model:AppModel
    @State private var action=""
    @State private var confirm=false
    var body:some View {
        ScrollView{VStack(alignment:.leading,spacing:16){
            Text(credential.title.isEmpty ? model.t("Untitled","Sin título"):credential.title).font(.title)
            Text(credential.url).textSelection(.enabled)
            Text(model.t("Display username: ","Usuario descriptivo: ")+credential.displayUsername).textSelection(.enabled)
            if credential.kind=="conventional" {
                #if SOVEREIGN
                Text(model.t("Stored encrypted. Recovery requires the seed and a sovereign backup.",
                             "Guardada cifrada. Para recuperarla necesitas la frase y un respaldo soberano.")).font(.callout).foregroundStyle(.orange)
                #else
                Text(model.t("Stored encrypted. The seed alone cannot recover this password; sovereign backups are not available until M5.","Guardada cifrada. La frase sola no recupera esta contraseña; no habrá respaldos soberanos hasta M5.")).font(.callout).foregroundStyle(.orange)
                #endif
            }
            if credential.deletedAt==nil {
                HStack{Button(model.shownPassword.isEmpty ? model.t("Show","Mostrar"):model.t("Hide","Ocultar")){if model.shownPassword.isEmpty{model.obtain(credential)}else{model.shownPassword=""}};Button(model.t("Copy","Copiar")){model.obtain(credential,copy:true)}}.disabled(model.busy)
                if !model.shownPassword.isEmpty{Text(model.shownPassword).font(.body.monospaced()).textSelection(.enabled).privacySensitive()}
                HStack{Button(model.t("Edit description","Editar descripción")){model.editor=credential};Button(credential.favorite ? model.t("Remove favorite","Quitar favorito"):model.t("Favorite","Favorito")){model.mutate(credential.id){$0.favorite.toggle()}}}.disabled(model.busy)
                if credential.derivation != nil {Button(model.t("Rotate or renew parameters","Rotar o renovar parámetros")){model.renewal=credential}.disabled(model.busy)}
                Button(role:.destructive){action="trash";confirm=true}label:{Text(model.t("Move to Trash","Mover a Papelera"))}.disabled(model.busy)
            }else{
                Button(model.t("Restore credential","Restaurar credencial")){model.mutate(credential.id){$0.deletedAt=nil}}.disabled(model.busy)
                Button(role:.destructive){action="purge";confirm=true}label:{Text(model.t("Delete permanently","Eliminar definitivamente"))}.disabled(model.busy)
            }
            if let p=credential.derivation{Divider();Text(model.t("Exact derivation parameters","Parámetros exactos de derivación")).font(.headline);ParametersDisplay(parameters:p)
                if !credential.history.isEmpty{DisclosureGroup(model.t("Previous parameters (encrypted operational retention)","Parámetros anteriores (retención operativa cifrada)")){ForEach(Array(credential.history.enumerated()),id:\.offset){_,p in ParametersDisplay(parameters:p);Divider()}}}}
            Divider();Text(model.t("Notes","Notas")).font(.headline);Text(credential.notes).textSelection(.enabled)
        }.padding(25).frame(maxWidth:.infinity,alignment:.leading)}
        .confirmationDialog(model.t("Confirm sensitive operation","Confirma la operación sensible"),isPresented:$confirm,titleVisibility:.visible){
            Button(model.t("Confirm","Confirmar"),role:.destructive){if action=="purge"{model.purge(credential.id)}else{model.mutate(credential.id){$0.deletedAt=max($0.createdAt,UInt64(max(0,Date().timeIntervalSince1970)))}}}
            Button(model.t("Cancel","Cancelar"),role:.cancel){}
        }message:{Text(action=="purge" ? model.t("This cannot be undone. Old snapshots and copies may still retain data.","No se puede deshacer. Snapshots y copias anteriores pueden conservar datos."):model.t("The credential can be restored from Trash.","Podrás restaurar la credencial desde Papelera."))}
    }
}
struct ParametersDisplay:View {
    let parameters:Derivation
    @EnvironmentObject var model:AppModel
    var body:some View {VStack(alignment:.leading,spacing:6){Text(parameters.protocolID+" · "+parameters.normalization).font(.caption.monospaced());Text(model.t("Original domain: ","Dominio original: ")+parameters.originalDomain);Text(model.t("Canonical domain: ","Dominio canónico: ")+parameters.domain);Text(model.t("Exact username: ","Usuario exacto: ")+parameters.username);Text(model.t("Revision: ","Revisión: ")+String(parameters.revision)+" · "+parameters.profile)}.font(.callout).textSelection(.enabled)}
}
struct EditorView:View {
    @EnvironmentObject var model:AppModel
    @Environment(\.dismiss) var dismiss
    @State var draft:Credential
    @State private var strip=false
    @State private var domain=""
    @State private var exactUsername=ExactText(string:"")
    private var username:String {get{exactUsername.string} nonmutating set{exactUsername=ExactText(string:newValue)}}
    @State private var profile="standard-v1"
    @State private var exactPassword=ExactText(string:"")
    private var password:String {get{exactPassword.string} nonmutating set{exactPassword=ExactText(string:newValue)}}
    @State private var length=24
    @State private var groups=[true,true,true,true]
    @State private var acknowledgeDuplicate=false
    @State private var invalid=false
    @State private var confirmPasswordChange=false
    init(credential:Credential){_draft=State(initialValue:credential)}
    var isExisting:Bool {model.vault?.credentials.contains{$0.id==draft.id} ?? false}
    var canonical:String {(try? CryptoBridge.domain(domain,strip:strip)) ?? "—"}
    var proposed:Derivation? {draft.kind=="deterministic" ? Derivation(originalDomain:domain,domain:canonical,username:username,profile:profile):nil}
    var duplicated:Bool {guard let p=proposed,!isExisting else{return false};return model.duplicate(p,excluding:draft.id)}
    var body:some View {
        VStack(alignment:.leading,spacing:15){
            Text(model.t("Credential","Credencial")).font(.title2)
            Form{
                TextField(model.t("Title","Título"),text:$draft.title)
                TextField(model.t("Current descriptive URL","URL descriptiva actual"),text:$draft.url)
                TextField(model.t("Display username (not derivation)","Usuario descriptivo (no derivación)"),text:$draft.displayUsername)
                Text(model.t("Notes","Notas"));TextEditor(text:$draft.notes).accessibilityLabel(model.t("Notes","Notas")).frame(height:75)
                if !isExisting && draft.kind=="deterministic"{
                    Text(model.t("Original domain","Dominio original"));TextEditor(text:$domain).accessibilityLabel(model.t("Original domain","Dominio original")).autocorrectionDisabled(true).frame(height:40)
                    Toggle(model.t("Remove one leading www.","Eliminar un prefijo www."),isOn:$strip)
                    Text(model.t("Canonical: ","Canónico: ")+canonical).font(.callout.monospaced())
                    Text(model.t("Exact derivation username (empty allowed)","Usuario exacto de derivación (puede estar vacío)"));TextEditor(text:Binding(get:{username},set:{username=$0})).accessibilityLabel(model.t("Exact derivation username","Usuario exacto de derivación")).autocorrectionDisabled(true).frame(height:40)
                    Picker(model.t("Profile","Perfil"),selection:$profile){Text(model.t("Standard · 24","Estándar · 24")).tag("standard-v1");Text(model.t("Extended · 32","Ampliado · 32")).tag("extended-v1");Text(model.t("Compatible · 16","Compatible · 16")).tag("compatible-v1");Text("PIN · 6").tag("pin-v1")}
                    Text(model.t("Starts at revision 1. Parameter changes require the renewal flow.","Comienza en revisión 1. Los cambios de parámetros exigen renovación.")).font(.caption)
                    if duplicated{Toggle(model.t("A matching derivation tuple exists. Keep this separate duplicate explicitly.","Ya existe la misma tupla. Conservar este duplicado separado explícitamente."),isOn:$acknowledgeDuplicate)}
                }else if draft.kind=="conventional"{
                    SecretEntry(label:model.t("Conventional password","Contraseña convencional"),value:Binding(get:{password},set:{password=$0}))
                    Stepper(model.t("Generator length: ","Longitud del generador: ")+String(length),value:$length,in:8...128)
                    ForEach(0..<4,id:\.self){i in Toggle(model.t(["Uppercase","Lowercase","Digits","Symbols"][i],["Mayúsculas","Minúsculas","Números","Símbolos"][i]),isOn:$groups[i])}
                    Button(model.t("Generate random password","Generar contraseña aleatoria")){let mask=groups.enumerated().reduce(0){$0|($1.element ? 1<<$1.offset:0)};model.generatedPassword(length:length,groups:mask){value in guard model.editor?.id==draft.id else{return};password=value}}.disabled(model.busy || !groups.contains(true))
                    if length<16 || groups.filter({$0}).count<2 {Text(model.t("This configuration may have low resistance. The service and threat model also matter.","Esta configuración puede ofrecer poca resistencia. También importan el servicio y las amenazas.")).foregroundStyle(.orange)}
                    #if SOVEREIGN
                    Text(model.t("Recover this password with the seed and a sovereign backup that includes it.",
                                 "Para recuperar esta contraseña necesitas la frase y un respaldo soberano que la incluya.")).foregroundStyle(.orange)
                    #else
                    Text(model.t("This password cannot be reconstructed from the seed alone. No full sovereign backup exists until M5.","Esta contraseña no se reconstruye solo con la frase. No hay respaldo soberano completo hasta M5.")).foregroundStyle(.orange)
                    #endif
                }else{Text(model.t("Cryptographic parameters are unchanged here; use renewal to modify them.","Aquí no cambian parámetros criptográficos; utiliza renovación."))}
            }
            .disabled(model.busy)
            if invalid{Text(model.t("Check the fields and their limits.","Comprueba los campos y sus límites.")).foregroundStyle(.red)}
            HStack{Button(model.t("Cancel","Cancelar")){model.editor=nil;dismiss()}.disabled(model.busy);Spacer();Button(model.t("Save encrypted","Guardar cifrado")){save()}.buttonStyle(.borderedProminent).disabled(model.busy || (duplicated && !acknowledgeDuplicate))}
        }.padding(25).frame(width:650).frame(maxHeight:850)
        .confirmationDialog(model.t("Confirm conventional password change","Confirmar cambio de contraseña convencional"),isPresented:$confirmPasswordChange,titleVisibility:.visible){
            Button(model.t("Confirm stored password change","Confirmar cambio almacenado")){model.saveCredential(draft)}
            Button(model.t("Cancel","Cancelar"),role:.cancel){}
        }message:{Text(model.t("This only changes the encrypted local record. Autarké has not changed the external service.","Esto solo cambia el registro local cifrado. Autarké no ha cambiado el servicio externo."))}
        .onAppear{password=draft.password ?? ""}
        .onDisappear{password="";username="";domain="";draft=Credential()}
    }
    func save(){
        if !isExisting && draft.kind=="deterministic"{guard canonical != "—" else{invalid=true;return};draft.derivation=proposed;draft.password=nil}
        if draft.kind=="conventional"{draft.password=password;draft.derivation=nil;draft.history=[]}
        if isExisting && draft.kind=="conventional" && !password.utf8.elementsEqual((model.vault?.credentials.first(where:{$0.id==draft.id})?.password ?? "").utf8) {confirmPasswordChange=true;return}
        model.saveCredential(draft)
    }
}
struct RenewalView:View {
    let credential:Credential
    @EnvironmentObject var model:AppModel
    @Environment(\.dismiss) var dismiss
    @State private var domain=""
    @State private var exactUsername=ExactText(string:"")
    private var username:String {get{exactUsername.string} nonmutating set{exactUsername=ExactText(string:newValue)}}
    @State private var revision=""
    @State private var profile="standard-v1"
    @State private var strip=false
    @State private var show=false
    @State private var confirmed=false
    @State private var oldPassword=""
    @State private var newPassword=""
    @State private var preparation=UUID()
    @State private var candidate:Derivation?
    @State private var invalid=false
    var body:some View {
        VStack(alignment:.leading,spacing:16){
            Text(model.t("Stage a rotation or renewal","Preparar rotación o renovación")).font(.title2)
            Text(model.t("Autarké never changes the password on an external service. Cancel leaves the active credential unchanged.","Autarké no cambia la contraseña de un servicio externo. Cancelar conserva la credencial activa."))
            Form{
                Text(model.t("Derivation domain","Dominio de derivación"));TextEditor(text:$domain).accessibilityLabel(model.t("Derivation domain","Dominio de derivación")).autocorrectionDisabled(true).frame(height:40)
                Toggle(model.t("Remove one leading www.","Eliminar un prefijo www."),isOn:$strip)
                Text(model.t("Exact username","Usuario exacto"));TextEditor(text:Binding(get:{username},set:{username=$0})).accessibilityLabel(model.t("Exact username","Usuario exacto")).autocorrectionDisabled(true).frame(height:40)
                Text(model.t("New revision","Nueva revisión"));TextEditor(text:$revision).accessibilityLabel(model.t("New revision","Nueva revisión")).frame(height:35)
                Picker(model.t("Profile","Perfil"),selection:$profile){ForEach(["standard-v1","extended-v1","compatible-v1","pin-v1"],id:\.self){Text($0)}}
            }
            .disabled(model.busy)
            Button(model.t("Generate candidate","Generar candidata")){prepare()}.disabled(model.busy)
            if candidate != nil {
                Toggle(model.t("Show old and candidate passwords","Mostrar contraseña anterior y candidata"),isOn:$show)
                Text(model.t("Previous: ","Anterior: ")+(show ? oldPassword:"••••••••" )).textSelection(.enabled).privacySensitive()
                Text(model.t("Candidate: ","Candidata: ")+(show ? newPassword:"••••••••")).textSelection(.enabled).privacySensitive()
                Button(model.t("Copy candidate","Copiar candidata")){model.clipboard.copy(newPassword,seconds:model.preferences.clipboardSeconds)}
                Toggle(model.t("I confirm I updated the password in the external service.","Confirmo que he actualizado la contraseña en el servicio externo."),isOn:$confirmed)
            }
            if invalid{Text(model.t("Invalid or unchanged parameters. Revision must fit v1.","Parámetros no válidos o sin cambios. La revisión debe ser válida en v1.")).foregroundStyle(.red)}
            HStack{Button(model.t("Cancel without changes","Cancelar sin cambios")){model.renewal=nil;dismiss()}.disabled(model.busy);Spacer();Button(model.t("Activate confirmed candidate","Activar candidata confirmada")){commit()}.disabled(!confirmed || candidate==nil || model.busy)}
        }.padding(25).frame(width:680)
        .onAppear{if let p=credential.derivation{domain=p.domain;username=p.username;revision=String(p.revision==UInt32.max ? p.revision:p.revision+1);profile=p.profile}}
        .onChange(of:domain){ invalidate()}.onChange(of:exactUsername){ invalidate()}.onChange(of:revision){ invalidate()}.onChange(of:profile){ invalidate()}.onChange(of:strip){ invalidate()}
        .onDisappear{invalidate();domain="";username=""}
    }
    func invalidate(){preparation=UUID();candidate=nil;oldPassword="";newPassword="";show=false;confirmed=false}
    func prepare(){guard let old=credential.derivation,revision.allSatisfy({$0.isASCII && $0.isNumber}),let number=UInt32(revision),number>0,let canonical=try? CryptoBridge.domain(domain,strip:strip) else{invalid=true;return};let next=Derivation(originalDomain:domain,domain:canonical,username:username,revision:number,profile:profile)
        guard !(old.domain==next.domain && old.username.utf8.elementsEqual(next.username.utf8) && old.revision==next.revision && old.profile==next.profile) else{invalid=true;return};invalid=false
        let ticket=preparation;let requestedRevision=revision;let requestedStrip=strip
        model.compare(old,next){a,b in guard model.renewal?.id==credential.id,ticket==preparation,domain==next.originalDomain,username.utf8.elementsEqual(next.username.utf8),revision==requestedRevision,profile==next.profile,strip==requestedStrip else{return};oldPassword=a;newPassword=b;candidate=next}
    }
    func commit(){guard confirmed,let candidate=candidate,let old=credential.derivation else{return};var updated=credential;updated.history.append(old);updated.derivation=candidate;updated.password=nil;model.saveCredential(updated)}
}
struct IdentityView:View {
    @EnvironmentObject var model:AppModel
    @State private var confirm=false
    var body:some View {
        VStack(alignment:.leading,spacing:20) {
            Text(model.t("My identity","Mi identidad")).font(.largeTitle)
            Text(model.vault?.identityID ?? "").font(.body.monospaced())
            #if SOVEREIGN
            Text(model.t("macOS protects the operational keys and the installation signing key. Keep your seed offline for recovery and history access.",
                         "macOS protege las claves operativas y la de firma de esta instalación. Conserva la frase offline para recuperar datos y leer el historial."))
            #else
            Text(model.t("The mnemonic is not stored. Daily use retrieves only the two operational keys through system authentication. No sovereign backup is available until M5.","La frase no se guarda. El uso cotidiano recupera solo dos claves operativas mediante autenticación del sistema. No hay respaldo soberano hasta M5."))
            #endif
            Button(role:.destructive){confirm=true}label:{Text(model.t("Delete local identity","Eliminar identidad local"))}.disabled(model.busy)
            Spacer()
        }.padding(30)
        .confirmationDialog(model.t("Delete the local identity and vault?","¿Eliminar identidad y bóveda locales?"),isPresented:$confirm,titleVisibility:.visible){Button(model.t("Reauthenticate and delete","Reautenticar y eliminar"),role:.destructive){model.deleteIdentity()};Button(model.t("Cancel","Cancelar"),role:.cancel){}}message:{Text(model.t("System reauthentication is required. Conventional passwords, notes and historical parameters can be lost permanently without a compatible file. Old snapshots may retain copies.","Se exige reautenticación del sistema. Contraseñas convencionales, notas y parámetros históricos pueden perderse definitivamente sin archivo compatible. Los snapshots pueden conservar copias."))}
    }
}
struct SettingsView:View {
    @EnvironmentObject var model:AppModel
    var body:some View {Form{
        Text(model.t("Local settings","Ajustes locales")).font(.largeTitle)
        Picker(model.t("Appearance","Apariencia"),selection:$model.preferences.appearance){Text(model.t("System","Sistema")).tag("system");Text(model.t("Dark","Oscuro")).tag("dark");Text(model.t("Light","Claro")).tag("light")}
        Stepper(model.t("Inactivity lock (seconds): ","Bloqueo por inactividad (segundos): ")+String(model.preferences.idleSeconds),value:$model.preferences.idleSeconds,in:30...3600,step:30)
        Stepper(model.t("Clipboard cleanup (seconds): ","Limpieza de portapapeles (segundos): ")+String(model.preferences.clipboardSeconds),value:$model.preferences.clipboardSeconds,in:10...300,step:10)
        Text(model.t("Clipboard cleanup only runs if its contents have not been replaced. History and memory erasure are not guaranteed. Losing window focus does not lock the app.","Solo se limpia el portapapeles si no ha sido sustituido. No se garantiza borrar historiales ni memoria. Perder el foco no bloquea la aplicación."))
        Text(model.t("autarke/v1 · domain-v1 · vault format 1","autarke/v1 · domain-v1 · formato de bóveda 1")).font(.caption.monospaced())
    }.padding(30).onChange(of:model.preferences.appearance){ model.savePreferences()}.onChange(of:model.preferences.idleSeconds){ model.savePreferences()}.onChange(of:model.preferences.clipboardSeconds){ model.savePreferences()}}
}
