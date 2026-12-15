import Foundation
import Darwin

#if AUTARKE_QA
enum FictionalInstallation {
    static var slot:String {
        guard let slot=Bundle.main.object(forInfoDictionaryKey:"AutarkeQASlot") as? String,
              ["migration","whole","ab","ac","bc","closure"].contains(slot) else {
            fatalError("Missing or invalid fictional installation slot")
        }
        return slot
    }
}
#endif

final class VaultStore {
    let directory:URL
    let fileName:String
    var file:URL {directory.appendingPathComponent(fileName)}
    init(directory:URL?=nil,fileName:String="vault.bin") {
        self.fileName=fileName
        #if AUTARKE_QA
        let name="Autarke-QA-"+FictionalInstallation.slot
        #elseif SOVEREIGN_QA
        let name="Autarke-M5-Fictional-Acceptance"
        #else
        let name="Autarke"
        #endif
        self.directory=directory ?? FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0].appendingPathComponent(name,isDirectory:true)
    }
    func ensureDirectory() throws {
        if FileManager.default.fileExists(atPath:directory.path){var statbuf=stat();guard lstat(directory.path,&statbuf)==0,(statbuf.st_mode&S_IFMT)==S_IFDIR else{throw AppFailure.storage("unsafe_path")}}
        else{try FileManager.default.createDirectory(at:directory,withIntermediateDirectories:true,attributes:[.posixPermissions:0o700])}
        guard chmod(directory.path,0o700)==0 else{throw AppFailure.storage("permissions")}
    }
    func exclusive<T>(_ body:()throws->T)throws ->T {
        try ensureDirectory();let fd=Darwin.open(directory.appendingPathComponent(".vault.lock").path,O_CREAT|O_RDWR|O_NOFOLLOW|O_NONBLOCK,0o600)
        guard fd>=0 else{throw AppFailure.storage("lock")};defer{flock(fd,LOCK_UN);Darwin.close(fd)}
        var lockStat=stat();guard fstat(fd,&lockStat)==0,(lockStat.st_mode&S_IFMT)==S_IFREG else{throw AppFailure.storage("unsafe_lock")};guard flock(fd,LOCK_EX|LOCK_NB)==0 else{throw AppFailure.storage("busy")};return try body()
    }
    var hasFileEntry:Bool {var st=stat();return lstat(file.path,&st)==0 || errno != ENOENT}
    func read()throws->Data? {
        let fd=Darwin.open(file.path,O_RDONLY|O_NOFOLLOW|O_NONBLOCK)
        if fd<0 {if errno==ENOENT{return nil};throw AppFailure.storage("read")}
        defer{Darwin.close(fd)};var metadata=stat();guard fstat(fd,&metadata)==0,(metadata.st_mode&S_IFMT)==S_IFREG,metadata.st_size>=77,metadata.st_size<=16777216+76 else{throw AppFailure.storage("format")}
        let handle=FileHandle(fileDescriptor:fd,closeOnDealloc:false);let data=try handle.read(upToCount:16777216+77) ?? Data()
        guard data.count==metadata.st_size else{throw AppFailure.storage("read")};return data
    }
    enum Fault {case duringWrite,beforeRename,afterRename}
    func replaceLocked(_ encrypted:Data,expected:Data?,cancel:Cancellation, fault:Fault?=nil,
                       beforeCommit:()throws->Void={})throws {
        guard try read()==expected else{throw AppFailure.storage("conflict")};try cancel.check()
        let temporary=directory.appendingPathComponent(".vault-"+UUID().uuidString+".tmp")
        let fd=Darwin.open(temporary.path,O_WRONLY|O_CREAT|O_EXCL|O_NOFOLLOW,0o600);guard fd>=0 else{throw AppFailure.storage("temporary")}
        var renamed=false;defer{Darwin.close(fd);if !renamed{try? FileManager.default.removeItem(at:temporary)}}
        try encrypted.withUnsafeBytes {raw in
            var offset=0
            while offset<raw.count {let count=Darwin.write(fd,raw.baseAddress!.advanced(by:offset),fault == .duringWrite ? max(1,(raw.count-offset)/2):raw.count-offset);if count<0{if errno==EINTR{continue};throw AppFailure.storage("write")};guard count>0 else{throw AppFailure.storage("write")};offset+=count;if fault == .duringWrite{throw AppFailure.storage("injected_partial_write")}}
        }
        guard fsync(fd)==0,fcntl(fd,F_FULLFSYNC)==0 else{throw AppFailure.storage("sync")}
        if fault == .beforeRename{throw AppFailure.storage("injected_before_rename")}
        try beforeCommit()
        try cancel.check()
        guard rename(temporary.path,file.path)==0 else{throw AppFailure.storage("rename")};renamed=true
        if fault == .afterRename{throw AppFailure.storage("commit_uncertain")}
        let parent=Darwin.open(directory.path,O_RDONLY);guard parent>=0 else{throw AppFailure.storage("commit_uncertain")};defer{Darwin.close(parent)}
        guard fsync(parent)==0 else{throw AppFailure.storage("commit_uncertain")}
    }
    func save(_ state:VaultState,key:Data,expected:Data?,cancel:Cancellation)throws->Data {
        let bytes=try CryptoBridge.seal(state,key:key)
        return try exclusive {try replaceLocked(bytes,expected:expected,cancel:cancel);return bytes}
    }
    func loadPreferences()->Preferences {guard let data=try? Data(contentsOf:directory.appendingPathComponent("preferences.json")),var p=try? JSONDecoder().decode(Preferences.self,from:data) else{return Preferences()};p.validate();return p}
    func savePreferences(_ preferences:Preferences)throws {
        try ensureDirectory();let path=directory.appendingPathComponent("preferences.json");try JSONEncoder().encode(preferences).write(to:path,options:.atomic);try FileManager.default.setAttributes([.posixPermissions:0o600],ofItemAtPath:path.path)
    }
}
