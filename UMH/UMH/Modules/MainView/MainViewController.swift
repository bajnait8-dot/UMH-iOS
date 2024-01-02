//
//  ViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 01/01/24.
//

import UIKit

class MainViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if !UserDefaults.standard.bool(forKey: "LanguageSwitcherShown") {
            UserDefaults.standard.set(true, forKey: "LanguageSwitcherShown")
            showLanguageSelection()
        } else {
            showOnboarding()
        }
    }
    
    private func showLanguageSelection() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.navigationController?.pushViewController(ViewControllerFactory.languageSwitcher, animated: true)
        }
    }
    
    private func showOnboarding() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5, execute: {
            self.navigationController?.pushViewController(ViewControllerFactory.onboarding, animated: true)
        })
    }
}
