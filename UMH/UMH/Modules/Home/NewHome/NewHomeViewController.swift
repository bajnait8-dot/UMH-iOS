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
    
    // Array de datos para las celdas de firstCollectionView
    var bannersData: [String] = ["Banner 1", "Banner 2", "Banner 3"]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        configureCollectionsView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        applyGradient()
    }
    
    @IBAction func helpAction(_ sender: Any) {
        
    }
}

extension NewHomeViewController {
    private func setupUI() {
        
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
        
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 20
        layout.sectionInset = UIEdgeInsets(top: 10, left: 20, bottom: 10, right: 20)
        firstCollectionView.collectionViewLayout = layout
        firstCollectionView.isPagingEnabled = false
        
        firstCollectionView.backgroundColor = .clear
        secondCollectionView.backgroundColor = .clear
    }
}

extension NewHomeViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return bannersData.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "NewBannersHomeCell", for: indexPath) as! NewBannersHomeCell
        cell.configure(with: bannersData[indexPath.row])
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = collectionView.frame.width - 40
        let height = collectionView.frame.height - 20
        return CGSize(width: width, height: height)
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let pageWidth = scrollView.frame.width
        let currentPage = Int(scrollView.contentOffset.x + (0.5 * pageWidth)) / Int(pageWidth)
        pageControl.currentPage = currentPage
    }
}
