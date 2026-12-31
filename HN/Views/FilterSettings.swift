import SwiftUI

struct BlockedPeopleView: View {
    @Binding var filter: ContentFilter

    var body: some View {
        List {
            ForEach(filter.blockedAuthors, id: \.self) { author in
                Text(author).appFont(.body)
            }
            .onDelete { offsets in
                for author in offsets.map({ filter.blockedAuthors[$0] }) { filter.unblock(author) }
            }
        }
        .overlay {
            if filter.blockedAuthors.isEmpty {
                ContentUnavailableView {
                    Label("No one is blocked", systemImage: "person.slash")
                        .appFont(.title2, weight: .bold)
                } description: {
                    Text("Touch and hold a story or comment to block the person who posted it.")
                        .appFont(.body)
                }
            }
        }
        .appTitle(Text("Blocked people"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { EditButton().disabled(filter.blockedAuthors.isEmpty) }
    }
}

struct MutedWordsView: View {
    @Binding var filter: ContentFilter

    @State private var draft = ""

    var body: some View {
        List {
            Section {
                TextField("Add a word or phrase", text: $draft)
                    .appFont(.body)
                    .textInputAutocapitalization(.never)
                    .submitLabel(.done)
                    .onSubmit(add)
            } footer: {
                Text("Stories and comments that contain these words are hidden. Saved stories always stay.")
                    .appFont(.footnote)
            }
            Section {
                ForEach(filter.mutedWords, id: \.self) { word in
                    Text(word).appFont(.body)
                }
                .onDelete { offsets in
                    for word in offsets.map({ filter.mutedWords[$0] }) { filter.unmute(word) }
                }
            }
        }
        .appTitle(Text("Muted words"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { EditButton().disabled(filter.mutedWords.isEmpty) }
    }

    private func add() {
        withAnimation { filter.mute(draft) }
        draft = ""
    }
}

#Preview {
    @Previewable @State var filter = ContentFilter()
    NavigationStack { MutedWordsView(filter: $filter) }
        .preferredColorScheme(.dark)
}
