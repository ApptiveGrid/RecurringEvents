"
Recurrences in Europe/Berlin. Summer time begins on 2027-03-28 at 02:00 (the clock jumps to
03:00) and ends on 2026-10-25 at 03:00 (the clock goes back to 02:00); both are Sundays.
2026-11-09 is a Monday.
"
Class {
	#name : 'RERecurrenceTest',
	#superclass : 'TestCase',
	#category : 'RecurringEvents-Tests',
	#package : 'RecurringEvents-Tests'
}

{ #category : 'helpers' }
RERecurrenceTest >> every: aWeekdaySymbol from: aString [

	^ RERecurrence
		  anchor: (self zoned: aString)
		  rule: (REDayInWeekExpression new weekdays: { aWeekdaySymbol })
]

{ #category : 'helpers' }
RERecurrenceTest >> everyHourFrom: aString [
	"every hour from the local time aString in Berlin on"

	^ RERecurrence
		  anchor: (self zoned: aString , '[Europe/Berlin]')
		  rule: (self hourlyFrom: aString)
]

{ #category : 'helpers' }
RERecurrenceTest >> hourlyFrom: aString [
	"the rule every hour, counted from the local time aString"

	^ REDurationExpression new
		  duration: 1 hour;
		  start: (self local: aString);
		  yourself
]

{ #category : 'helpers' }
RERecurrenceTest >> local: aString [
	"a local time as the rule sees it, with offset zero"

	^ (self zoned: aString , '[Europe/Berlin]') localDateAndTime
]

{ #category : 'helpers' }
RERecurrenceTest >> moment: aString [

	^ DateAndTime fromString: aString
]

{ #category : 'helpers' }
RERecurrenceTest >> zoned: aString [

	^ REZonedDateAndTime fromString: aString
]

{ #category : 'tests' }
RERecurrenceTest >> testAMondayAfterTheClockChangeIsStillNineInBerlin [

	self
		assert: ((self every: #Monday from: '2026-11-09T09:00:00[Europe/Berlin]')
				 nextOccurrenceAfter: (self moment: '2027-03-22T08:00:00Z'))
		equals: (self moment: '2027-03-29T07:00:00Z')
]

{ #category : 'tests' }
RERecurrenceTest >> testARuleThatEndsHasNoOccurrenceAfterItsEnd [

	| recurrence |
	recurrence := RERecurrence
		              anchor: (self zoned: '2026-11-09T09:00:00[Europe/Berlin]')
		              rule: (REIntersectionTemporalExpression new expressions: {
					               (REDayInWeekExpression new weekdays: #( #Monday )).
					               (REAbsoluteRangeExpression new
						                from: nil
						                to: (self local: '2026-11-24T00:00:00')) }).
	self
		assert: (recurrence nextOccurrenceAfter: (self moment: '2026-11-16T08:00:00Z'))
		equals: (self moment: '2026-11-23T08:00:00Z').
	self assert: (recurrence nextOccurrenceAfter: (self moment: '2026-11-23T08:00:00Z')) isNil
]

{ #category : 'tests' }
RERecurrenceTest >> testATimeTheClockJumpsOverIsTakenWithTheOffsetBeforeTheJump [
	"02:30 does not exist on 2027-03-28; it is read with +01:00, the moment that is 03:30
	summer time"

	self
		assert: ((self every: #Sunday from: '2027-03-21T02:30:00[Europe/Berlin]')
				 nextOccurrenceAfter: (self moment: '2027-03-21T02:00:00Z'))
		equals: (self moment: '2027-03-28T01:30:00Z')
]

{ #category : 'tests' }
RERecurrenceTest >> testATimeThatComesTwiceOccursOnceAtTheFirst [
	"02:30 comes twice on 2026-10-25, at 00:30Z and at 01:30Z; the second is no occurrence"

	| recurrence |
	recurrence := self every: #Sunday from: '2026-10-18T02:30:00[Europe/Berlin]'.
	self
		assert: (recurrence nextOccurrenceAfter: (self moment: '2026-10-18T12:00:00Z'))
		equals: (self moment: '2026-10-25T00:30:00Z').
	self
		assert: (recurrence nextOccurrenceAfter: (self moment: '2026-10-25T00:30:00Z'))
		equals: (self moment: '2026-11-01T01:30:00Z')
]

{ #category : 'tests' }
RERecurrenceTest >> testAnEndBeforeTheTimeOfDayKeepsThatDayOut [
	"the interval answers 1 February at midnight, which is before the end; 9:00 is not"

	| recurrence |
	recurrence := RERecurrence
		              anchor: (self zoned: '2026-11-01T09:00:00[Europe/Berlin]')
		              rule: (REIntersectionTemporalExpression new expressions: {
					               (REIntervalExpression new
						                start: (self local: '2026-11-01T09:00:00')
						                unit: #month
						                interval: 3).
					               (REDayInMonthExpression new day: 1).
					               (REAbsoluteRangeExpression new
						                from: nil
						                to: (self local: '2027-02-01T05:00:00')) }).
	self assert: (recurrence nextOccurrenceAfter: (self moment: '2026-11-01T08:00:00Z')) isNil
]

{ #category : 'tests' }
RERecurrenceTest >> testAnHourlyScheduleIsReadFromJson [
	"as the front end writes every hour: the start of the rule is the local time, with
	offset zero"

	| recurrence |
	recurrence := RERecurrence fromJsonString:
		'{"start": "2026-12-09T09:00:00+01:00[Europe/Berlin]", "rule": {"type": "duration", "every": "PT1H", "start": "2026-12-09T09:00:00+00:00"}}'.
	self
		assert: (recurrence nextOccurrenceAfter: (self moment: '2026-12-09T09:23:00Z'))
		equals: (self moment: '2026-12-09T10:00:00Z').
	self
		assert: ((RERecurrence fromJsonString: recurrence asJsonString) nextOccurrenceAfter:
				 (self moment: '2026-12-09T10:00:00Z'))
		equals: (self moment: '2026-12-09T11:00:00Z')
]

{ #category : 'tests' }
RERecurrenceTest >> testAnHourlyScheduleIsReadWithoutOffsets [
	"the start and the start of the rule may both leave the offset out: the zone gives the
	one, and the other is a local time"

	| recurrence |
	recurrence := RERecurrence fromJsonString:
		'{"start": "2026-12-09T09:00:00[Europe/Berlin]", "rule": {"type": "duration", "every": "PT1H", "start": "2026-12-09T09:00:00"}}'.
	self
		assert: (recurrence nextOccurrenceAfter: (self moment: '2026-12-01T00:00:00Z'))
		equals: (self moment: '2026-12-09T08:00:00Z').
	self
		assert: (recurrence nextOccurrenceAfter: (self moment: '2026-12-09T09:23:00Z'))
		equals: (self moment: '2026-12-09T10:00:00Z')
]

{ #category : 'tests' }
RERecurrenceTest >> testAnIntervalOfMonthsKeepsTheTimeOfTheAnchor [
	"every third month on the first: the interval answers the first of a month at midnight,
	and the occurrence is at 9:00 nonetheless -- in winter and in summer"

	| recurrence |
	recurrence := RERecurrence
		              anchor: (self zoned: '2026-11-01T09:00:00[Europe/Berlin]')
		              rule: (REIntersectionTemporalExpression new expressions: {
					               (REIntervalExpression new
						                start: (self local: '2026-11-01T09:00:00')
						                unit: #month
						                interval: 3).
					               (REDayInMonthExpression new day: 1) }).
	self
		assert: (recurrence nextOccurrenceAfter: (self moment: '2026-11-01T08:00:00Z'))
		equals: (self moment: '2027-02-01T08:00:00Z').
	self
		assert: (recurrence nextOccurrenceAfter: (self moment: '2027-02-01T08:00:00Z'))
		equals: (self moment: '2027-05-01T07:00:00Z')
]

{ #category : 'tests' }
RERecurrenceTest >> testAnOccurrenceIsNotAfterItself [

	self
		assert: ((self every: #Monday from: '2026-11-09T09:00:00[Europe/Berlin]')
				 nextOccurrenceAfter: (self moment: '2026-11-16T08:00:00Z'))
		equals: (self moment: '2026-11-23T08:00:00Z')
]

{ #category : 'tests' }
RERecurrenceTest >> testEveryHourBeginsAtTheAnchor [

	| recurrence |
	recurrence := self everyHourFrom: '2026-12-09T09:00:00'.
	self
		assert: (recurrence nextOccurrenceAfter: (self moment: '2026-12-01T00:00:00Z'))
		equals: (self moment: '2026-12-09T08:00:00Z').
	self
		assert: (recurrence nextOccurrenceAfter: (self moment: '2026-12-09T08:00:00Z'))
		equals: (self moment: '2026-12-09T09:00:00Z').
	self
		assert: (recurrence nextOccurrenceAfter: (self moment: '2026-12-09T09:23:00Z'))
		equals: (self moment: '2026-12-09T10:00:00Z').
	self
		assert: (recurrence nextOccurrenceAfter: (self moment: '2026-12-09T22:30:00Z'))
		equals: (self moment: '2026-12-09T23:00:00Z')
]

{ #category : 'tests' }
RERecurrenceTest >> testEveryHourEndsWithItsRange [

	| recurrence |
	recurrence := RERecurrence
		              anchor: (self zoned: '2026-12-09T09:00:00[Europe/Berlin]')
		              rule: (REIntersectionTemporalExpression new expressions: {
					               (self hourlyFrom: '2026-12-09T09:00:00').
					               (REAbsoluteRangeExpression new
						                from: nil
						                to: (self local: '2026-12-10T00:00:00')) }).
	self
		assert: (recurrence nextOccurrenceAfter: (self moment: '2026-12-09T21:30:00Z'))
		equals: (self moment: '2026-12-09T22:00:00Z').
	self assert: (recurrence nextOccurrenceAfter: (self moment: '2026-12-09T22:00:00Z')) isNil
]

{ #category : 'tests' }
RERecurrenceTest >> testEveryHourIsEveryFullHourOfTheClock [
	"the clock goes back from 03:00 to 02:00 on 2026-10-25: 02:00 is the first of the two,
	at 00:00Z, and the next full hour is 03:00, at 02:00Z"

	| recurrence |
	recurrence := self everyHourFrom: '2026-10-24T09:00:00'.
	self
		assert: (recurrence nextOccurrenceAfter: (self moment: '2026-10-24T23:00:00Z'))
		equals: (self moment: '2026-10-25T00:00:00Z').
	self
		assert: (recurrence nextOccurrenceAfter: (self moment: '2026-10-25T00:00:00Z'))
		equals: (self moment: '2026-10-25T02:00:00Z').
	self
		assert: (recurrence nextOccurrenceAfter: (self moment: '2026-10-25T01:30:00Z'))
		equals: (self moment: '2026-10-25T02:00:00Z')
]

{ #category : 'tests' }
RERecurrenceTest >> testEveryHourOnWorkdaysSkipsTheWeekend [
	"2026-12-11 is a Friday; after 23:00 on it comes Monday at 00:00"

	| recurrence |
	recurrence := RERecurrence
		              anchor: (self zoned: '2026-12-11T09:00:00[Europe/Berlin]')
		              rule: (REIntersectionTemporalExpression new expressions: {
					               (self hourlyFrom: '2026-12-11T09:00:00').
					               (REDayInWeekExpression new weekdays:
						                #( #Monday #Tuesday #Wednesday #Thursday #Friday )) }).
	self
		assert: (recurrence nextOccurrenceAfter: (self moment: '2026-12-11T21:30:00Z'))
		equals: (self moment: '2026-12-11T22:00:00Z').
	self
		assert: (recurrence nextOccurrenceAfter: (self moment: '2026-12-11T22:00:00Z'))
		equals: (self moment: '2026-12-13T23:00:00Z')
]

{ #category : 'tests' }
RERecurrenceTest >> testEveryHourOverTheJumpToSummerTime [
	"the clock jumps from 02:00 to 03:00 on 2027-03-28: 02:00 is taken with the offset
	before the jump, the moment 03:00 summer time is, and is there once"

	| recurrence |
	recurrence := self everyHourFrom: '2027-03-27T09:00:00'.
	self
		assert: (recurrence nextOccurrenceAfter: (self moment: '2027-03-28T00:00:00Z'))
		equals: (self moment: '2027-03-28T01:00:00Z').
	self
		assert: (recurrence nextOccurrenceAfter: (self moment: '2027-03-28T01:00:00Z'))
		equals: (self moment: '2027-03-28T02:00:00Z')
]

{ #category : 'tests' }
RERecurrenceTest >> testEveryOtherMondayCountsFromTheAnchor [

	| recurrence |
	recurrence := RERecurrence
		              anchor: (self zoned: '2026-11-09T09:00:00[Europe/Berlin]')
		              rule: (REIntersectionTemporalExpression new expressions: {
					               (REIntervalExpression new
						                start: (self local: '2026-11-09T09:00:00')
						                unit: #week
						                interval: 2).
					               (REDayInWeekExpression new weekdays: #( #Monday )) }).
	self
		assert: (recurrence nextOccurrenceAfter: (self moment: '2026-11-09T08:00:00Z'))
		equals: (self moment: '2026-11-23T08:00:00Z').
	self
		assert: (recurrence nextOccurrenceAfter: (self moment: '2026-11-23T08:00:00Z'))
		equals: (self moment: '2026-12-07T08:00:00Z')
]

{ #category : 'tests' }
RERecurrenceTest >> testItIsWrittenAsJsonAndReadBackAsItself [

	| recurrence read |
	recurrence := RERecurrence
		              anchor: (self zoned: '2026-11-09T09:00:00[Europe/Berlin]')
		              rule: (REIntersectionTemporalExpression new expressions: {
					               (REIntervalExpression new
						                start: (self local: '2026-11-09T09:00:00')
						                unit: #week
						                interval: 2).
					               (REDayInWeekExpression new weekdays: #( #Monday )) }).
	read := RERecurrence fromJsonString: recurrence asJsonString.
	self
		assert: (recurrence asJsonDict at: 'start')
		equals: '2026-11-09T09:00:00+01:00[Europe/Berlin]'.
	self assert: read asJsonDict equals: recurrence asJsonDict.
	self
		assert: (read nextOccurrenceAfter: (self moment: '2026-11-09T08:00:00Z'))
		equals: (self moment: '2026-11-23T08:00:00Z')
]

{ #category : 'tests' }
RERecurrenceTest >> testNothingOccursBeforeTheDayOfTheAnchor [

	self
		assert: ((self every: #Monday from: '2026-11-18T09:00:00[Europe/Berlin]')
				 nextOccurrenceAfter: (self moment: '2026-11-09T00:00:00Z'))
		equals: (self moment: '2026-11-23T08:00:00Z')
]

{ #category : 'tests' }
RERecurrenceTest >> testTheSameDayCountsWhileItsTimeIsStillAhead [

	self
		assert: ((self every: #Monday from: '2026-11-09T09:00:00[Europe/Berlin]')
				 nextOccurrenceAfter: (self moment: '2026-11-16T07:00:00Z'))
		equals: (self moment: '2026-11-16T08:00:00Z')
]

{ #category : 'tests' }
RERecurrenceTest >> testTheTimeOfDayComesFromTheAnchorNotFromTheMomentAskedAfter [
	"asked on a Wednesday at 10:23, the next Monday is at 9:00"

	self
		assert: ((self every: #Monday from: '2026-11-09T09:00:00[Europe/Berlin]')
				 nextOccurrenceAfter: (self moment: '2026-11-11T09:23:00Z'))
		equals: (self moment: '2026-11-16T08:00:00Z')
]

{ #category : 'tests' }
RERecurrenceTest >> testWithoutARuleTheAnchorIsTheOnlyOccurrence [

	| recurrence |
	recurrence := RERecurrence anchor: (self zoned: '2026-11-20T15:00:00[Europe/Berlin]').
	self
		assert: (recurrence nextOccurrenceAfter: (self moment: '2026-11-10T00:00:00Z'))
		equals: (self moment: '2026-11-20T14:00:00Z').
	self assert: (recurrence nextOccurrenceAfter: (self moment: '2026-11-20T14:00:00Z')) isNil.
	self assert: (recurrence asJsonDict keys) asArray equals: #( 'start' )
]
