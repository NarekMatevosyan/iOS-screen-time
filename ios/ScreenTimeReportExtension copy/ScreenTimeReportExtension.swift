//
//  ScreenTimeReportExtension.swift
//  ScreenTimeReportExtension
//
//  Created by Matevosyan Narek on 28.01.26.
//

import DeviceActivity
import ExtensionKit
import SwiftUI

@main
struct ScreenTimeReportExtension: DeviceActivityReportExtension {
    var body: some DeviceActivityReportScene {
        // Create a report for each DeviceActivityReport.Context that your app supports.
        CategoryReport { data in
                    CategoryView(data: data)
                }
        // Add more reports here...
    }
}
