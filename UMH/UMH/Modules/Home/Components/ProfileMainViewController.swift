//
//  ProfileMainViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 18/01/24.
//

import UIKit

class ProfileMainViewController: UIViewController {
    
    // MARK: - Outlets
    @IBOutlet weak var mainStackView: UIStackView!
    @IBOutlet weak var profileButton: UIButton!
    @IBOutlet weak var profileIcon: UIImageView!
    @IBOutlet weak var goProfileIcon: UIImageView!
    @IBOutlet weak var pinProviderButton: UIButton!
    @IBOutlet weak var importantContactsButton: UIButton!
    @IBOutlet weak var supportContactButton: UIButton!
    @IBOutlet weak var umhPlanButton: UIButton!
    @IBOutlet weak var faqButton: UIButton!
    @IBOutlet weak var termsAndConditionsButton: UIButton!
    @IBOutlet weak var privacyButton: UIButton!
    @IBOutlet weak var logoutButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    // MARK: - Actions
    @IBAction func profileAction(_ sender: Any) {
        self.navigationController?.pushViewController(ViewControllerFactory.profileDetails, animated: true)
    }
    
    @IBAction func pinProviderAction(_ sender: Any) {
        
    }
    
    @IBAction func importantContactsAction(_ sender: Any) {
    }
    
    @IBAction func supportContactAction(_ sender: Any) {
        
    }
    
    @IBAction func umhPlanAction(_ sender: Any) {
        
    }
    
    @IBAction func faqAction(_ sender: Any) {
        
    }
    
    @IBAction func termsAction(_ sender: Any) {
        
    }
    
    @IBAction func privacyAction(_ sender: Any) {
        
    }
    
    @IBAction func logoutAction(_ sender: Any) {
        
    }
}

extension ProfileMainViewController {
    private func setupUI() {
        
    }
}
