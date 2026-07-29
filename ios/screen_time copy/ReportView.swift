//import DeviceActivity
//import FamilyControls
//import Foundation
//import SwiftUI
//
//struct ReportView: View {
//    private var context: DeviceActivityReport.Context = .init(
//            rawValue: "Category Activity"
//        )
//        @State private var filter = DeviceActivityFilter(
//            segment: .daily(
//                during: Calendar.current.dateInterval(
//                    of: .day,
//                    for: .now
//                )!
//            ),
//            users: .all,
//            devices: .init([.iPhone, .iPad, .mac])
//        )
//    var body: some View {
//            DeviceActivityReport(context, filter: filter)
//    }
//}
