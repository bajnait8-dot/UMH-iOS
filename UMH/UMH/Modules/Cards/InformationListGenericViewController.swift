//
//  InformationListGenericViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 19/01/24.
//

import UIKit

typealias cardsLovesOnesAction = (() -> Void)

protocol InformationListGenericViewControllerDelegate: AnyObject {
    func newCard(_ viewController: InformationListGenericViewController, type: InformationListGenericType)
    func backButton(_ viewController: InformationListGenericViewController)
}

enum InformationListGenericType {
    case familiarInformation, importantContacts, cardsList, newGift, favorites, distributions, notesAndMoreStuff, newTask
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
    
    var type: InformationListGenericType = .familiarInformation
    weak var delegate: InformationListGenericViewControllerDelegate?
    var viewModel: InformationListGenericViewModel?
    private var loaderView: UIView!
    
    // Filter search
    private var filteredFavorites: [FavoritesResponseData] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        elementsCollectionView.delegate = self
        elementsCollectionView.dataSource = self
        filterSelectionTextField.delegate = self
        registercell()
        setupUI()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(true, animated: animated)
        configuration()
    }
    
    @IBAction func newCardAction(_ sender: Any) {
        delegate?.newCard(self, type: type)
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
        filterSelectionTextField.placeholder = NSLocalizedString("filterSearchPlaceHolder", comment: "")
        switch type {
        case .distributions:
            totalLabel.isHidden = false
            filterSelectionTextField.isHidden = true
            headerTitle.text = NSLocalizedString("distributionTitle", comment: "")
            newElementButton.setTitle(NSLocalizedString("distributionNewDistribution", comment: ""), for: .normal)
            backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            plusImageView.image = UIImage(named: "addCard")
        case .notesAndMoreStuff:
            totalLabel.isHidden = true
            filterSelectionTextField.isHidden = true
            headerTitle.text = NSLocalizedString("notesAndMoreStuffTitle", comment: "")
            newElementButton.setTitle(NSLocalizedString("notesAndMoreStuffButtonTitle", comment: ""), for: .normal)
            backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            plusImageView.image = UIImage(named: "addCard")
        case .favorites:
            totalLabel.isHidden = true
            filterSelectionTextField.isHidden = false
            headerTitle.text = NSLocalizedString("newFavoriteTitleHeader", comment: "")
            newElementButton.setTitle(NSLocalizedString("newFavoriteNewFavoriteButton", comment: ""), for: .normal)
            backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            plusImageView.image = UIImage(named: "addContact")
        case .newGift:
            totalLabel.isHidden = true
            filterSelectionTextField.isHidden = true
            headerTitle.text = NSLocalizedString("newGiftTitle", comment: "")
            newElementButton.setTitle(NSLocalizedString("newGiftNewGiftButton", comment: ""), for: .normal)
            backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            plusImageView.image = UIImage(named: "addContact")
        case .familiarInformation:
            totalLabel.isHidden = true
            filterSelectionTextField.isHidden = true
            headerTitle.text = NSLocalizedString("familiarInformationTitle", comment: "")
            newElementButton.setTitle(NSLocalizedString("familiarInformationAddFamily", comment: ""), for: .normal)
            backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            backButton.setTitleColor(UIColor(hex: "#273B80"), for: .normal)
            plusImageView.image = UIImage(named: "addCard")
        case .importantContacts:
            totalLabel.isHidden = true
            filterSelectionTextField.isHidden = true
            headerTitle.text = NSLocalizedString("importantContactsHeaderTitle", comment: "")
            newElementButton.setTitle(NSLocalizedString("importantContactsAddContact", comment: ""), for: .normal)
            backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            backButton.setTitleColor(UIColor(hex: "#273B80"), for: .normal)
            plusImageView.image = UIImage(named: "addContact")
        case .cardsList:
            totalLabel.isHidden = true
            filterSelectionTextField.isHidden = true
            headerTitle.text = NSLocalizedString("yourCardsMainTitle", comment: "")
            newElementButton.setTitle(NSLocalizedString("yourCardsNewCard", comment: ""), for: .normal)
            backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            backButton.setTitleColor(UIColor(hex: "#273B80"), for: .normal)
            plusImageView.image = UIImage(named: "addCard")
            backButton.isHidden = false
        case .newTask:
            totalLabel.isHidden = true
            filterSelectionTextField.isHidden = true
            headerTitle.text = NSLocalizedString("unfinishedTaskTitleHeader", comment: "")
            newElementButton.setTitle(NSLocalizedString("unfinishedTaskNewTask", comment: ""), for: .normal)
            backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            backButton.setTitleColor(UIColor(hex: "#273B80"), for: .normal)
            plusImageView.image = UIImage(named: "addContact")
            backButton.isHidden = false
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
        setupBasicLoader()
        switch type {
        case .newTask:
            showBasicLoader()
            viewModel?.getAllTask(completion: { error in
                DispatchQueue.main.async {
                    self.hideBasicLoader()
                    if let error = error {
                        self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok", okActionHandler: { _ in
                            self.navigationController?.popViewController(animated: true)
                        })
                    } else {
                        self.elementsCollectionView.reloadData()
                    }
                }
            })
        case .distributions:
            showBasicLoader()
            viewModel?.getAllDistributions(completion: { [weak self] error in
                DispatchQueue.main.async {
                    self?.hideBasicLoader()
                    if let error = error {
                        self?.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok", okActionHandler: { _ in
                            self?.navigationController?.popViewController(animated: true)
                        })
                    } else {
                        guard let distributions = self?.viewModel?.distributionModel, !distributions.isEmpty else {
                            self?.totalLabel.text = "Total: $0.00"
                            return
                        }
                        
                        let totalAmount = distributions.reduce(0.0) { (sum, distribution) in
                            guard let amountString = distribution.distributionAmmount,
                                  let amount = Double(amountString) else {
                                return sum
                            }
                            return sum + amount
                        }
                        
                        let formatter = NumberFormatter()
                        formatter.numberStyle = .currency
                        formatter.currencySymbol = "Total: $"
                        formatter.maximumFractionDigits = 2
                        if let formattedTotal = formatter.string(from: NSNumber(value: totalAmount)) {
                            self?.totalLabel.text = formattedTotal
                        } else {
                            self?.totalLabel.text = "Total: $0.00"
                        }
                        
                        self?.elementsCollectionView.reloadData()
                    }
                }
            })
        case .notesAndMoreStuff:
            showBasicLoader()
            viewModel?.getAllNotes(completion: { error in
                DispatchQueue.main.async {
                    self.hideBasicLoader()
                    if let error = error {
                        self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok", okActionHandler: { _ in
                            self.navigationController?.popViewController(animated: true)
                        })
                    } else {
                        self.elementsCollectionView.reloadData()
                    }
                }
            })
        case .favorites:
            showBasicLoader()
            viewModel?.getAllFavorites(completion: { error in
                DispatchQueue.main.async {
                    self.hideBasicLoader()
                    if let error = error {
                        self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok", okActionHandler: { _ in
                            self.navigationController?.popViewController(animated: true)
                        })
                    } else {
                        self.filteredFavorites = self.viewModel?.favoritesModel ?? []
                        self.elementsCollectionView.reloadData()
                    }
                }
            })
        case .newGift:
            showBasicLoader()
            viewModel?.getAllGifts(completion: { error in
                DispatchQueue.main.async {
                    self.hideBasicLoader()
                    if let error = error {
                        self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok", okActionHandler: { _ in
                            self.navigationController?.popViewController(animated: true)
                        })
                    } else{
                        self.elementsCollectionView.reloadData()
                    }
                }
            })
        case .familiarInformation:
            showBasicLoader()
            viewModel?.getFamiliarInformation(completion: { error in
                DispatchQueue.main.async {
                    self.hideBasicLoader()
                    if let error = error {
                        self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok", okActionHandler: { _ in
                            self.navigationController?.popViewController(animated: true)
                        })
                    } else {
                        self.elementsCollectionView.reloadData()
                    }
                }
            })
        case .importantContacts:
            showBasicLoader()
            viewModel?.getAllTheImportantContacts(completion: { error in
                DispatchQueue.main.async {
                    self.hideBasicLoader()
                    if let error = error {
                        self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok", okActionHandler: { _ in
                            self.navigationController?.popViewController(animated: true)
                        })
                    } else {
                        self.elementsCollectionView.reloadData()
                    }
                }
            })
        case .cardsList:
            showBasicLoader()
            viewModel?.getAllCards(completion: { error in
                DispatchQueue.main.async {
                    self.hideBasicLoader()
                    if let error = error {
                        self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok", okActionHandler: { _ in
                            self.navigationController?.popViewController(animated: true)
                        })
                    } else {
                        self.elementsCollectionView.reloadData()
                    }
                }
            })
        }
    }
    
    private func setupBasicLoader() {
        loaderView = UIView(frame: UIScreen.main.bounds)
        loaderView?.backgroundColor = UIColor.white.withAlphaComponent(1.0)
        let activityIndicator = UIActivityIndicatorView(style: .large)
        activityIndicator.center = loaderView!.center
        activityIndicator.startAnimating()
        loaderView?.addSubview(activityIndicator)
        UIApplication.shared.keyWindowInConnectedScenes?.addSubview(loaderView!)
        loaderView?.isHidden = true
    }
    
    private func showBasicLoader() {
        loaderView?.isHidden = false
    }
    
    private func hideBasicLoader() {
        loaderView?.isHidden = true
    }
}

