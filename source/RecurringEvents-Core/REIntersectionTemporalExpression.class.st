Class {
	#name : 'REIntersectionTemporalExpression',
	#superclass : 'RETemporalExpression',
	#instVars : [
		'expressions'
	],
	#category : 'RecurringEvents-Core',
	#package : 'RecurringEvents-Core'
}

{ #category : 'json' }
REIntersectionTemporalExpression class >> fromJsonDict: aDict [
	^ self new expressions: ((aDict at: 'expressions') collect: [ :each | RETemporalExpression fromJsonDict: each ])
]

{ #category : 'json' }
REIntersectionTemporalExpression >> asJsonDict [
	^ Dictionary new
		at: 'type' put: 'intersection';
		at: 'expressions' put: (expressions collect: [ :each | each asJsonDict ]) asArray;
		yourself
]

{ #category : 'accessing' }
REIntersectionTemporalExpression >> expressions [
	^ expressions
]

{ #category : 'accessing' }
REIntersectionTemporalExpression >> expressions: aCollection [
	expressions := aCollection
]

{ #category : 'testing' }
REIntersectionTemporalExpression >> includes: aDateAndTime [
	^ expressions allSatisfy: [ :each | each includes: aDateAndTime ]
]

{ #category : 'testing' }
REIntersectionTemporalExpression >> includesNothingFrom: aDateAndTime [

	^ expressions anySatisfy: [ :each | each includesNothingFrom: aDateAndTime ]
]

{ #category : 'private' }
REIntersectionTemporalExpression >> maxNextOccurrenceAfter: aDateAndTime [
	"Answers the latest of each sub-expression's next occurrence after aDateAndTime, or nil if any sub-expression has no further occurrence."
	| result next |
	result := nil.
	expressions do: [ :each |
		next := each nextOccurrenceAfter: aDateAndTime.
		next ifNil: [ ^ nil ].
		(result isNil or: [ next > result ]) ifTrue: [ result := next ] ].
	^ result
]

{ #category : 'as yet unclassified' }
REIntersectionTemporalExpression >> nextOccurrenceAfter: aDateAndTime [
	| candidate |
	candidate := aDateAndTime.
	[ candidate := self maxNextOccurrenceAfter: candidate.
	  candidate notNil and: [ (self includes: candidate) not ] ] whileTrue.
	^ candidate
]

{ #category : 'accessing' }
REIntersectionTemporalExpression >> nextTimeAfter: aDateAndTime [
	"the earliest next time of my parts that recur within a day. The other parts only filter
	those times (#includes:): every hour on workdays is every hour, of which the workdays
	count"

	| times |
	times := (expressions select: [ :each | each recursWithinDay ])
		         collect: [ :each | each nextTimeAfter: aDateAndTime ].
	(times isEmpty or: [ times includes: nil ]) ifTrue: [ ^ nil ].
	^ times detectMin: [ :each | each ]
]

{ #category : 'printing' }
REIntersectionTemporalExpression >> printOn: aStream [
	aStream nextPutAll: (String with: $().
	expressions
		do: [ :each | each printOn: aStream ]
		separatedBy: [ aStream nextPutAll: ' and ' ].
	aStream nextPutAll: (String with: $))
]

{ #category : 'testing' }
REIntersectionTemporalExpression >> recursWithinDay [

	^ expressions anySatisfy: [ :each | each recursWithinDay ]
]
