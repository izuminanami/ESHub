//
//  HomeView.swift
//  ESHub
//
//  Created by 泉七海 on 2025/04/22.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: Store
    @EnvironmentObject private var router: AppRouter
    @State private var showInfo = false
    @State private var showPremium = false

    var body: some View {
        NavigationStack {
            ScreenContainer {
                VStack(spacing: 30) {
                    Button {
                        requestReview()
                    } label: {
                        Image("Logo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 200)
                    }

                    HStack {
                        if !store.isPurchased {
                            Button {
                                withAnimation { showPremium = true }
                            } label: {
                                AdRemoveIcon()
                            }
                        }

                        Spacer()

                        Button {
                            withAnimation { showInfo = true }
                        } label: {
                            Image(systemName: "questionmark.circle")
                                .font(.system(size: 30))
                        }
                    }
                    .foregroundColor(.emphasis)
                    .padding(.horizontal, 50)

                    NavigationLink {
                        LiveCreateView()
                    } label: {
                        LargeButtonLabelComponent(text: "ライブを開催する", systemName: "music.mic")
                    }

                    NavigationLink {
                        ReceiveLoginView()
                    } label: {
                        LargeButtonLabelComponent(text: "ESを確認する", systemName: "doc.text.magnifyingglass")
                    }

                    NavigationLink {
                        SubmitFormView()
                    } label: {
                        LargeButtonLabelComponent(text: "ESを提出する", systemName: "tray.and.arrow.up", fillColor: .popup, textColor: .text)
                    }

                    HStack {
                        Spacer()
                        Text("version \(AppConfiguration.appVersion)")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.trailing)
                }

                if showInfo {
                    InfoPopup { withAnimation { showInfo = false } }
                }

                if showPremium {
                    PremiumPopup { withAnimation { showPremium = false } }
                }
            }
            .navigationDestination(unwrapping: $router.entryLive) { live in
                SubmitFormView(live: live)
            }
            .navigationDestination(unwrapping: $router.manageLive) { live in
                ReceiveListView(live: live)
            }
            .alert("URLエラー", isPresented: $router.alertMessage.isPresent()) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(router.alertMessage ?? "")
            }
        }
        .navigationBarBackButtonHidden()
    }
}

#Preview {
    HomeView()
        .environmentObject(Store())
        .environmentObject(AppRouter())
}
