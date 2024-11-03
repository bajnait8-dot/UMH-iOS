//
//  NewHomeViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 12/09/24.
//

import UIKit

class NewHomeViewController: UIViewController {
    
    @IBOutlet weak var helpOutlet: UIButton!
    @IBOutlet weak var icon: UIImageView!
    @IBOutlet weak var welcome: UILabel!
    @IBOutlet weak var username: UILabel!
    @IBOutlet weak var profileImage: UIImageView!
    @IBOutlet weak var firstCollectionView: UICollectionView!
    @IBOutlet weak var pageControl: UIPageControl!
    @IBOutlet weak var secondCollectionView: UICollectionView!
    
    var viewModel: HomeMainViewModel?
    private var alertViewController: CustomGenericAlertViewController?
    private var cellActions: [IndexPath: String] = [:]
    private var bannersData: [String] = ["1", "2"]
    // Banner images
    private var bannerImages: [UIImage] = [
        UIImage(named: "bannerHomeFirst")!,
        UIImage(named: "bannerHomeSecond")!
    ]
    
    // Banner actions
    private var bannerActions: [String] = [
        "action1",
        "action2"
    ]
    
    private var secondCellActions: [IndexPath: String] = [:]
    private var cardsActions: [String] = [
        "action1",
        "action2",
        "action3",
        "action4",
        ]
    private var cardTitles: [String] = ["", "", "", ""]
    private var backgroundImages: [UIImage] = [
        UIImage(named: "firstCardHome")!,
        UIImage(named: "secondCardHome")!,
        UIImage(named: "thirdCardHome")!,
        UIImage(named: "fourthCardHome")!
    ]
    private var iconImages: [UIImage] = [
        UIImage(named: "closeButton")!,
        UIImage(named: "closeButton")!,
        UIImage(named: "closeButton")!,
        UIImage(named: "closeButton")!
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        configureCollectionsView()
        setupProfileImageTap()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        applyGradient()
        fetchMeInfo()
    }
    
    @IBAction func helpAction(_ sender: Any) {
        // Implement help action
    }
}

extension NewHomeViewController {
    private func setupUI() {
        username.text = viewModel?.credentialManager.userName
        view.backgroundColor = UIColor(hex: "#F5F5F5")
    }
    
    private func fetchMeInfo() {
        viewModel?.getAndUpdateUserData(completion: { error in})
        if let profileDownloadedImage = viewModel?.credentialManager.userProfileImage {
            DispatchQueue.main.async {
                self.profileImage.image = profileDownloadedImage
                self.profileImage.makeCircular()
            }
        } else {
            DispatchQueue.main.async {
                self.profileImage.image = UIImage(named: "AddProfileImage")
            }
        }
    }
    
    private func showCustomHelpAlert() {
        let vc = ViewControllerFactory.genericAlert(
            title: "About: Gift of a lifetime",
            message: "Write ongoing letters for your kids or partner, marking life's big moments—birthdays, graduations, weddings, and more. Your words will be a lasting gift through every milestone.",
            delegate: self
        )
        
        self.alertViewController = vc
        
        if let window = UIApplication.shared.keyWindowInConnectedScenes {
            window.addSubview(vc.view)
            vc.view.frame = CGRect(x: 0, y: window.frame.height, width: window.frame.width, height: window.frame.height)
            UIView.animate(withDuration: 0.3) {
                vc.view.frame = window.frame
            }
        }
    }
    
    private func setupProfileImageTap() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(profileImageTapped))
        profileImage.isUserInteractionEnabled = true
        profileImage.addGestureRecognizer(tapGesture)
    }
    
    @objc private func profileImageTapped() {
        let vc = ViewControllerFactory.profileMain
        vc.modalPresentationStyle = .pageSheet
        
        if let sheet = vc.sheetPresentationController {
            sheet.detents = [
                .large()
            ]
            sheet.preferredCornerRadius = 10
        }
        self.present(vc, animated: true, completion: nil)
    }
    
    private func applyGradient() {
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor(fromHex: "#EEE7DD").cgColor,
            UIColor.white.cgColor
        ]
        gradientLayer.locations = [0.0, 0.5]
        gradientLayer.startPoint = CGPoint(x: 0.0, y: 0.0)
        gradientLayer.endPoint = CGPoint(x: 0.0, y: 1.0)
        gradientLayer.frame = view.bounds
        view.layer.insertSublayer(gradientLayer, at: 0)
    }
    
    private func configureCollectionsView() {
        firstCollectionView.register(NewBannersHomeCell.self, forCellWithReuseIdentifier: "NewBannersHomeCell")
        firstCollectionView.delegate = self
        firstCollectionView.dataSource = self
        firstCollectionView.showsVerticalScrollIndicator = false
        firstCollectionView.showsHorizontalScrollIndicator = false
        
        pageControl.numberOfPages = bannersData.count
        pageControl.currentPage = 0
        pageControl.currentPageIndicatorTintColor = .black
        pageControl.pageIndicatorTintColor = .gray
        
        let firstLayout = UICollectionViewFlowLayout()
        firstLayout.scrollDirection = .horizontal
        firstLayout.minimumLineSpacing = 20
        firstLayout.sectionInset = UIEdgeInsets(top: 10, left: 20, bottom: 10, right: 20)
        firstCollectionView.collectionViewLayout = firstLayout
        firstCollectionView.isPagingEnabled = false
        
        firstCollectionView.backgroundColor = .clear
        
        secondCollectionView.delegate = self
        secondCollectionView.dataSource = self
        secondCollectionView.register(HomeUglyCards.self, forCellWithReuseIdentifier: "HomeUglyCards")
        
        let secondLayout = UICollectionViewFlowLayout()
        secondLayout.scrollDirection = .vertical
        secondLayout.minimumLineSpacing = 10
        secondLayout.minimumInteritemSpacing = 10
        secondLayout.sectionInset = UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10)
        secondCollectionView.collectionViewLayout = secondLayout
        
        secondCollectionView.backgroundColor = .clear
    }
}

