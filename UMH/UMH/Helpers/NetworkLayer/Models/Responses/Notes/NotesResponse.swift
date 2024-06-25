//
//  NotesResponse.swift
//  UMH
//
//  Created by Daniel Vázquez on 25/06/24.
//

import Foundation

struct NotesResponse: Codable {
    
    let data: [NotesResponseData]
    
}

struct NotesResponseData: Codable {
    let noteTitle, noteDate: String?
    let noteFileURL: String?
    let noteID, noteDescription: String?
}
