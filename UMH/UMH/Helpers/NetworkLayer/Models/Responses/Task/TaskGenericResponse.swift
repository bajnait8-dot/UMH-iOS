//
//  TaskGenericResponse.swift
//  UMH
//
//  Created by Daniel Vázquez on 27/06/24.
//

import Foundation

struct TaskGenericResponse: Codable {
    
    let message: String?
    let data: [TaskGenericResponseData]?
    
}

struct TaskGenericResponseData: Codable {
    let taskID: String?
}
