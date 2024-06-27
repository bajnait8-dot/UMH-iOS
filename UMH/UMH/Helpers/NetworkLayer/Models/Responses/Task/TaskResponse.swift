//
//  TaskResponse.swift
//  UMH
//
//  Created by Daniel Vázquez on 27/06/24.
//

import Foundation

struct TaskResponse: Codable {
    let data: [TaskResponseData]
}

struct TaskResponseData: Codable {
    let taskName: String?
    let taskFileURL: String?
    let taskID, taskCreationDate, taskDescription: String?
    let taskCompleted: Bool?
}
