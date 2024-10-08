//
//  CustomGenericAlertViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 07/10/24.
//

import UIKit

protocol CustomGenericAlertViewControllerDelegate: AnyObject {
    func didClose()
}

class CustomGenericAlertViewController: UIViewController {
    
    @IBOutlet weak var principalBackgrounView: UIView!
    @IBOutlet weak var secondaryView: UIView!
    @IBOutlet weak var cardTitle: UILabel!
    @IBOutlet weak var cardDescription: UILabel!
    @IBOutlet weak var closeButton: UIButton!
   
    var princpalTile: String?
    var secondaryTitle: String?
    
    weak var delegate: CustomGenericAlertViewControllerDelegate?
   
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func closeAction(_ sender: Any) {
        delegate?.didClose()
    }
}

extension CustomGenericAlertViewController {
    private func setupUI() {
        cardTitle.text = princpalTile
        cardTitle.textColor = UIColor(fromHex: "#050835")
        cardDescription.text = secondaryTitle
        cardDescription.textColor = UIColor(fromHex: "#050835")
        principalBackgrounView.backgroundColor = .clear
        secondaryView.layer.cornerRadius = 40.0
        secondaryView.backgroundColor = .white
        secondaryView.alpha = 0.9
    }
}
