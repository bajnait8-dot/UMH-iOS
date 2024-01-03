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
    case launchScreen
    case mainViewController
    
    var name: String {
        switch self {
        case .languageSwitcher:
            return "LanguageSwitcher"
        case .launchScreen:
            return "LaunchScreen"
        case .mainViewController:
            return "MainViewController"
        }
    }
    
    var identifier: String? {
        switch self {
        case .languageSwitcher:
            return "LanguageSwitcher"
        case .launchScreen:
            return "LaunchScreen"
        case .mainViewController:
            return "MainViewController"
        }
    }
}

class ViewControllerFactory {
    
    class var languageSwitcher: LanguageSwitchViewController {
        return controllerFromNib(type: LanguageSwitchViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
    }
    
    class var onboarding: OnboardingViewController {
        let returnable = controllerFromNib(type: OnboardingViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.model = OnboardingViewModel()
        return returnable
    }
    
    class var signUp: SignUpViewController {
        return controllerFromNib(type: SignUpViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
    }
    
    class var signUpPhone: SignUpCellPhoneViewController {
        return controllerFromNib(type: SignUpCellPhoneViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
    }
    
    class var signUpVerificationCode: SignUpVeriificationCodeViewController {
        return controllerFromNib(type: SignUpVeriificationCodeViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
    }
    
    class var signUpOfflinePinVerification: SignUpOfflinePinValidationViewController {
        return controllerFromNib(type: SignUpOfflinePinValidationViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
    }
    
    class var signUpPasswordVerification: SignUpPasswordVerificationViewController {
        return controllerFromNib(type: SignUpPasswordVerificationViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
    }
    
    class var signUpBiometrics: SignUpBiometricsViewController {
        return controllerFromNib(type: SignUpBiometricsViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
    }
    
    class func genericErrorWhiteModal(type: ErrorwhiteModalType) -> GenericErrorWhiteModalViewController {
        let returnable = controllerFromNib(type: GenericErrorWhiteModalViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.type = type
        returnable.modalPresentationStyle = .overCurrentContext
        return returnable
    }
    
    class func genericSuccessWhiteModal(type: SuccessWhiteModalType) -> GenericSuccessWhiteModalViewController {
        let returnable = controllerFromNib(type: GenericSuccessWhiteModalViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.type = type
        returnable.modalPresentationStyle = .overCurrentContext
        return returnable
    }
    
    class func genericWhiteModal(type: GenericWhiteModalType) -> GenericWhiteModalViewController {
        let returnable = controllerFromNib(type: GenericWhiteModalViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.type = type
        returnable.modalPresentationStyle = .overCurrentContext
        return returnable
    }
    
    class var mainNavigationController: MainViewController {
        let returnable = viewController(name: .mainViewController, type: MainViewController.self)
        return returnable
    }
    
    private class func controllerFromNib<T: UIViewController>(type: T.Type, isNavigationBarHidden: Bool = false, hidesBackButton: Bool = false) -> T {
        let viewController = T.init(nibName: type.className, bundle: nil)
        viewController.configureNavigationBar(isNavigationBarHidden: isNavigationBarHidden, hidesBackButton: hidesBackButton)
        return viewController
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
