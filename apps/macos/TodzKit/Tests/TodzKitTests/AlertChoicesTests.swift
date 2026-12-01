import Testing
@testable import TodzKit

private let none = AlertChoices(reminders: [])
private let one = AlertChoices(reminders: [.fifteenMinutesBefore])
private let two = AlertChoices(reminders: [.fifteenMinutesBefore, .oneDayBefore])

@Suite struct AlertChoicesTests {
    @Test func theFirstReminderIsTheFirstSlotAndTheSecondIsTheSecondSlot() {
        #expect(two.chosen(in: .first) == .fifteenMinutesBefore)
        #expect(two.chosen(in: .second) == .oneDayBefore)
        #expect(one.chosen(in: .second) == nil)
        #expect(none.chosen(in: .first) == nil)
    }

    @Test func aTimedTaskOffersTheNinePresetsOfTheTimedKind() {
        #expect(none.options(in: .first, kind: .timed) == ReminderPreset.presets(of: .timed))
        #expect(none.options(in: .first, kind: .timed).count == 9)
    }

    @Test func anAllDayTaskOffersTheFourPresetsOfTheAllDayKind() {
        #expect(none.options(in: .second, kind: .allDay) == ReminderPreset.presets(of: .allDay))
        #expect(none.options(in: .second, kind: .allDay).count == 4)
    }

    @Test func aSlotNeverOffersThePresetTheOtherSlotChose() {
        #expect(!two.options(in: .first, kind: .timed).contains(.oneDayBefore))
        #expect(two.options(in: .first, kind: .timed).contains(.fifteenMinutesBefore))
        #expect(!two.options(in: .second, kind: .timed).contains(.fifteenMinutesBefore))
        #expect(two.options(in: .second, kind: .timed).contains(.oneDayBefore))
    }

    @Test func choosingAPresetInAnEmptySlotAddsIt() {
        #expect(none.setting(.atTime, in: .first) == [.atTime])
        #expect(one.setting(.oneDayBefore, in: .second) == [.fifteenMinutesBefore, .oneDayBefore])
    }

    @Test func theListStaysInCalendarsOrderWhateverTheSlot() {
        #expect(one.setting(.atTime, in: .second) == [.atTime, .fifteenMinutesBefore])
        #expect(two.setting(.thirtyMinutesBefore, in: .first) == [.thirtyMinutesBefore, .oneDayBefore])
    }

    @Test func choosingNoneClearsOnlyThatSlot() {
        #expect(two.setting(nil, in: .first) == [.oneDayBefore])
        #expect(two.setting(nil, in: .second) == [.fifteenMinutesBefore])
        #expect(one.setting(nil, in: .first) == [])
    }

    @Test func replacingAPresetKeepsTheOtherSlot() {
        #expect(two.setting(.fiveMinutesBefore, in: .first) == [.fiveMinutesBefore, .oneDayBefore])
        #expect(two.setting(.twoDaysBefore, in: .second) == [.fifteenMinutesBefore, .twoDaysBefore])
    }

    @Test func aPresetTheOtherSlotHoldsIsNotCountedTwice() {
        #expect(two.setting(.oneDayBefore, in: .first) == [.oneDayBefore])
    }
}
