Class {
	#name : 'REDurationExpression',
	#superclass : 'RETemporalExpression',
	#instVars : [
		'duration',
		'start'
	],
	#category : 'RecurringEvents-Core',
	#package : 'RecurringEvents-Core'
}

{ #category : 'json' }
REDurationExpression class >> fromJsonDict: aDict [
	^ self new
		duration: (Duration fromISO8601Duration: (aDict at: 'every'));
		start: (self dateAndTimeFromString: (aDict at: 'start'));
		yourself
]

{ #category : 'json' }
REDurationExpression >> asJsonDict [
	^ Dictionary new
		at: 'type' put: 'duration';
		at: 'start' put: start asString;
		at: 'every' put: duration asISO8601Duration;
		yourself
]

{ #category : 'accessing' }
REDurationExpression >> duration: anObject [
	duration := anObject
]

{ #category : 'testing' }
REDurationExpression >> includes: aDateAndTime [
	^ aDateAndTime >= start and: [ ((aDateAndTime - start) / duration) isInteger ]
]

{ #category : 'initialize' }
REDurationExpression >> initialize [
	super initialize.
	start := DateAndTime now rounded.
]

{ #category : 'accessing' }
REDurationExpression >> nextOccurrenceAfter: aDateAndTime [
	"the first of my times strictly after aDateAndTime: my start, or my start and a whole
	number of durations after it, as #includes: has them"

	| periods |
	aDateAndTime ifNil: [ ^ start ].
	aDateAndTime < start ifTrue: [ ^ start ].
	periods := ((aDateAndTime - start) / duration) floor + 1.
	^ start + (duration * periods)
]

{ #category : 'printing' }
REDurationExpression >> printOn: aStream [
	aStream
		nextPutAll: 'every ';
		nextPutAll: duration asString
]

{ #category : 'testing' }
REDurationExpression >> recursWithinDay [
	"my times are my start and every whole number of durations after it. Unless the duration
	is a whole number of days, they come at more than one time of day"

	^ (duration asNanoSeconds \\ 1 day asNanoSeconds) ~= 0
]

{ #category : 'accessing' }
REDurationExpression >> start [
	^ start
]

{ #category : 'accessing' }
REDurationExpression >> start: aDateAndTime [
	start := aDateAndTime
]
