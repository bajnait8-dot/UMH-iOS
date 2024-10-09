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
    
    private var alertViewController: CustomGenericAlertViewController?
    
    var viewModel: HomeMainViewModel?
    
    var bannersData: [String] = ["Banner 1", "Banner 2", "Banner 3"]
    
    var cardTitles: [String] = ["Title 1", "Title 2", "Title 3", "Title 4"]
    var backgroundImages: [UIImage] = [
        UIImage(named: "daillyReflection")!,
        UIImage(named: "daillyReflection")!,
        UIImage(named: "daillyReflection")!,
        UIImage(named: "daillyReflection")!
    ]
    var iconImages: [UIImage] = [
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
            return cell
        } else {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "HomeUglyCards", for: indexPath) as! HomeUglyCards
            
            cell.cardTitleValue = cardTitles[indexPath.item]
            cell.backgroundImageValue = backgroundImages[indexPath.item]
            cell.iconImageValue = iconImages[indexPath.item]
            
            return cell
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if collectionView == firstCollectionView {
            let width = collectionView.frame.width - 40
            let height = collectionView.frame.height - 20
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
