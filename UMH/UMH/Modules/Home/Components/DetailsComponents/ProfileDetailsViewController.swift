//
//  ProfileDetailsViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 19/01/24.
//

import UIKit

class ProfileDetailsViewController: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setupNavigationBar()
    }
}

extension ProfileDetailsViewController {
    private func setupUI() {
        
    }
    
    private func setupNavigationBar() {
        let backImage = UIImage(systemName: "arrow.backward")?.withTintColor(.black)
        navigationController?.navigationBar.backIndicatorImage = backImage
        navigationController?.navigationBar.backIndicatorTransitionMaskImage = backImage
        navigationItem.backBarButtonItem = UIBarButtonItem(title: "", style: .plain, target: nil, action: nil)
        UIBarButtonItem.appearance().tintColor = UIColor(fromHex: "#4A4A4A")
    }
}
