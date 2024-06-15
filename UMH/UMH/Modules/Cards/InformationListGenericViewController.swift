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
    case yourCardsList, yourLovedOnes, yourRegisteredContacts, distributions, newFavourite, newGift, notesAndMoreStuff, unfinishedTasks, familiarInformation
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
    var viewModel: InformationListGenericViewModel?
    private var loaderView: UIView!
    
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
        configuration()
    }
    
    @IBAction func newCardAction(_ sender: Any) {
        delegate?.newCard(self)
    }
    
    @IBAction func backButtonAction(_ sender: Any) {
        delegate?.backButton(self)
    }
}

// MARK: - UI and configuration of cells on this extension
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
        case .familiarInformation:
            totalLabel.isHidden = true
            filterSelectionTextField.isHidden = true
            headerTitle.text = NSLocalizedString("familiarInformationTitle", comment: "")
            newElementButton.setTitle(NSLocalizedString("familiarInformationAddFamily", comment: ""), for: .normal)
            backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            backButton.setTitleColor(UIColor(hex: "#273B80"), for: .normal)
            plusImageView.image = UIImage(named: "addCard")
        }
    }
    
    private func registercell() {
        elementsCollectionView.register(InformationCardGenericCell.self, forCellWithReuseIdentifier: "InformationCardGenericCell")
        elementsCollectionView.register(RoundedInformationCollectionViewCell.self, forCellWithReuseIdentifier: "RoundedInformationCollectionViewCell")
    }
}

// MARK: - Configurations methods
extension InformationListGenericViewController {
    private func configuration() {
        setupLoaderView()
        switch type {
        case .yourCardsList:
            break
        case .yourLovedOnes:
            break
        case .yourRegisteredContacts:
            break
        case .distributions:
            break
        case .newFavourite:
            break
        case .newGift:
            break
        case .notesAndMoreStuff:
            break
        case .unfinishedTasks:
            break
        case .familiarInformation:
            showLoader()
            viewModel?.getFamiliarInformation(completion: { error in
                DispatchQueue.main.async {
                    if let error = error {
                        self.hideLoader()
                        self.showSimpleErrorAlert(message: error.localizedDescription) { action in
                            self.navigationController?.popViewController(animated: true)
                        }
                    } else {
                        self.elementsCollectionView.reloadData()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: {
                            self.hideLoader()
                        })
                    }
                }
            })
        }
    }
    
    private func setupLoaderView() {
        loaderView = UIView(frame: UIScreen.main.bounds)
        loaderView.backgroundColor = UIColor.white.withAlphaComponent(1.0)
        let activityIndicator = UIActivityIndicatorView(style: .large)
        activityIndicator.center = loaderView.center
        activityIndicator.startAnimating()
        loaderView.addSubview(activityIndicator)
        UIApplication.shared.keyWindowInConnectedScenes?.addSubview(loaderView)
        loaderView.isHidden = true
    }
    
    private func showLoader() {
        loaderView.isHidden = false
    }
    
    private func hideLoader() {
        loaderView.isHidden = true
    }
}

extension InformationListGenericViewController: UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        switch type {
        case .yourCardsList:
            return 0
        case .yourLovedOnes:
            return 0
        case .yourRegisteredContacts:
            return 0
        case .distributions:
            return 0
        case .newFavourite:
            return 0
        case .newGift:
            return 0
        case .notesAndMoreStuff:
            return 0
        case .unfinishedTasks:
            return 0
        case .familiarInformation:
            return viewModel?.familyMembers.count ?? 0
        }
     }
    
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let identifier: String
        switch type {
        case .yourCardsList, .yourRegisteredContacts, .distributions, .newFavourite, .newGift, .notesAndMoreStuff, .unfinishedTasks:
            identifier = "InformationCardGenericCell"
            
        case .familiarInformation:
            identifier = "InformationCardGenericCell"
            
        case .yourLovedOnes:
            identifier = "RoundedInformationCollectionViewCell"
        }
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: identifier, for: indexPath)
        switch type {
        case .yourCardsList, .yourRegisteredContacts, .distributions, .newFavourite, .newGift, .notesAndMoreStuff, .unfinishedTasks:
            if let informationCell = cell as? RoundedInformationCollectionViewCell {
                informationCell.updateType(type)
            }
        case .familiarInformation:
            if let familyMemberCell = cell as? InformationCardGenericCell, let member = viewModel?.familyMembers[indexPath.item] {
                familyMemberCell.type = type
                familyMemberCell.delegate = self
                familyMemberCell.setupUI()
                familyMemberCell.configure(with: member)
            }
        case .yourLovedOnes:
            if let roundedCell = cell as? RoundedInformationCollectionViewCell {
                roundedCell.updateType(type)
            }
        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let cellWidth = collectionView.bounds.width
        let cellHeight: CGFloat
        switch type {
        case .yourCardsList:
            cellHeight = 65
        case .yourLovedOnes:
            cellHeight = 120.0
        case .yourRegisteredContacts:
            cellHeight = 65
        case .distributions:
            cellHeight = 65
        case .newFavourite:
            cellHeight = 65
        case .newGift:
            cellHeight = 65
        case .notesAndMoreStuff:
            cellHeight = 65
        case .unfinishedTasks:
            cellHeight = 65
        case .familiarInformation:
            cellHeight = 65
        }
        
        return CGSize(width: cellWidth, height: cellHeight)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        let minimumSpacing: CGFloat
        switch type {
        case .yourCardsList:
            minimumSpacing = 5.0
        case .yourLovedOnes:
            minimumSpacing = 10.0
        case .yourRegisteredContacts:
            minimumSpacing = 5.0
        case .distributions:
            minimumSpacing = 5
        case .newFavourite:
            minimumSpacing = 5.0
        case .newGift:
            minimumSpacing = 5.0
        case .notesAndMoreStuff:
            minimumSpacing = 5.0
        case .unfinishedTasks:
            minimumSpacing = 5.0
        case .familiarInformation:
            minimumSpacing = 5.0
        }
        return minimumSpacing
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
    
    func didTapFamiliarInformation() {
        print("User tap on familiar info delegate")
    }
}
