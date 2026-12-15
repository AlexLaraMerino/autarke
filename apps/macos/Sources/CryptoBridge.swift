import Foundation

enum CryptoBridge {
    static func call(_ operation:UInt32,_ input:Data=Data(),key:Data=Data()) throws ->Data {
        var output=AutarkeBuffer(data:nil,length:0)
        let status=input.withUnsafeBytes { bytes in key.withUnsafeBytes { keys in
            autarke_call(operation,bytes.bindMemory(to:UInt8.self).baseAddress,input.count,keys.bindMemory(to:UInt8.self).baseAddress,key.count,&output)
        }}
        defer {autarke_buffer_free(output)}
        guard status==0, let pointer=output.data else {throw AppFailure.crypto(status)}
        return Data(bytes:pointer,count:output.length)
    }
    static func text(_ operation:UInt32,_ input:Data=Data(),key:Data=Data()) throws ->String {
        var data=try call(operation,input,key:key);defer{data.resetBytes(in:0..<data.count)}
        guard let value=String(data:data,encoding:.utf8) else{throw AppFailure.crypto(1)};return value
    }
    static func newMnemonic() throws ->String {try text(1)}
    static func keys(_ mnemonic:String) throws ->OperationalKeys {
        var bytes=Data(mnemonic.utf8);defer{bytes.resetBytes(in:0..<bytes.count)}
        var result=try call(2,bytes);defer{result.resetBytes(in:0..<result.count)}
        guard result.count==64 else{throw AppFailure.crypto(1)}
        return OperationalKeys(password:Data(result.prefix(32)),vault:Data(result.suffix(32)))
    }
    static func password(_ parameters:Derivation,key:Data) throws ->String {try text(3,JSONEncoder().encode(parameters),key:key)}
    static func seal(_ state:VaultState,key:Data) throws ->Data {
        #if SOVEREIGN
        if let sovereignty=state.sovereignty {
            var plain=try JSONEncoder().encode(ExtendedVault(state,sovereignty:sovereignty))
            defer{plain.resetBytes(in:0..<plain.count)}
            guard !SovereigntyCapacity(vaultBytes:plain.count,ledger:sovereignty.ledger).exceedsLimit else {
                throw AppFailure.capacity
            }
            return try call(30,plain,key:key)
        }
        #endif
        var plain=try JSONEncoder().encode(state);defer{plain.resetBytes(in:0..<plain.count)}
        return try call(4,plain,key:key)
    }
    static func open(_ file:Data,key:Data) throws ->VaultState {
        #if SOVEREIGN
        if file.count>=10 && file[8]==0 && file[9]==2 {
            var plain=try call(31,file,key:key)
            defer{plain.resetBytes(in:0..<plain.count)}
            return try JSONDecoder().decode(ExtendedVault.self,from:plain).state
        }
        #endif
        var plain=try call(5,file,key:key);defer{plain.resetBytes(in:0..<plain.count)}
        return try JSONDecoder().decode(VaultState.self,from:plain)
    }
    static func random(length:Int=24,groups:Int=15) throws ->String {try text(6,JSONSerialization.data(withJSONObject:["length":length,"groups":groups]))}
    static func domain(_ source:String,strip:Bool) throws ->String {try text(7,JSONSerialization.data(withJSONObject:["source":source,"strip_www":strip]))}
}
