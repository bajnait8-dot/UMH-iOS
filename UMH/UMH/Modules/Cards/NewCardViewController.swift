//
//  NewCardViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 22/01/24.
//

import UIKit

class NewCardViewController: UIViewController {
    
    @IBOutlet weak var newCardHeader: UILabel!
    @IBOutlet weak var cardForLabel: UILabel!
    @IBOutlet weak var cardTextView: UITextView!
    @IBOutlet weak var addfileButton: UIButton!
    @IBOutlet weak var charactersCountLabel: UILabel!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var notNowButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        cardTextView.delegate = self
        setupUI()
    }
    
    @IBAction func addFileAction(_ sender: Any) {
        
    }
    
    @IBAction func continueAction(_ sender: Any) {
        
    }
    
    @IBAction func notNowAction(_ sender: Any) {
        
    }
}

extension NewCardViewController {
    private func setupUI() {
        continueButton.layer.cornerRadius = 20
        notNowButton.tintColor = UIColor(fromHex: "#1B1B3A")
        cardTextView.layer.cornerRadius = 25
        cardTextView.textAlignment = .left
        cardTextView.font = UIFont.systemFont(ofSize: 16)
        cardTextView.textContainerInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        cardTextView.layer.borderWidth = 2.0
        cardTextView.layer.borderColor = UIColor(fromHex: "#EEEEF2").cgColor
        cardTextView.text = "\n"
        charactersCountLabel.text = "0/250"
    }
}

extension NewCardViewController: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        let currentCount = textView.text.count
        charactersCountLabel.text = "\(currentCount)/250"
        if currentCount > 250 {
            let index = textView.text.index(textView.text.startIndex, offsetBy: 250)
            textView.text = String(textView.text.prefix(upTo: index))
            charactersCountLabel.text = "250/250"
        }
    }
}
