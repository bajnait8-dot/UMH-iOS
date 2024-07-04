//
//  UMHLocalizables.swift
//  UMH
//
//  Created by Daniel Vázquez on 03/07/24.
//

import Foundation

class UMHLocalizables {
    var localizables: [String: String] = [:]

    init(data: Data?) {
        if let data = data {
            do {
                localizables = try JSONDecoder().decode([String: String].self, from: data)
            } catch {
                print("Error al decodificar los localizables: \(error)")
            }
        }
    }

    func getStrings() {
        for (key, value) in localizables {
            // Do anything with the values here
        }
    }
}
