//
//  ViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 01/01/24.
//

import UIKit

class MainViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        makeMockNavigation()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        recoverConfiguration()
    }
}

extension MainViewController {
    private func makeMockNavigation() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5, execute: {
            self.navigationController?.pushViewController(ViewControllerFactory.languageSwitcher, animated: true)
        })
    }
    
    private func recoverConfiguration() {
        
    }
}
