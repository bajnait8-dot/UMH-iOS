//
//  DistributionsTabBarOptionsViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 24/06/24.
//

import UIKit

class DistributionsTabBarOptionsViewController: UIViewController {
    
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
    
    @IBOutlet weak var profileImageUser: UIImageView!
    
    var viewModel: CardsAndNotesViewModel?
    private var alertViewController: CustomGenericAlertViewController?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func helpAction(_ sender: Any) {
//        navigationbarOptions()
        showCustomHelpAlert(title: "About: Your Legacy", message: "")
    }
    
    @IBAction func distributionActon(_ sender: Any) {
        self.navigationController?.pushViewController(ViewControllerFactory.informationListTypeSelector(type: .distributions, delegate: self), animated: true)
    }
    
    @IBAction func dreamAction(_ sender: Any) {
        self.navigationController?.pushViewController(ViewControllerFactory.informationListTypeSelector(type: .newTask, delegate: self), animated: true)
    }
}

extension DistributionsTabBarOptionsViewController {
    private func setupUI() {
        profileImageUser.makeCircular()
        profileImageUser.image = viewModel?.credentialManager.userProfileImage
        labelsConfiguration()
        configurationRecognizers()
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
    
    private func configurationRecognizers() {
        firstSubTitle.isUserInteractionEnabled = true
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(firstLabeltapped))
        firstSubTitle.addGestureRecognizer(tapGesture)
        
        secondDescription.isUserInteractionEnabled = true
        let secondTapGesture = UITapGestureRecognizer(target: self, action: #selector(secondLabeltapped))
        secondDescription.addGestureRecognizer(secondTapGesture)
    }
    
    @objc func firstLabeltapped() {
        showCustomHelpAlert(title: "About: Your distributions", message: "What matters most is the values we leave behind. But we worked hard to build assets with the hope that they bring joy and togetherness. Assets should create connection rather than division. Jot down anything you’d like your family/friends to receive in terms of value.")
    }
    
    @objc func secondLabeltapped() {
        showCustomHelpAlert(title: "About: Your dreams", message: "The day has come that you are not with us in body. What does that day look like as you watch us from above?.")
    }
    
    private func labelsConfiguration() {
        let firstFullText = "What matters most is the values we leave behind. But we worked hard to buil ass... more"
        let firstColoredText = "more"
        let firstAttributedString = createAttributedString(fullText: firstFullText, coloredText: firstColoredText)
        
        firstSubTitle.attributedText = firstAttributedString
        
        let secondFullText = "The day has come that you are not with us in body. What does that day look ike as you... more"
        let secondColoredText = "more"
        let secondAttributedString = createAttributedString(fullText: secondFullText, coloredText: secondColoredText)
        
        secondDescription.attributedText = secondAttributedString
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
    
    private func createAttributedString(fullText: String, coloredText: String) -> NSAttributedString {
        let attributedString = NSMutableAttributedString(string: fullText)
        let hexColor = UIColor(red: 0x6F/255.0, green: 0x96/255.0, blue: 0xD1/255.0, alpha: 1.0)
        
        if let range = fullText.range(of: coloredText, options: .backwards) {
            let nsRange = NSRange(range, in: fullText)
            attributedString.addAttribute(.foregroundColor, value: hexColor, range: nsRange)
        }
        
        return attributedString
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

extension DistributionsTabBarOptionsViewController: InformationListGenericViewControllerDelegate{
    func newCard(_ viewController: InformationListGenericViewController, type: InformationListGenericType) {
        switch type {
        case .distributions:
            self.navigationController?.pushViewController(ViewControllerFactory.newDistribution, animated: true)
        case .notesAndMoreStuff:
            break
        case .familiarInformation:
            break
        case .importantContacts:
            break
        case .cardsList:
            break
        case .newGift:
            break
        case .favorites:
            break
        case .newTask:
            self.navigationController?.pushViewController(ViewControllerFactory.newTask, animated: true)
        }
    }
    
    func backButton(_ viewController: InformationListGenericViewController) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension DistributionsTabBarOptionsViewController: ProfileMainHelpOptionsDelegate {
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

extension DistributionsTabBarOptionsViewController: CustomGenericAlertViewControllerDelegate {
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
