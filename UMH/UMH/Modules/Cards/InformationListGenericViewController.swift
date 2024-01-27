//
//  InformationListGenericViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 19/01/24.
//

import UIKit

typealias cardsLovesOnesAction = (() -> Void)

protocol InformationListGenericViewControllerDelegate: AnyObject {
    func newCard(_ viewController: InformationListGenericViewController)
    func backButton(_ viewController: InformationListGenericViewController)
}

enum InformationListGenericType {
    case yourCardsList, yourLovedOnes, yourRegisteredContacts
}

class InformationListGenericViewController: UIViewController {
    
    @IBOutlet var mainView: UIView!
    @IBOutlet weak var yourCardsLabel: UILabel!
    @IBOutlet weak var plusImageView: UIImageView!
    @IBOutlet weak var newCardButton: UIButton!
    @IBOutlet weak var cardsCollectionView: UICollectionView!
    @IBOutlet weak var backButton: UIButton!
    
    var type: InformationListGenericType = .yourCardsList
    weak var delegate: InformationListGenericViewControllerDelegate?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        cardsCollectionView.delegate = self
        cardsCollectionView.dataSource = self
        registercell()
        setupUI()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(true, animated: animated)
    }
    
    @IBAction func newCardAction(_ sender: Any) {
        delegate?.newCard(self)
    }
    
    @IBAction func backButtonAction(_ sender: Any) {
        delegate?.backButton(self)
    }
}

extension InformationListGenericViewController {
    private func setupUI() {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        cardsCollectionView.collectionViewLayout = layout
        switch type {
        case .yourCardsList:
            yourCardsLabel.text = NSLocalizedString("yourCardsMainTitle", comment: "")
            newCardButton.setTitle(NSLocalizedString("yourCardsNewCard", comment: ""), for: .normal)
            backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            plusImageView.image = UIImage(named: "addCard")
        case .yourLovedOnes:
            yourCardsLabel.text = NSLocalizedString("yourCardsYourLovedOnesTitle", comment: "")
            newCardButton.setTitle(NSLocalizedString("yourCardsYourLovedOnesAddLovedOne", comment: ""), for: .normal)
            backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            plusImageView.image = UIImage(named: "addLoved")
        case .yourRegisteredContacts:
            yourCardsLabel.text = NSLocalizedString("yourRegisteredContactsAddContact", comment: "")
            newCardButton.setTitle(NSLocalizedString("yourRegisteredContacts", comment: ""), for: .normal)
            backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            plusImageView.image = UIImage(named: "addLoved")
        }
    }
    
    
    private func registercell() {
        cardsCollectionView.register(InformationCardGenericCell.self, forCellWithReuseIdentifier: "InformationCardGenericCell")
    }
}

extension InformationListGenericViewController: UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 1
    }
    
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "InformationCardGenericCell", for: indexPath)
        (cell as? InformationCardGenericCell)?.delegate = self
        (cell as? InformationCardGenericCell)?.updateType(type)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let cellWidth = collectionView.bounds.width
        let cellHeight: CGFloat = 65.0
        return CGSize(width: cellWidth, height: cellHeight)
    }
    
    // Cell separation
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 5.0
    }
}

extension InformationListGenericViewController: InformationCardGenericCellDelegate {
    func didTapCardListButton() {
        // Define here another action
    }
    
    func didTapLovedButton() {
        // Check tapped here
    }
    
    func didTapRegisteredContactsAddContact() {
        // Check tapped here
    }
}
