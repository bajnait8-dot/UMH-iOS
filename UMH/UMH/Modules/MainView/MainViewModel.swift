//
//  MainViewModel.swift
//  UMH
//
//  Created by Daniel Vázquez on 05/02/24.
//

import Foundation

class MainViewModel {
    
    let credentialManager = CredentialManager.shared
    let firebaseManager = FirebaseManager()
    let networkManager = NetworkManager.shared
    
    // Models
    var familyMembers: [FamilyMembersResponseData] = []
    var familyTree: [FamilyTreeResponseData] = []
    
}

extension MainViewModel {
    final func setInitialValueForInternalFamilyTree(value: Int?) {
        CredentialManager.shared.idGeneratedToUseOnfamilyTree = value
    }
}

extension MainViewModel {
    final func getFamiliarInformation(completion: @escaping (Error?) -> Void) {
        guard let bearerToken = credentialManager.bearerToken else { return }
        let headers = [
            Constants.APIEnvironment.APIValuesHeaders.authorization: "\(bearerToken)",
            Constants.APIEnvironment.APIValuesHeaders.contentType: Constants.APIEnvironment.APIValuesHeaders.applicationJSON
        ]
        
        guard let currentUID = firebaseManager.auth.currentUser?.uid else {
            completion(NSError(domain: "life.unlockmyheart.ios", code: 400, userInfo: [NSLocalizedDescriptionKey: "Current user ID not found"]))
            return
        }
        
        let bodyDict: [String: Any] = [
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.uid: currentUID
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            networkManager.genericRequestToEndpoint(endpoint: .retrieveFamilyMembersInformation, method: .POST, headers: headers, body: bodyData, modelResponseType: FamilyMembersResponse.self, success: { [weak self] success in
                self?.familyMembers = success.data
                completion(nil)
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
    
    final func fetchFamilyTree(completion: @escaping (Error?) -> Void) {
        guard let bearerToken = credentialManager.bearerToken else { return }
        let headers = [
            Constants.APIEnvironment.APIValuesHeaders.authorization: "\(bearerToken)",
            Constants.APIEnvironment.APIValuesHeaders.contentType: Constants.APIEnvironment.APIValuesHeaders.applicationJSON
        ]
        
        guard let currentUID = firebaseManager.auth.currentUser?.uid else {
            completion(NSError(domain: "life.unlockmyheart.ios", code: 400, userInfo: [NSLocalizedDescriptionKey: "Current user ID not found"]))
            return
        }
        
        let bodyDict: [String: Any] = [
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.uid: currentUID
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            networkManager.genericRequestToEndpoint(endpoint: .fetchFammilyTree, method: .POST, headers: headers, body: bodyData, modelResponseType: FamilyTreeResponse.self, success: { [weak self] success in
                self?.familyTree = success.data ?? []
                self?.saveFamilyDataLocally(success.data ?? [])
                completion(nil)
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
}

// Methods
extension MainViewModel {
    private func saveFamilyDataLocally(_ familyData: [FamilyTreeResponseData]) {
        copyJSONToDocumentsDirectoryIfNeeded()
        guard let fileURL = getDocumentsDirectory()?.appendingPathComponent("UMHFamilyTree.json") else {
            print("Error al obtener la URL del archivo")
            return
        }
        
        do {
            let jsonData = try JSONEncoder().encode(familyData)
            try jsonData.write(to: fileURL, options: .atomic)
            print("JSON guardado correctamente en el directorio de documentos: \(fileURL)")
            
            let fileContents = try String(contentsOf: fileURL, encoding: .utf8)
            print("Contenido del archivo JSON: \(fileContents)")
            credentialManager.familyTreeJSONURL = fileContents
            
        } catch {
            print("Error al guardar o leer el JSON local: \(error)")
        }
    }

    private func copyJSONToDocumentsDirectoryIfNeeded() {
        let fileManager = FileManager.default
        guard let sourceURL = Bundle.main.url(forResource: "UMHFamilyTree", withExtension: "json") else {
            print("Error al encontrar el archivo en el bundle. Creando nuevo archivo JSON.")
            
            let newContent = [
                "data": [
                    [
                        "phone": "000-000-0000",
                        "name": "Nombre Ejemplo",
                        "childOf": "",
                        "parentOf": "",
                        "id": 0,
                        "relationship": "Desconocido",
                        "email": "email@example.com",
                        "dateAdded": "",
                        "memberID": "000000"
                    ]
                ]
            ]
            
            guard let destinationURL = getDocumentsDirectory()?.appendingPathComponent("UMHFamilyTree.json") else {
                print("Error al obtener la URL del archivo")
                return
            }
            
            do {
                let jsonData = try JSONSerialization.data(withJSONObject: newContent, options: .prettyPrinted)
                try jsonData.write(to: destinationURL, options: .atomic)
                print("Nuevo archivo JSON creado y guardado en el directorio de documentos en \(destinationURL)")
                print("Contenido del nuevo archivo JSON: \(String(data: jsonData, encoding: .utf8) ?? "Error al convertir a cadena")")
            } catch {
                print("Error al crear el nuevo archivo JSON: \(error)")
            }
            
            return
        }
        
        guard let destinationURL = getDocumentsDirectory()?.appendingPathComponent("UMHFamilyTree.json") else {
            print("Error al obtener la URL del archivo")
            return
        }

        if !fileManager.fileExists(atPath: destinationURL.path) {
            do {
                try fileManager.copyItem(at: sourceURL, to: destinationURL)
                print("Archivo JSON copiado al directorio de documentos")
            } catch {
                print("Error al copiar el archivo JSON: \(error)")
            }
        }
    }

    private func getDocumentsDirectory() -> URL? {
        return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
    }
}
