//
//  StorageManager.swift
//  UMH
//
//  Created by Daniel Vázquez on 03/07/24.
//

import Firebase
import Foundation
import FirebaseStorage

class StorageManager {
    static func configureLocalizables() {
        let languages = ["es", "en"]
        for language in languages {
            configureLocalizables(for: language)
        }
    }

    static func configureLocalizables(for language: String) {
        let storageURL = Constants.APIEnvironment.FirebaseStorage.localizablesURL.replacingOccurrences(of: "Localizable.json", with: "Localizable_\(language).json")
        let storage = Storage.storage().reference(forURL: storageURL)
        storage.getMetadata { metadata, error in
            if let error = error {
                print("Error al obtener metadata: ", error.localizedDescription)
                loadLocalizables(for: language)
            } else {
                let generation = metadata?.generation
                guard let savedMetadata = UserSettings.getStorageMetadata(forKey: "storageMetadata_\(language)") else {
                    downloadLocalizables(for: language, generation: generation)
                    return
                }
                guard savedMetadata == generation else {
                    downloadLocalizables(for: language, generation: generation)
                    return
                }
                loadLocalizables(for: language)
            }
        }
    }

    static func loadLocalizables(for language: String) {
        let localURL = localizablesURL(for: language)
        let savedData = try? Data(contentsOf: localURL)
        if let data = savedData {
            let localizables = UMHLocalizables(data: data)
            localizables.getStrings()
        } else {
            print("No se pudo cargar los localizables para el idioma \(language).")
        }
    }

    static func downloadLocalizables(for language: String, generation: Int64?) {
        let storageURL = Constants.APIEnvironment.FirebaseStorage.localizablesURL.replacingOccurrences(of: "Localizable.json", with: "Localizable_\(language).json")
        let storage = Storage.storage().reference(forURL: storageURL)
        storage.getData(maxSize: (1 * 1_024 * 1_024)) { data, error in
            if let error = error?.localizedDescription {
                print("Error al descargar localizables: ", error)
                loadLocalizables(for: language)
            } else {
                UserSettings.saveStorageMetadata(metadata: generation, forKey: "storageMetadata_\(language)")
                let localURL = localizablesURL(for: language)
                try? data?.write(to: localURL)
                let localizables = UMHLocalizables(data: data)
                localizables.getStrings()
            }
        }
    }
}

extension StorageManager {
    static func localizablesURL(for language: String) -> URL {
        let fileManager = FileManager.default
        let directoryURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return URL(fileURLWithPath: "Localizable_\(language).json", relativeTo: directoryURL)
    }
}
