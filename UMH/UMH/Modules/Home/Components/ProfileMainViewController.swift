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
    @IBOutlet weak var offlineButton: UIButton!
    @IBOutlet weak var importantContactsButton: UIButton!
    @IBOutlet weak var familyTree: UIButton!
    
    @IBOutlet weak var contactSupportButton: UIButton!
    @IBOutlet weak var umhPlanButton: UIButton!
    @IBOutlet weak var faqQuestionsButton: UIButton!
    @IBOutlet weak var tutorialButton: UIButton!
    @IBOutlet weak var termsAndConditionsButton: UIButton!
    @IBOutlet weak var privacyButton: UIButton!
    @IBOutlet weak var logoutButton: UIButton!
    
    private let firebaseManager = FirebaseManager()
    
    var viewModel: ProfileMainViewModel?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        fetchUserData()
    }
    
    // MARK: - Actions
    @IBAction func profileAction(_ sender: Any) {
        self.navigationController?.pushViewController(ViewControllerFactory.profileDetails, animated: true)
    }
    
    @IBAction func pinProviderAction(_ sender: Any) {
        self.navigationController?.pushViewController(ViewControllerFactory.newCard1sthStep, animated: true)
    }
    
    @IBAction func offlineAction(_ sender: Any) {
        
    }
    
    @IBAction func importantContactsAction(_ sender: Any) {
        
    }
    
    @IBAction func familyTreeAction(_ sender: Any) {
        let vc = FamilyTreeViewController.init()
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func umhPlanAction(_ sender: Any) {
        
    }
    
    @IBAction func termsAction(_ sender: Any) {
        
    }
    
    @IBAction func privacyAction(_ sender: Any) {
        
    }
    
    @IBAction func logoutAction(_ sender: Any) {
        signOutAndDeleteUserData()
    }
    
    @IBAction func faqQuestionsAction(_ sender: Any) {
        
    }
    
    @IBAction func tutorialAction(_ sender: Any) {
        
    }
}

extension ProfileMainViewController {
    private func setupUI() {
        profileButton.setTitle(NSLocalizedString("myProfileTitle", comment: ""), for: .normal)
        pinProviderButton.setTitle(NSLocalizedString("profilePINProvider", comment: ""), for: .normal)
        offlineButton.setTitle(NSLocalizedString("profilePINOffline", comment: ""), for: .normal)
        importantContactsButton.setTitle(NSLocalizedString("profileImportantContacts", comment: ""), for: .normal)
//        familyTree.setTitle(NSLocalizedString("profileContactSupport", comment: ""), for: .normal)
        umhPlanButton.setTitle(NSLocalizedString("profileUMHPlan", comment: ""), for: .normal)
        contactSupportButton.setTitle(NSLocalizedString("profileFAQ", comment: ""), for: .normal)
        termsAndConditionsButton.setTitle(NSLocalizedString("profileTyC", comment: ""), for: .normal)
        privacyButton.setTitle(NSLocalizedString("profilePrivacy", comment: ""), for: .normal)
        logoutButton.setTitle(NSLocalizedString("profileLogout", comment: ""), for: .normal)
    }
    
    private func signOutAndDeleteUserData() {
        clearUserDefaults()
        firebaseManager.signOut { success, error in
            if success {
                DispatchQueue.main.async {
                    self.navigationController?.popToRootViewController(animated: true)
                }
            } else {
                
            }
        }
    }
    
    private func fetchUserData() {
        viewModel?.getAndUpdateUserData(completion: { error in
            if let error = error {
                // Manage error
                print("Error occurred: \(error.localizedDescription)")
            } else {
                UserDefaults.standard.synchronize()
            }
        })
    }
    
    private func clearUserDefaults() {
        let languageSwitcherShowValue = UserDefaults.standard.bool(forKey: Constants.UserDefaultsKeys.languageSwitcherShow)
        let allKeys = UserDefaults.standard.dictionaryRepresentation().keys
        for key in allKeys {
            if key != Constants.UserDefaultsKeys.languageSwitcherShow {
                UserDefaults.standard.removeObject(forKey: key)
            }
        }
        
        UserDefaults.standard.set(languageSwitcherShowValue, forKey: Constants.UserDefaultsKeys.languageSwitcherShow)
        UserDefaults.standard.synchronize()
    }
}
