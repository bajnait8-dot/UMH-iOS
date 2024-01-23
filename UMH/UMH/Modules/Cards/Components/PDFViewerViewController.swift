//
//  PDFViewerViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 22/01/24.
//

import UIKit
import PDFKit

class PDFViewerViewController: UIViewController {
    
    @IBOutlet weak var pdfView: PDFView!
    
    var pdfURL: URL?
    

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadPDF()
    }
}

extension PDFViewerViewController {
    private func setupUI() {
        
    }
    
    private func loadPDF() {
        if let pdfURL = pdfURL {
            let pdfView = PDFView(frame: view.bounds)
            pdfView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            pdfView.document = PDFDocument(url: pdfURL)
            view.addSubview(pdfView)
        }
    }
}
