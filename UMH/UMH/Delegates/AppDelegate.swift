//
//  AppDelegate.swift
//  UMH
//
//  Created by Daniel Vázquez on 01/01/24.
//

import UIKit
import CoreData
import FirebaseCore

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    
    var window: UIWindow?
    private let networkManager = NetworkManager.shared
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        FirebaseApp.configure()
        getAPIToken()
        let mainViewController = UMHMainViewController()
        if let delegate = UIApplication.shared.connectedScenes.first?.delegate as? SceneDelegate {
            delegate.window?.rootViewController = mainViewController
            delegate.window?.makeKeyAndVisible()
        }
        return true
    }
    
    // MARK: UISceneSession Lifecycle
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }
    
    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        
    }
    
    // MARK: - Core Data stack
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "UMH")
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        return container
    }()
    
    // MARK: - Core Data Saving support
    func saveContext () {
        let context = persistentContainer.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nserror = error as NSError
                fatalError("Unresolved error \(nserror), \(nserror.userInfo)")
            }
        }
    }
}

extension AppDelegate {
    private func getAPIToken() {
        UserDefaults.standard.removeObject(forKey: Constants.UserDefaultsKeys.bearerToken)
        let headers = [Constants.APIEnvironment.APIValuesHeaders.headerOCPMSubscriptionKey: Constants.APIEnvironment.Secrets.oocpmSubscriptionKey]
        networkManager.genericRequestToEndpoint(urlString: "api/newToken", method: "GET", headers: headers, body: nil, modelType: TokenResponse.self, success: { tokenResponse in
            guard let authorization = tokenResponse.authorization, !authorization.isEmpty else { return }
            UserDefaults.standard.set(authorization, forKey: Constants.UserDefaultsKeys.bearerToken)
            UserDefaults.standard.synchronize()
        }, failure: { error in
            print(error.localizedDescription)
        })
    }
}
