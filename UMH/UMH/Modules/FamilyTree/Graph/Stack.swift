//
//  Stack.swift
//  UMH
//
//  Created by Daniel Vázquez on 04/09/24.
//

import Foundation

class Stack<T> {
    
    var elements: [T] = []
    
    func push(element: T) {
        self.elements.append(element)
    }
    
    func pop() -> T? {
        if self.elements.isEmpty {
            return nil
        }
        return self.elements.removeLast()
    }
    
    func peek() -> T? {
        if self.elements.isEmpty {
            return nil
        }
        return self.elements.last
    }
    
    func clear() {
        self.elements.removeAll()
    }
    
    var isEmpty: Bool {
        return self.elements.isEmpty
    }
}