extension InformationListGenericViewController: UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        switch type {
        case .newTask:
            return viewModel?.taskModel.count ?? 0
        case .distributions:
            return viewModel?.distributionModel.count ?? 0
        case .notesAndMoreStuff:
            return viewModel?.notesModel.count ?? 0
        case .favorites:
            return filteredFavorites.count
        case .newGift:
            return viewModel?.giftsModel.count ?? 0
        case .familiarInformation:
            return viewModel?.familyMembers.count ?? 0
        case .importantContacts:
            return viewModel?.importantContactsModel.count ?? 0
        case .cardsList:
            return viewModel?.cardsListModel.count ?? 0
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        // MARK: - Identifier cell
        let identifier: String
        switch type {
        case .newTask:
            identifier = "InformationCardGenericCell"
        case .notesAndMoreStuff:
            identifier = "RoundedInformationCollectionViewCell"
        case .distributions:
            identifier = "InformationCardGenericCell"
        case .favorites:
            identifier = "InformationCardGenericCell"
        case .newGift:
            identifier = "InformationCardGenericCell"
        case .familiarInformation:
            identifier = "InformationCardGenericCell"
        case .importantContacts:
            identifier = "InformationCardGenericCell"
        case .cardsList:
            identifier = "InformationCardGenericCell"
        }
        
