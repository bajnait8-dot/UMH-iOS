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
    @IBOutlet weak var familyInformationOutlet: UIButton!
    @IBOutlet weak var pinProviderOutlet: UIButton!
    @IBOutlet weak var pinOfflineOutlet: UIButton!
    @IBOutlet weak var importantContactsOutlet: UIButton!
    @IBOutlet weak var contactSupportButton: UIButton!
    @IBOutlet weak var umhPlanButton: UIButton!
    @IBOutlet weak var faqQuestionsButton: UIButton!
    @IBOutlet weak var tutorialButton: UIButton!
    @IBOutlet weak var termsAndConditionsButton: UIButton!
    @IBOutlet weak var privacyButton: UIButton!
    @IBOutlet weak var logoutButton: UIButton!
    @IBOutlet weak var navigationBar: UINavigationBar!
    @IBOutlet weak var navigationBarRightButton: UIButton!
    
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
    }
    
    // MARK: - Actions
    @IBAction func profileAction(_ sender: Any) {
        self.navigationController?.pushViewController(ViewControllerFactory.profileDetails, animated: true)
    }
    
    @IBAction func familyInformationAction(_ sender: Any) {
        self.navigationController?.pushViewController(ViewControllerFactory.informationListTypeSelector(type: .familiarInformation, delegate: self), animated: true)
    }
    
    @IBAction func pinProviderAction(_ sender: Any) {
        
    }
    
    @IBAction func offlinePINAction(_ sender: Any) {
        
    }
    
    @IBAction func importantContectsAction(_ sender: Any) {
        self.navigationController?.pushViewController(ViewControllerFactory.informationListTypeSelector(type: .importantContacts, delegate: self), animated: true)
    }
    
    @IBAction func contactSupportAction(_ sender: Any) {
        
    }
    
    @IBAction func umhPlanAction(_ sender: Any) {
        
    }
    
    @IBAction func faqQuestionsAction(_ sender: Any) {
        
    }
    
    @IBAction func tutorialAction(_ sender: Any) {
        
    }
    
    @IBAction func termsAction(_ sender: Any) {
        
    }
    
    @IBAction func privacyAction(_ sender: Any) {
        
    }
    
    @IBAction func logoutAction(_ sender: Any) {
        signOutAndDeleteUserData()
    }
    
    @IBAction func navigationBarRightAction(_ sender: Any) {
        let profileMainHelpOptionsVC = ViewControllerFactory.profileMainHelpOptions
        addChild(profileMainHelpOptionsVC)
        profileMainHelpOptionsVC.view.frame = CGRect(x: 0, y: -self.view.frame.height, width: self.view.frame.width, height: self.view.frame.height)
        self.view.addSubview(profileMainHelpOptionsVC.view)
        profileMainHelpOptionsVC.didMove(toParent: self)
        let swipeUpGesture = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipeUp(_:)))
        swipeUpGesture.direction = .up
        profileMainHelpOptionsVC.view.addGestureRecognizer(swipeUpGesture)
        UIView.animate(withDuration: 0.5, animations: {
            profileMainHelpOptionsVC.view.frame = CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height)
        })
    }
}

extension ProfileMainViewController {
    private func setupUI() {
        profileButton.setTitle(NSLocalizedString("myProfileTitle", comment: ""), for: .normal)
        familyInformationOutlet.setTitle(NSLocalizedString("profilePINProvider", comment: ""), for: .normal)
        pinProviderOutlet.setTitle(NSLocalizedString("profilePINOffline", comment: ""), for: .normal)
        pinOfflineOutlet.setTitle(NSLocalizedString("profileImportantContacts", comment: ""), for: .normal)
        importantContactsOutlet.setTitle(NSLocalizedString("profileContactSupport", comment: ""), for: .normal)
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
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: {
                    self.navigationController?.pushViewController(ViewControllerFactory.profileDetails, animated: true)
                })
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
    
    @objc func handleSwipeUp(_ gesture: UISwipeGestureRecognizer) {
        guard let swipedView = gesture.view else { return }
        UIView.animate(withDuration: 0.5, animations: {
            swipedView.frame = CGRect(x: 0, y: -self.view.frame.height, width: self.view.frame.width, height: self.view.frame.height)
        }, completion: { _ in
            swipedView.removeFromSuperview()
        })
    }
}

extension ProfileMainViewController: InformationListGenericViewControllerDelegate {
    func newCard(_ viewController: InformationListGenericViewController, type: InformationListGenericType) {
        switch type {
        case .distributions:
            break
        case .newFavourite:
            break
        case .newGift:
            break
        case .notesAndMoreStuff:
            break
        case .unfinishedTasks:
            break
        case .familiarInformation:
            self.navigationController?.pushViewController(ViewControllerFactory.recordMemberLoved, animated: true)
        case .importantContacts:
            self.navigationController?.pushViewController(ViewControllerFactory.newContact, animated: true)
        }
    }
    
    func backButton(_ viewController: InformationListGenericViewController) {
        self.navigationController?.popViewController(animated: true)
    }
}
