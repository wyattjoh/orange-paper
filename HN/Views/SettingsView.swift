import SwiftUI

struct SettingsView: View {
    @Binding var tint: AppTint
    @Binding var font: AppFont
    @Binding var hasPaperGrain: Bool
    @Binding var articleMode: ArticleMode

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 64))], spacing: 16) {
                        ForEach(AppTint.allCases) { option in
                            TintSwatch(option: option, isSelected: option == tint) {
                                withAnimation(.smooth) { tint = option }
                            }
                        }
                    }
                    .padding(.vertical, 8)
                } header: {
                    Text("Tint").appFont(.headline, weight: .semibold)
                }
                Picker(selection: $font.animation(.smooth)) {
                    ForEach(AppFont.allCases) { option in
                        Text(option.title)
                            .font(option.font(.body, weight: .regular))
                    }
                } label: {
                    Text("Font").appFont(.headline, weight: .semibold)
                }
                .pickerStyle(.inline)
                Toggle(isOn: $hasPaperGrain.animation(.smooth)) {
                    Text("Paper grain").appFont(.body)
                }
                Picker(selection: $articleMode) {
                    ForEach(ArticleMode.allCases) { option in
                        Text(option.title)
                            .appFont(.body)
                    }
                } label: {
                    Text("Open articles in").appFont(.headline, weight: .semibold)
                }
                .pickerStyle(.inline)
                Section {
                    NavigationLink {
                        FontLicenseView()
                    } label: {
                        LabeledContent {
                            Text("SIL Open Font License").appFont(.subheadline)
                        } label: {
                            Text("Paper Mono").appFont(.body)
                        }
                    }
                } header: {
                    Text("Licenses").appFont(.headline, weight: .semibold)
                }
            }
            .appTitle(Text("Settings"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", systemImage: "checkmark") { dismiss() }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: tint)
        .sensoryFeedback(.selection, trigger: font)
    }
}

private struct TintSwatch: View {
    let option: AppTint
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Circle()
                    .fill(option.color)
                    .frame(width: 40, height: 40)
                    .padding(4)
                    .overlay {
                        Circle()
                            .strokeBorder(option.color, lineWidth: 2)
                            .opacity(isSelected ? 1 : 0)
                            .scaleEffect(isSelected ? 1 : 0.8)
                    }
                Text(option.title)
                    .appFont(.caption)
                    .foregroundStyle(isSelected ? .primary : .secondary)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    @Previewable @State var tint = AppTint.orange
    @Previewable @State var font = AppFont.sans
    @Previewable @State var hasPaperGrain = true
    @Previewable @State var articleMode = ArticleMode.reader
    SettingsView(tint: $tint, font: $font, hasPaperGrain: $hasPaperGrain, articleMode: $articleMode)
        .tint(tint.color)
        .preferredColorScheme(.dark)
}
