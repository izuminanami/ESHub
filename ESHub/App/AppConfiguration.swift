//
//  AppConfiguration.swift
//  ESHub
//
//  Created by 泉七海 on 2026/04/18.
//

import Foundation

enum AppConfiguration {
    static let appStoreURL = "https://apps.apple.com/jp/app/eshub/id6745217075"
    static let removeAdsProductID = "com.NanamiIzumi.ESHub.removeAds"

    static var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "???"
    }

    static var adMobAppID: String {
        infoValue(for: "GADApplicationIdentifier")
    }

    static var bannerAdUnitID: String {
        #if DEBUG
        return "ca-app-pub-3940256099942544/2934735716"
        #else
        return infoValue(for: "GADBannerAdUnitID")
        #endif
    }

    static var interstitialAdUnitID: String {
        #if DEBUG
        return "ca-app-pub-3940256099942544/4411468910"
        #else
        return infoValue(for: "GADInterstitialAdUnitID")
        #endif
    }

    private static func infoValue(for key: String) -> String {
        Bundle.main.object(forInfoDictionaryKey: key) as? String ?? ""
    }
}
