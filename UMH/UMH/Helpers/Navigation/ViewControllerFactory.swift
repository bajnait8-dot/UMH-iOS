//
//  ViewControllerFactory.swift
//  UMH
//
//  Created by Daniel Vázquez on 01/01/24.
//

import UIKit
import Foundation

enum StoryboardFileNames {
    
    case languageSwitcher
    
    var name: String {
        switch self {
        case .languageSwitcher:
            return "LanguageSwitcher"
        }
    }
    
    var identifier: String? {
        switch self {
        case .languageSwitcher:
            return "LanguageSwitcher"
        }
    }
}

class ViewControllerFactory {
    
    class var languageSwitcher: LanguageSwitchViewController {
        return controllerFromNib(type: LanguageSwitchViewController.self)
    }
    
    private class func controllerFromNib<T: UIViewController>(type: T.Type) -> T {
        return T.init(nibName: type.className, bundle: nil)
    }
    
    private class func viewController<T>(name storyboardName: StoryboardFileNames, type: T.Type) -> T {
        let name = storyboardName.name
        let identifier = storyboardName.identifier
        let storyboard = UIStoryboard(name: name, bundle: nil)
        var viewController: T?
        if let identifier = identifier {
            viewController = storyboard.instantiateViewController(withIdentifier: identifier) as? T
        } else {
            viewController = storyboard.instantiateInitialViewController() as? T
        }
        guard let returnable = viewController else {
            preconditionFailure("Couldn't load initial view controller for " + name)
        }
        return returnable
    }
}
