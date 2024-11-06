//
//  LanguageSwitchViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 01/01/24.
//

import UIKit

class LanguageSwitchViewController: UIViewController {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var welcomeLabel: UILabel!
    @IBOutlet weak var selectYourLanguageES: UILabel!
    @IBOutlet weak var selectYourLanguageEN: UILabel!
    @IBOutlet weak var englishButton: UIButton!
    @IBOutlet weak var spanishButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        updateLanguageLabels()
    }
    
    @IBAction func englishButtonAction(_ sender: Any) {
        UserDefaults.standard.set(true, forKey: Constants.UserDefaultsKeys.languageSwitcherShow)
        changeLanguage(to: .english(.us))
    }
    
    @IBAction func spanishButtonAction(_ sender: Any) {
        UserDefaults.standard.set(true, forKey: Constants.UserDefaultsKeys.languageSwitcherShow)
        changeLanguage(to: .spanish(.mx))
    }
}

extension LanguageSwitchViewController {
    private func setupUI() {
        addGradientToBackground()
        navigationItem.setHidesBackButton(true, animated: false)
        englishButton.layer.cornerRadius = 20
        imageView.isHidden = false
        spanishButton.layer.cornerRadius = 20
        welcomeLabel.textColor = UIColor(fromHex: "#273B80")
        selectYourLanguageES.textColor = UIColor(fromHex: "#273B80")
        selectYourLanguageEN.textColor = UIColor(fromHex: "#273B80")
        
        englishButton.backgroundColor = UIColor(fromHex: "#273B80")
        englishButton.setTitleColor(UIColor(fromHex: "#FFFFFF"), for: .normal)
        spanishButton.backgroundColor = UIColor(fromHex: "#273B80")
        spanishButton.setTitleColor(UIColor(fromHex: "#FFFFFF"), for: .normal)
    }
    
    private func addGradientToBackground() {
        let gradientLayer = CAGradientLayer()
        let topColor = UIColor(hex: "#82A5D4")
        let bottomColor = UIColor(hex: "#FFFFFF")
        gradientLayer.colors = [topColor.cgColor, bottomColor.cgColor]
        gradientLayer.locations = [0.0, 0.9]
        let extraWidth: CGFloat = 40
        gradientLayer.frame = CGRect(
            x: -extraWidth,
            y: 0,
            width: view.frame.width + (extraWidth * 2),
            height: view.frame.height / 2
        )
        view.layer.insertSublayer(gradientLayer, at: 0)
    }
    
    private func updateLanguageLabels() {
        let selectedLanguageCode = UserDefaults.standard.string(forKey: "SelectedLanguageCode") ?? "en"
        let selectedLanguage = Language(languageCode: selectedLanguageCode) ?? Language.english(.us)
        switch selectedLanguage {
        case .english:
            selectYourLanguageEN.isHidden = false
            selectYourLanguageES.isHidden = false
        case .spanish:
            selectYourLanguageEN.isHidden = false
            selectYourLanguageES.isHidden = false
        }
    }
    
    private func changeLanguage(to language: Language) {
        Bundle.set(language: language)
        let languageCode = language.code
        UserDefaults.standard.set(languageCode, forKey: Constants.UserDefaultsKeys.selectedLanguage)
        performAsyncTasksAndRestartApplication()
    }
    
    private func performAsyncTasksAndRestartApplication() {
        DispatchQueue.global().async {
            Thread.sleep(forTimeInterval: 0.5)
            DispatchQueue.main.async {
                self.restartApplication()
            }
        }
    }
    
    private func restartApplication() {
        let viewController = UMHMainViewController()
        let navigationController = UINavigationController(rootViewController: viewController)
        
        guard let window = UIApplication.shared.keyWindowInConnectedScenes else {
            return
        }
        
        UIView.transition(with: window, duration: 0.3, options: [.transitionFlipFromRight, .curveEaseInOut], animations: {
            window.rootViewController = navigationController
        }, completion: { completed in
            
        })
    }
}
