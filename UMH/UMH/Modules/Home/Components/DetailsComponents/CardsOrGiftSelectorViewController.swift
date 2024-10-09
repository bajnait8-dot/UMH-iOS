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
    
    
    var viewModel: CardsAndNotesViewModel?
    
    private var alertViewController: CustomGenericAlertViewController?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func navigationAction(_ sender: Any) {
//        navigationbarOptions()
        showCustomHelpAlert()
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
        firstButtonAction.setTitle("", for: .normal)
        secondButtonOutlet.setTitle("", for: .normal)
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
