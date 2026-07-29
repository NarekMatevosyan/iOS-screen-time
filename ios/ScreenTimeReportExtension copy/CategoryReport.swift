import DeviceActivity
import ExtensionKit
import SwiftUI
internal import ManagedSettings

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

extension DeviceActivityReport.Context {
    // If your app initializes a DeviceActivityReport with this context, then the system will use
    // your extension's corresponding DeviceActivityReportScene to render the contents of the
    // report.
    static let categoryActivity = Self("Category Activity")
}


struct CategoryReport: DeviceActivityReportScene {
    // Define which context your scene will represent.
        let context: DeviceActivityReport.Context = .categoryActivity
        
        // Define the custom configuration and the resulting view for this report.
        let content: (DeviceActivityResults<DeviceActivityData>) -> CategoryView
        
    func makeConfiguration(
        representing data: DeviceActivityResults<DeviceActivityData>
    ) async -> DeviceActivityResults<DeviceActivityData> {
        return data
    }
}

struct CategoryView: View {
    let data: DeviceActivityResults<DeviceActivityData>

    @State private var categories: [CategoryUsage] = []

    var body: some View {
        VStack(alignment: .leading) {
            ForEach(categories) { category in
                HStack {
                    Label {
                        Text(category.name)
                    } icon: {
                        Image(systemName: categoryIconMap[category.name] ?? "square.grid.2x2.fill")
                    }

                    Spacer()

                    Text("\(Int(category.duration / 60)) min")
                }
            }
        }
        .task {
            categories = await extractCategories(from: data)
        }
    }
}

func extractCategories(
    from data: DeviceActivityResults<DeviceActivityData>
) async -> [CategoryUsage] {

    var result: [CategoryUsage] = []

    for await day in data {
        for await segment in day.activitySegments {
            for await category in segment.categories {

                guard let name = category.category.localizedDisplayName else {
                    continue
                }

                guard name != "System" else {
                    continue
                }

                result.append(
                    CategoryUsage(
                        name: name,
                        duration: category.totalActivityDuration
                    )
                )
            }
        }
    }

    return result
}

struct CategoryUsage: Identifiable {
    let id = UUID()
    let name: String
    let duration: TimeInterval
}