        // MARK: - Cell
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: identifier, for: indexPath)
        switch type {
        case .newTask:
            if let task = cell as? InformationCardGenericCell, let taskData = viewModel?.taskModel[indexPath.row] {
                task.type = type
                task.setupUI()
                task.delegate = self
                task.configure(with: taskData)
            }
        case .notesAndMoreStuff:
            if let notesAndMoreStuff = cell as? RoundedInformationCollectionViewCell, let notesdata = viewModel?.notesModel[indexPath.row] {
                notesAndMoreStuff.type = type
                notesAndMoreStuff.setupUI()
                notesAndMoreStuff.delegate = self
                notesAndMoreStuff.configure(with: notesdata)
            }
        case .distributions:
            if let distribution = cell as? InformationCardGenericCell, let distributionData = viewModel?.distributionModel[indexPath.row] {
                distribution.type = type
                distribution.delegate = self
                distribution.setupUI()
                distribution.configure(with: distributionData)
            }
        case .favorites:
            if let favorite = cell as? InformationCardGenericCell {
                let favoriteFilter = filteredFavorites[indexPath.row]
                favorite.type = type
                favorite.delegate = self
                favorite.setupUI()
                favorite.configure(with: favoriteFilter)
            }
        case .newGift:
            if let giftcell = cell as? InformationCardGenericCell, let gift = viewModel?.giftsModel[indexPath.row] {
                giftcell.type = type
                giftcell.delegate = self
                giftcell.setupUI()
                giftcell.configure(with: gift)
            }
        case .familiarInformation:
            if let familyMemberCell = cell as? InformationCardGenericCell, let member = viewModel?.familyMembers[indexPath.item] {
                familyMemberCell.type = type
                familyMemberCell.delegate = self
                familyMemberCell.setupUI()
                familyMemberCell.configure(with: member)
            }
            
        case .importantContacts:
            if let importantContactCell = cell as? InformationCardGenericCell, let contact = viewModel?.importantContactsModel[indexPath.item] {
                importantContactCell.type = type
                importantContactCell.delegate = self
                importantContactCell.setupUI()
                importantContactCell.configure(with: contact)
            }
            
        case .cardsList:
            if let cardCell = cell as? InformationCardGenericCell, let card = viewModel?.cardsListModel[indexPath.item] {
                cardCell.type = type
                cardCell.delegate = self
                cardCell.setupUI()
                cardCell.configure(with: card)
            }
        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let cellWidth = collectionView.bounds.width
        let cellHeight: CGFloat
        switch type {
        case .newTask:
            cellHeight = 75.0
        case .notesAndMoreStuff:
            cellHeight = 110.0
        case .distributions:
            cellHeight = 65.0
        case .favorites:
            cellHeight = 65.0
        case .newGift:
            cellHeight = 65.0
        case .familiarInformation:
            cellHeight = 65.0
        case .importantContacts:
            cellHeight = 65.0
        case .cardsList:
            cellHeight = 65.0
        }
        
        return CGSize(width: cellWidth, height: cellHeight)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        let minimumSpacing: CGFloat
        switch type {
        case .newTask:
            minimumSpacing = 5.0
        case .notesAndMoreStuff:
            minimumSpacing = 5.0
        case .distributions:
            minimumSpacing = 5.0
        case .favorites:
            minimumSpacing = 5.0
        case .newGift:
            minimumSpacing = 5.0
        case .familiarInformation:
            minimumSpacing = 5.0
        case .importantContacts:
            minimumSpacing = 5.0
        case .cardsList:
            minimumSpacing = 5.0
        }
        return minimumSpacing
    }
}

