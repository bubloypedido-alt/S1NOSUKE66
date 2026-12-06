
import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @State private var showImporter = false
    @State private var files: [URL] = []
    @State private var message = ""
    @State private var showAlert = false

    private var folder: URL {
        FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0]
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Image(systemName: "folder.fill")
                    .font(.system(size: 65))
                    .foregroundColor(.blue)

                Text("S1NOSUKE XIT7")
                    .font(.largeTitle)
                    .bold()

                Button("📂 Importar archivo") {
                    showImporter = true
                }
                .buttonStyle(.borderedProminent)

                List {
                    ForEach(files, id: \.self) { file in
                        HStack {
                            Image(systemName: "doc.fill")
                            Text(file.lastPathComponent)
                        }
                    }
                    .onDelete(perform: deleteFiles)
                }
            }
            .navigationTitle("Mis archivos")
            .onAppear(perform: loadFiles)
            .fileImporter(
                isPresented: $showImporter,
                allowedContentTypes: [.item],
                allowsMultipleSelection: true
            ) { result in
                switch result {
                case .success(let urls):
                    for url in urls {
                        importFile(url)
                    }
                    loadFiles()

                case .failure(let error):
                    message = error.localizedDescription
                    showAlert = true
                }
            }
            .alert("S1NOSUKE", isPresented: $showAlert) {
                Button("Aceptar", role: .cancel) {}
            } message: {
                Text(message)
            }
        }
    }

    private func importFile(_ url: URL) {
        let access = url.startAccessingSecurityScopedResource()
        defer {
            if access {
                url.stopAccessingSecurityScopedResource()
            }
        }

        let destination = folder.appendingPathComponent(
            url.lastPathComponent
        )

        do {
            if FileManager.default.fileExists(
                atPath: destination.path
            ) {
                try FileManager.default.removeItem(
                    at: destination
                )
            }

            try FileManager.default.copyItem(
                at: url,
                to: destination
            )

            message = "Archivo importado correctamente"
            showAlert = true

        } catch {
            message = "Error: \(error.localizedDescription)"
            showAlert = true
        }
    }

    private func loadFiles() {
        files = (try? FileManager.default.contentsOfDirectory(
            at: folder,
            includingPropertiesForKeys: nil
        )) ?? []
    }

    private func deleteFiles(at offsets: IndexSet) {
        for index in offsets {
            try? FileManager.default.removeItem(
                at: files[index]
            )
        }
        loadFiles()
    }
}

