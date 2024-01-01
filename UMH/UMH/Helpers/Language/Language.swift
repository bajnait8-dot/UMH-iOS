//
//  Language.swift
//  UMH
//
//  Created by Daniel Vázquez on 01/01/24.
//

import Foundation

enum Language: Equatable {
    
    case english(English)
    case spanish(Spanish)
    
    enum English {
        case us
    }
    
    enum Spanish {
        case mx
    }
}

extension Language {
    
    var code: String {
        switch self {
        case .english(let english):
            switch english {
            case .us:
                return "en"
            }
        case .spanish(let spanish):
            switch spanish {
            case .mx:
                return "es-MX"
            }
        }
    }
    
    var name: String {
        switch self {
        case .english(let english):
            switch english {
            case .us:
                return "English"
            }
        case .spanish(let spanish):
            switch spanish {
            case .mx:
                return "Español (Latinoamerica)"
            }
        }
    }
}

extension Language {
    init?(languageCode: String?) {
        guard let languageCode = languageCode else { return nil }
        switch languageCode {
        case "en", "en-US":
            self = .english(.us)
        case "es-MX":
            self = .spanish(.mx)
        default:
            return nil
        }
    }
}
