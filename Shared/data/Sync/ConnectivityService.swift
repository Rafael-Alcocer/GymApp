//
//  ConnectivityService.swift
//  GymApp
//
//  Created by Axel Rafael Alcocer Lizardi on 15/08/25.
//

import Foundation
import WatchConnectivity

final class ConnectivityService: NSObject, WCSessionDelegate {
    static let shared = ConnectivityService()
    private var session: WCSession? = WCSession.isSupported() ? WCSession.default : nil
    
    override init() {
        super.init()
        session?.delegate = self
        session?.activate()
    }
    
    struct Payload: Codable {
        var type: String // "routineUpdate", "runState"
        var version: Int
        var routine: Data? // JSON codificado
        var runState: Data?
        var updatedAt: Date
        var logicalClock: UInt64
    }
    
    func sendRunState(_ state: RunState) {
        guard let session = session else { return }
        let data = try! JSONEncoder().encode(state)
        let p = Payload(type: "runState", version: 1, routine: nil, runState: data, updatedAt: .now, logicalClock: state.logicalClock)
        let dict = try! JSONSerialization.jsonObject(with: JSONEncoder().encode(p)) as! [String: Any]
        
        if session.isReachable {
            session.sendMessage(dict, replyHandler: nil, errorHandler: nil)
        } else {
            session.transferUserInfo(dict)
        }
        try? session.updateApplicationContext(dict)
    }
    
    // MARK: WCSessionDelegate
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) { }
    #if os(iOS)
    func sessionDidBecomeInactive(_ session: WCSession) {}
    func sessionDidDeactivate(_ session: WCSession) { session.activate() }
    #endif
    
    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        // TODO: decodificar y mergear estado/rutinas; publicar via NotificationCenter o Combine Subject
    }
    
    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String : Any]) {
        // idem
    }
}
