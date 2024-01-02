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
        
    }
    
    @IBAction func spanishButtonAction(_ sender: Any) {
        self.navigationController?.pushViewController(ViewControllerFactory.onboarding, animated: true)
    }
}

extension LanguageSwitchViewController {
    private func setupUI() {
        navigationItem.setHidesBackButton(true, animated: false)
        englishButton.layer.cornerRadius = 20
        spanishButton.layer.cornerRadius = 20
    }
}
