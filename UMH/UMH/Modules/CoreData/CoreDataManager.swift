//
//  CoreDataManager.swift
//  UMH
//
//  Created by Daniel Vázquez on 14/02/24.
//

import CoreData

protocol CoreDataSynchronizable {
    associatedtype EntityType: NSManagedObject
    func updateEntity(_ entity: EntityType)
}

class CoreDataManager {
    
    static let shared = CoreDataManager()
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "UMHOfflineDataModel")
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Error while loading persist storage: \(error), \(error.userInfo)")
            }
        })
        return container
    }()
    
    lazy var managedObjectContext: NSManagedObjectContext = {
        return persistentContainer.viewContext
    }()
    
    // MARK: - CRUD Methods
    func createObject(entityName: String, attributes: [String: Any]) {
        let entity = NSEntityDescription.entity(forEntityName: entityName, in: managedObjectContext)!
        let object = NSManagedObject(entity: entity, insertInto: managedObjectContext)
        
        for (key, value) in attributes {
            object.setValue(value, forKey: key)
        }
        saveContext()
    }
    
    func updateObject(object: NSManagedObject, attributes: [String: Any]) {
        for (key, value) in attributes {
            object.setValue(value, forKey: key)
        }
        saveContext()
    }
    
    func deleteObject(object: NSManagedObject) {
        managedObjectContext.delete(object)
        saveContext()
    }
    
    func getObject(entityName: String, predicate: NSPredicate? = nil) -> [NSManagedObject] {
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: entityName)
        fetchRequest.predicate = predicate
        
        do {
            let results = try managedObjectContext.fetch(fetchRequest)
            if let objects = results as? [NSManagedObject] {
                return objects
            }
        } catch let error as NSError {
            print("Error while fetching objects: \(error), \(error.userInfo)")
        }
        return []
    }
    
    // MARK: - Helper Methods
    func saveContext() {
        do {
            try managedObjectContext.save()
        } catch let error as NSError {
            print("Error while saving to Core Data: \(error), \(error.userInfo)")
        }
    }
}
