//
//  URL+Extensions.swift
//  UMH
//
//  Created by Daniel Vázquez on 25/06/24.
//

import Foundation
import UniformTypeIdentifiers

extension URL {
    func mimeType() -> String {
        let pathExtension = self.pathExtension
        if let uttype = UTType(filenameExtension: pathExtension) {
            return uttype.preferredMIMEType ?? "application/octet-stream"
        }
        return "application/octet-stream"
    }
}
