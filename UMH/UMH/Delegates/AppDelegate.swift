//
//  AppDelegate.swift
//  UMH
//
//  Created by Daniel Vázquez on 01/01/24.
//

import UIKit
import CoreData
import FirebaseCore
import UserNotifications
import FirebaseMessaging
import IQKeyboardManagerSwift

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    
    var window: UIWindow?
    private let networkManager = NetworkManager.shared
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Request API Token to our custom backend
        getAPIToken()
        
        // Firebase config
        FirebaseApp.configure()
        
        // First time user
        checkFirstTimeUser()
        
        // External keyboard configuration
        IQKeyboardManager.shared.enable = true
        
        // Push notifications configuration
        setupPushNotifications(application: application)
        
        // Fetching remote localizables
        StorageManager.configureLocalizables()
        
        let selectedLanguageCode = UserDefaults.standard.string(forKey: Constants.UserDefaultsKeys.selectedLanguage) ?? "en"
        print("El idioma actual de la aplicación es: \(selectedLanguageCode)")
               
        
        // Change main scene configuration
        let mainViewController = UMHMainViewController()
        if let delegate = UIApplication.shared.connectedScenes.first?.delegate as? SceneDelegate {
            delegate.window?.rootViewController = mainViewController
            delegate.window?.makeKeyAndVisible()
        }
        return true
    }
    
    func setupPushNotifications(application: UIApplication) {
        UNUserNotificationCenter.current().delegate = self
        let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
        UNUserNotificationCenter.current().requestAuthorization(options: authOptions, completionHandler: {_, _ in })
        Messaging.messaging().delegate = self
        application.registerForRemoteNotifications()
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
    func saveContext() {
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
        if InternetConnection.isReachable() {
            UserDefaults.standard.removeObject(forKey: Constants.UserDefaultsKeys.bearerToken)
            let headers = [Constants.APIEnvironment.APIValuesHeaders.headerOCPMSubscriptionKey: Constants.APIEnvironment.Secrets.oocpmSubscriptionKey]
            networkManager.genericRequestToEndpoint(endpoint: .newToken, method: .GET, headers: headers, body: nil, modelResponseType: TokenResponse.self, success: { tokenResponse in
                guard let authorization = tokenResponse.authorization, !authorization.isEmpty else { return }
                UserDefaults.standard.set(authorization, forKey: Constants.UserDefaultsKeys.bearerToken)
                UserDefaults.standard.synchronize()
                CredentialManager.shared.bearerToken = authorization
            }, failure: { error in
                self.getAPIToken()
            })
        } else {
            // Do nothing
        }
    }
    
    private func checkFirstTimeUser() {
        let isFirstTimeUser = UserDefaults.standard.bool(forKey: Constants.UserDefaultsKeys.firstTime)
        if !isFirstTimeUser {
            FirebaseManager.shared.signOut(completion: { success, error in })
            clearUserDefaults()
            UserDefaults.standard.set(true, forKey: Constants.UserDefaultsKeys.firstTime)
            UserDefaults.standard.synchronize()
        }
    }
    
    private func clearUserDefaults() {
        if let appDomain = Bundle.main.bundleIdentifier {
            UserDefaults.standard.removePersistentDomain(forName: appDomain)
        }
    }
}

extension AppDelegate: UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any]) {
        // TODO: Handle data of notification
    }
    
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        completionHandler(UIBackgroundFetchResult.newData)
    }
    
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("Unable to register for remote notifications: \(error.localizedDescription)")
    }
    
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        Messaging.messaging().apnsToken = deviceToken
    }
}

extension AppDelegate: MessagingDelegate {
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        guard let fcm = fcmToken else { return }
        print("Firebase registration token: \(fcm)")
        UserDefaults.standard.set(fcmToken, forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.pushApn)
        UserDefaults.standard.synchronize()
        messaging.subscribe(toTopic: "PUSH_RC") { error in
            print("Subscribed to PUSH_RC topic")
        }
    }
}
