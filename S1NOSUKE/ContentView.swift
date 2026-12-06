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

                Text("S1NOSUKE")
                    .font(.largeTitle)
                    .bold()

                Button {
                    showImporter = true
                } label: {
                    Label("Importar archivo",
                          systemImage: "plus.circle.fill")
                        .padding()
                        .foregroundColor(.white)
                        .background(Color.blue)
                        .cornerRadius(12)
                }

                List {
                    ForEach(files, id: \.self) { file in
                        Button {
                            shareFile(file)
                        } label: {
                            Label(file.lastPathComponent,
                                  systemImage: "doc.fill")
                        }
                    }
                    .onDelete(perform: deleteFiles)
                }
            }
            .navigationTitle("Mis archivos")
            .fileImporter(
                isPresented: $showImporter,
                allowedContentTypes: [.item],
                allowsMultipleSelection: true
            ) { result in
                do {
                    let urls = try result.get()

                    for url in urls {
                        let access = url.startAccessingSecurityScopedResource()
                        defer {
                            if access {
                                url.stopAccessingSecurityScopedResource()
                            }
                        }

                        let destination = folder
                            .appendingPathComponent(url.lastPathComponent)

                        if !FileManager.default.fileExists(
                            atPath: destination.path
                        ) {
                            try FileManager.default.copyItem(
                                at: url,
                                to: destination
                            )
                        }
                    }

                    loadFiles()
                    message = "Archivos importados correctamente"
                    showAlert = true
                } catch {
                    message = error.localizedDescription
                    showAlert = true
                    loadFiles()
                }
            }
            .alert("S1NOSUKE", isPresented: $showAlert) {
                Button("Aceptar", role: .cancel) {}
            } message: {
                Text(message)
            }
            .onAppear {
                loadFiles()
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private func loadFiles() {
        files = (try? FileManager.default.contentsOfDirectory(
            at: folder,
            includingPropertiesForKeys: nil
        )) ?? []
    }

    private func deleteFiles(at offsets: IndexSet) {
        for index in offsets {
            try? FileManager.default.removeItem(at: files[index])
        }
        loadFiles()
    }

    private func shareFile(_ url: URL) {
        let controller = UIActivityViewController(
            activityItems: [url],
            applicationActivities: nil
        )

        if let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive }),
           let root = scene.windows.first(where: { $0.isKeyWindow })?.rootViewController {

            if let popover = controller.popoverPresentationController {
                popover.sourceView = root.view
                popover.sourceRect = CGRect(
                    x: root.view.bounds.midX,
                    y: root.view.bounds.midY,
                    width: 1,
                    height: 1
                )
            }

            root.present(controller, animated: true)
        }
    }
}
