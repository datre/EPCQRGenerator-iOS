//
//  DraftsListView.swift
//  EPCQRGenerator
//
//  Created by Claude
//

import SwiftUI

struct DraftsListView: View {
    @EnvironmentObject var draftManager: DraftManager
    @State private var draftToEdit: PaymentDraft?
    @State private var draftToShowQR: PaymentDraft?
    
    var body: some View {
        ZStack {
            if draftManager.drafts.isEmpty {
                // Empty State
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
                    ForEach(draftManager.drafts) { draft in
                        DraftRow(draft: draft)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                draftToEdit = draft
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    withAnimation {
                                        draftManager.deleteDraft(draft)
                                    }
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
                    .onDelete { indexSet in
                        withAnimation {
                            draftManager.deleteDrafts(at: indexSet)
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle(NSLocalizedString("drafts.title", comment: ""))
        .sheet(item: $draftToEdit) { draft in
            NavigationView {
                EditDraftView(originalDraft: draft)
                    .environmentObject(draftManager)
            }
        }
        .sheet(item: $draftToShowQR) { draft in
            QRCodeView(draft: draft)
        }
    }
}

struct DraftRow: View {
    let draft: PaymentDraft
    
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
            
            Text(formatDate(draft.updatedAt))
                .font(.caption2)
                .foregroundColor(.secondary)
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
                Button(action: {
                    showingAdvanced = true
                }) {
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
                Button(action: {
                    showingQRCode = true
                }) {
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

struct DraftsListView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            DraftsListView()
                .environmentObject(DraftManager())
        }
    }
}
