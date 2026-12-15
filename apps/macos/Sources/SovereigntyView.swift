#if SOVEREIGN
import SwiftUI
import AppKit

struct SovereigntyView:View {
    @EnvironmentObject var model:AppModel
    @State private var phrase=""
    @State private var includeLedger=false
    @State private var intervalHours=24
    @State private var removeCount=1
    @State private var retentionDays=90
    @State private var expiredOnly=false
    @State private var history:[String]=[]
    @State private var confirmFull=false
    @State private var confirmCut=false
    @State private var resumeEnrollment=false
    @State private var checkedExport:ExportInspection?
    @State private var checkedPaths:[URL]=[]

    var body:some View {
        ScrollView {
            VStack(alignment:.leading,spacing:16) {
                Text(model.t("Sovereignty","Soberanía")).font(.largeTitle)
                if let metadata=model.vault?.sovereignty {
                    DisclosureGroup(model.t("Public identity and installation","Identidad pública e instalación")) {
                        Text(metadata.manifest).font(.caption.monospaced()).textSelection(.enabled)
                        Text(metadata.certificate).font(.caption.monospaced()).textSelection(.enabled)
                    }
                    Toggle(model.t("Include encrypted history","Incluir historial cifrado"),isOn:$includeLedger)
                    Button(model.t("Create encrypted backup","Crear respaldo cifrado")){export(distributed:false)}
                    Button(model.t("Create three distributed parts","Crear tres fragmentos distribuidos")){export(distributed:true)}
                    Text(model.t("Keep parts on independent media. Different folders may be on the same device.","Guarda las partes en soportes independientes. Distintas carpetas pueden estar en el mismo dispositivo.")).font(.callout)
                    DisclosureGroup(model.t("Automatic local backup","Respaldo automático local")) {
                        Text(model.t("Runs while Autarké is open and unlocked. macOS may request authorization.","Se ejecuta con Autarké abierta y desbloqueada. macOS puede pedir autorización."))
                        Stepper(model.t("Interval (hours): ","Intervalo (horas): ")+String(intervalHours),value:$intervalHours,in:1...720)
                        Button(model.t("Select schedule folder","Elegir carpeta automática")) {
                            let picker=NSOpenPanel();picker.canChooseFiles=false;picker.canChooseDirectories=true
                            if picker.runModal() == .OK {model.configureSovereignSchedule(picker.url,hours:intervalHours)}
                        }
                        if let schedule=model.preferences.sovereignSchedule {
                            Text(model.t("Scheduled interval: ","Intervalo configurado: ")+String(schedule.intervalHours))
                            Button(model.t("Stop automatic backup","Desactivar respaldo automático")){model.configureSovereignSchedule(nil)}
                        }
                    }
                    if let pending=metadata.pending {
                        Text(model.t("An export needs verification: ","Un respaldo requiere verificación: ")+pending.names.joined(separator:", "))
                        Button(model.t("Verify the files already saved","Verificar archivos ya guardados")){
                            let picker=NSOpenPanel();picker.allowsMultipleSelection=true
                            if picker.runModal() == .OK {
                                let paths=picker.urls
                                checkedExport=nil
                                checkedPaths=[]
                                model.inspectExport(paths){result in checkedExport=result;checkedPaths=paths}
                            }
                        }
                        if let result=checkedExport {
                            if !result.confirmed.isEmpty {Text(model.t("Matched files: ","Archivos coincidentes: ")+result.confirmed.joined(separator:", "))}
                            if !result.missing.isEmpty {Text(model.t("Missing expected files: ","Archivos esperados ausentes: ")+result.missing.joined(separator:", "))}
                            if !result.rejected.isEmpty {Text(model.t("Changed, duplicate or unreadable files: ","Archivos alterados, duplicados o ilegibles: ")+result.rejected.joined(separator:", "))}
                            Button(model.t("Confirm verified publication","Confirmar publicación verificada")) {
                                model.resolveExport(checkedPaths)
                            }.disabled(!result.complete)
                        }
                    }
                    Text(model.t("History policy","Política de historial")).font(.headline)
                    Text(model.t("Current policy: ","Política actual: ")+policyName(metadata.policy))
                    if let capacity=model.sovereigntyCapacity {
                        ProgressView(value:min(1,capacity.usage)) {
                            Text(model.t("Highest capacity usage: \(Int(capacity.usage * 100))%",
                                         "Mayor uso de capacidad: \(Int(capacity.usage * 100))%"))
                        }
                        Text(model.t("Local state: \(capacity.vaultBytes) of \(SovereigntyCapacity.vaultLimit) bytes. Encrypted history: \(capacity.historyBytes) of \(SovereigntyCapacity.historyLimit) bytes. Events: \(capacity.events) of \(SovereigntyCapacity.eventLimit).",
                                     "Estado local: \(capacity.vaultBytes) de \(SovereigntyCapacity.vaultLimit) bytes. Historial cifrado: \(capacity.historyBytes) de \(SovereigntyCapacity.historyLimit) bytes. Eventos: \(capacity.events) de \(SovereigntyCapacity.eventLimit).")).font(.caption)
                        if capacity.usage>=0.8 {
                            Text(model.t("Storage is nearing a limit. Use your seed to compact retained history before new writes are rejected.",
                                         "El almacenamiento se acerca a un límite. Usa la frase para compactar el historial conservado antes de que se rechacen nuevas escrituras.")).font(.callout)
                        }
                    }
                    HStack {
                        Button(model.t("No new credential history","Sin nuevos eventos de credenciales")){model.sovereigntyPolicy("off")}
                        Button(model.t("Keep full history","Conservar historial completo")){confirmFull=true}
                        Button(model.t("Apply limited history","Aplicar historial limitado")){model.sovereigntyPolicy("limited",days:retentionDays)}
                    }
                    Stepper(model.t("Limited period (days): ","Periodo limitado (días): ")+String(retentionDays),value:$retentionDays,in:1...3650)
                    Text(model.t("Limited history can be trimmed only with the seed. Old exported copies may retain it.","El historial limitado solo puede recortarse con la frase. Las copias exportadas pueden conservarlo.")).font(.callout)
                    SecretEntry(label:model.t("24 fictional words","24 palabras ficticias"),value:$phrase)
                    HStack {
                        Button(model.t("Read and verify history","Leer y verificar historial")){
                            let words=phrase;phrase="";history=[]
                            model.readLedger(words){history=$0}
                        }
                        Button(model.t("Clear displayed history","Limpiar historial visible")){history=[]}
                        Button(model.t("Compact local history","Compactar historial local"),role:.destructive){expiredOnly=false;confirmCut=true}
                            .disabled(metadata.ledger.frames.isEmpty)
                        if metadata.policy=="limited" {
                            Button(model.t("Compact expired prefix","Compactar prefijo vencido")){expiredOnly=true;confirmCut=true}
                        }
                    }
                    if metadata.pending != nil {
                        Button(model.t("Record interrupted export using seed","Registrar respaldo interrumpido con frase")) {
                            let words=phrase;phrase="";model.resolveExport([],abandonWith:words)
                        }.disabled(phrase.isEmpty)
                    }
                    if !metadata.ledger.frames.isEmpty {
                        Stepper(model.t("Oldest events to remove: ","Eventos más antiguos a retirar: ")+String(removeCount),
                                value:$removeCount,in:1...max(1,metadata.ledger.frames.count))
                    }
                    if metadata.ledger.anchor != nil {Text(model.t("History has been compacted.","El historial está compactado."))}
                    Text(model.t("Retained encrypted events: ","Eventos cifrados conservados: ")+String(metadata.ledger.frames.count))
                    .confirmationDialog(model.t("Remove selected local history?","¿Retirar el historial local seleccionado?"),isPresented:$confirmCut,titleVisibility:.visible){
                        Button(model.t("Authorize removal","Autorizar eliminación"),role:.destructive){
                            let words=phrase;phrase="";history=[]
                            model.compactLedger(words,remove:min(removeCount,metadata.ledger.frames.count),expiredOnly:expiredOnly)
                        }
                    }message:{Text(model.t("Exports and snapshots may still contain these events.","Exportaciones y snapshots pueden conservar estos eventos."))}
                    ForEach(Array(history.enumerated()),id:\.offset){_,event in Text(event).font(.caption.monospaced()).privacySensitive()}
                }else {
                    Text(model.t("Confirm the existing identity with its 24 words to enable sovereign backups.","Confirma la identidad existente con sus 24 palabras para activar respaldos soberanos."))
                    SecretEntry(label:model.t("24 fictional words","24 palabras ficticias"),value:$phrase)
                    Toggle(model.t("Resume interrupted enrollment","Reanudar alta interrumpida"),isOn:$resumeEnrollment)
                    Button(model.t("Enable sovereignty","Activar soberanía")) {
                        let words=phrase;phrase="";model.enableSovereignty(words,resume:resumeEnrollment)
                    }
                        .disabled(phrase.isEmpty)
                }
                Divider()
                SovereignRecoveryPanel(allowRestore:false)
            }.padding(28).frame(maxWidth:.infinity,alignment:.leading)
        }.disabled(model.busy)
        .confirmationDialog(model.t("Retain every new event?","¿Conservar todos los eventos nuevos?"),isPresented:$confirmFull,titleVisibility:.visible){
            Button(model.t("Keep full history","Conservar historial completo")){model.sovereigntyPolicy("full")}
        }message:{Text(model.t("Events remain until you authorize removal with your seed.","Los eventos se conservan hasta que autorices su eliminación con la frase."))}
        .onChange(of:model.vault?.sovereignty?.pending?.digests){checkedExport=nil;checkedPaths=[]}
        .onDisappear{phrase="";history=[];checkedExport=nil;checkedPaths=[]}
    }