extension InformationListGenericViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        var searchText = (textField.text! as NSString).replacingCharacters(in: range, with: string)
        if searchText.isEmpty {
            filteredFavorites = viewModel?.favoritesModel ?? []
        } else {
            searchText = searchText.lowercased()
            filteredFavorites = viewModel?.favoritesModel.filter { favorite in
                if let favoriteCategory = favorite.favoriteCategory {
                    return favoriteCategory.lowercased().contains(searchText)
                }
                return false
            } ?? []
        }
        
        elementsCollectionView.reloadData()
        return true
    }
}

extension InformationListGenericViewController: InformationCardGenericCellDelegate {
    func didTapTask(task: TaskResponseData) {
        let vc = ViewControllerFactory.taskDetails(taskID: task.taskID ?? "", taskTitleFromService: task.taskName ?? "", taskDescriptionFromService: task.taskDescription ?? "", taskDate: task.taskCreationDate ?? "", taskFileURL: task.taskFileURL ?? "", taskCompleted: task.taskCompleted ?? false)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func didTapDistribution(distribution: DistributionResponseData) {
        let vc = ViewControllerFactory.favoriteOrDistributionDetails(idToDelete: distribution.distributionID ?? "", zeroValue: "", firstValue: distribution.distributionTo ?? "", secondValue: distribution.distributionRelationShip ?? "", thirdValue: distribution.distributionAmmount ?? "", fourthValue: distribution.distributionReason ?? "", type: .distributions)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func didTapFavoriteDetail(favorite: FavoritesResponseData) {
        let vc = ViewControllerFactory.favoriteOrDistributionDetails(idToDelete: favorite.favoriteID ?? "", zeroValue: favorite.favoriteType ?? "", firstValue: favorite.favoriteTitle ?? "", secondValue: favorite.favoriteCategory ?? "", thirdValue: favorite.favoriteNote ?? "", type: .favorites)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func didTapGiftDetail(gift: GiftResponseData) {
        let vc = ViewControllerFactory.giftDetails(giftID: gift.giftID ?? "", lovedPersonToGift: gift.lovedPersonToGift ?? "", giftType: gift.giftType ?? "", giftTypeDetailDescription: gift.giftTypeDetailDescription ?? "", giftToReason: gift.giftToReason ?? "", giftAccomplished: gift.giftAccomplished ?? "", giftDescription: gift.giftDescription ?? "", giftLinkURL: gift.giftLinkURL ?? "")
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func didTapFamiliarInformation(familyMember: FamilyMembersResponseData) {
        let vc = ViewControllerFactory.memberDetails(memberID: familyMember.memberID ?? "", name: familyMember.name ?? "", relationShip: familyMember.relationship ?? "", phone: familyMember.phone ?? "", mail: familyMember.email ?? "", hideAddressField: true, type: .familiarInformation)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func didTapContact(contactInformation: ImportantContactsResponseData) {
        let vc = ViewControllerFactory.memberDetails(memberID: contactInformation.contactID ?? "", name: contactInformation.contactName ?? "", relationShip: contactInformation.contactType ?? "", phone: contactInformation.contactPhone ?? "", mail: contactInformation.contactEmail ?? "", hideAddressField: false, address: contactInformation.contactAddress ?? "", type: .importantContacts)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func didTapSpecificCard(cardInformation: CardsResponseData) {
        let vc = ViewControllerFactory.cardDetails(currentCardID: cardInformation.cardID ?? "", cardFamiliarText: cardInformation.cardFamiliar ?? "", cardTitleText: cardInformation.cardTitle ?? "", cardFileURL: cardInformation.cardFileURL ?? "", cardMessage: cardInformation.cardMessage ?? "")
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

extension InformationListGenericViewController: RoundedInformationGenericCellDelegate {
    func didTapNotesAndMoreStuff(notesAndMoreStuff: NotesResponseData) {
        let vc = ViewControllerFactory.daillyReflectionsDetail(noteID: notesAndMoreStuff.noteID ?? "", titleText: notesAndMoreStuff.noteTitle ?? "", message: notesAndMoreStuff.noteDescription ?? "", fileURL: notesAndMoreStuff.noteFileURL ?? "")
        self.navigationController?.pushViewController(vc, animated: true)
    }
}
