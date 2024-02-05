//
//  MyFavouritesAndDistributionsDetailsViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 28/01/24.
//

import UIKit

protocol MyFavouritesAndDistributionsDetailsViewControllerDelegate: AnyObject {
    func didTapFavoriteBackButton()
    func didTapDistributionBackButton()
}

enum MyFavouritesAndDistributionsDetailsType {
    case favorite, distribution
}

class MyFavouritesAndDistributionsDetailsViewController: UIViewController {
    
    @IBOutlet weak var titleHeader: UILabel!
    @IBOutlet weak var firstStack: UIStackView!
    @IBOutlet weak var firstTitle: UILabel!
    @IBOutlet weak var firstTitleDescription: UILabel!
    @IBOutlet weak var secondStack: UIStackView!
    @IBOutlet weak var secondTitle: UILabel!
    @IBOutlet weak var secondDescription: UILabel!
    @IBOutlet weak var thirdStack: UIStackView!
    @IBOutlet weak var thirdTitle: UILabel!
    @IBOutlet weak var thirdDescription: UILabel!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var fourthStack: UIStackView!
    @IBOutlet weak var fourthTitle: UILabel!
    @IBOutlet weak var fourthDescription: UILabel!
    
    weak var delegate: MyFavouritesAndDistributionsDetailsViewControllerDelegate?
    var type: MyFavouritesAndDistributionsDetailsType = .favorite
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func backAction(_ sender: Any) {
        switch type {
        case .favorite:
            delegate?.didTapFavoriteBackButton()
        case .distribution:
            delegate?.didTapDistributionBackButton()
        }
    }
}

extension MyFavouritesAndDistributionsDetailsViewController {
    private func setupUI() {
        switch type {
        case .favorite:
            fourthStack.isHidden = true
            titleHeader.text = NSLocalizedString("favoriteDetailTitle", comment: "")
            firstTitle.text = NSLocalizedString("favoriteDetailFirstOptionTitle", comment: "")
            secondTitle.text = NSLocalizedString("favoriteDetailSecondOptionTItle", comment: "")
            thirdTitle.text = NSLocalizedString("favoriteDetailThirdOptiionTitle", comment: "")
            backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
        case .distribution:
            fourthStack.isHidden = false
            titleHeader.text = NSLocalizedString("distributionDetailTitle", comment: "")
            firstTitle.text = NSLocalizedString("distributionDetailFirstOptionTItle", comment: "")
            secondTitle.text = NSLocalizedString("distributionDetailSecondOptionTitle", comment: "")
            thirdTitle.text = NSLocalizedString("distributionDetailThirdOptionTitle", comment: "")
            fourthTitle.text = NSLocalizedString("distributionDetailFourthOptionTItle", comment: "")
        }
    }
}
