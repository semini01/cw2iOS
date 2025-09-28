//
//  iOSbookingAppFrontendApp.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-08-06.
//

import SwiftUI
import UserNotifications
import EventKit
@main
struct iOSbookingAppFrontendApp: App {
    var body: some Scene {
        WindowGroup {
            RootViewWrapper()
        }
    }
}

struct RootViewWrapper: View {
    @State private var isLoggedIn: Bool = false
    @State private var didSeeWelcome: Bool = false
    let persistenceController = PersistenceController.shared
    
    var body: some View {
        RootView(isLoggedIn: $isLoggedIn, didSeeWelcome: $didSeeWelcome)
            .environment(\.managedObjectContext, persistenceController.container.viewContext)
            .onAppear {
                if KeychainHelper.shared.getToken() != nil {
                    print(" Saved token found")
                }
                else {
                    print(" No token found")
                    
                }
                NotificationManager.shared.requestPermission()
                print("=========== App launched successfully ===========")
                
                //Force calendar permission request at startup
                let eventKitManager = EventKitManager()
                print("Requesting calendar access now...")

                eventKitManager.requestAccess { granted in
                                   print("Callback reached")  // Confirms that requestAccess actually runs
                                   print(granted
                                         ? "Calendar access granted."
                                         : "Calendar access denied or not yet granted.")
                    
                    let status = EKEventStore.authorizationStatus(for: .event)
                    print("Calendar authorization status: \(status.rawValue)")
                }
            }
    }
}
