import SwiftUI

struct ContentView: View {
    @State private var showImporter = false
    @State private var files: [String] = []

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Image(systemName: "folder.fill")
                    .font(.system(size: 65))
                    .foregroundColor(.red)

                Text("S1NOSUKE XIT7")
                    .font(.largeTitle)
                    .fontWeight(.black)
                    .foregroundColor(.red)

                Text("File Manager | iOS 15+")
                    .foregroundColor(.gray)

                Button {
                    showImporter = true
                } label: {
                    Label("Importar archivos",
                          systemImage: "folder.badge.plus")
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.red)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }

                List(files, id: \.self) { file in
                    Label(file, systemImage: "doc")
                }

                Text("Version 1.0.0")
                    .foregroundColor(.gray)
            }
            .padding()
            .background(Color.black.ignoresSafeArea())
            .navigationTitle("Archivos")
            .preferredColorScheme(.dark)
            .fileImporter(
                isPresented: $showImporter,
                allowedContentTypes: [.item],
                allowsMultipleSelection: true
            ) { result in
                if case .success(let urls) = result {
                    files.append(contentsOf:
                        urls.map { $0.lastPathComponent })
                }
            }
        }
    }
}
