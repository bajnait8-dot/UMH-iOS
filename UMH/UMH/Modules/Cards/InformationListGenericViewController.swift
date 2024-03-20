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
    case yourCardsList, yourLovedOnes, yourRegisteredContacts, distributions, newFavourite, newGift, notesAndMoreStuff, unfinishedTasks
}

class InformationListGenericViewController: UIViewController {
    
    @IBOutlet var mainView: UIView!
    @IBOutlet weak var headerTitle: UILabel!
    @IBOutlet weak var plusImageView: UIImageView!
    @IBOutlet weak var newElementButton: UIButton!
    @IBOutlet weak var collectionViewStack: UIStackView!
    @IBOutlet weak var elementsCollectionView: UICollectionView!
    @IBOutlet weak var totalLabel: UILabel!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var principalStackView: UIStackView!
    @IBOutlet weak var newElementStackView: UIStackView!
    @IBOutlet weak var filterSelectionTextField: UITextField!
    
    var type: InformationListGenericType = .yourCardsList
    weak var delegate: InformationListGenericViewControllerDelegate?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        elementsCollectionView.delegate = self
        elementsCollectionView.dataSource = self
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
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        elementsCollectionView.collectionViewLayout = layout
        switch type {
        case .yourCardsList:
            totalLabel.isHidden = true
            filterSelectionTextField.isHidden = true
            headerTitle.text = NSLocalizedString("yourCardsMainTitle", comment: "")
            newElementButton.setTitle(NSLocalizedString("yourCardsNewCard", comment: ""), for: .normal)
            backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            plusImageView.image = UIImage(named: "addCard")
        case .yourLovedOnes:
            totalLabel.isHidden = true
            filterSelectionTextField.isHidden = true
            headerTitle.text = NSLocalizedString("yourCardsYourLovedOnesTitle", comment: "")
            newElementButton.setTitle(NSLocalizedString("yourCardsYourLovedOnesAddLovedOne", comment: ""), for: .normal)
            backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            plusImageView.image = UIImage(named: "addLoved")
        case .yourRegisteredContacts:
            totalLabel.isHidden = true
            filterSelectionTextField.isHidden = true
            headerTitle.text = NSLocalizedString("yourRegisteredContactsAddContact", comment: "")
            newElementButton.setTitle(NSLocalizedString("yourRegisteredContacts", comment: ""), for: .normal)
            backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            plusImageView.image = UIImage(named: "addLoved")
        case .distributions:
            totalLabel.isHidden = false
            filterSelectionTextField.isHidden = true
            headerTitle.text = NSLocalizedString("distributionTitle", comment: "")
            newElementButton.setTitle(NSLocalizedString("distributionNewDistribution", comment: ""), for: .normal)
            backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            plusImageView.image = UIImage(named: "addCard")
        case .newFavourite:
            totalLabel.isHidden = true
            filterSelectionTextField.isHidden = false
            headerTitle.text = NSLocalizedString("distributionTitle", comment: "")
            newElementButton.setTitle(NSLocalizedString("distributionNewDistribution", comment: ""), for: .normal)
            backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            plusImageView.image = UIImage(named: "addCard")
        case .newGift:
            totalLabel.isHidden = true
            filterSelectionTextField.isHidden = true
            headerTitle.text = NSLocalizedString("newGiftTitle", comment: "")
            newElementButton.setTitle(NSLocalizedString("newGiftNewGiftButton", comment: ""), for: .normal)
            backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            plusImageView.image = UIImage(named: "addCard")
        case .notesAndMoreStuff:
            totalLabel.isHidden = true
            filterSelectionTextField.isHidden = true
            headerTitle.text = NSLocalizedString("notesAndMoreStuffTitle", comment: "")
            newElementButton.setTitle(NSLocalizedString("notesAndMoreStuffButtonTitle", comment: ""), for: .normal)
            backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            plusImageView.image = UIImage(named: "addCard")
        case .unfinishedTasks:
            totalLabel.isHidden = true
            filterSelectionTextField.isHidden = true
            headerTitle.text = NSLocalizedString("unfinishedTaskTitleHeader", comment: "")
            newElementButton.setTitle(NSLocalizedString("unfinishedTaskNewTask", comment: ""), for: .normal)
            backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            plusImageView.image = UIImage(named: "addCard")
        }
    }
    
    
    private func registercell() {
        elementsCollectionView.register(InformationCardGenericCell.self, forCellWithReuseIdentifier: "InformationCardGenericCell")
        elementsCollectionView.register(RoundedInformationCollectionViewCell.self, forCellWithReuseIdentifier: "RoundedInformationCollectionViewCell")
    }
}

extension InformationListGenericViewController: UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 50
    }
    
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "RoundedInformationCollectionViewCell", for: indexPath)
//        (cell as? RoundedInformationCollectionViewCell)?.delegate = self
//        (cell as? InformationCardGenericCell)?.updateType(type)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let cellWidth = collectionView.bounds.width
        let cellHeight: CGFloat = 100.0
        return CGSize(width: cellWidth, height: cellHeight)
    }
    
    // Cell separation
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 5.0
    }
}

extension InformationListGenericViewController: InformationCardGenericCellDelegate {
    func didTapUnfinishedTasks() {
        // Did tap unfinished task
    }
    
    func didTapNotesAndMoreStuffButton() {
        // Notes and more stuff tap
    }
    
    func didTapNewFavourite() {
        // Define here another action
    }
    
    func didTapCardListButton() {
        // Define here another action
    }
    
    func didTapLovedButton() {
        // Check tapped here
    }
    
    func didTapRegisteredContactsAddContact() {
        // Check tapped here
    }
    
    func didTapNewDistribution() {
        // Check tapped here
    }
    
    func didTapNewGift() {
        // Check tapped here
    }
}
