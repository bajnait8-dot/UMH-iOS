//
//  PDFViewerViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 22/01/24.
//

import UIKit
import PDFKit

class PDFViewerViewController: UIViewController {
    
    @IBOutlet weak var pdfView: UIView!
    @IBOutlet weak var uploadFileButton: UIButton!
    @IBOutlet weak var closeButton: UIButton!
    @IBOutlet weak var fileNameLabel: UILabel!
    
    var pdfURL: URL?
    var pdfViewer: PDFView?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadPDF()
    }
    
    @IBAction func uploadFileAction(_ sender: Any) {
        
    }
    
    @IBAction func closeAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension PDFViewerViewController {
    private func setupUI() {
        
    }
    
    private func loadPDF() {
        if let pdfURL = pdfURL {
            pdfViewer = PDFView(frame: pdfView.bounds)
            pdfViewer?.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            pdfViewer?.document = PDFDocument(url: pdfURL)
            pdfView.addSubview(pdfViewer!)
            let fileNameWithoutExtension = pdfURL.deletingPathExtension().lastPathComponent
            let uppercaseExtension = pdfURL.pathExtension.uppercased()
            let formattedFileName = fileNameWithoutExtension + "." + uppercaseExtension
            fileNameLabel.text = formattedFileName
        }
    }
}
