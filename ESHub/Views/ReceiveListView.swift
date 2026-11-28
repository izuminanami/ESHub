//
//  ReceiveListView.swift
//  ESHub
//
//  Created by 泉七海 on 2025/04/22.
//

import SwiftUI

struct ReceiveListView: View {
    @Environment(\.editMode) private var editMode
    @State private var entries: [LiveEntry] = []
    @State private var isLoading = true
    @State private var isShowingExportDialog = false
    @State private var shareText: String?
    @State private var startTime = Date()
    @State private var breakMinutes = 10

    let live: LiveEvent

    /// 並べ替えた順番を端末に保存するキー
    private var orderKey: String {
        "sortedOrder_\(live.id)"
    }

    var body: some View {
        NavigationStack {
            ScreenContainer {
                if isLoading {
                    ProgressView("loading...")
                } else if entries.isEmpty {
                    emptyView
                } else {
                    entryListView
                }
            }
            .shareSheet(text: $shareText)
            .task {
                await loadEntries()
            }
        }
        .navigationTitle("参加バンドリスト")
        .toolbar {
            if !entries.isEmpty {
                EditButton()
            }
        }
    }

    // MARK: - Subviews

    private var emptyView: some View {
        VStack(spacing: 30) {
            Text("提出されたESはありません")

            Button {
                shareText = live.entryShareMessage
            } label: {
                MiddleButtonLabelComponent(text: "告知をする")
            }
        }
    }

    private var entryListView: some View {
        VStack {
            timeTableSettings
                .padding()

            List {
                ForEach(entries) { entry in
                    NavigationLink {
                        ReceiveDetailView(entry: entry)
                    } label: {
                        HStack {
                            Text(entry.bandName)
                            Spacer()
                                .padding()
                            Text(entry.totalDurationText)
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                    }
                }
                .onMove(perform: editMode?.wrappedValue.isEditing == true ? moveEntry : nil)
            }
            .scrollContentBackground(.hidden)
            .background(Color.background)

            Button {
                isShowingExportDialog = true
            } label: {
                SmallButtonLabelComponent(text: "出力")
            }
            .confirmationDialog("", isPresented: $isShowingExportDialog) {
                Button("タイムテーブルを出力") {
                    shareText = EntryExporter.timeTable(entries: entries, startTime: startTime, breakMinutes: breakMinutes)
                }
                Button("音響要望のみを出力") {
                    shareText = EntryExporter.soundRequests(entries: entries)
                }
                Button("照明要望のみを出力") {
                    shareText = EntryExporter.lightingRequests(entries: entries)
                }
            }

            Spacer()
                .frame(height: 70)
        }
    }

    private var timeTableSettings: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading) {
                HStack {
                    Text("開始時間：")
                        .lineLimit(1)
                    DatePicker("", selection: $startTime, displayedComponents: .hourAndMinute)
                        .datePickerStyle(.compact)
                        .frame(width: 40)
                }
                HStack {
                    Text("転換時間：")
                        .lineLimit(1)
                    Spacer()
                    Picker("", selection: $breakMinutes) {
                        ForEach(0..<31) { number in
                            Text("\(number)").tag(number)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(width: 50, height: 50)
                    Text("分")
                }
            }
            .padding()

            Spacer()

            Button {
                entries.sort { $0.totalDurationSeconds < $1.totalDurationSeconds }
                saveOrder()
            } label: {
                Text("おまかせ並べ替え")
                    .foregroundColor(.primaryButton)
            }
        }
    }

    // MARK: - Actions

    private func loadEntries() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let fetched = try await FirestoreManager.shared.fetchEntries(for: live)
            if let savedOrder = UserDefaults.standard.stringArray(forKey: orderKey) {
                entries = fetched.sorted {
                    (savedOrder.firstIndex(of: $0.id) ?? Int.max) < (savedOrder.firstIndex(of: $1.id) ?? Int.max)
                }
            } else {
                entries = fetched
            }
        } catch {
            print("Error: \(error)")
        }
    }

    private func moveEntry(from source: IndexSet, to destination: Int) {
        entries.move(fromOffsets: source, toOffset: destination)
        saveOrder()
    }

    private func saveOrder() {
        UserDefaults.standard.set(entries.map(\.id), forKey: orderKey)
    }
}

#Preview {
    ReceiveListView(live: LiveEvent(id: "preview-live", name: "模擬データ"))
        .environmentObject(Store())
}
