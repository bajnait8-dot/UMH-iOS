//
//  RecordMemberViewmodel.swift
//  UMH
//
//  Created by Daniel Vázquez on 27/04/24.
//

import Foundation

final class RecordMemberViewmodel {
    
    let credentialManager = CredentialManager.shared
    let firebaseManager = FirebaseManager()
    let networkManager = NetworkManager.shared
    var userInformation: UserInformationModelResponse?
    var destinationsModel: DestinationsModel?
    var cardsTypesModel: CardsTypesModel?
    var recordsMemberModel: RecordMemberModel?
    
}
