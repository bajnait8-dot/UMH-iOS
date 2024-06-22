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
    case distributions, newFavourite, newGift, notesAndMoreStuff, unfinishedTasks
    
    // Prod
    case familiarInformation, importantContacts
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
        switch type {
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
            
        // Production start from here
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
            showBasicLoader()
            viewModel?.getFamiliarInformation(completion: { error in
                DispatchQueue.main.async {
                    self.hideBasicLoader()
                    if let error = error {
                        print("Error \(error.localizedDescription)")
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
                        print("Some error has been ocrred: \(error.localizedDescription)")
                    } else {
                        self.elementsCollectionView.reloadData()
                    }
                }
            })
        }
    }
    
    func setupBasicLoader() {
        loaderView = UIView(frame: UIScreen.main.bounds)
        loaderView?.backgroundColor = UIColor.white.withAlphaComponent(1.0)
        let activityIndicator = UIActivityIndicatorView(style: .large)
        activityIndicator.center = loaderView!.center
        activityIndicator.startAnimating()
        loaderView?.addSubview(activityIndicator)
        UIApplication.shared.keyWindowInConnectedScenes?.addSubview(loaderView!)
        loaderView?.isHidden = true
    }
    
    func showBasicLoader() {
        loaderView?.isHidden = false
    }
    
    func hideBasicLoader() {
        loaderView?.isHidden = true
    }
}

extension InformationListGenericViewController: UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        switch type {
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
        case .importantContacts:
            return viewModel?.importantContactsModel.count ?? 0
        }
     }
    
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        // MARK: - Identifier cell
        let identifier: String
        switch type {
        case .distributions, .newGift, .notesAndMoreStuff, .unfinishedTasks:
            identifier = "InformationCardGenericCell"
        
        case .newFavourite:
            identifier = "RoundedInformationCollectionViewCell"
            
        case .familiarInformation:
            identifier = "InformationCardGenericCell"
        case .importantContacts:
            identifier = "InformationCardGenericCell"
        }
        
        // MARK: - Cell
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: identifier, for: indexPath)
        switch type {
        case .distributions, .newGift, .notesAndMoreStuff, .unfinishedTasks:
            if let informationCell = cell as? RoundedInformationCollectionViewCell {
                informationCell.updateType(type)
            }
            
        case .newFavourite:
            if let roundedCell = cell as? RoundedInformationCollectionViewCell {
                roundedCell.updateType(type)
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
        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let cellWidth = collectionView.bounds.width
        let cellHeight: CGFloat
        switch type {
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
            cellHeight = 65.0
        case .importantContacts:
            cellHeight = 65.0
        }
        
        return CGSize(width: cellWidth, height: cellHeight)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        let minimumSpacing: CGFloat
        switch type {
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
        case .importantContacts:
            minimumSpacing = 5.0
        }
        return minimumSpacing
    }
}

extension InformationListGenericViewController: InformationCardGenericCellDelegate {
    func didTapCardListButton() {
        // Do nothing
    }
    
    func didTapLovedButton() {
        // Do nothing
    }
    
    func didTapRegisteredContactsAddContact() {
        // Do nothing
    }
    
    func didTapNewDistribution() {
        // Do nothing
    }
    
    func didTapNewFavourite() {
        // Do nothing
    }
    
    func didTapNewGift() {
        // Do nothing
    }
    
    func didTapNotesAndMoreStuffButton() {
        // Do nothing
    }
    
    func didTapUnfinishedTasks() {
        // Do nothing
    }
    
    func didTapFamiliarInformation(familyMember: FamilyMembersResponseData) {
        let vc = ViewControllerFactory.memberDetails(memberID: familyMember.memberID ?? "", name: familyMember.name ?? "", relationShip: familyMember.relationship ?? "", phone: familyMember.phone ?? "", mail: familyMember.email ?? "", hideAddressField: true, type: .familiarInformation)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func didTapContact(contactInformation: ImportantContactsResponseData) {
        let vc = ViewControllerFactory.memberDetails(memberID: contactInformation.contactID ?? "", name: contactInformation.contactName ?? "", relationShip: contactInformation.contactType ?? "", phone: contactInformation.contactPhone ?? "", mail: contactInformation.contactEmail ?? "", hideAddressField: false, address: contactInformation.contactAddress ?? "", type: .importantContacts)
        self.navigationController?.pushViewController(vc, animated: true)
    }
}
