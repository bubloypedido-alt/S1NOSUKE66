import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @State private var showImporter = false
    @State private var files: [String] = []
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
                    Label(file, systemImage: "doc.fill")
                }

                Text("Version 2.0.0")
                    .foregroundColor(.gray)
            }
            .padding()
            .onAppear {
                loadFiles()
            }
            .fileImporter(
                isPresented: $showImporter,
                allowsMultipleSelection: false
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

                        var destination = folder.appendingPathComponent(
                            url.lastPathComponent
                        )

                        if FileManager.default.fileExists(
                            atPath: destination.path
                        ) {
                            destination = folder.appendingPathComponent(
                                UUID().uuidString + "_" + url.lastPathComponent
                            )
                        }

                        try FileManager.default.copyItem(
                            at: url,
                            to: destination
                        )
                    }

                    message = "Archivos importados correctamente."
                } catch {
                    message = error.localizedDescription
                }

                loadFiles()
                showAlert = true
            }
            .alert("S1NOSUKE XIT7", isPresented: $showAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(message)
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    func loadFiles() {
        files = (try? FileManager.default.contentsOfDirectory(
            atPath: folder.path
        ))?.sorted() ?? []
    }
}
