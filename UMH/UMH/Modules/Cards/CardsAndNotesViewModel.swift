//
//  CardsAndNotesViewModel.swift
//  UMH
//
//  Created by Daniel Vázquez on 26/04/24.
//

import Foundation

final class CardsAndNotesViewModel {
    
    let credentialManager = CredentialManager.shared
    let firebaseManager = FirebaseManager()
    let networkManager = NetworkManager.shared
    var userInformation: UserInformationModelResponse?
    var destinationsModel: DestinationsModel?
    
    func fetchDestinations() {
        firebaseManager.fetchDestinationsLists { [weak self] (model, error) in
            guard let self = self else { return }
            if let error = error {
                print("Error fetching destinations: \(error.localizedDescription)")
            } else if let model = model {
                self.destinationsModel = model
            }
        }
    }
}
