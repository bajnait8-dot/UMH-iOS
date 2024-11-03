//
//  InformationCardGenericCell.swift
//  UMH
//
//  Created by Daniel Vázquez on 19/01/24.
//

import UIKit

protocol InformationCardGenericCellDelegate: AnyObject {
    func didTapFavoriteDetail(favorite: FavoritesResponseData)
    func didTapGiftDetail(gift: GiftResponseData)
    func didTapFamiliarInformation(familyMember: FamilyMembersResponseData)
    func didTapContact(contactInformation: ImportantContactsResponseData)
    func didTapSpecificCard(cardInformation: CardsResponseData)
    func didTapDistribution(distribution: DistributionResponseData)
    func didTapTask(task: TaskResponseData)
}

class InformationCardGenericCell: NibDesignableCollectionViewCell, CellConfigurable {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subTitleLabel: UILabel!
    @IBOutlet weak var cellButton: UIButton!
    @IBOutlet weak var initialsView: UIView!
    @IBOutlet weak var initialsLabel: UILabel!
    
    var type: InformationListGenericType = .familiarInformation
    weak var delegate: InformationCardGenericCellDelegate?
    
    var currentObject: Any?
    
    override class func awakeFromNib() {
        super.awakeFromNib()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    @IBAction func cellButtonAction(_ sender: Any) {
        switch type {
        case .newTask:
            if let task = currentObject as? TaskResponseData {
                delegate?.didTapTask(task: task)
            }
        case .distributions:
            if let distribution = currentObject as? DistributionResponseData {
                delegate?.didTapDistribution(distribution: distribution)
            }
        case .notesAndMoreStuff:
            // No apply here
            break
        case .favorites:
            if let favorite = currentObject as? FavoritesResponseData {
                delegate?.didTapFavoriteDetail(favorite: favorite)
            }
        case .newGift:
            if let gift = currentObject as? GiftResponseData {
                delegate?.didTapGiftDetail(gift: gift)
            }
        case .familiarInformation:
            if let familyMember = currentObject as? FamilyMembersResponseData {
                delegate?.didTapFamiliarInformation(familyMember: familyMember)
            }
        case .importantContacts:
            if let contact = currentObject as? ImportantContactsResponseData {
                delegate?.didTapContact(contactInformation: contact)
            }
        case .cardsList:
            if let card = currentObject as? CardsResponseData {
                delegate?.didTapSpecificCard(cardInformation: card)
            }
        }
    }
}

extension InformationCardGenericCell {
    func configure(with object: Any?) {
        currentObject = object
        switch type {
        case .newTask:
            if let task = object as? TaskResponseData {
                titleLabel.text = task.taskName
                if task.taskCompleted ?? false {
                    imageView.image = UIImage(named: "taskBluecircleLigth")
                    let date = task.taskCreationDate
                    let message = task.taskDescription
                    subTitleLabel.text = "\(message ?? "")\n\(date ?? "")"
                    titleLabel.textColor = UIColor(fromHex: "#273B80")
                } else {
                    imageView.image = UIImage(named: "taskBlueCircleStrong")
                    subTitleLabel.text = task.taskDescription
                }
            }
        case .distributions:
            if let distribution = object as? DistributionResponseData {
                titleLabel.text = distribution.distributionTo
                subTitleLabel.text = "$\(distribution.distributionAmmount ?? "")"
                initialsLabel.text = distribution.distributionTo?.first?.uppercased()
            }
        case .notesAndMoreStuff:
            break
        case .favorites:
            if let favorite = object as? FavoritesResponseData {
                titleLabel.text = favorite.favoriteTitle
                subTitleLabel.text = favorite.favoriteCategory
                let url = favorite.favoriteURL ?? ""
                if url.isEmpty {
                    imageView.isHidden = true
                    initialsView.isHidden = false
                    initialsView.backgroundColor = UIColor(fromHex: "#273B80")
                } else {
                    downloadImage(from: url, completion: { [weak self] image in
                        DispatchQueue.main.async {
                            self?.imageView.image = image
                        }
                    })
                }
            }
        case .newGift:
            if let gift = object as? GiftResponseData {
                titleLabel.text = gift.lovedPersonToGift
                subTitleLabel.text = gift.giftType
            }
        case .familiarInformation:
            if let familyMember = object as? FamilyMembersResponseData {
                titleLabel.text = familyMember.relationship
                subTitleLabel.text = familyMember.name
                initialsLabel.text = familyMember.name?.initial()
            }
        case .importantContacts:
            if let contact = object as? ImportantContactsResponseData {
                titleLabel.text = contact.contactType
                subTitleLabel.text = contact.contactName
                initialsLabel.text = contact.contactName?.initial()
            }
        case .cardsList:
            if let card = object as? CardsResponseData {
                titleLabel.text = "\(NSLocalizedString("dedicationCard", comment: "")) \(card.cardFamiliar ?? "")"
                subTitleLabel.text = card.dateAdded
            }
        }
    }
    
