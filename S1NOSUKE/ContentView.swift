import SwiftUI
import UIKit
import UniformTypeIdentifiers
import ZIPFoundation

struct ContentView: View {
    private let fm = FileManager.default

    @State private var folder = FileManager.default.urls(
        for: .documentDirectory,
        in: .userDomainMask
    )[0]

    @State private var files: [URL] = []
    @State private var search = ""
    @State private var importing = false
    @State private var applications = false
    @State private var clipboard: URL?
    @State private var cutting = false
    @State private var message = ""
    @State private var alert = false

    var body: some View {
        NavigationView {
            VStack {
                HStack {
                    Button {
                        importing = true
                    } label: {
                        Label("Importar", systemImage: "folder.badge.plus")
                    }

                    Spacer()

                    Button {
                        applications = true
                    } label: {
                        Label("Apps", systemImage: "square.grid.2x2")
                    }
                }
                .padding()

                Text(folder.path)
                    .font(.caption2)

                TextField("Buscar archivos", text: $search)
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal)

                List {
                    Button {
                        folder = folder.deletingLastPathComponent()
                        reload()
                    } label: {
                        Label("Volver", systemImage: "arrow.up")
                    }

                    ForEach(files.filter {
                        search.isEmpty ||
                        $0.lastPathComponent.localizedCaseInsensitiveContains(search)
                    }, id: \.self) { file in
                        Button {
                            if isFolder(file) {
                                folder = file
                                reload()
                            } else if file.pathExtension.lowercased() == "zip" {
                                extract(file)
                            } else {
                                notify(file.lastPathComponent)
                            }
                        } label: {
                            Label(
                                file.lastPathComponent,
                                systemImage: isFolder(file)
                                    ? "folder.fill"
                                    : "doc.fill"
                            )
                        }
                        .contextMenu {
                            Button("Copiar") {
                                clipboard = file
                                cutting = false
                            }

                            Button("Cortar") {
                                clipboard = file
                                cutting = true
                            }

                            if file.pathExtension.lowercased() == "zip" {
                                Button("Extraer aquí") {
                                    extract(file)
                                }
                            }

                            Button("Eliminar", role: .destructive) {
                                do {
                                    try fm.removeItem(at: file)
                                    reload()
                                } catch {
                                    notify(error.localizedDescription)
                                }
                            }
                        }
                    }
                }

                HStack {
                    Button {
                        paste()
                    } label: {
                        Label("Pegar", systemImage: "clipboard")
                    }
                    .disabled(clipboard == nil)

                    Spacer()

                    Button {
                        reload()
                    } label: {
                        Label("Actualizar", systemImage: "arrow.clockwise")
                    }
                }
                .padding()
            }
            .navigationTitle("S1NOSUKE XIT7")
            .onAppear {
                reload()
            }
            .fileImporter(
                isPresented: $importing,
                allowedContentTypes: [.item],
                allowsMultipleSelection: true
            ) { result in
                do {
                    for source in try result.get() {
                        let access = source.startAccessingSecurityScopedResource()
                        defer {
                            if access {
                                source.stopAccessingSecurityScopedResource()
                            }
                        }

                        let destination = folder.appendingPathComponent(
                            source.lastPathComponent
                        )

                        try fm.copyItem(at: source, to: destination)
                    }

                    reload()
                    notify("Archivos importados correctamente")
                } catch {
                    reload()
                    notify(error.localizedDescription)
                }
            }
            .sheet(isPresented: $applications) {
                NavigationView {
                    List {
                        Section(header: Text("Documentos disponibles")) {
                            Button {
                                folder = fm.urls(
                                    for: .documentDirectory,
                                    in: .userDomainMask
                                )[0]
                                applications = false
                                reload()
                            } label: {
                                Label(
                                    "S1NOSUKE XIT7",
                                    systemImage: "folder.fill"
                                )
                            }

                            Button {
                                applications = false
                                DispatchQueue.main.asyncAfter(
                                    deadline: .now() + 0.5
                                ) {
                                    importing = true
                                }
                            } label: {
                                Label(
                                    "Explorar archivos del iPhone",
                                    systemImage: "iphone"
                                )
                            }
                        }

                        Section(header: Text("Aplicaciones externas")) {
                            Text("El acceso depende de los permisos de iOS y de las carpetas compartidas por cada aplicación.")
                                .font(.footnote)
                        }
                    }
                    .navigationTitle("Aplicaciones")
                    .toolbar {
                        Button("Cerrar") {
                            applications = false
                        }
                    }
                }
            }
            .alert("S1NOSUKE XIT7", isPresented: $alert) {
                Button("Aceptar", role: .cancel) {}
            } message: {
                Text(message)
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private func isFolder(_ url: URL) -> Bool {
        var directory: ObjCBool = false
        fm.fileExists(
            atPath: url.path,
            isDirectory: &directory
        )
        return directory.boolValue
    }

    private func reload() {
        do {
            files = try fm.contentsOfDirectory(
                at: folder,
                includingPropertiesForKeys: nil
            ).sorted {
                $0.lastPathComponent < $1.lastPathComponent
            }
        } catch {
            files = []
            notify(error.localizedDescription)
        }
    }

    private func extract(_ file: URL) {
        do {
            let destination = folder.appendingPathComponent(
                file.deletingPathExtension().lastPathComponent
            )

            try fm.createDirectory(
                at: destination,
                withIntermediateDirectories: false
            )

            try fm.unzipItem(at: file, to: destination)
            reload()
            notify("ZIP extraído correctamente")
        } catch {
            reload()
            notify(error.localizedDescription)
        }
    }

    private func paste() {
        guard let source = clipboard else { return }

        let destination = folder.appendingPathComponent(
            source.lastPathComponent
        )

        do {
            if cutting {
                try fm.moveItem(at: source, to: destination)
                clipboard = nil
            } else {
                try fm.copyItem(at: source, to: destination)
            }

            reload()
            notify("Archivo pegado correctamente")
        } catch {
            notify(error.localizedDescription)
        }
    }

    private func notify(_ text: String) {
        message = text
        alert = true
    }
}
