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
    var cardsTypesModel: CardsTypesModel?
    
    // MARK: - This method fetch destination names
    func fetchCardsDestinationsNames(completion: @escaping () -> Void) {
        firebaseManager.fetchDestinationsLists { [weak self] (model, error) in
            guard let self = self else { return }
            if let error = error {
                print("Error fetching destinations: \(error.localizedDescription)")
            } else if let model = model {
                self.destinationsModel = model
                completion()
            }
        }
    }
    
    // MARK: This method fetch cards types
    func fetchCardsTypes(completion: @escaping () -> Void) {
        firebaseManager.fetchCardsTypesLists(completion: { [weak self] (model, error) in
            guard let self = self else { return }
            if let error = error {
                print("Error by fetching cards types \(error.localizedDescription)")
            } else if let model = model {
                self.cardsTypesModel = model
                completion()
            }
        })
    }
}
