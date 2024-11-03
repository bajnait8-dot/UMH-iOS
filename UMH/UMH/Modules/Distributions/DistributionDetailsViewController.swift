//
//  DistributionDetailsViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 28/06/24.
//

import UIKit

class DistributionDetailsViewController: UIViewController {
    
    @IBOutlet weak var titleOutlet: UILabel!
    @IBOutlet weak var beneficiaryStack: UIStackView!
    @IBOutlet weak var beneficiaryTitle: UILabel!
    @IBOutlet weak var beneficiaryTextField: UMHCustomTextField!
    @IBOutlet weak var relationshipStack: UIStackView!
    @IBOutlet weak var relationshipTitle: UILabel!
    @IBOutlet weak var relationshipTextField: UMHCustomTextField!
    @IBOutlet weak var ammountStack: UIStackView!
    @IBOutlet weak var ammountLabel: UILabel!
    @IBOutlet weak var ammountTextField: UMHCustomTextField!
    @IBOutlet weak var reasonStack: UIStackView!
    @IBOutlet weak var reasonLabel: UILabel!
    @IBOutlet weak var reasonTextfield: UMHCustomTextField!
    @IBOutlet weak var buttonsStack: UIStackView!
    @IBOutlet weak var deleteButton: UIButton!
    @IBOutlet weak var backButton: UIButton!
    
    var viewModel: InformationListGenericViewModel?
    
    // Retrieved values
    var distributionTo: String?
    var distributionAmmount: String?
    var distributionReason: String?
    var distributionRelationShip: String?

    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
    
    @IBAction func deleteAction(_ sender: Any) {
        
    }
    
    @IBAction func backAction(_ sender: Any) {
        
    }
}

extension DistributionDetailsViewController {
    private func setupUI() {
        ammountTextField.configureKeyboard(type: .numberPad)
    }
}
