//
//  DraftManager.swift
//  EPCQRGenerator
//
//  Created by Claude
//

import Foundation

class DraftManager: ObservableObject {
    @Published var drafts: [PaymentDraft] = []
    @Published var folders: [DraftFolder] = []

    private let savePath = FileManager.documentsDirectory.appendingPathComponent("drafts.json")
    private let foldersSavePath = FileManager.documentsDirectory.appendingPathComponent("folders.json")

    init() {
        loadDrafts()
        loadFolders()
    }

    // MARK: - Draft CRUD

    func addDraft(_ draft: PaymentDraft) {
        var newDraft = draft
        newDraft.id = UUID()          // always a fresh identity so multiple saves never collide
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

    func moveDraft(_ draft: PaymentDraft, toFolder folder: DraftFolder?) {
        if let index = drafts.firstIndex(where: { $0.id == draft.id }) {
            drafts[index].folderId = folder?.id
            drafts[index].updatedAt = Date()
            saveDrafts()
        }
    }

    // MARK: - Folder CRUD

    func addFolder(name: String) {
        let folder = DraftFolder(name: name)
        folders.insert(folder, at: 0)
        saveFolders()
    }

    func renameFolder(_ folder: DraftFolder, to name: String) {
        if let index = folders.firstIndex(where: { $0.id == folder.id }) {
            folders[index].name = name
            saveFolders()
        }
    }

    func deleteFolder(_ folder: DraftFolder) {
        // Move all drafts in this folder back to root
        for index in drafts.indices where drafts[index].folderId == folder.id {
            drafts[index].folderId = nil
        }
        folders.removeAll { $0.id == folder.id }
        saveDrafts()
        saveFolders()
    }

    func draftCount(for folder: DraftFolder) -> Int {
        drafts.filter { $0.folderId == folder.id }.count
    }

    // MARK: - Persistence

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
            drafts = []
        }
    }

    private func saveFolders() {
        do {
            let data = try JSONEncoder().encode(folders)
            try data.write(to: foldersSavePath, options: [.atomic, .completeFileProtection])
        } catch {
            print("Unable to save folders: \(error.localizedDescription)")
        }
    }

    private func loadFolders() {
        do {
            let data = try Data(contentsOf: foldersSavePath)
            folders = try JSONDecoder().decode([DraftFolder].self, from: data)
        } catch {
            folders = []
        }
    }
}

extension FileManager {
    static var documentsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
}
