import SwiftUI
//import FamilyControls
//import DeviceActivity

@available(iOS 15.0, *)
struct ScreenTimeRootView: View {

    let onSubmit: ([String: Any]) -> Void
    let onCancel: () -> Void

    let categories = [
        "Social",
        "Games",
        "Entertainment",
        "Creativity",
        "Education",
        "Health & Fitness",
        "Information & Reading",
        "Productivity & Finance",
        "Shopping & Food",
        "Travel",
        "Utilities",
        "Other"
    ]
    
    let categoryIconMap: [String: String] = [
        "Social": "person.2.fill",
        "Games": "gamecontroller.fill",
        "Entertainment": "tv.fill",
        "Creativity": "paintbrush.fill",
        "Education": "graduationcap.fill",
        "Health & Fitness": "heart.fill",
        "Information & Reading": "newspaper.fill",
        "Productivity & Finance": "briefcase.fill",
        "Shopping & Food": "cart.fill",
        "Travel": "airplane",
        "Utilities": "wrench.and.screwdriver.fill",
        "Other": "ellipsis.circle.fill",
        "System": "gearshape.fill",
    ]

    @State private var inputs: [String: String] = [:]

    var body: some View {

        VStack(spacing: 0) {

            // ✅ Report зафиксирован
//            ReportView().padding()

            Divider()

            // ✅ Скроллятся только поля
            ScrollView {

                VStack(spacing: 16) {

                    ForEach(categories, id: \.self) { category in
                        HStack {
                            Image(systemName: categoryIconMap[category] ?? "square.grid.2x2.fill")

                            Text(category)
                                .frame(width: 180, alignment: .leading)

                            TextField("0", text: binding(for: category))
                                .keyboardType(.numberPad)
                                .textFieldStyle(.roundedBorder)
                        }
                    }
                }
                .padding()
            }

            Divider()

            // ✅ Кнопка фиксирована снизу
            Button(action: submit) {
                Text("Submit")
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .buttonStyle(.borderedProminent)
            .padding()
        }
    }

    private func binding(for category: String) -> Binding<String> {
        Binding(
            get: { inputs[category] ?? "" },
            set: { inputs[category] = $0 }
        )
    }

    private func submit() {

        var payload: [String: Any] = [:]

        for (key, value) in inputs {
            payload[key] = Int(value) ?? 0
        }

        onSubmit(payload)
    }
}
