//
//  CardsOrGiftSelectorViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 22/06/24.
//

import UIKit

class CardsOrGiftSelectorViewController: UIViewController {
    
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
    }
    
    @IBAction func navigationAction(_ sender: Any) {
//        navigationbarOptions()
        showCustomHelpAlert(title: "About: Letters", message: "Write letters to your kids' guardians, Family and Friends. When you're not around, your personal words are meaningful. No one can express your thoughts and feelings better than you!")
    }
    
    @IBAction func cardsAction(_ sender: Any) {
        self.navigationController?.pushViewController(ViewControllerFactory.informationListTypeSelector(type: .cardsList, delegate: self), animated: true)
    }
    
    @IBAction func giftAction(_ sender: Any) {
        self.navigationController?.pushViewController(ViewControllerFactory.informationListTypeSelector(type: .newGift, delegate: self), animated: true)
    }
}

extension CardsOrGiftSelectorViewController {
    private func setupUI() {
        profileImageView.makeCircular()
        profileImageView.image = viewModel?.credentialManager.userProfileImage
        firstButtonAction.setTitle("", for: .normal)
        secondButtonOutlet.setTitle("", for: .normal)
        labelsConfiguration()
        configurationRecognizers()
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
        showCustomHelpAlert(title: "About: Gift of a lifetime", message: "Write ongoing letters for your kids or partner, marking life's big moments—birthdays, graduations, weddings, and more. Your words will be a lasting gift through every milestone.")
    }
    
    @objc func secondLabeltapped() {
        showCustomHelpAlert(title: "About: One time letter", message: "Write a one-time letter to a friend/family member. Telling them how much you love them or instructions on something you would like for them to do.")
    }
    
    private func labelsConfiguration() {
        let firstFullText = "On-going letters. Think about writing letters for your kids or significant other to ke... more"
        let firstColoredText = "more"
        let firstAttributedString = createAttributedString(fullText: firstFullText, coloredText: firstColoredText)
        
        firstSubTitle.attributedText = firstAttributedString
        
        let secondFullText = "Write a one-time letter to a friend/family member. Telling them how much you l... more"
        let secondColoredText = "more"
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
    
    @objc func handleSwipeUp(_ gesture: UISwipeGestureRecognizer) {
        guard let swipedView = gesture.view else { return }
        UIView.animate(withDuration: 0.5, animations: {
            swipedView.frame = CGRect(x: 0, y: -self.view.frame.height, width: self.view.frame.width, height: self.view.frame.height)
        }, completion: { _ in
            swipedView.removeFromSuperview()
        })
    }
}

extension CardsOrGiftSelectorViewController: InformationListGenericViewControllerDelegate {
    func newCard(_ viewController: InformationListGenericViewController, type: InformationListGenericType) {
        switch type {
        case .newTask:
            break
        case .distributions:
            break
        case .favorites:
            self.navigationController?.pushViewController(ViewControllerFactory.newFavorite, animated: true)
        case .newGift:
            self.navigationController?.pushViewController(ViewControllerFactory.newGift, animated: true)
        case .notesAndMoreStuff:
            break
        case .familiarInformation:
            break
        case .importantContacts:
            break
        case .cardsList:
            self.navigationController?.pushViewController(ViewControllerFactory.newCard1sthStep, animated: true)
        }
    }
    
    func backButton(_ viewController: InformationListGenericViewController) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension CardsOrGiftSelectorViewController: ProfileMainHelpOptionsDelegate {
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

extension CardsOrGiftSelectorViewController: CustomGenericAlertViewControllerDelegate {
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
