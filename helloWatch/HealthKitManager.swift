//
//  Manager.swift
//  helloWatch
//
//  Created by christina on 31.08.2025.
//

import Foundation
import HealthKit

final class HealthKitManager: ObservableObject {
    static let shared = HealthKitManager()
    private let store = HKHealthStore()

    @Published var todaySteps: Int = 0
    @Published var lastHeartRate: Int? = nil

    private var stepsQuery: HKObserverQuery?
    private var hrQueryTimer: Timer?

    private var stepType: HKQuantityType { .quantityType(forIdentifier: .stepCount)! }
    private var heartRateType: HKQuantityType { .quantityType(forIdentifier: .heartRate)! }

    func requestAuthorization() {
        let toRead: Set<HKObjectType> = [stepType, heartRateType]
        store.requestAuthorization(toShare: nil, read: toRead) { [weak self] success, error in
            DispatchQueue.main.async {
                if success {
                    self?.refreshAll()
                    self?.startObservers()
                } else {
                    print("HK auth failed:", error?.localizedDescription ?? "nil")
                }
            }
        }
    }

    func refreshAll() {
        fetchTodaySteps()
        fetchLatestHeartRate()
    }

    func fetchTodaySteps() {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: Date(), options: .strictStartDate)

        let sumOptions: HKStatisticsOptions = .cumulativeSum
        let query = HKStatisticsQuery(quantityType: stepType, quantitySamplePredicate: predicate, options: sumOptions) { [weak self] _, stats, _ in
            let sum = stats?.sumQuantity()?.doubleValue(for: HKUnit.count()) ?? 0
            DispatchQueue.main.async {
                self?.todaySteps = Int(sum)
            }
        }
        store.execute(query)
    }

    func fetchLatestHeartRate() {
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
        let q = HKSampleQuery(sampleType: heartRateType, predicate: nil, limit: 1, sortDescriptors: [sort]) { [weak self] _, samples, _ in
            guard let q = samples?.first as? HKQuantitySample else {
                DispatchQueue.main.async { self?.lastHeartRate = nil }
                return
            }
            let bpm = q.quantity.doubleValue(for: HKUnit.count().unitDivided(by: HKUnit.minute()))
            DispatchQueue.main.async { self?.lastHeartRate = Int(bpm.rounded()) }
        }
        store.execute(q)

        hrQueryTimer?.invalidate()
        hrQueryTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            self?.fetchLatestHeartRate()
        }
    }

    func startObservers() {
        let obs = HKObserverQuery(sampleType: stepType, predicate: nil) { [weak self] _, _, error in
            if let error { print("Observer error:", error); return }
            self?.fetchTodaySteps()
        }
        stepsQuery = obs
        store.execute(obs)
    }
}
