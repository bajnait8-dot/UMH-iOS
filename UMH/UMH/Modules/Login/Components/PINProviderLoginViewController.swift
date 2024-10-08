//
//  PINProviderLoginViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 04/10/24.
//

import UIKit

class PINProviderLoginViewController: UIViewController {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var mailLabel: UILabel!
    @IBOutlet weak var mailTextField: UMHCustomTextField!
    @IBOutlet weak var passwordLabel: UILabel!
    @IBOutlet weak var passwordTextField: UMHCustomTextField!
    @IBOutlet weak var loginOutlet: UIButton!
    @IBOutlet weak var backOutlet: UIButton!
    
    var model: LoginViewModel!

    override func viewDidLoad() {
        super.viewDidLoad()
        setuÚI()
    }
    
    @IBAction func loginAction(_ sender: Any) {
        
    }
    
    @IBAction func backAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension PINProviderLoginViewController {
    private func setuÚI() {
        view.backgroundColor = UIColor(hex: "#273B80")
        mailTextField.layer.cornerRadius = 25.0
        passwordTextField.layer.cornerRadius = 25.0
        loginOutlet.layer.cornerRadius = 20.0
        mailTextField.configureKeyboard(type: .emailAddress)
        passwordTextField.isPasswordField = true
    }
}
