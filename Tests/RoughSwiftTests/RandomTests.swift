import XCTest
@testable import RoughSwift

final class RandomTests: XCTestCase {

    // MARK: - randomSeed()

    func testRandomSeedInRange() {
        for _ in 0..<100 {
            let seed = randomSeed()
            XCTAssertGreaterThanOrEqual(seed, 0)
            XCTAssertLessThan(seed, 1 << 31)
        }
    }

    // MARK: - Random.next() range

    func testNextReturnsValuesInZeroToOneRange() {
        let rng = Random(seed: 42)
        for _ in 0..<1000 {
            let val = rng.next()
            XCTAssertGreaterThan(val, 0)
            XCTAssertLessThanOrEqual(val, 1)
        }
    }

    // MARK: - Determinism: same seed -> same sequence

    func testSameSeedProducesSameSequence() {
        let rng1 = Random(seed: 99)
        let rng2 = Random(seed: 99)
        for _ in 0..<100 {
            XCTAssertEqual(rng1.next(), rng2.next())
        }
    }

    // MARK: - Different seeds -> different sequences

    func testDifferentSeedsProduceDifferentSequences() {
        let rng1 = Random(seed: 1)
        let rng2 = Random(seed: 2)
        var allEqual = true
        for _ in 0..<20 {
            if rng1.next() != rng2.next() {
                allEqual = false
                break
            }
        }
        XCTAssertFalse(allEqual)
    }

    // MARK: - Seed 0 is deterministic (fix JS bug)

    func testSeedZeroIsDeterministic() {
        let rng1 = Random(seed: 0)
        let rng2 = Random(seed: 0)
        for _ in 0..<20 {
            XCTAssertEqual(rng1.next(), rng2.next())
        }
    }

    // MARK: - Cross-platform determinism: match JS output exactly

    func testSeed1MatchesJSOutput() {
        let expected: [Double] = [
            0.000022477935999631882, 0.08503244863823056, 0.6013282160274684,
            0.714315861929208, 0.7409711848013103, 0.4200615440495312,
            0.7907928149215877, 0.3599690799601376, 0.06745875580236316,
            0.3016013358719647, 0.5980838756076992, 0.10675945924594998,
            0.3858572612516582, 0.715857878793031, 0.1756672183983028,
            0.6322993044741452, 0.7197262714616954, 0.9068497275002301,
            0.5431961636058986, 0.6220134203322232
        ]
        let rng = Random(seed: 1)
        for (i, exp) in expected.enumerated() {
            let val = rng.next()
            XCTAssertEqual(val, exp, accuracy: 1e-15, "Mismatch at index \(i)")
        }
    }

    func testSeed12345MatchesJSOutput() {
        let expected: [Double] = [
            0.2774901199154556, 0.7255784389562905, 0.3968268590979278,
            0.22931551607325673, 0.2892763721756637, 0.6597612914629281,
            0.3373002070002258, 0.818292107898742, 0.7783403801731765,
            0.26849133940413594, 0.34544437704607844, 0.9455243912525475,
            0.40789015172049403, 0.26551369996741414, 0.6118111270479858,
            0.7349137333221734, 0.020821194630116224, 0.05988599034026265,
            0.7566397148184478, 0.7556740012951195
        ]
        let rng = Random(seed: 12345)
        for (i, exp) in expected.enumerated() {
            let val = rng.next()
            XCTAssertEqual(val, exp, accuracy: 1e-15, "Mismatch at index \(i)")
        }
    }

    func testSeed2147483647MatchesJSOutput() {
        let expected: [Double] = [
            0.9999775220640004, 0.9149675513617694, 0.39867178397253156,
            0.28568413807079196, 0.2590288151986897, 0.5799384559504688,
            0.2092071850784123, 0.6400309200398624, 0.9325412441976368,
            0.6983986641280353, 0.40191612439230084, 0.89324054075405,
            0.6141427387483418, 0.284142121206969, 0.8243327816016972,
            0.3677006955258548, 0.28027372853830457, 0.09315027249976993,
            0.4568038363941014, 0.3779865796677768
        ]
        let rng = Random(seed: 2147483647)
        for (i, exp) in expected.enumerated() {
            let val = rng.next()
            XCTAssertEqual(val, exp, accuracy: 1e-15, "Mismatch at index \(i)")
        }
    }
}
