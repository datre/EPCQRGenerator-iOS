//
//  AdvancedPaymentView.swift
//  EPCQRGenerator
//
//  Created by Claude
//

import SwiftUI

struct AdvancedPaymentView: View {
    @Environment(\.dismiss) var dismiss
    @Binding var draft: PaymentDraft
    
    var body: some View {
        Form {
            Section {
                InfoRow(
                    label: NSLocalizedString("advanced.field.servicetag", comment: ""),
                    value: $draft.serviceTag,
                    info: NSLocalizedString("advanced.field.servicetag.info", comment: ""),
                    isReadOnly: true
                )
                
                InfoRow(
                    label: NSLocalizedString("advanced.field.version", comment: ""),
                    value: $draft.version,
                    info: NSLocalizedString("advanced.field.version.info", comment: ""),
                    isReadOnly: true
                )
                
                InfoRow(
                    label: NSLocalizedString("advanced.field.charset", comment: ""),
                    value: $draft.characterSet,
                    info: NSLocalizedString("advanced.field.charset.info", comment: ""),
                    isReadOnly: true
                )
                
                InfoRow(
                    label: NSLocalizedString("advanced.field.identification", comment: ""),
                    value: $draft.identification,
                    info: NSLocalizedString("advanced.field.identification.info", comment: ""),
                    isReadOnly: true
                )
            } header: {
                Text(NSLocalizedString("advanced.section.technical", comment: ""))
            } footer: {
                Text(NSLocalizedString("advanced.section.technical.footer", comment: ""))
                    .font(.caption)
            }
            
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(NSLocalizedString("advanced.field.bic", comment: ""))
                        Spacer()
                        InfoButton(info: NSLocalizedString("advanced.field.bic.info", comment: ""))
                    }
                    TextField("DEUTDEFFXXX", text: $draft.bic)
                        .textFieldStyle(.roundedBorder)
                        .autocapitalization(.allCharacters)
                }
            } header: {
                Text(NSLocalizedString("advanced.section.bank", comment: ""))
            }
            
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(NSLocalizedString("advanced.field.purpose_code", comment: ""))
                        Spacer()
                        InfoButton(info: NSLocalizedString("advanced.field.purpose_code.info", comment: ""))
                    }
                    TextField("SALA", text: $draft.purpose)
                        .textFieldStyle(.roundedBorder)
                        .autocapitalization(.allCharacters)
                        .onChange(of: draft.purpose) { newValue in
                            draft.purpose = String(newValue.prefix(4))
                        }
                    
                    if !draft.purpose.isEmpty {
                        Text(String(format: NSLocalizedString("advanced.chars_count", comment: ""), draft.purpose.count, 4))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            } header: {
                Text(NSLocalizedString("advanced.section.purpose", comment: ""))
            }
            
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(NSLocalizedString("advanced.field.structured_ref", comment: ""))
                        Spacer()
                        InfoButton(info: NSLocalizedString("advanced.field.structured_ref.info", comment: ""))
                    }
                    TextField("RF18539007547034", text: $draft.structuredReference)
                        .textFieldStyle(.roundedBorder)
                        .onChange(of: draft.structuredReference) { newValue in
                            draft.structuredReference = String(newValue.prefix(35))
                        }
                    
                    if !draft.structuredReference.isEmpty {
                        Text(String(format: NSLocalizedString("advanced.chars_count", comment: ""), draft.structuredReference.count, 35))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(NSLocalizedString("advanced.field.unstructured", comment: ""))
                        Spacer()
                        InfoButton(info: NSLocalizedString("advanced.field.unstructured.info", comment: ""))
                    }
                    TextField(NSLocalizedString("simple.field.reference.placeholder", comment: ""), text: $draft.unstructuredRemittance)
                        .textFieldStyle(.roundedBorder)
                        .onChange(of: draft.unstructuredRemittance) { newValue in
                            draft.unstructuredRemittance = String(newValue.prefix(140))
                        }
                    
                    if !draft.unstructuredRemittance.isEmpty {
                        Text(String(format: NSLocalizedString("advanced.chars_count", comment: ""), draft.unstructuredRemittance.count, 140))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            } header: {
                Text(NSLocalizedString("advanced.section.references", comment: ""))
            } footer: {
                Text(NSLocalizedString("advanced.section.references.footer", comment: ""))
                    .font(.caption)
            }
            
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(NSLocalizedString("advanced.field.beneficiary_info", comment: ""))
                        Spacer()
                        InfoButton(info: NSLocalizedString("advanced.field.beneficiary_info.info", comment: ""))
                    }
                    TextField(NSLocalizedString("advanced.field.beneficiary_info.placeholder", comment: ""), text: $draft.information)
                        .textFieldStyle(.roundedBorder)
                        .onChange(of: draft.information) { newValue in
                            draft.information = String(newValue.prefix(70))
                        }
                    
                    if !draft.information.isEmpty {
                        Text(String(format: NSLocalizedString("advanced.chars_count", comment: ""), draft.information.count, 70))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            } header: {
                Text(NSLocalizedString("advanced.section.additional", comment: ""))
            }
        }
        .navigationTitle(NSLocalizedString("advanced.title", comment: ""))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(NSLocalizedString("advanced.button.done", comment: "")) {
                    dismiss()
                }
                .fontWeight(.semibold)
            }
        }
    }
}

struct InfoRow: View {
    let label: String
    @Binding var value: String
    let info: String
    var isReadOnly: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(label)
                Spacer()
                InfoButton(info: info)
            }
            
            if isReadOnly {
                Text(value)
                    .foregroundColor(.secondary)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(UIColor.tertiarySystemGroupedBackground))
                    .cornerRadius(8)
            } else {
                TextField(label, text: $value)
                    .textFieldStyle(.roundedBorder)
            }
        }
    }
}

struct InfoButton: View {
    let info: String
    @State private var showingInfo = false
    
    var body: some View {
        Button(action: {
            showingInfo = true
        }) {
            Image(systemName: "info.circle")
                .foregroundColor(Color(red: 0/255, green: 102/255, blue: 204/255))
        }
        .buttonStyle(BorderlessButtonStyle())
        .alert(NSLocalizedString("advanced.info.title", comment: ""), isPresented: $showingInfo) {
            Button(NSLocalizedString("advanced.info.ok", comment: "")) { }
        } message: {
            Text(info)
        }
    }
}

struct AdvancedPaymentView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            AdvancedPaymentView(draft: .constant(PaymentDraft()))
        }
    }
}
