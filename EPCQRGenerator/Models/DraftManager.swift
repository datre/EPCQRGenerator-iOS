//
//  DraftManager.swift
//  EPCQRGenerator
//
//  Created by Claude
//

import Foundation

class DraftManager: ObservableObject {
    @Published var drafts: [PaymentDraft] = []
    
    private let savePath = FileManager.documentsDirectory.appendingPathComponent("drafts.json")
    
    init() {
        loadDrafts()
    }
    
    func addDraft(_ draft: PaymentDraft) {
        var newDraft = draft
        newDraft.createdAt = Date()
        newDraft.updatedAt = Date()
        drafts.insert(newDraft, at: 0)
        saveDrafts()
    }
    
    func updateDraft(_ draft: PaymentDraft) {
        if let index = drafts.firstIndex(where: { $0.id == draft.id }) {
            var updatedDraft = draft
            updatedDraft.updatedAt = Date()
            drafts[index] = updatedDraft
            saveDrafts()
        }
    }
    
    func deleteDraft(_ draft: PaymentDraft) {
        drafts.removeAll { $0.id == draft.id }
        saveDrafts()
    }
    
    func deleteDrafts(at offsets: IndexSet) {
        drafts.remove(atOffsets: offsets)
        saveDrafts()
    }
    
    private func saveDrafts() {
        do {
            let data = try JSONEncoder().encode(drafts)
            try data.write(to: savePath, options: [.atomic, .completeFileProtection])
        } catch {
            print("Unable to save drafts: \(error.localizedDescription)")
        }
    }
    
    private func loadDrafts() {
        do {
            let data = try Data(contentsOf: savePath)
            drafts = try JSONDecoder().decode([PaymentDraft].self, from: data)
        } catch {
            // No saved data or error - start with empty array
            drafts = []
        }
    }
}

extension FileManager {
    static var documentsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
}