    private func policyName(_ policy:String)->String {
        switch policy {
        case "full":return model.t("Full","Completo")
        case "limited":return model.t("Limited","Limitado")
        default:return model.t("Off","Desactivado")
        }
    }

    private func export(distributed:Bool) {
        let count=distributed ? 3 : 1
        let stem="Autarke-"+UUID().uuidString.lowercased()
        var paths:[URL]=[]
        for index in 1...count {
            let panel=NSOpenPanel()
            panel.canChooseFiles=false
            panel.canChooseDirectories=true
            panel.canCreateDirectories=true
            panel.prompt=model.t("Choose folder","Elegir carpeta")
            panel.message=distributed ? model.t("Choose a folder for part \(index) of 3.","Elige carpeta para fragmento \(index) de 3.") : model.t("Choose the new backup folder.","Elige carpeta para el respaldo nuevo.")
            guard panel.runModal() == .OK, let folder=panel.url else{return}
            paths.append(folder.appendingPathComponent(distributed ? "\(stem)-\(index).autarkepart" : "\(stem).autarke"))
        }
        if distributed && Set(paths.map{$0.deletingLastPathComponent().resolvingSymlinksInPath()}).count<3 {
            let notice=NSAlert()
            notice.messageText=model.t("Some parts will share a folder","Algunos fragmentos compartirán carpeta")
            notice.informativeText=model.t("One storage failure can destroy more than one part.","Un solo fallo de almacenamiento puede destruir varios fragmentos.")
            notice.addButton(withTitle:model.t("Continue","Continuar"))
            notice.addButton(withTitle:model.t("Cancel","Cancelar"))
            guard notice.runModal() == .alertFirstButtonReturn else{return}
        }
        model.exportSovereignBackup(paths,includeLedger:includeLedger)
    }
}

