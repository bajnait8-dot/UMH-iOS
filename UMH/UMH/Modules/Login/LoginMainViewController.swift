//
//  LoginMainViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 05/02/24.
//

import UIKit

class LoginMainViewController: UIViewController {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var enterYourMail: UILabel!
    @IBOutlet weak var mailTextField: UITextField!
    @IBOutlet weak var passwordLabel: UILabel!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var resetPassword: UIButton!
    @IBOutlet weak var login: UIButton!
    @IBOutlet weak var back: UIButton!
    
    var model: LoginViewModel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func resetPasswordAction(_ sender: Any) {
        
    }
    
    @IBAction func continueAction(_ sender: Any) {
        
    }
    
    @IBAction func backAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension LoginMainViewController {
    private func setupUI() {
        login.layer.cornerRadius = 20
    }
}
