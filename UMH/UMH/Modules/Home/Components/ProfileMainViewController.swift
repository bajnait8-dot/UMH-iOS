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
    @IBOutlet weak var familiyTreeOutlet: UIButton!
    @IBOutlet weak var logoutButton: UIButton!
    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var greetingsLabel: UILabel!
    @IBOutlet weak var username: UILabel!
    
    private let firebaseManager = FirebaseManager()
    
    var viewModel: ProfileMainViewModel?
    
    private var alertViewController: CustomGenericAlertViewController?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        fetchMeInfo()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        fetchFamilyTree()
        applyGradient()
    }
    
    // MARK: - Actions
    @IBAction func profileAction(_ sender: Any) {
        self.navigationController?.pushViewController(ViewControllerFactory.profileDetails, animated: true)
    }
    
    @IBAction func familyInformationAction(_ sender: Any) {
        self.navigationController?.pushViewController(ViewControllerFactory.informationListTypeSelector(type: .familiarInformation, delegate: self), animated: true)
    }
    
    @IBAction func pinProviderAction(_ sender: Any) {
        self.navigationController?.pushViewController(ViewControllerFactory.genericInformationWhiteModal(type: .pinProviderCreationLegacyContact), animated: true)
    }
    
    @IBAction func offlinePINAction(_ sender: Any) {
        self.navigationController?.pushViewController(ViewControllerFactory.profileCreationPIN(type: .ownPin), animated: true)
    }
    
    @IBAction func importantContectsAction(_ sender: Any) {
        self.navigationController?.pushViewController(ViewControllerFactory.informationListTypeSelector(type: .importantContacts, delegate: self), animated: true)
    }
    
    @IBAction func familyTreeActiion(_ sender: Any) {
//        let vc = FamilyTreeViewController()
//        self.navigationController?.pushViewController(vc, animated: true)
        navigationBarAction()
    }
    
    @IBAction func logoutAction(_ sender: Any) {
        signOutAndDeleteUserData()
    }
    
    @IBAction func navigationBarRightAction(_ sender: Any) {
//        showCustomHelpAlert()
        navigationBarAction()
    }
}

extension ProfileMainViewController {
    private func setupUI() {
        profileButton.setTitle(NSLocalizedString("myProfileTitle", comment: ""), for: .normal)
        familyInformationOutlet.setTitle(NSLocalizedString("profilePINProvider", comment: ""), for: .normal)
        pinProviderOutlet.setTitle(NSLocalizedString("profilePINOffline", comment: ""), for: .normal)
        pinOfflineOutlet.setTitle(NSLocalizedString("profileImportantContacts", comment: ""), for: .normal)
        importantContactsOutlet.setTitle(NSLocalizedString("profileContactSupport", comment: ""), for: .normal)
        logoutButton.setTitle(NSLocalizedString("profileLogout", comment: ""), for: .normal)
        logoutButton.layer.cornerRadius = 20
        username.text = viewModel?.credentialManager.userName
    }
    
    private func showCustomHelpAlert() {
        let vc = ViewControllerFactory.genericAlert(
            title: "About: Gift of a lifetime",
            message: "Write ongoing letters for your kids or partner, marking life's big moments—birthdays, graduations, weddings, and more. Your words will be a lasting gift through every milestone.",
            delegate: self
        )
        
        self.alertViewController = vc
        
        if let window = UIApplication.shared.keyWindowInConnectedScenes {
            window.addSubview(vc.view)
            vc.view.frame = CGRect(x: 0, y: window.frame.height, width: window.frame.width, height: window.frame.height)
            UIView.animate(withDuration: 0.3) {
                vc.view.frame = window.frame
            }
        }
    }
    
    // Old present alert
    private func navigationBarAction() {
        let profileMainHelpOptionsVC = ViewControllerFactory.profileMainHelpOptions(delegate: self)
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
    
    private func fetchMeInfo() {
        viewModel?.getAndUpdateUserData(completion: { error in})
        if let profileDownloadedImage = viewModel?.credentialManager.userProfileImage {
            DispatchQueue.main.async {
                self.profileImageView.image = profileDownloadedImage
                self.profileImageView.makeCircular()
                self.viewModel?.credentialManager.userProfileImage = profileDownloadedImage
            }
        } else {
            DispatchQueue.main.async {
                self.profileImageView.image = UIImage(named: "AddProfileImage")
            }
        }
    }
    
    private func applyGradient() {
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor(fromHex: "#ACC4E8").cgColor,
            UIColor.white.cgColor
        ]
        gradientLayer.locations = [0.0, 0.5]
        gradientLayer.startPoint = CGPoint(x: 0.0, y: 0.0)
        gradientLayer.endPoint = CGPoint(x: 0.0, y: 1.0)
        gradientLayer.frame = view.bounds
        view.layer.insertSublayer(gradientLayer, at: 0)
    }
    
    private func signOutAndDeleteUserData() {
        clearUserDefaults()
        viewModel?.credentialManager.signOut()
        firebaseManager.signOut { success, error in
            if success {
                DispatchQueue.main.async {
                    self.navigationController?.popToRootViewController(animated: true)
                }
            } else {
                
            }
        }
    }
    
    // MARK: - Fetching family tree
    private func fetchFamilyTree() {
        viewModel?.getFamilyTree(completion: { error in
            if let error = error {
                print("Error while fetching familiar information: \(error)")
            } else {
                UMHData.configurationToParsiFamilyMembersResponsengJSON(filename: "UMHFamilyTree")
            }
        })
    }
    
    private func clearUserDefaults() {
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
        case .newTask:
            break
        case .distributions:
            break
        case .favorites:
            break
        case .newGift:
            break
        case .notesAndMoreStuff:
            break
        case .familiarInformation:
            self.navigationController?.pushViewController(ViewControllerFactory.recordMemberLoved, animated: true)
        case .importantContacts:
            self.navigationController?.pushViewController(ViewControllerFactory.newContact, animated: true)
        case .cardsList:
            print("To add new shit")
        }
    }
    
    func backButton(_ viewController: InformationListGenericViewController) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension ProfileMainViewController: ProfileMainHelpOptionsDelegate {
    func didTapClose() {
        if let profileMainHelpOptionsVC = children.first(where: { $0 is ProfileMainHelpOptionsViewController }) {
            UIView.animate(withDuration: 0.5, animations: {
                profileMainHelpOptionsVC.view.frame = CGRect(x: 0, y: -self.view.frame.height, width: self.view.frame.width, height: self.view.frame.height)
            }, completion: { _ in
                profileMainHelpOptionsVC.view.removeFromSuperview()
                profileMainHelpOptionsVC.removeFromParent()
            })
        }
    }
}

extension ProfileMainViewController: CustomGenericAlertViewControllerDelegate {
    func didClose() {
        guard let alertVC = alertViewController, let window = UIApplication.shared.keyWindowInConnectedScenes else { return }
        UIView.animate(withDuration: 0.3, animations: {
            alertVC.view.frame = CGRect(x: 0, y: window.frame.height, width: window.frame.width, height: window.frame.height)
        }, completion: { _ in
            alertVC.view.removeFromSuperview()
            self.alertViewController = nil
        })
    }
}
