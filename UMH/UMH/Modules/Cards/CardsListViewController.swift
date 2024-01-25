//
//  CardsListViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 19/01/24.
//

import UIKit

class CardsListViewController: UIViewController {
    
    @IBOutlet var mainView: UIView!
    @IBOutlet weak var yourCardsLabel: UILabel!
    @IBOutlet weak var plusImageView: UIImageView!
    @IBOutlet weak var newCardButton: UIButton!
    @IBOutlet weak var cardsCollectionView: UICollectionView!
    @IBOutlet weak var backButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func newCardAction(_ sender: Any) {
        
    }
    
    @IBAction func backButtonAction(_ sender: Any) {
        
    }
}

extension CardsListViewController {
    private func setupUI() {
        yourCardsLabel.text = NSLocalizedString("yourCardsMainTitle", comment: "")
        newCardButton.setTitle(NSLocalizedString("yourCardsNewCard", comment: ""), for: .normal)
        backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
    }
}
