//
//  SignUpErrorViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 03/01/24.
//

import UIKit

class SignUpErrorViewController: UIViewController {
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subTitleLabel: UILabel!
    @IBOutlet weak var retryButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func retryAction(_ sender: Any) {
        
    }
}

extension SignUpErrorViewController {
    private func setupUI() {
        retryButton.layer.cornerRadius = 20
    }
}
