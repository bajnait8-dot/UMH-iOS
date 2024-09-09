//
//  FamilyTree.swift
//  UMH
//
//  Created by Daniel Vázquez on 04/09/24.
//

import Foundation

class FamilyTree {
    
    private(set) var isReady: Bool = false
    
    private let adjacencyList = AdjacencyList<Int>()
    
    init() {
        self.isReady = self.loadData()
        printAdjacencyList()
        if let firstId = UMHData.characterIDs.first {
            printFirstLevelRelatives(of: firstId)
            printRelativesOf(id: firstId, withRelationship: .Partner)
            printDFS(from: firstId)
        }
    }
    
    func firstLevelRelatives(of id: Int) -> [Int] {
        let source = Vertex<Int>.init(data: id)
        guard let edges = self.adjacencyList.edges(from: source) else {
            return []
        }
        return edges.map { $0.destination.data }
    }
    
    func relativesOf(id: Int, withRelationship relationship: Relationship) -> [Int] {
        let src = Vertex<Int>.init(data: id)
        guard let edges = self.adjacencyList.edges(from: src) else { return [] }
        return edges.filter({ $0.relationship == relationship }).map({ $0.destination.data })
    }
    
    func relationship(between id1: Int, and id2: Int) -> Relationship? {
        
        let c1 = Vertex<Int>.init(data: id1)
        
        guard let edges = self.adjacencyList.edges(from: c1) else { return nil }
        
        for e in edges {
            if e.destination.data == id2 {
                return e.relationship
            }
        }
        return nil
    }
    
    // MARK: - Printing Methods
    
    func printFirstLevelRelatives(of id: Int) {
        let relatives = firstLevelRelatives(of: id)
        print("Primer nivel de parientes de \(id): \(relatives)")
    }
    
    func printRelativesOf(id: Int, withRelationship relationship: Relationship) {
        let relatives = relativesOf(id: id, withRelationship: relationship)
        print("Parientes de \(id) con la relación \(relationship): \(relatives)")
    }
    
    func printRelationship(between id1: Int, and id2: Int) {
        if let relationship = relationship(between: id1, and: id2) {
            print("La relación entre \(id1) y \(id2) es \(relationship)")
        } else {
            print("No hay relación entre \(id1) y \(id2)")
        }
    }
    
    func printDFS(from id: Int) {
        let source = Vertex<Int>.init(data: id)
        let reachableVertices = DFS(source: source)
        let reachableIDs = reachableVertices.map { $0.data }
        print("Vértices alcanzables desde \(id) mediante DFS: \(reachableIDs)")
    }
    
    func printAdjacencyList() {
        for (vertex, edges) in adjacencyList.adjacencyDict {
            let edgeDescriptions = edges.map { "\($0.destination.data) (\(String(describing: $0.relationship)))" }
            print("Vértice \(vertex.data) tiene conexiones: \(edgeDescriptions.joined(separator: ", "))")
        }
    }
}

// MARK: - Depth First Search
extension FamilyTree {
    
    func DFS(source: Vertex<Int>) -> [Vertex<Int>] {
        var reachableVertex: [Vertex<Int>] = []
        var isVisited: [Int: Bool] = [:]
        for vertex in self.adjacencyList.adjacencyDict.keys {
            isVisited[vertex.data] = false
        }
        self.DFSUtil(vertex: source, visited: &isVisited, reachableArray: &reachableVertex)
        return reachableVertex
    }
    
    fileprivate func DFSUtil(vertex: Vertex<Int>, visited: inout [Int: Bool], reachableArray: inout [Vertex<Int>]) {
        visited[vertex.data] = true
        for adjVertex in self.adjacencyList.adjacencyDict[vertex]!.map({ $0.destination }) {
            if !visited[adjVertex.data]! {
                reachableArray.append(adjVertex)
                DFSUtil(vertex: adjVertex, visited: &visited, reachableArray: &reachableArray)
            }
        }
    }
}

// MARK: - Data

extension FamilyTree {
    
    func loadData() -> Bool {
        
        let ids = UMHData.characterIDs
        
        for id in ids {
            let connections = UMHData.characterConnections(id: id)
            let src = self.adjacencyList.createVertex(data: id)
            let gender = UMHData.gender(id: id)
            
            // Parent of
            if let parentOf = connections["parentOf"] {
                for child in parentOf {
                    let des = self.adjacencyList.createVertex(data: child)
                    self.adjacencyList.add(.directed, from: src, to: des, relationship: gender == 0 ? Relationship.Father : Relationship.Mother)
                }
            }
            
            // Partner of
            if let partnerOf = connections["partnerOf"] {
                for partner in partnerOf {
                    let des = self.adjacencyList.createVertex(data: partner)
                    self.adjacencyList.add(.directed, from: src, to: des, relationship: .Partner)
                }
            }
            
            // Child of
            if let childOf = connections["childOf"] {
                for parent in childOf {
                    let des = self.adjacencyList.createVertex(data: parent)
                    self.adjacencyList.add(.directed, from: src, to: des, relationship: gender == 0 ? Relationship.Son : Relationship.Daughter)
                }
            }
        }
        return true
    }
}
