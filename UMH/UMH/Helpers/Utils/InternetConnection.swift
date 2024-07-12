//
//  InternetConnection.swift
//  UMH
//
//  Created by Daniel Vázquez on 03/01/24.
//

import Foundation
import Reachability

public class InternetConnection {
    private var reachability: Reachability?
    private var timer: Timer?
    public static let shared = InternetConnection()
    
    public var connectionAvailable: Bool {
        return reachability?.connection != .unavailable
    }
    
    private init() {
        setupReachability()
    }
    
    private func setupReachability() {
        do {
            reachability = try Reachability()
            try reachability?.startNotifier()
        } catch {
            print("Unable to start notifier")
        }
        
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(reachabilityChanged(_:)),
                                               name: .reachabilityChanged,
                                               object: reachability)
    }
    
    @objc private func reachabilityChanged(_ notification: Notification) {
        if let reachability = notification.object as? Reachability {
            if reachability.connection == .unavailable {
                startRetryTimer()
            } else {
                stopRetryTimer()
                notifyConnectionStatus(isConnected: true)
            }
        }
    }
    
    private func startRetryTimer() {
        stopRetryTimer() // Para asegurarse de que no haya múltiples temporizadores
        timer = Timer.scheduledTimer(timeInterval: 2.0, target: self, selector: #selector(checkConnection), userInfo: nil, repeats: true)
    }
    
    private func stopRetryTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    @objc private func checkConnection() {
        if let reachability = reachability, reachability.connection != .unavailable {
            stopRetryTimer()
            notifyConnectionStatus(isConnected: true)
        } else {
            notifyConnectionStatus(isConnected: false)
        }
    }
    
    private func notifyConnectionStatus(isConnected: Bool) {
        NotificationCenter.default.post(name: .connectionStatusChanged, object: isConnected)
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self, name: .reachabilityChanged, object: reachability)
        reachability?.stopNotifier()
        stopRetryTimer()
    }
}

extension Notification.Name {
    static let connectionStatusChanged = Notification.Name("connectionStatusChanged")
}
