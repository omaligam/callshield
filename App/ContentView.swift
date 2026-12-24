import SwiftUI
import CallKit

struct ContentView: View {
    private let extensionID = "com.omaligam.CallShield.CallDirectory"

    @State private var numbers: [Int64] = NumberStore.load()
    @State private var input = ""
    @State private var status = ""

    var body: some View {
        NavigationView {
            List {
                Section {
                    TextEditor(text: $input)
                        .frame(minHeight: 100)
                    Button("Agregar números") { addMany() }
                        .disabled(input.isEmpty)
                } header: {
                    Text("Pega uno o varios números")
                } footer: {
                    Text("Un número por línea. Puedes copiarlos desde Recientes o desde tus correos.")
                }

                Section("Bloqueados (\(numbers.count))") {
                    ForEach(numbers, id: \.self) { n in
                        Text(NumberStore.display(n))
                    }
                    .onDelete(perform: delete)
                }

                Section {
                    Button("Aplicar bloqueo en el iPhone") { reload() }
                    if !status.isEmpty {
                        Text(status).font(.footnote)
                    }
                } footer: {
                    Text("Después de aplicar, activa CallShield en Ajustes > Teléfono > Bloqueo e identificación de llamadas.")
                }
            }
            .navigationTitle("CallShield")
        }
    }

    private func addMany() {
        let parsed = NumberStore.parseMany(input)
        guard !parsed.isEmpty else {
            status = "No encontré números válidos. Usa al menos 10 dígitos por línea."
            return
        }
        let new = Set(parsed).subtracting(numbers)
        numbers = Array(Set(numbers).union(new)).sorted()
        NumberStore.save(numbers)
        status = "Agregados \(new.count) números nuevos (\(parsed.count - new.count) ya estaban). Aplica el bloqueo para activarlos."
        input = ""
    }

    private func delete(at offsets: IndexSet) {
        numbers.remove(atOffsets: offsets)
        NumberStore.save(numbers)
        status = "Eliminado. Aplica el bloqueo para actualizar."
    }

    private func reload() {
        CXCallDirectoryManager.sharedInstance.reloadExtension(withIdentifier: extensionID) { error in
            DispatchQueue.main.async {
                if let error {
                    status = "Error: \(error.localizedDescription)"
                } else {
                    status = "Bloqueo actualizado con \(numbers.count) números."
                }
            }
        }
    }
}
