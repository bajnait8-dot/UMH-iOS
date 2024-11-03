//
//  OfflineUserDataManager.swift
//  UMH
//
//  Created by Daniel Vázquez on 14/02/24.
//

import CoreData

class OfflineUserDataManager {
    
    static let shared = OfflineUserDataManager()
    
    func saveUserData(_ userData: OfflineUserDataModel) {
        let context = CoreDataManager.shared.managedObjectContext
        let fetchRequest: NSFetchRequest<OfflineData> = OfflineData.fetchRequest()
        
        do {
            let entities = try context.fetch(fetchRequest)
            if let existingEntity = entities.first {
                userData.updateEntity(existingEntity)
            } else {
                let newEntity = OfflineData(context: context)
                userData.updateEntity(newEntity)
            }
            
            CoreDataManager.shared.saveContext()
        } catch {
            print("Error saving UserData to Core Data: \(error)")
        }
    }
}
