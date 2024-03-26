//
//  MyFavouritesSelectionViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 27/01/24.
//

import UIKit

class MyFavouritesSelectionViewController: UIViewController {
    
    @IBOutlet weak var myFavoritesHeaderLabel: UILabel!
    @IBOutlet weak var elementTypeLabel: UILabel!
    @IBOutlet weak var elementTypePicker: UITextField!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var titleTextField: UITextField!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var descriptionTextField: UITextField!
    @IBOutlet weak var linkLabel: UILabel!
    @IBOutlet weak var linkTextField: UITextField!
    @IBOutlet weak var continueOutlet: UIButton!
    @IBOutlet weak var backOutlet: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func continueAction(_ sender: Any) {
        
    }
    
    @IBAction func backAction(_ sender: Any) {
        
    }
}

extension MyFavouritesSelectionViewController {
    private func setupUI() {
        continueOutlet.layer.cornerRadius = 20.0
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
    }
}
