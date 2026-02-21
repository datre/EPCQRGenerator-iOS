//
//  DraftsListView.swift
//  EPCQRGenerator
//
//  Created by Claude
//

import SwiftUI

// MARK: - DraftsListView

struct DraftsListView: View {
    @EnvironmentObject var draftManager: DraftManager
    @State private var draftToEdit: PaymentDraft?
    @State private var draftToShowQR: PaymentDraft?
    @State private var draftToMove: PaymentDraft?
    @State private var showingNewFolder = false
    @State private var newFolderName = ""
    @State private var folderToDelete: DraftFolder?
    @State private var folderToRename: DraftFolder?
    @State private var renameFolderText = ""
    @State private var searchText = ""

    var searchResults: [PaymentDraft] {
        guard !searchText.isEmpty else { return [] }
        return draftManager.drafts.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.beneficiaryName.localizedCaseInsensitiveContains(searchText) ||
            $0.beneficiaryIBAN.localizedCaseInsensitiveContains(searchText) ||
            $0.unstructuredRemittance.localizedCaseInsensitiveContains(searchText)
        }
    }

    var unfiledDrafts: [PaymentDraft] {
        draftManager.drafts.filter { $0.folderId == nil }
    }

    var isEmpty: Bool {
        draftManager.drafts.isEmpty && draftManager.folders.isEmpty
    }

    var body: some View {
        ZStack {
            if isEmpty {
                emptyState
            } else if !searchText.isEmpty {
                searchResultsList
            } else {
                mainList
            }
        }
        .navigationTitle(NSLocalizedString("drafts.title", comment: ""))
        .searchable(
            text: $searchText,
            prompt: NSLocalizedString("drafts.search.prompt", comment: "")
        )
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showingNewFolder = true }) {
                    Image(systemName: "folder.badge.plus")
                }
            }
        }
        // New folder alert
        .alert(NSLocalizedString("drafts.folder.new_title", comment: ""), isPresented: $showingNewFolder) {
            TextField(NSLocalizedString("drafts.folder.new_placeholder", comment: ""), text: $newFolderName)
            Button(NSLocalizedString("simple.alert.save.cancel", comment: ""), role: .cancel) { newFolderName = "" }
            Button(NSLocalizedString("simple.alert.save.confirm", comment: "")) {
                if !newFolderName.isEmpty {
                    draftManager.addFolder(name: newFolderName)
                }
                newFolderName = ""
            }
        } message: {
            Text(NSLocalizedString("drafts.folder.new_message", comment: ""))
        }
        // Delete folder confirmation
        .alert(NSLocalizedString("drafts.folder.delete_title", comment: ""), isPresented: Binding(
            get: { folderToDelete != nil },
            set: { if !$0 { folderToDelete = nil } }
        )) {
            Button(NSLocalizedString("drafts.folder.delete_confirm", comment: ""), role: .destructive) {
                if let folder = folderToDelete {
                    withAnimation { draftManager.deleteFolder(folder) }
                }
                folderToDelete = nil
            }
            Button(NSLocalizedString("simple.alert.save.cancel", comment: ""), role: .cancel) { folderToDelete = nil }
        } message: {
            Text(NSLocalizedString("drafts.folder.delete_message", comment: ""))
        }
        // Rename folder alert
        .alert(NSLocalizedString("drafts.folder.rename_title", comment: ""), isPresented: Binding(
            get: { folderToRename != nil },
            set: { if !$0 { folderToRename = nil } }
        )) {
            TextField(NSLocalizedString("drafts.folder.new_placeholder", comment: ""), text: $renameFolderText)
            Button(NSLocalizedString("simple.alert.save.cancel", comment: ""), role: .cancel) { folderToRename = nil }
            Button(NSLocalizedString("simple.alert.save.confirm", comment: "")) {
                if let folder = folderToRename, !renameFolderText.isEmpty {
                    draftManager.renameFolder(folder, to: renameFolderText)
                }
                folderToRename = nil
            }
        }
        // Edit draft sheet
        .sheet(item: $draftToEdit) { draft in
            NavigationView {
                EditDraftView(originalDraft: draft)
                    .environmentObject(draftManager)
            }
        }
        // QR code sheet
        .sheet(item: $draftToShowQR) { draft in
            QRCodeView(draft: draft)
        }
        // Move to folder sheet
        .sheet(item: $draftToMove) { draft in
            MoveDraftSheet(draft: draft)
                .environmentObject(draftManager)
        }
    }

    // MARK: - Subviews

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "folder")
                .font(.system(size: 80))
                .foregroundColor(.gray.opacity(0.5))
            Text(NSLocalizedString("drafts.empty.title", comment: ""))
                .font(.title2)
                .fontWeight(.semibold)
            Text(NSLocalizedString("drafts.empty.subtitle", comment: ""))
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }

    private var searchResultsList: some View {
        Group {
            if searchResults.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 48))
                        .foregroundColor(.gray.opacity(0.5))
                    Text(NSLocalizedString("drafts.search.no_results", comment: ""))
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(searchResults) { draft in
                        DraftRow(draft: draft, folderName: folderName(for: draft))
                            .contentShape(Rectangle())
                            .onTapGesture { draftToEdit = draft }
                            .swipeActions(edge: .leading, allowsFullSwipe: false) {
                                moveButton(for: draft)
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                deleteButton(for: draft)
                                qrButton(for: draft)
                            }
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
    }

    private var mainList: some View {
        List {
            // Folders section
            if !draftManager.folders.isEmpty {
                Section(NSLocalizedString("drafts.section.folders", comment: "")) {
                    ForEach(draftManager.folders) { folder in
                        FolderRow(folder: folder)
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    folderToDelete = folder
                                } label: {
                                    Label(NSLocalizedString("drafts.swipe.delete", comment: ""), systemImage: "trash")
                                }
                                Button {
                                    renameFolderText = folder.name
                                    folderToRename = folder
                                } label: {
                                    Label(NSLocalizedString("drafts.folder.rename", comment: ""), systemImage: "pencil")
                                }
                                .tint(.orange)
                            }
                    }
                }
            }

            // Unfiled drafts section
            if !unfiledDrafts.isEmpty {
                Section(draftManager.folders.isEmpty ? "" : NSLocalizedString("drafts.section.drafts", comment: "")) {
                    ForEach(unfiledDrafts) { draft in
                        DraftRow(draft: draft, folderName: nil)
                            .contentShape(Rectangle())
                            .onTapGesture { draftToEdit = draft }
                            .swipeActions(edge: .leading, allowsFullSwipe: false) {
                                moveButton(for: draft)
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                deleteButton(for: draft)
                                qrButton(for: draft)
                            }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    // MARK: - Helpers

    private func folderName(for draft: PaymentDraft) -> String? {
        guard let folderId = draft.folderId else { return nil }
        return draftManager.folders.first(where: { $0.id == folderId })?.name
    }

    @ViewBuilder
    private func moveButton(for draft: PaymentDraft) -> some View {
        Button {
            draftToMove = draft
        } label: {
            Label(NSLocalizedString("drafts.swipe.move", comment: ""), systemImage: "folder")
        }
        .tint(.blue)
    }

    @ViewBuilder
    private func deleteButton(for draft: PaymentDraft) -> some View {
        Button(role: .destructive) {
            withAnimation { draftManager.deleteDraft(draft) }
        } label: {
            Label(NSLocalizedString("drafts.swipe.delete", comment: ""), systemImage: "trash")
        }
    }

    @ViewBuilder
    private func qrButton(for draft: PaymentDraft) -> some View {
        Button {
            draftToShowQR = draft
        } label: {
            Label(NSLocalizedString("drafts.swipe.qrcode", comment: ""), systemImage: "qrcode")
        }
        .tint(Color(red: 0/255, green: 102/255, blue: 204/255))
    }
}

// MARK: - FolderRow

struct FolderRow: View {
    @EnvironmentObject var draftManager: DraftManager
    let folder: DraftFolder

    var body: some View {
        NavigationLink(destination:
            FolderContentsView(folder: folder)
                .environmentObject(draftManager)
        ) {
            HStack(spacing: 12) {
                Image(systemName: "folder.fill")
                    .font(.title3)
                    .foregroundColor(Color(red: 0/255, green: 102/255, blue: 204/255))

                VStack(alignment: .leading, spacing: 2) {
                    Text(folder.name)
                        .font(.headline)
                    Text(String(format: NSLocalizedString("drafts.folder.draft_count", comment: ""), draftManager.draftCount(for: folder)))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.vertical, 2)
        }
    }
}

// MARK: - FolderContentsView

struct FolderContentsView: View {
    @EnvironmentObject var draftManager: DraftManager
    let folder: DraftFolder

    @State private var draftToEdit: PaymentDraft?
    @State private var draftToShowQR: PaymentDraft?
    @State private var draftToMove: PaymentDraft?

    var draftsInFolder: [PaymentDraft] {
        draftManager.drafts.filter { $0.folderId == folder.id }
    }

    var body: some View {
        Group {
            if draftsInFolder.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "folder")
                        .font(.system(size: 80))
                        .foregroundColor(.gray.opacity(0.5))
                    Text(NSLocalizedString("drafts.empty.title", comment: ""))
                        .font(.title2)
                        .fontWeight(.semibold)
                    Text(NSLocalizedString("drafts.empty.subtitle", comment: ""))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
            } else {
                List {
                    ForEach(draftsInFolder) { draft in
                        DraftRow(draft: draft, folderName: nil)
                            .contentShape(Rectangle())
                            .onTapGesture { draftToEdit = draft }
                            .swipeActions(edge: .leading, allowsFullSwipe: false) {
                                Button {
                                    draftToMove = draft
                                } label: {
                                    Label(NSLocalizedString("drafts.swipe.move", comment: ""), systemImage: "folder")
                                }
                                .tint(.blue)
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    withAnimation { draftManager.deleteDraft(draft) }
                                } label: {
                                    Label(NSLocalizedString("drafts.swipe.delete", comment: ""), systemImage: "trash")
                                }
                                Button {
                                    draftToShowQR = draft
                                } label: {
                                    Label(NSLocalizedString("drafts.swipe.qrcode", comment: ""), systemImage: "qrcode")
                                }
                                .tint(Color(red: 0/255, green: 102/255, blue: 204/255))
                            }
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle(folder.name)
        .navigationBarTitleDisplayMode(.large)
        .sheet(item: $draftToEdit) { draft in
            NavigationView {
                EditDraftView(originalDraft: draft)
                    .environmentObject(draftManager)
            }
        }
        .sheet(item: $draftToShowQR) { draft in
            QRCodeView(draft: draft)
        }
        .sheet(item: $draftToMove) { draft in
            MoveDraftSheet(draft: draft)
                .environmentObject(draftManager)
        }
    }
}

// MARK: - MoveDraftSheet

struct MoveDraftSheet: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var draftManager: DraftManager
    let draft: PaymentDraft

    var body: some View {
        NavigationView {
            List {
                // No folder option
                Button(action: {
                    draftManager.moveDraft(draft, toFolder: nil)
                    dismiss()
                }) {
                    HStack {
                        Image(systemName: "tray")
                            .foregroundColor(.secondary)
                        Text(NSLocalizedString("drafts.move.no_folder", comment: ""))
                        Spacer()
                        if draft.folderId == nil {
                            Image(systemName: "checkmark")
                                .foregroundColor(Color(red: 0/255, green: 102/255, blue: 204/255))
                        }
                    }
                }
                .foregroundColor(.primary)

                // Folder options
                ForEach(draftManager.folders) { folder in
                    Button(action: {
                        draftManager.moveDraft(draft, toFolder: folder)
                        dismiss()
                    }) {
                        HStack {
                            Image(systemName: "folder.fill")
                                .foregroundColor(Color(red: 0/255, green: 102/255, blue: 204/255))
                            Text(folder.name)
                            Spacer()
                            if draft.folderId == folder.id {
                                Image(systemName: "checkmark")
                                    .foregroundColor(Color(red: 0/255, green: 102/255, blue: 204/255))
                            }
                        }
                    }
                    .foregroundColor(.primary)
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle(NSLocalizedString("drafts.move.title", comment: ""))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(NSLocalizedString("advanced.button.done", comment: "")) {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - DraftRow

struct DraftRow: View {
    let draft: PaymentDraft
    let folderName: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(draft.name)
                    .font(.headline)

                Spacer()

                if draft.hasAmount {
                    Text("\(draft.amount) EUR")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(Color(red: 0/255, green: 102/255, blue: 204/255))
                }
            }

            HStack {
                Image(systemName: "person")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(draft.beneficiaryName)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            HStack {
                Image(systemName: "creditcard")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(IBANValidator.format(draft.beneficiaryIBAN))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            if !draft.unstructuredRemittance.isEmpty {
                HStack {
                    Image(systemName: "text.alignleft")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(draft.unstructuredRemittance)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }

            HStack {
                Text(formatDate(draft.updatedAt))
                    .font(.caption2)
                    .foregroundColor(.secondary)

                if let name = folderName {
                    Spacer()
                    Label(name, systemImage: "folder")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        let relativeTime = formatter.localizedString(for: date, relativeTo: Date())
        return String(format: NSLocalizedString("drafts.row.updated", comment: ""), relativeTime)
    }
}

// MARK: - EditDraftView

struct EditDraftView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var draftManager: DraftManager

    let originalDraft: PaymentDraft
    @State private var draft: PaymentDraft
    @State private var showingQRCode = false
    @State private var showingAdvanced = false
    @State private var showingSaveAsNew = false
    @State private var newDraftName = ""
    @State private var ibanFormatted: String

    init(originalDraft: PaymentDraft) {
        self.originalDraft = originalDraft
        _draft = State(initialValue: originalDraft)
        _ibanFormatted = State(initialValue: originalDraft.beneficiaryIBAN)
    }

    var isIBANValid: Bool {
        IBANValidator.validate(draft.beneficiaryIBAN)
    }

    var canGenerateQR: Bool {
        !draft.beneficiaryName.isEmpty &&
        !draft.beneficiaryIBAN.isEmpty &&
        isIBANValid
    }

    var body: some View {
        Form {
            Section(NSLocalizedString("edit.section.name", comment: "")) {
                TextField(NSLocalizedString("edit.field.draft_name", comment: ""), text: $draft.name)
            }

            Section(NSLocalizedString("edit.section.details", comment: "")) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(NSLocalizedString("edit.field.iban", comment: ""))
                        .font(.caption)
                        .foregroundColor(.secondary)

                    HStack {
                        TextField(NSLocalizedString("edit.field.iban", comment: ""), text: $ibanFormatted)
                            .autocapitalization(.allCharacters)
                            .onChange(of: ibanFormatted) { newValue in
                                draft.beneficiaryIBAN = newValue
                            }

                        if !draft.beneficiaryIBAN.isEmpty {
                            Image(systemName: isIBANValid ? "checkmark.circle.fill" : "xmark.circle.fill")
                                .foregroundColor(isIBANValid ? .green : .red)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text(NSLocalizedString("edit.field.recipient", comment: ""))
                        .font(.caption)
                        .foregroundColor(.secondary)
                    TextField(NSLocalizedString("edit.field.recipient", comment: ""), text: $draft.beneficiaryName)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text(NSLocalizedString("edit.field.amount", comment: ""))
                        .font(.caption)
                        .foregroundColor(.secondary)
                    HStack {
                        TextField("0.00", text: $draft.amount)
                            .keyboardType(.decimalPad)
                        Text("EUR")
                            .foregroundColor(.secondary)
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text(NSLocalizedString("edit.field.reference", comment: ""))
                        .font(.caption)
                        .foregroundColor(.secondary)
                    TextField(NSLocalizedString("edit.field.reference", comment: ""), text: $draft.unstructuredRemittance)
                }
            }

            Section {
                Button(action: { showingAdvanced = true }) {
                    HStack {
                        Image(systemName: "gearshape")
                        Text(NSLocalizedString("edit.button.advanced", comment: ""))
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }

            Section {
                Button(action: { showingQRCode = true }) {
                    HStack {
                        Image(systemName: "qrcode")
                        Text(NSLocalizedString("edit.button.generate", comment: ""))
                    }
                    .frame(maxWidth: .infinity)
                }
                .disabled(!canGenerateQR)
            }
        }
        .navigationTitle(NSLocalizedString("edit.title", comment: ""))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(NSLocalizedString("edit.button.cancel", comment: "")) {
                    dismiss()
                }
            }

            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: {
                        draftManager.updateDraft(draft)
                        dismiss()
                        let generator = UINotificationFeedbackGenerator()
                        generator.notificationOccurred(.success)
                    }) {
                        Label(NSLocalizedString("edit.button.save", comment: ""), systemImage: "square.and.arrow.down")
                    }

                    Button(action: {
                        newDraftName = draft.name
                        showingSaveAsNew = true
                    }) {
                        Label(NSLocalizedString("edit.button.save_as_new", comment: ""), systemImage: "doc.badge.plus")
                    }
                } label: {
                    Text(NSLocalizedString("edit.button.save", comment: ""))
                        .fontWeight(.semibold)
                }
                .disabled(!canGenerateQR)
            }
        }
        .sheet(isPresented: $showingQRCode) {
            QRCodeView(draft: draft)
        }
        .sheet(isPresented: $showingAdvanced) {
            NavigationView {
                AdvancedPaymentView(draft: $draft)
            }
        }
        .alert(NSLocalizedString("edit.alert.save_new.title", comment: ""), isPresented: $showingSaveAsNew) {
            TextField(NSLocalizedString("edit.alert.save_new.placeholder", comment: ""), text: $newDraftName)
            Button(NSLocalizedString("simple.alert.save.cancel", comment: ""), role: .cancel) { }
            Button(NSLocalizedString("simple.alert.save.confirm", comment: "")) {
                var newDraft = draft
                newDraft.id = UUID()
                newDraft.name = newDraftName.isEmpty ? draft.name : newDraftName
                draftManager.addDraft(newDraft)
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.success)
            }
        } message: {
            Text(NSLocalizedString("edit.alert.save_new.message", comment: ""))
        }
    }
}

// MARK: - Previews

struct DraftsListView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            DraftsListView()
                .environmentObject(DraftManager())
        }
    }
}
