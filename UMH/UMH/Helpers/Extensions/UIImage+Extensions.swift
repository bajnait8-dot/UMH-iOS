//
//  UIImage+Extensions.swift
//  UMH
//
//  Created by Daniel Vázquez on 05/11/24.
//

import UIKit
import ImageIO

extension UIImage {
    class func gifImageWithName(_ name: String) -> UIImage? {
        guard let path = Bundle.main.path(forResource: name, ofType: "gif") else {
            return nil
        }
        
        guard let url = URL(string: path),
              let imageSource = CGImageSourceCreateWithURL(url as CFURL, nil) else {
            return nil
        }
        
        let count = CGImageSourceGetCount(imageSource)
        var images: [UIImage] = []
        var duration: TimeInterval = 0
        
        for i in 0..<count {
            guard let cgImage = CGImageSourceCreateImageAtIndex(imageSource, i, nil) else {
                continue
            }
            images.append(UIImage(cgImage: cgImage))
            duration += gifDuration(imageSource: imageSource, index: i)
        }
        
        return UIImage.animatedImage(with: images, duration: duration)
    }
    
    private class func gifDuration(imageSource: CGImageSource, index: Int) -> TimeInterval {
        guard let properties = CGImageSourceCopyPropertiesAtIndex(imageSource, index, nil) else {
            return 0
        }
        
        let gifProperties = unsafeBitCast(CFDictionaryGetValue(properties, Unmanaged.passUnretained(kCGImagePropertyGIFDictionary).toOpaque()), to: CFDictionary.self)
        let delayTime = unsafeBitCast(CFDictionaryGetValue(gifProperties, Unmanaged.passUnretained(kCGImagePropertyGIFUnclampedDelayTime).toOpaque()), to: CFNumber.self)
        
        var delay = 0.1
        CFNumberGetValue(delayTime, .float64Type, &delay)
        
        return delay
    }
}

extension UIImageView {
    func loadGIF(name: String, in bundle: Bundle = .main) {
        if let data = NSDataAsset(name: name, bundle: bundle)?.data {
            CGAnimateImageDataWithBlock(data as CFData, nil) { [weak self] (index, cgImage, stop) in
                guard let self = self else {
                    stop.pointee = true
                    return
                }
                self.image = UIImage(cgImage: cgImage)
            }
        }
    }
}
