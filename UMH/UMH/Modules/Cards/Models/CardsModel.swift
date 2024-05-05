//
//  CardsModel.swift
//  UMH
//
//  Created by Daniel Vázquez on 27/04/24.
//

import Foundation

struct CardsModel: Codable {
    
    var dateAdded: Date?
    var message: String?
    var fileURL: String?
    var title: String?
    var destination: String?
    var cardType: String?
    
    enum Codingkeys: String, CodingKey {
        case dateAdded = "DateAdded"
        case message = "Message"
        case fileURL = "FileURL"
        case title = "Title"
        case destination = "Destination"
        case cardType = "CardType"
    }
}