    private func downloadImage(from urlString: String, completion: @escaping (UIImage?) -> Void) {
        guard let url = URL(string: urlString) else {
            completion(nil)
            return
        }
        
        URLSession.shared.dataTask(with: url) { (data, response, error) in
            if error != nil {
                completion(nil)
                return
            }
            
            guard let imageData = data else {
                completion(nil)
                return
            }
            
            if let image = UIImage(data: imageData) {
                completion(image)
            } else {
                completion(nil)
            }
        }.resume()
    }
    
    final func setupUI() {
        switch type {
        case .distributions:
            imageView.isHidden = true
            initialsView.isHidden = false
            initialsLabel.isHidden = false
            initialsView.layoutIfNeeded()
            initialsLabel.layer.cornerRadius = initialsLabel.bounds.width / 2
            initialsLabel.clipsToBounds = true
            initialsView.backgroundColor = UIColor(fromHex: "#1B1B3A")
            initialsView.layoutIfNeeded()
            initialsView.layer.cornerRadius = initialsView.bounds.width / 2
            initialsView.clipsToBounds = true
            initialsLabel.font = UIFont(name: "Inter", size: 14.0)
            initialsLabel.textColor = .white
        case .notesAndMoreStuff:
            break
            
            // MARK: - Integrated cases start from here
            
        case .newTask:
            initialsLabel.isHidden = true
            initialsView.isHidden = true
            initialsView.backgroundColor = UIColor(fromHex: "#273B80")
            imageView.isHidden = false
            titleLabel.textColor = UIColor(fromHex: "#050835")
            titleLabel.font = UIFont(name: "Inter-Bold", size: 14.0)
            subTitleLabel.textColor = UIColor(fromHex: "#4A4A4A")
        case .favorites:
            initialsLabel.isHidden = true
            initialsView.isHidden = true
            initialsView.backgroundColor = UIColor(fromHex: "#273B80")
            imageView.isHidden = false
            titleLabel.textColor = UIColor(fromHex: "#050835")
            titleLabel.font = UIFont(name: "Inter-Bold", size: 14.0)
            subTitleLabel.textColor = UIColor(fromHex: "#4A4A4A")
        case .newGift:
            initialsLabel.isHidden = true
            initialsView.isHidden = false
            initialsView.backgroundColor = UIColor(fromHex: "#273B80")
            imageView.isHidden = true
            titleLabel.textColor = UIColor(fromHex: "#050835")
            titleLabel.font = UIFont(name: "Inter-Bold", size: 14.0)
            subTitleLabel.textColor = UIColor(fromHex: "#4A4A4A")
        case .familiarInformation:
            initialsView.isHidden = false
            initialsLabel.isHidden = false
            initialsLabel.textColor = UIColor(fromHex: "#FFFFFF")
            imageView.isHidden = true
            initialsView.backgroundColor = UIColor(fromHex: "#ADC4E8")
            initialsView.layoutIfNeeded()
            initialsView.layer.cornerRadius = initialsView.bounds.width / 2
            initialsView.clipsToBounds = true
        case .importantContacts:
            initialsView.isHidden = false
            initialsLabel.isHidden = false
            initialsLabel.textColor = UIColor(fromHex: "#FFFFFF")
            imageView.isHidden = true
            initialsView.backgroundColor = UIColor(fromHex: "#ADC4E8")
            initialsView.layoutIfNeeded()
            initialsView.layer.cornerRadius = initialsView.bounds.width / 2
            initialsView.clipsToBounds = true
        case .cardsList:
            initialsView.isHidden = true
            initialsLabel.isHidden = true
            initialsLabel.textColor = UIColor(fromHex: "#FFFFFF")
            imageView.isHidden = false
            initialsView.backgroundColor = UIColor(fromHex: "#ADC4E8")
            initialsView.layoutIfNeeded()
            initialsView.layer.cornerRadius = initialsView.bounds.width / 2
            initialsView.clipsToBounds = true
            imageView.image = UIImage(named: "cardImageLock")
        }
    }
    
    func updateType(_ newType: InformationListGenericType) {
        type = newType
        setupUI()
    }
}
