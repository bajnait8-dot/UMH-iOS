//
//  ProifileMainHelpOptionsViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 22/06/24.
//

import UIKit

protocol ProfileMainHelpOptionsDelegate: AnyObject {
    func didTapClose()
}

class ProfileMainHelpOptionsViewController: UIViewController {
    
    @IBOutlet weak var mainStack: UIStackView!
    @IBOutlet weak var contactSupport: UIStackView!
    @IBOutlet weak var UMHPlan: UIButton!
    @IBOutlet weak var faqQuestions: UIButton!
    @IBOutlet weak var tutorial: UIButton!
    @IBOutlet weak var termsAndConditions: UIButton!
    @IBOutlet weak var privacy: UIButton!
    @IBOutlet weak var closeOutlet: UIButton!
    
    var viewModel: ProfileMainViewModel?
    weak var delegate: ProfileMainHelpOptionsDelegate?

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func contactAction(_ sender: Any) {
        
    }
    
    @IBAction func planAction(_ sender: Any) {
        
    }
    
    @IBAction func faqAction(_ sender: Any) {
        
    }
    
    @IBAction func tutorialAction(_ sender: Any) {
        
    }
    
    @IBAction func termsAction(_ sender: Any) {
        
    }
    
    @IBAction func privacyAction(_ sender: Any) {
        
    }
    
    @IBAction func closeAction(_ sender: Any) {
        delegate?.didTapClose()
    }
}

extension ProfileMainHelpOptionsViewController {
    private func setupUI() {
        
    }
}