struct SovereignRecoveryPanel:View {
    @EnvironmentObject var model:AppModel
    var allowRestore:Bool
    @State private var urls:[URL]=[]
    @State private var phrase=""
    @State private var recoveredCount:Int?
    @State private var recoveredDate:UInt64?
    @State private var verifyRequest=UUID()
    @State private var approvedDigest:Data?
    @State private var resumeEnrollment=false

    var body:some View {
        VStack(alignment:.leading,spacing:10) {
            Button(model.t("Select sovereign backup or parts","Seleccionar respaldo soberano o fragmentos")){select()}
            if !urls.isEmpty {
                Text(model.t("Selected files: ","Archivos elegidos: ")+String(urls.count))
                SecretEntry(label:model.t("24 fictional words","24 palabras ficticias"),value:$phrase)
                Button(model.t("Verify cryptographic recovery","Comprobar recuperación criptográfica")) {
                    let words=phrase
                    phrase=""
                    invalidate()
                    let ticket=UUID();verifyRequest=ticket
                    model.previewSovereignBackup(urls,phrase:words){count,date,digest in
                        guard verifyRequest==ticket else{return}
                        recoveredCount=count
                        recoveredDate=date
                        approvedDigest=digest
                    }
                }.disabled(phrase.isEmpty || model.busy)
                if let count=recoveredCount, let date=recoveredDate {
                    Text(model.t("Verified \(count) credentials. Backup timestamp \(date). Recent changes may be missing.","Verificadas \(count) credenciales. Fecha Unix \(date). Pueden faltar cambios recientes."))
                }
                if allowRestore {
                    if approvedDigest != nil {
                        Text(model.t("Enter the words again to authorize restoration.","Introduce de nuevo las palabras para autorizar la recuperación."))
                        Toggle(model.t("Resume interrupted enrollment","Reanudar alta interrumpida"),isOn:$resumeEnrollment)
                    }
                    Button(model.t("Authorize restoration to this empty installation","Autorizar recuperación en esta instalación vacía")) {
                        guard let digest=approvedDigest else{return}
                        let chosen=urls,words=phrase,resume=resumeEnrollment
                        phrase="";urls=[];invalidate()
                        model.restoreSovereignBackup(chosen,phrase:words,approvedDigest:digest,resume:resume)
                    }.disabled(approvedDigest==nil || model.busy || phrase.isEmpty)
                }
                Button(model.t("Clear recovery form","Limpiar formulario")){phrase="";urls=[];invalidate()}
            }
        }
        .onChange(of:urls){model.recoveryFormChanged(active:!urls.isEmpty)}
        .onDisappear{phrase="";invalidate();model.recoveryFormChanged(active:false)}
    }

    private func invalidate(){verifyRequest=UUID();approvedDigest=nil;recoveredCount=nil;recoveredDate=nil;resumeEnrollment=false}

    private func select(){
        let panel=NSOpenPanel()
        panel.allowsMultipleSelection=true
        panel.canChooseDirectories=false
        guard panel.runModal() == .OK, (1...3).contains(panel.urls.count) else{return}
        phrase="";invalidate();urls=panel.urls
    }
}
#endif
