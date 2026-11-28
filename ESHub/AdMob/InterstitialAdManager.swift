//
//  InterstitialAdManager.swift
//  ESHub
//
//  Created by 泉七海 on 2025/05/01.
//

import SwiftUI
import GoogleMobileAds

/// インタースティシャル広告の読み込みと表示を管理する
final class InterstitialAdManager: NSObject, ObservableObject, FullScreenContentDelegate {
    private var interstitialAd: InterstitialAd?

    func load() {
        InterstitialAd.load(with: AppConfiguration.interstitialAdUnitID, request: Request()) { [weak self] ad, error in
            if let error {
                print("インタースティシャル広告の読み込み失敗: \(error)")
                return
            }
            self?.interstitialAd = ad
            ad?.fullScreenContentDelegate = self
        }
    }

    func present() {
        guard let interstitialAd, let root = UIApplication.shared.topViewController else {
            print("広告の準備ができていません")
            load()
            return
        }
        interstitialAd.present(from: root)
        self.interstitialAd = nil
    }

    // MARK: - FullScreenContentDelegate

    func ad(_ ad: FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        print("インタースティシャル広告の表示失敗: \(error)")
        load()
    }
}
