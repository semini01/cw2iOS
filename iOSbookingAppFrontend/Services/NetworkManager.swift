//
//  NetworkManager.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-09-12.
//

import Foundation
import Network

func isConnectedToInternet() async -> Bool {
    return await withCheckedContinuation { continuation in
        let monitor = NWPathMonitor()
        let queue = DispatchQueue(label: "NetworkMonitor")
        monitor.pathUpdateHandler = { path in
            continuation.resume(returning: path.status == .satisfied)
            monitor.cancel()
        }
        monitor.start(queue: queue)
    }
}
