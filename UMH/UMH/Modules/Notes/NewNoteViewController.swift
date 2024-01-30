//
//  NewNoteViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 30/01/24.
//

import UIKit

class NewNoteViewController: UIViewController {
    
    @IBOutlet weak var titleHeader: UILabel!
    @IBOutlet weak var titleStack: UIStackView!
    @IBOutlet weak var titleLabelInStack: UILabel!
    @IBOutlet weak var titleTextField: UITextField!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var descriptionTextView: UITextView!
    @IBOutlet weak var addfileButton: UIButton!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var backButton: UIButton!

    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
    
    @IBAction func addFileAction(_ sender: Any) {
        
    }
    
    @IBAction func continueAction(_ sender: Any) {
        
    }
    
    @IBAction func backAction(_ sender: Any) {
        
    }
}

extension NewNoteViewController {
    private func setupUI() {
        continueButton.layer.cornerRadius = 20.0
    }
}
