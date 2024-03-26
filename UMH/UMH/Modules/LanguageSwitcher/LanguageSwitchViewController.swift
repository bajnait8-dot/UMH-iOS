//
//  LanguageSwitchViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 01/01/24.
//

import UIKit

class LanguageSwitchViewController: UIViewController {
    
    @IBOutlet weak var selectYourLanguageES: UILabel!
    @IBOutlet weak var selectYourLanguageEN: UILabel!
    @IBOutlet weak var englishButton: UIButton!
    @IBOutlet weak var spanishButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func englishButtonAction(_ sender: Any) {
        changeLanguage(to: .english(.us))
        restartApplication()
    }
    
    @IBAction func spanishButtonAction(_ sender: Any) {
        changeLanguage(to: .spanish(.mx))
        restartApplication()
    }
}

extension LanguageSwitchViewController {
    private func setupUI() {
        navigationItem.setHidesBackButton(true, animated: false)
        englishButton.layer.cornerRadius = 20
        spanishButton.layer.cornerRadius = 20
    }
    
    private func changeLanguage(to language: Language) {
         Bundle.set(language: language)
         let languageCode = language.code
         UserDefaults.standard.set(languageCode, forKey: "SelectedLanguageCode")
     }
    
    func restartApplication() {
        UserDefaults.standard.setValue(true, forKey: "appWasRestartedManually")
        let selectedLanguage = Language(languageCode: UserDefaults.standard.string(forKey: "SelectedLanguageCode") ?? "en")
        Bundle.set(language: selectedLanguage ?? Language.english(.us))
        let viewController = UMHMainViewController()
        let navigationController = UINavigationController(rootViewController: viewController)
        guard let window = UIApplication.shared.keyWindowInConnectedScenes, let rootViewController = window.rootViewController else {
            return
        }
        navigationController.view.frame = rootViewController.view.frame
        navigationController.view.layoutIfNeeded()
        UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve, animations: {
            window.rootViewController = navigationController
        })
    }
}
