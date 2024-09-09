//
//  Edge.swift
//  UMH
//
//  Created by Daniel Vázquez on 04/09/24.
//

import Foundation

public enum EdgeType {
    
    case directed, undirected
    
}

public struct Edge<T: Hashable> {
    
    public var source: Vertex<T>
    public var destination: Vertex<T>
    public var relationship: Relationship?
    
}

extension Edge: Hashable {
    
    public func hash(into hasher: inout Hasher) {
        hasher.combine("\(source)\(destination)\(String(describing: relationship))".hashValue)
    }
    static public func ==(lhs: Edge<T>, rhs: Edge<T>) -> Bool {
        return lhs.source == rhs.source &&
        lhs.destination == rhs.destination &&
        lhs.relationship == rhs.relationship
    }
}
