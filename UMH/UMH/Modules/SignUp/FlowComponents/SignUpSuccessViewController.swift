//
//  SignUpSuccessViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 03/01/24.
//

import UIKit

class SignUpSuccessViewController: UIViewController {
    
    @IBOutlet weak var backgroundImageView: UIView!
    @IBOutlet weak var successImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subTitleLabel: UILabel!
    @IBOutlet weak var continueButtonOutlet: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    
    @IBAction func continueAction(_ sender: Any) {
        
    }
}

extension SignUpSuccessViewController {
    private func setupUI() {
        continueButtonOutlet.layer.cornerRadius = 20
    }
}
