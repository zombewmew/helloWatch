//
//  WatchHealthKitManager.swift
//  helloWatch
//
//  Created by christina on 01.09.2025.
//

import Foundation
import HealthKit

import Foundation
import HealthKit

final class WatchHealthKitManager: ObservableObject {
    static let shared = WatchHealthKitManager()
    private let store = HKHealthStore()

    @Published var lastHeartRate: Int? = nil

    private var heartRateType: HKQuantityType { .quantityType(forIdentifier: .heartRate)! }
    private var liveQuery: HKAnchoredObjectQuery?

    func requestAuthAndStart() {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        store.requestAuthorization(toShare: nil, read: [heartRateType]) { [weak self] ok, err in
            DispatchQueue.main.async {
                if ok {
                    self?.pullLastSamples()
                    self?.startLive()
                } else {
                    print("HK auth failed:", err?.localizedDescription ?? "nil")
                }
            }
        }
    }

    func pullLastSamples() {
        let pred = HKQuery.predicateForSamples(withStart: Date().addingTimeInterval(-24*3600), end: nil, options: .strictStartDate)
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
        let q = HKSampleQuery(sampleType: heartRateType, predicate: pred, limit: 1, sortDescriptors: [sort]) { [weak self] _, samples, _ in
            guard let s = (samples as? [HKQuantitySample])?.first else { return }
            let bpm = s.quantity.doubleValue(for: HKUnit.count().unitDivided(by: .minute()))
            DispatchQueue.main.async { self?.lastHeartRate = Int(bpm.rounded()) }
        }
        store.execute(q)
    }

    private func startLive() {
        let pred = HKQuery.predicateForSamples(withStart: Date().addingTimeInterval(-600), end: nil, options: .strictStartDate)

        if let q = liveQuery { store.stop(q) }

        liveQuery = HKAnchoredObjectQuery(type: heartRateType,
                                          predicate: pred,
                                          anchor: nil,
                                          limit: HKObjectQueryNoLimit) { [weak self] _, samples, _, _, _ in
            self?.apply(samples)
        }
        liveQuery?.updateHandler = { [weak self] _, samples, _, _, _ in
            self?.apply(samples)
        }
        if let q = liveQuery {
            store.execute(q)
        }
    }

    private func apply(_ samples: [HKSample]?) {
        guard let s = (samples?.last as? HKQuantitySample) else { return }
        let bpm = s.quantity.doubleValue(for: HKUnit.count().unitDivided(by: .minute()))
        DispatchQueue.main.async { self.lastHeartRate = Int(bpm.rounded()) }
    }
}
