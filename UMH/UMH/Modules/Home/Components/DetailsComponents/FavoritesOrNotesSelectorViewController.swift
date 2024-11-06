//
//  FavoritesOrNotesSelectorViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 24/06/24.
//

import UIKit

class FavoritesOrNotesSelectorViewController: UIViewController {
    
    @IBOutlet weak var buttonOutlet: UIButton!
    @IBOutlet weak var bannerImage: UIImageView!
    @IBOutlet weak var icon: UIImageView!
    @IBOutlet weak var firstheadertitle: UILabel!
    @IBOutlet weak var secondHeaderTitle: UILabel!
    
    @IBOutlet weak var firstImage: UIImageView!
    @IBOutlet weak var firstTitle: UILabel!
    @IBOutlet weak var firstSubTitle: UILabel!
    
    @IBOutlet weak var secondImage: UIImageView!
    @IBOutlet weak var SecondTitle: UILabel!
    @IBOutlet weak var secondDescription: UILabel!
    
    @IBOutlet weak var firstButtonAction: UIButton!
    @IBOutlet weak var secondButtonOutlet: UIButton!
    
    @IBOutlet weak var profileImageView: UIImageView!
    
    var viewModel: CardsAndNotesViewModel?
    private var alertViewController: CustomGenericAlertViewController?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        configurationRecognizers()
    }
    
    @IBAction func helpAction(_ sender: Any) {
        showCustomHelpAlert(title: NSLocalizedString("aboutYourEssenceTitle", comment: ""), message: NSLocalizedString("aboutYourEssenceMessage", comment: ""))
    }
    
    @IBAction func favoritesAction(_ sender: Any) {
        self.navigationController?.pushViewController(ViewControllerFactory.informationListTypeSelector(type: .favorites, delegate: self), animated: true)
    }
    
    @IBAction func notesAction(_ sender: Any) {
        self.navigationController?.pushViewController(ViewControllerFactory.informationListTypeSelector(type: .notesAndMoreStuff, delegate: self), animated: true)
    }
}

extension FavoritesOrNotesSelectorViewController {
    private func setupUI() {
        profileImageView.makeCircular()
        profileImageView.image = viewModel?.credentialManager.userProfileImage
        let firstFullText = NSLocalizedString("whatIsYourFavoriteBook", comment: "")
        let firstColoredText = firstFullText.contains("more") ? "more" : "más"
        let firstAttributedString = createAttributedString(fullText: firstFullText, coloredText: firstColoredText)
        
        firstSubTitle.attributedText = firstAttributedString
        
        let secondFullText = NSLocalizedString("writeDownYourBelife", comment: "")
        let secondColoredText = secondFullText.contains("more") ? "more" : "más"
        let secondAttributedString = createAttributedString(fullText: secondFullText, coloredText: secondColoredText)
        
        secondDescription.attributedText = secondAttributedString
    }
    
    private func createAttributedString(fullText: String, coloredText: String) -> NSAttributedString {
        let attributedString = NSMutableAttributedString(string: fullText)
        let hexColor = UIColor(red: 0x6F/255.0, green: 0x96/255.0, blue: 0xD1/255.0, alpha: 1.0)
        
        if let range = fullText.range(of: coloredText, options: .backwards) {
            let nsRange = NSRange(range, in: fullText)
            attributedString.addAttribute(.foregroundColor, value: hexColor, range: nsRange)
        }
        
        return attributedString
    }
    
    private func configurationRecognizers() {
        firstSubTitle.isUserInteractionEnabled = true
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(firstLabeltapped))
        firstSubTitle.addGestureRecognizer(tapGesture)
        
        secondDescription.isUserInteractionEnabled = true
        let secondTapGesture = UITapGestureRecognizer(target: self, action: #selector(secondLabeltapped))
        secondDescription.addGestureRecognizer(secondTapGesture)
    }
    
    @objc func firstLabeltapped() {
        showCustomHelpAlert(title: NSLocalizedString("aboutMyFavoritesTitle", comment: ""), message: NSLocalizedString("aboutMyFavoritesMessage", comment: ""))
    }
    
    @objc func secondLabeltapped() {
        showCustomHelpAlert(title: NSLocalizedString("aboutYourNotesTitle", comment: ""), message: NSLocalizedString("aboutYourNotesMessage", comment: ""))
    }
    
    private func navigationbarOptions() {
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
    
    @objc func handleSwipeUp(_ gesture: UISwipeGestureRecognizer) {
        guard let swipedView = gesture.view else { return }
        UIView.animate(withDuration: 0.5, animations: {
            swipedView.frame = CGRect(x: 0, y: -self.view.frame.height, width: self.view.frame.width, height: self.view.frame.height)
        }, completion: { _ in
            swipedView.removeFromSuperview()
        })
    }
    
    private func showCustomHelpAlert(title: String, message: String) {
        let vc = ViewControllerFactory.genericAlert(
            title: title,
            message: message,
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
}

extension FavoritesOrNotesSelectorViewController: InformationListGenericViewControllerDelegate {
    func newCard(_ viewController: InformationListGenericViewController, type: InformationListGenericType) {
        switch type {
        case .newTask:
            break
        case .notesAndMoreStuff:
            self.navigationController?.pushViewController(ViewControllerFactory.addNote, animated: true)
        case .familiarInformation:
            break
        case .importantContacts:
            break
        case .cardsList:
            break
        case .newGift:
            break
            // MARK: - This has been used to prod
        case .distributions:
            break
        case .favorites:
            self.navigationController?.pushViewController(ViewControllerFactory.newFavorite, animated: true)
        }
    }
    
    func backButton(_ viewController: InformationListGenericViewController) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension FavoritesOrNotesSelectorViewController: ProfileMainHelpOptionsDelegate {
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

extension FavoritesOrNotesSelectorViewController: CustomGenericAlertViewControllerDelegate {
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
