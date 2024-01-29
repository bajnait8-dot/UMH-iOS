//
//  NewGiftViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 29/01/24.
//

import UIKit

class NewGiftViewController: UIViewController {
    
    @IBOutlet weak var titleHeader: UILabel!
    @IBOutlet weak var firstStack: UIStackView!
    @IBOutlet weak var firstLabel: UILabel!
    @IBOutlet weak var firstTextField: UITextField!
    @IBOutlet weak var secondStack: UIStackView!
    @IBOutlet weak var secondLabel: UILabel!
    @IBOutlet weak var secondTextField: UITextField!
    @IBOutlet weak var thirdStack: UIStackView!
    @IBOutlet weak var thirdLabel: UILabel!
    @IBOutlet weak var thirdTextField: UITextField!
    @IBOutlet weak var fourhtStack: UIStackView!
    @IBOutlet weak var fourthLabel: UILabel!
    @IBOutlet weak var fourthTextField: UITextField!
    @IBOutlet weak var fifthStack: UIStackView!
    @IBOutlet weak var fifthLabel: UILabel!
    @IBOutlet weak var fifthTextField: UITextField!
    @IBOutlet weak var sixthStack: UIStackView!
    @IBOutlet weak var sixthLabel: UILabel!
    @IBOutlet weak var sixthTextView: UITextView!
    @IBOutlet weak var selectFileButton: UIButton!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var backButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func continueAction(_ sender: Any) {
        
    }
    
    @IBAction func backaction(_ sender: Any) {
        
    }
}

extension NewGiftViewController {
    private func setupUI() {
        continueButton.layer.cornerRadius = 20.0
        sixthTextView.layer.cornerRadius = 25
        sixthTextView.textAlignment = .left
        sixthTextView.font = UIFont.systemFont(ofSize: 16)
        sixthTextView.layer.borderWidth = 2.0
        sixthTextView.layer.borderColor = UIColor(fromHex: "#EEEEF2").cgColor
        sixthTextView.text = "\n"
        sixthTextView.textContainerInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        titleHeader.text = NSLocalizedString("newGiftNewGiftTile", comment: "")
        firstLabel.text = NSLocalizedString("newGiftToBeLoved", comment: "")
        firstTextField.placeholder = NSLocalizedString("newGiftToBeLovedPlaceHolder", comment: "")
        secondLabel.text = NSLocalizedString("newGiftGiftType", comment: "")
        secondTextField.placeholder = NSLocalizedString("newGiftGiftTypePlaceholder", comment: "")
        thirdLabel.text = NSLocalizedString("newGiftGiftFirstDescription", comment: "")
        thirdTextField.placeholder = NSLocalizedString("newGiftGiftFirstDescriptionPlaceholder", comment: "")
        fourthLabel.text = NSLocalizedString("newGiftReason", comment: "")
        fourthTextField.placeholder = NSLocalizedString("newGiftReasonPlaceholder", comment: "")
        fifthLabel.text = NSLocalizedString("newGiftCompliance", comment: "")
        fifthTextField.placeholder = NSLocalizedString("newGiftCompliancePlaceholder", comment: "")
        sixthLabel.text = NSLocalizedString("newGiftDescriptionSecondElement", comment: "")
        selectFileButton.setTitle(NSLocalizedString("newGiftSelectFile", comment: ""), for: .normal)
        selectFileButton.titleLabel?.font = UIFont(name: "Inter", size: 12.0)
        selectFileButton.tintColor = UIColor(fromHex: "#4A4A4A")
        continueButton.setTitle(NSLocalizedString("continueButton", comment: ""), for: .normal)
        backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
    }
}