extension NewHomeViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView == firstCollectionView {
            return bannersData.count
        } else {
            return min(8, cardTitles.count)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView == firstCollectionView {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "NewBannersHomeCell", for: indexPath) as! NewBannersHomeCell
              cell.configure(with: bannersData[indexPath.row])
              cell.backgroundImageValue = bannerImages[indexPath.row]
              cell.delegate = self
              cellActions[indexPath] = bannerActions[indexPath.row]
              return cell
        } else {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "HomeUglyCards", for: indexPath) as! HomeUglyCards
            cell.cardTitleValue = cardTitles[indexPath.item]
            cell.backgroundImageValue = backgroundImages[indexPath.item]
            cell.iconImageValue = iconImages[indexPath.item]
            cell.delegate = self
            secondCellActions[indexPath] = cardsActions[indexPath.item]
            return cell
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if collectionView == firstCollectionView {
            let width = 321
            let height = 112
            return CGSize(width: width, height: height)
        } else {
            let totalWidth = collectionView.frame.width
            let spacing: CGFloat = 20
            let numberOfColumns: CGFloat = 2
            let availableWidth = totalWidth - (spacing * (numberOfColumns + 1))
            let cellWidth = availableWidth / numberOfColumns
            return CGSize(width: cellWidth, height: cellWidth)
        }
    }
}

extension NewHomeViewController: CustomGenericAlertViewControllerDelegate {
    func didClose() {
        guard let alertVC = alertViewController, let window = UIApplication.shared.keyWindowInConnectedScenes else { return }
        UIView.animate(withDuration: 0.3, animations: {
            alertVC.view.frame = CGRect(x: 0, y: window.frame.height, width: window.frame.width, height: window.frame.height)
        }, completion: { _ in
            alertVC.view.removeFromSuperview()
            self.alertViewController = nil
        })
    }
}

extension NewHomeViewController: NewBannersHomeCellDelegate {
    func didTapBanner(_ cell: NewBannersHomeCell) {
        guard let indexPath = firstCollectionView.indexPath(for: cell),
              let action = cellActions[indexPath] else { return }
        switch action {
        case "action1":
            if let url = URL(string: "https://www.google.com") {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
        case "action2":
            if let url = URL(string: "https://www.facebook.com") {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
        default:
            break
        }
    }
}

extension NewHomeViewController: HomeUglyCardsDelegate {
    func didTapCard(cell: HomeUglyCards) {
        guard let indexPath = secondCollectionView.indexPath(for: cell), let action = secondCellActions[indexPath] else { return }
        switch action {
        case "action1":
            self.navigationController?.pushViewController(ViewControllerFactory.informationListTypeSelector(type: .importantContacts, delegate: self), animated: true)
        case "action2":
            self.navigationController?.pushViewController(ViewControllerFactory.informationListTypeSelector(type: .cardsList, delegate: self), animated: true)
        case "action3":
            self.navigationController?.pushViewController(ViewControllerFactory.informationListTypeSelector(type: .familiarInformation, delegate: self), animated: true)
        case "action4":
            if let url = URL(string: "https://www.youtube.com") {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
        default:
            break
        }
    }
}

extension NewHomeViewController: InformationListGenericViewControllerDelegate {
    func newCard(_ viewController: InformationListGenericViewController, type: InformationListGenericType) {
        switch type {
        case .newTask:
            break
        case .distributions:
            break
        case .favorites:
            break
        case .newGift:
            break
        case .notesAndMoreStuff:
            break
        case .familiarInformation:
            self.navigationController?.pushViewController(ViewControllerFactory.recordMemberLoved, animated: true)
        case .importantContacts:
            self.navigationController?.pushViewController(ViewControllerFactory.newContact, animated: true)
        case .cardsList:
            print("add more things")
        }
    }
    
    func backButton(_ viewController: InformationListGenericViewController) {
        if let tabBarController = self.tabBarController as? HomeTabBarViewController {
            tabBarController.selectedIndex = 2
        }
        self.navigationController?.popViewController(animated: true)
    }
}
