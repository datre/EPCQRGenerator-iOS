//
//  SimplePaymentView.swift
//  EPCQRGenerator
//
//  Created by Claude
//

import SwiftUI
import PhotosUI

struct SimplePaymentView: View {
    @EnvironmentObject var draftManager: DraftManager
    @State private var draft = PaymentDraft()
    @State private var showingQRCode = false
    @State private var showingAdvanced = false
    @State private var showingSaveDraft = false
    @State private var draftName = ""
    @State private var ibanFormatted = ""
    @State private var showingImagePicker = false
    @State private var importErrorMessage: String?
    @State private var showingImportError = false
    
    var isIBANValid: Bool {
        IBANValidator.validate(draft.beneficiaryIBAN)
    }
    
    var canGenerateQR: Bool {
        !draft.beneficiaryName.isEmpty && 
        !draft.beneficiaryIBAN.isEmpty && 
        isIBANValid
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 8) {
                    Image(systemName: "qrcode.viewfinder")
                        .font(.system(size: 60))
                        .foregroundColor(Color(red: 0/255, green: 102/255, blue: 204/255))
                    
                    Text("EPC QR Code Generator")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text(NSLocalizedString("simple.header.subtitle", comment: ""))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.top)
                
                // Form Card
                VStack(alignment: .leading, spacing: 20) {
                    // IBAN Field
                    VStack(alignment: .leading, spacing: 8) {
                        Label(NSLocalizedString("simple.field.iban", comment: ""), systemImage: "creditcard")
                            .font(.headline)
                        
                        HStack {
                            TextField(NSLocalizedString("simple.field.iban.placeholder", comment: ""), text: $ibanFormatted)
                                .textFieldStyle(RoundedTextFieldStyle())
                                .keyboardType(.asciiCapable)
                                .autocapitalization(.allCharacters)
                                .onChange(of: ibanFormatted) { newValue in
                                    draft.beneficiaryIBAN = newValue
                                }
                            
                            if !draft.beneficiaryIBAN.isEmpty {
                                Image(systemName: isIBANValid ? "checkmark.circle.fill" : "xmark.circle.fill")
                                    .foregroundColor(isIBANValid ? .green : .red)
                                    .transition(.scale)
                            }
                        }
                        
                        if !draft.beneficiaryIBAN.isEmpty && !isIBANValid {
                            Text(NSLocalizedString("simple.field.iban.invalid", comment: ""))
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }
                    
                    // Beneficiary Name
                    VStack(alignment: .leading, spacing: 8) {
                        Label(NSLocalizedString("simple.field.recipient", comment: ""), systemImage: "person")
                            .font(.headline)
                        
                        TextField(NSLocalizedString("simple.field.recipient.placeholder", comment: ""), text: $draft.beneficiaryName)
                            .textFieldStyle(RoundedTextFieldStyle())
                    }
                    
                    // Amount
                    VStack(alignment: .leading, spacing: 8) {
                        Label(NSLocalizedString("simple.field.amount", comment: ""), systemImage: "eurosign.circle")
                            .font(.headline)
                        
                        HStack {
                            TextField("0.00", text: $draft.amount)
                                .textFieldStyle(RoundedTextFieldStyle())
                                .keyboardType(.decimalPad)
                            
                            Text("EUR")
                                .foregroundColor(.secondary)
                                .padding(.trailing, 8)
                        }
                    }
                    
                    // Remittance/Purpose
                    VStack(alignment: .leading, spacing: 8) {
                        Label(NSLocalizedString("simple.field.reference", comment: ""), systemImage: "text.alignleft")
                            .font(.headline)
                        
                        TextField(NSLocalizedString("simple.field.reference.placeholder", comment: ""), text: $draft.unstructuredRemittance)
                            .textFieldStyle(RoundedTextFieldStyle())
                    }
                }
                .padding()
                .background(Color(UIColor.secondarySystemGroupedBackground))
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
                .padding(.horizontal)
                
                // Action Buttons
                VStack(spacing: 12) {
                    Button(action: {
                        showingQRCode = true
                    }) {
                        HStack {
                            Image(systemName: "qrcode")
                            Text(NSLocalizedString("simple.button.generate", comment: ""))
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(canGenerateQR ? Color(red: 0/255, green: 102/255, blue: 204/255) : Color.gray.opacity(0.3))
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .disabled(!canGenerateQR)

                    Button(action: {
                        showingImagePicker = true
                    }) {
                        HStack {
                            Image(systemName: "qrcode.viewfinder")
                            Text(NSLocalizedString("import.button.hint", comment: ""))
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(UIColor.tertiarySystemGroupedBackground))
                        .foregroundColor(Color(red: 0/255, green: 102/255, blue: 204/255))
                        .cornerRadius(12)
                    }

                    HStack(spacing: 12) {
                        Button(action: {
                            showingAdvanced = true
                        }) {
                            HStack {
                                Image(systemName: "gearshape")
                                Text(NSLocalizedString("simple.button.advanced", comment: ""))
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(UIColor.tertiarySystemGroupedBackground))
                            .foregroundColor(Color(red: 0/255, green: 102/255, blue: 204/255))
                            .cornerRadius(12)
                        }

                        Button(action: {
                            showingSaveDraft = true
                        }) {
                            HStack {
                                Image(systemName: "square.and.arrow.down")
                                Text(NSLocalizedString("simple.button.save", comment: ""))
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(UIColor.tertiarySystemGroupedBackground))
                            .foregroundColor(Color(red: 0/255, green: 102/255, blue: 204/255))
                            .cornerRadius(12)
                        }
                        .disabled(!canGenerateQR)
                    }
                }
                .padding(.horizontal)
                
                Spacer(minLength: 40)
            }
        }
        .background(Color(UIColor.systemGroupedBackground))
        .navigationTitle(NSLocalizedString("simple.title", comment: ""))
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingQRCode) {
            QRCodeView(draft: draft)
        }
        .sheet(isPresented: $showingAdvanced) {
            NavigationView {
                AdvancedPaymentView(draft: $draft)
            }
        }
        .sheet(isPresented: $showingImagePicker) {
            QRImagePicker { image in
                handleImportedImage(image)
            }
        }
        .alert(NSLocalizedString("import.error.title", comment: ""), isPresented: $showingImportError) {
            Button(NSLocalizedString("advanced.info.ok", comment: "")) { }
        } message: {
            Text(importErrorMessage ?? "")
        }
        .alert(NSLocalizedString("simple.alert.save.title", comment: ""), isPresented: $showingSaveDraft) {
            TextField(NSLocalizedString("simple.alert.save.placeholder", comment: ""), text: $draftName)
            Button(NSLocalizedString("simple.alert.save.cancel", comment: ""), role: .cancel) { }
            Button(NSLocalizedString("simple.alert.save.confirm", comment: "")) {
                var draftToSave = draft
                let defaultName = String(format: NSLocalizedString("simple.draft.default_name", comment: ""), draft.beneficiaryName)
                draftToSave.name = draftName.isEmpty ? defaultName : draftName
                draftManager.addDraft(draftToSave)
                draftName = ""

                // Show success feedback
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.success)
            }
        } message: {
            Text(NSLocalizedString("simple.alert.save.message", comment: ""))
        }
    }

    // MARK: - Import helper

    private func handleImportedImage(_ image: UIImage) {
        guard let payload = EPCQRCodeGenerator.decodeQRFromImage(image) else {
            importErrorMessage = NSLocalizedString("import.error.no_qr", comment: "")
            showingImportError = true
            return
        }
        guard let parsed = EPCQRCodeGenerator.parseEPCString(payload) else {
            importErrorMessage = NSLocalizedString("import.error.not_epc", comment: "")
            showingImportError = true
            return
        }
        draft = parsed
        ibanFormatted = parsed.beneficiaryIBAN
    }
}

// MARK: - QR Image Picker

struct QRImagePicker: UIViewControllerRepresentable {
    let onImagePicked: (UIImage) -> Void

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration()
        config.filter = .images
        config.selectionLimit = 1
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: QRImagePicker
        init(_ parent: QRImagePicker) { self.parent = parent }

        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            picker.dismiss(animated: true)
            guard let result = results.first else { return }
            result.itemProvider.loadObject(ofClass: UIImage.self) { object, _ in
                DispatchQueue.main.async {
                    if let image = object as? UIImage {
                        self.parent.onImagePicked(image)
                    }
                }
            }
        }
    }
}

// Custom TextField Style
struct RoundedTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding()
            .background(Color(UIColor.tertiarySystemGroupedBackground))
            .cornerRadius(10)
    }
}

struct SimplePaymentView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            SimplePaymentView()
                .environmentObject(DraftManager())
        }
    }
}
